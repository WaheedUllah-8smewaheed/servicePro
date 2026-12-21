using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Auth;

public sealed class CurrentUserContext(
    IHttpContextAccessor httpContextAccessor,
    ServiceHubDbContext db)
{
    public long? UserId
    {
        get
        {
            var claim = httpContextAccessor.HttpContext?.User.FindFirst("user_id")?.Value
                ?? httpContextAccessor.HttpContext?.User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            return long.TryParse(claim, out var userId) ? userId : null;
        }
    }

    public async Task<AccountsUser> GetRequiredAsync(CancellationToken cancellationToken = default)
    {
        if (UserId is not long userId)
        {
            throw ApiException.Unauthorized("Authentication credentials were not provided.");
        }

        return await db.AccountsUser.SingleOrDefaultAsync(
                user => user.Id == userId && user.IsActive,
                cancellationToken)
            ?? throw ApiException.Unauthorized("User not found or inactive.");
    }
}
