using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Auth;

public sealed class JwtTokenService(IConfiguration configuration)
{
    private readonly SigningCredentials _credentials = new(
        new SymmetricSecurityKey(Encoding.UTF8.GetBytes(
            configuration["Jwt:SigningKey"]
            ?? throw new InvalidOperationException("Jwt:SigningKey is not configured."))),
        SecurityAlgorithms.HmacSha256);

    public (string Access, string Refresh) CreateTokenPair(AccountsUser user)
    {
        var now = DateTime.UtcNow;
        var accessDays = configuration.GetValue("Jwt:AccessTokenDays", 30);
        var refreshDays = configuration.GetValue("Jwt:RefreshTokenDays", 90);

        return (
            CreateToken(user.Id, "access", now, TimeSpan.FromDays(accessDays)),
            CreateToken(user.Id, "refresh", now, TimeSpan.FromDays(refreshDays)));
    }

    public long ValidateRefreshToken(string token)
    {
        try
        {
            var handler = new JwtSecurityTokenHandler();
            var principal = handler.ValidateToken(token, GetValidationParameters(), out var validated);
            if (validated is not JwtSecurityToken jwt
                || !string.Equals(jwt.Header.Alg, SecurityAlgorithms.HmacSha256, StringComparison.Ordinal)
                || principal.FindFirst("token_type")?.Value != "refresh"
                || !long.TryParse(principal.FindFirst("user_id")?.Value, out var userId))
            {
                throw ApiException.Unauthorized("Token is invalid or expired.");
            }

            return userId;
        }
        catch (ApiException)
        {
            throw;
        }
        catch (Exception exception) when (exception is SecurityTokenException or ArgumentException)
        {
            throw ApiException.Unauthorized("Token is invalid or expired.");
        }
    }

    private string CreateToken(long userId, string tokenType, DateTime now, TimeSpan lifetime)
    {
        var claims = new[]
        {
            new Claim("token_type", tokenType),
            new Claim("user_id", userId.ToString(System.Globalization.CultureInfo.InvariantCulture)),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString("N")),
            new Claim(JwtRegisteredClaimNames.Iat,
                new DateTimeOffset(now).ToUnixTimeSeconds().ToString(System.Globalization.CultureInfo.InvariantCulture),
                ClaimValueTypes.Integer64),
        };
        var token = new JwtSecurityToken(
            claims: claims,
            notBefore: now,
            expires: now.Add(lifetime),
            signingCredentials: _credentials);

        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    private TokenValidationParameters GetValidationParameters() =>
        new()
        {
            ValidateIssuer = false,
            ValidateAudience = false,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = _credentials.Key,
            ClockSkew = TimeSpan.Zero,
        };
}
