using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Auth;
using ServiceHubApi.Data;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Pages.Admin;

[EnableRateLimiting(StaffPortal.LoginLimit)]
public class LoginModel(ServiceHubDbContext db, IPasswordHasher<AccountsUser> hasher) : PageModel
{
    [BindProperty] public string? Identifier { get; set; }
    [BindProperty] public string? Password { get; set; }
    [BindProperty(SupportsGet = true)] public string? ReturnUrl { get; set; }

    public async Task<IActionResult> OnPostAsync(CancellationToken ct)
    {
        var key = Identifier?.Trim().ToLowerInvariant() ?? "";
        if (key.Length is > 0 and <= 254 && Password is { Length: > 0 and <= 1024 })
        {
            var phone = key.Replace(" ", "").Replace("-", "");
            var users = db.AccountsUser.AsNoTracking().Where(u => u.IsActive && (u.IsStaff || u.IsSuperuser));
            var matches = await (key.Contains('@')
                ? users.Where(u => u.Email != null && u.Email.ToLower() == key)
                : users.Where(u => u.Phone == phone)).Take(2).ToListAsync(ct);
            var staff = matches.Count == 1 ? matches[0] : null;
            if (staff != null && !string.IsNullOrWhiteSpace(staff.Password) && !staff.Password.StartsWith('!')
                && hasher.VerifyHashedPassword(staff, staff.Password, Password) != PasswordVerificationResult.Failed)
            {
                await HttpContext.SignInAsync(StaffPortal.Scheme, StaffPortal.Principal(staff));
                if (Url.IsLocalUrl(ReturnUrl) && ReturnUrl!.StartsWith("/admin/", StringComparison.OrdinalIgnoreCase))
                    return LocalRedirect(ReturnUrl);
                return RedirectToPage("/Admin/Index");
            }
        }
        ModelState.AddModelError("", "Sign-in failed. Check your credentials and staff access.");
        return Page();
    }
}
