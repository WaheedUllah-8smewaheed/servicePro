using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using ServiceHubApi.Auth;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Pages.Admin;

public class CreateAccountModel(ServiceHubDbContext db, CurrentUserContext current,
    IPasswordHasher<AccountsUser> hasher, ILogger<CreateAccountModel> logger) : PageModel
{
    [BindProperty] public EmailSignUpDto Input { get; set; } = new();

    public async Task<IActionResult> OnPostAsync(CancellationToken ct)
    {
        var reviewer = await current.GetRequiredAsync(ct);
        if (!StaffPortal.CanSignIn(reviewer)) return Forbid(StaffPortal.Scheme);
        if (Input.Password is { Length: > 1024 })
            ModelState.AddModelError("Input.Password", "Use a password of at most 1,024 characters.");
        if (!ModelState.IsValid) return Page();
        foreach (var error in DjangoPasswordPolicy.Validate(Input.Email, Input.Password))
            ModelState.AddModelError("Input.Password", error);
        if (!ModelState.IsValid) return Page();

        if (await db.AccountsUser.AnyAsync(u => u.Email != null && u.Email.ToLower() == Input.Email, ct))
            return DuplicateEmail();
        try
        {
            await using var transaction = await db.Database.BeginTransactionAsync(ct);
            var user = await MemberRegistration.CreateAsync(db, hasher, Input, ct);
            await transaction.CommitAsync(ct);
            logger.LogInformation("Staff {ReviewerId} created {Role} account {Id}", reviewer.Id, user.Role, user.Id);
            TempData["Notice"] = "Account created. The user can now sign in with their email and password.";
            return RedirectToPage("/Admin/Account", new { id = user.Id });
        }
        catch (DbUpdateException e) when (e.InnerException is PostgresException
            { SqlState: PostgresErrorCodes.UniqueViolation, ConstraintName: "accounts_user_email_key" })
        {
            return DuplicateEmail();
        }
    }

    private IActionResult DuplicateEmail()
    {
        ModelState.AddModelError("Input.Email", "An account already uses this email address.");
        return Page();
    }
}
