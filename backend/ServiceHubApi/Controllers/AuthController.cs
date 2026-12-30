using System.Security.Cryptography;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using ServiceHubApi.Auth;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Controllers;

[ApiController]
[Route("api/v1")]
public sealed partial class AuthController(
    ServiceHubDbContext db,
    IConfiguration configuration,
    IWebHostEnvironment environment,
    JwtTokenService tokenService,
    CurrentUserContext currentUser,
    IPasswordHasher<AccountsUser> passwordHasher) : ControllerBase
{
    [AllowAnonymous]
    [HttpPost("auth/signup/")]
    public async Task<IActionResult> SignUp(
        [FromBody] EmailSignUpDto request,
        CancellationToken cancellationToken)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        var passwordErrors = DjangoPasswordPolicy.Validate(email, request.Password);
        if (passwordErrors.Length > 0)
        {
            return BadRequest(ApiErrorContract.Create(
                "ValidationError",
                $"password: {passwordErrors[0]}",
                new Dictionary<string, string[]> { ["password"] = passwordErrors }));
        }

        if (await db.AccountsUser.AnyAsync(
                user => user.Email != null && user.Email.ToLower() == email,
                cancellationToken))
        {
            return BadRequest(ApiErrorContract.Validation(
                "email",
                "An account with this email address already exists."));
        }

        var user = new AccountsUser
        {
            Email = email,
            Phone = null,
            Name = request.Name.Trim(),
            Role = request.Role,
            IsActive = true,
            IsStaff = false,
            IsSuperuser = false,
            CreatedAt = DateTime.UtcNow,
        };
        user.Password = passwordHasher.HashPassword(user, request.Password);
        db.AccountsUser.Add(user);

        try
        {
            await using var transaction =
                await db.Database.BeginTransactionAsync(cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            await EnsureWorkerRelatedEntitiesAsync(user, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            var (access, refresh) = tokenService.CreateTokenPair(user);
            await transaction.CommitAsync(cancellationToken);

            return StatusCode(StatusCodes.Status201Created, new
            {
                success = true,
                access,
                refresh,
                user = ToUserResponse(user),
                is_new_user = true,
            });
        }
        catch (DbUpdateException exception)
            when (exception.InnerException is PostgresException
            {
                SqlState: PostgresErrorCodes.UniqueViolation,
                ConstraintName: "accounts_user_email_key",
            })
        {
            return BadRequest(ApiErrorContract.Validation(
                "email",
                "An account with this email address already exists."));
        }
    }

    [AllowAnonymous]
    [HttpPost("auth/login/")]
    public async Task<IActionResult> Login(
        [FromBody] EmailLoginDto request,
        CancellationToken cancellationToken)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        var user = await db.AccountsUser.SingleOrDefaultAsync(
            item => item.Email != null && item.Email.ToLower() == email,
            cancellationToken);
        var verificationResult = user is null || !user.IsActive
            ? PasswordVerificationResult.Failed
            : passwordHasher.VerifyHashedPassword(user, user.Password, request.Password);
        if (user is null || !user.IsActive || verificationResult == PasswordVerificationResult.Failed)
        {
            return BadRequest(ApiErrorContract.Create(
                "ValidationError",
                "Email or password is incorrect.",
                new Dictionary<string, object?> { ["detail"] = "Email or password is incorrect." }));
        }

        if (verificationResult == PasswordVerificationResult.SuccessRehashNeeded)
        {
            user.Password = passwordHasher.HashPassword(user, request.Password);
            await db.SaveChangesAsync(cancellationToken);
        }

        var (access, refresh) = tokenService.CreateTokenPair(user);
        return Ok(new
        {
            success = true,
            access,
            refresh,
            user = ToUserResponse(user),
            is_new_user = false,
        });
    }

    [AllowAnonymous]
    [HttpPost("auth/request-otp/")]
    public async Task<IActionResult> RequestOtp(
        [FromBody] RequestOtpDto request,
        CancellationToken cancellationToken)
    {
        var phone = NormalizePhone(request.Phone);
        if (!PakistaniPhonePattern().IsMatch(phone))
        {
            throw ApiException.BadRequest(
                $"phone: Enter a valid Pakistani mobile number (e.g., 03001234567 or +923001234567).",
                new Dictionary<string, string[]>
                {
                    ["phone"] = ["Enter a valid Pakistani mobile number (e.g., 03001234567 or +923001234567)."],
                });
        }

        var configuredCode = environment.IsDevelopment() ? configuration["Otp:DevCode"] : null;
        var code = string.IsNullOrEmpty(configuredCode)
            ? RandomNumberGenerator.GetInt32(100000, 1_000_000).ToString(System.Globalization.CultureInfo.InvariantCulture)
            : configuredCode;

        await db.AccountsOtpcode
            .Where(otp => otp.Phone == phone && !otp.IsUsed)
            .ExecuteUpdateAsync(update => update.SetProperty(otp => otp.IsUsed, true), cancellationToken);

        db.AccountsOtpcode.Add(new AccountsOtpcode
        {
            Phone = phone,
            Code = code,
            CreatedAt = DateTime.UtcNow,
            ExpiresAt = DateTime.UtcNow.AddMinutes(5),
            IsUsed = false,
            Attempts = 0,
        });
        await db.SaveChangesAsync(cancellationToken);

        return Ok(new
        {
            success = true,
            message = "OTP generated and sent successfully.",
            phone,
            dev_otp = environment.IsDevelopment() && configuration.GetValue<bool>("Application:Debug") ? code : null,
        });
    }

    [AllowAnonymous]
    [HttpPost("auth/verify-otp/")]
    public async Task<IActionResult> VerifyOtp(
        [FromBody] VerifyOtpDto request,
        CancellationToken cancellationToken)
    {
        var phone = NormalizePhone(request.Phone);
        var code = request.Code.Trim();
        var name = request.Name?.Trim() ?? string.Empty;
        var role = request.Role;

        var otp = await db.AccountsOtpcode
            .Where(item => item.Phone == phone && !item.IsUsed)
            .OrderByDescending(item => item.CreatedAt)
            .FirstOrDefaultAsync(cancellationToken);

        if (otp is null || DateTime.UtcNow > NormalizeUtc(otp.ExpiresAt))
        {
            return OtpFailure("OTP code has expired or is invalid. Please request a new one.");
        }

        if (otp.Attempts >= 5)
        {
            otp.IsUsed = true;
            await db.SaveChangesAsync(cancellationToken);
            return OtpFailure("Maximum verification attempts exceeded. Please request a new OTP.");
        }

        if (!string.Equals(otp.Code, code, StringComparison.Ordinal))
        {
            otp.Attempts += 1;
            await db.SaveChangesAsync(cancellationToken);
            var message = $"Incorrect OTP code. {5 - otp.Attempts} attempts remaining.";
            return OtpFailure(message);
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        otp.IsUsed = true;

        var user = await db.AccountsUser
            .SingleOrDefaultAsync(item => item.Phone == phone, cancellationToken);
        var isNewUser = user is null;
        if (user is null)
        {
            user = new AccountsUser
            {
                Phone = phone,
                Name = name,
                Role = role,
                Password = string.Empty,
                IsActive = true,
                IsStaff = false,
                IsSuperuser = false,
                CreatedAt = DateTime.UtcNow,
            };
            db.AccountsUser.Add(user);
            await db.SaveChangesAsync(cancellationToken);
        }
        else if (!user.IsActive)
        {
            throw ApiException.Unauthorized("Account is inactive.");
        }
        else if (name.Length > 0 && user.Name.Length == 0)
        {
            user.Name = name;
        }

        await EnsureWorkerRelatedEntitiesAsync(user, cancellationToken);

        await db.SaveChangesAsync(cancellationToken);
        var (access, refresh) = tokenService.CreateTokenPair(user);
        await transaction.CommitAsync(cancellationToken);

        return Ok(new
        {
            success = true,
            access,
            refresh,
            user = ToUserResponse(user),
            is_new_user = isNewUser,
        });
    }

    [AllowAnonymous]
    [HttpPost("auth/refresh/")]
    public async Task<IActionResult> Refresh(
        [FromBody] RefreshTokenDto request,
        CancellationToken cancellationToken)
    {
        var userId = tokenService.ValidateRefreshToken(request.Refresh);
        var user = await db.AccountsUser.SingleOrDefaultAsync(
            item => item.Id == userId && item.IsActive,
            cancellationToken);
        if (user is null)
        {
            throw ApiException.Unauthorized("User not found or inactive.");
        }

        return Ok(new { access = tokenService.CreateTokenPair(user).Access });
    }

    [Authorize]
    [HttpGet("me/")]
    public async Task<IActionResult> GetCurrentUser(CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(new { success = true, user = ToUserResponse(user) });
    }

    [Authorize]
    [HttpPatch("me/")]
    public async Task<IActionResult> UpdateCurrentUser(
        [FromBody] UserUpdateDto request,
        CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        if (request.Role is not null && request.Role != user.Role)
        {
            var hasJobs = await db.JobsJob.AnyAsync(job => job.CustomerId == user.Id, cancellationToken);
            var hasOffers = await db.OffersOffer.AnyAsync(offer => offer.WorkerId == user.Id, cancellationToken);
            if (hasJobs || hasOffers || user.Role == "admin")
            {
                throw ApiException.BadRequest(
                    "role: Role cannot be changed after account activity has started.",
                    new Dictionary<string, string[]>
                    {
                        ["role"] = ["Role cannot be changed after account activity has started."],
                    });
            }

            user.Role = request.Role;
        }

        if (request.Name is not null)
        {
            user.Name = request.Name.Trim();
        }

        await EnsureWorkerRelatedEntitiesAsync(user, cancellationToken);

        await db.SaveChangesAsync(cancellationToken);
        return Ok(new { success = true, user = ToUserResponse(user) });
    }

    private static string NormalizePhone(string phone) =>
        phone.Trim().Replace(" ", string.Empty, StringComparison.Ordinal)
            .Replace("-", string.Empty, StringComparison.Ordinal);

    private async Task EnsureWorkerRelatedEntitiesAsync(
        AccountsUser user,
        CancellationToken cancellationToken)
    {
        if (user.Role != "worker")
        {
            return;
        }

        if (!await db.WorkersWorkerprofile.AnyAsync(
                profile => profile.UserId == user.Id,
                cancellationToken))
        {
            db.WorkersWorkerprofile.Add(new WorkersWorkerprofile
            {
                UserId = user.Id,
                Bio = string.Empty,
                ExperienceYears = 0,
                CnicNumber = string.Empty,
                VerificationStatus = "pending",
                RejectionReason = string.Empty,
                Tier = "new",
                RatingAvg = 0m,
                RatingCount = 0,
                JobsCompleted = 0,
                IsAvailable = true,
            });
        }

        if (!await db.WalletWallet.AnyAsync(
                wallet => wallet.WorkerId == user.Id,
                cancellationToken))
        {
            db.WalletWallet.Add(new WalletWallet
            {
                WorkerId = user.Id,
                Balance = 0m,
            });
        }
    }

    private static DateTime NormalizeUtc(DateTime value) =>
        value.Kind == DateTimeKind.Unspecified
            ? DateTime.SpecifyKind(value, DateTimeKind.Utc)
            : value.ToUniversalTime();

    private static UserResponseDto ToUserResponse(AccountsUser user) =>
        new(user.Id, user.Phone, user.Email, user.Name, user.Role, user.IsActive, NormalizeUtc(user.CreatedAt));

    private IActionResult OtpFailure(string message) =>
        BadRequest(new
        {
            success = false,
            error = new
            {
                type = "ValidationError",
                message,
            },
        });

    [GeneratedRegex(@"^((\+92)|(0092)|(92)|0)?3\d{9}$", RegexOptions.CultureInvariant)]
    private static partial Regex PakistaniPhonePattern();
}
