using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Auth;

internal static class MemberRegistration
{
    // The caller commits the user, profile and wallet together.
    internal static async Task<AccountsUser> CreateAsync(ServiceHubDbContext db,
        IPasswordHasher<AccountsUser> passwordHasher, EmailSignUpDto request, CancellationToken ct)
    {
        if (request.Role is not ("worker" or "customer")) throw new ArgumentException("Invalid member role.");
        var user = new AccountsUser
        {
            Email = request.Email,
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

        await db.SaveChangesAsync(ct);
        await EnsureWorkerRelatedEntitiesAsync(db, user, ct);
        await db.SaveChangesAsync(ct);
        return user;
    }

    internal static async Task EnsureWorkerRelatedEntitiesAsync(ServiceHubDbContext db,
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
}
