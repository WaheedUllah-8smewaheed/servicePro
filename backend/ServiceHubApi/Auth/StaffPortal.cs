using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Auth;

public static class StaffPortal
{
    public const string Scheme = "StaffPortal";
    public const string LoginLimit = "StaffLogin";

    public static void AddStaffPortal(this IServiceCollection services, bool development)
    {
        services.AddAuthentication().AddCookie(Scheme, options =>
        {
            options.Cookie.Name = "ServicePro.Staff";
            options.Cookie.Path = "/admin";
            options.Cookie.HttpOnly = true;
            options.Cookie.SameSite = SameSiteMode.Lax;
            options.Cookie.SecurePolicy = development ? CookieSecurePolicy.SameAsRequest : CookieSecurePolicy.Always;
            options.LoginPath = "/admin/login";
            options.AccessDeniedPath = "/admin/login";
            options.ExpireTimeSpan = TimeSpan.FromMinutes(30);
            options.SlidingExpiration = true;
            options.Events.OnValidatePrincipal = ValidateSessionAsync;
        });
        services.AddAuthorizationBuilder().AddPolicy(Scheme, policy =>
            policy.AddAuthenticationSchemes(Scheme).RequireAuthenticatedUser().RequireClaim("staff", "yes"));
        services.Configure<RouteOptions>(options => options.LowercaseUrls = true);
        services.AddRazorPages(options =>
        {
            options.Conventions.AddPageRoute("/Admin/Queue", "admin/finance/{kind:regex(^(payments|topups)$)}");
            options.Conventions.AddPageRoute("/Admin/Queue", "admin/records/{kind:regex(^(accounts|jobs|offers|reviews)$)}");
            options.Conventions.AuthorizeFolder("/Admin", Scheme);
            options.Conventions.AllowAnonymousToPage("/Admin/Login");
        });
        services.AddRateLimiter(options =>
        {
            options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
            options.AddPolicy(LoginLimit, context =>
                RateLimitPartition.GetFixedWindowLimiter(
                    context.Connection.RemoteIpAddress?.ToString() ?? "unknown",
                    _ => new FixedWindowRateLimiterOptions { PermitLimit = 12, Window = TimeSpan.FromMinutes(1) }));
        });
    }

    public static bool CanSignIn(AccountsUser user) => user.IsActive && (user.IsStaff || user.IsSuperuser);

    public static ClaimsPrincipal Principal(AccountsUser user)
    {
        if (!CanSignIn(user)) throw new InvalidOperationException("Staff access required.");
        return new ClaimsPrincipal(new ClaimsIdentity([
            new Claim(ClaimTypes.NameIdentifier, user.Id.ToString()),
            new Claim(ClaimTypes.Name, string.IsNullOrWhiteSpace(user.Name) ? "Staff" : user.Name),
            new Claim("staff", "yes"),
            new Claim("stamp", Stamp(user))
        ], Scheme));
    }

    private static string Stamp(AccountsUser user) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(user.Password)));

    private static async Task ValidateSessionAsync(CookieValidatePrincipalContext context)
    {
        if (long.TryParse(context.Principal?.FindFirstValue(ClaimTypes.NameIdentifier), out var id))
        {
            var db = context.HttpContext.RequestServices.GetRequiredService<ServiceHubDbContext>();
            var user = await db.AccountsUser.AsNoTracking().SingleOrDefaultAsync(u => u.Id == id, context.HttpContext.RequestAborted);
            if (user != null && CanSignIn(user) && Stamp(user) == context.Principal?.FindFirstValue("stamp"))
                return;
        }
        context.RejectPrincipal();
        await context.HttpContext.SignOutAsync(Scheme);
    }
}
