using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Identity;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Auth;

public sealed class DjangoPasswordHasher : IPasswordHasher<AccountsUser>
{
    private const string DjangoAlgorithm = "pbkdf2_sha256";
    private const int MaximumIterations = 10_000_000;
    private readonly PasswordHasher<AccountsUser> identityHasher = new();

    public string HashPassword(AccountsUser user, string password) =>
        identityHasher.HashPassword(user, password);

    public PasswordVerificationResult VerifyHashedPassword(
        AccountsUser user,
        string hashedPassword,
        string providedPassword)
    {
        if (!hashedPassword.StartsWith($"{DjangoAlgorithm}$", StringComparison.Ordinal))
        {
            return identityHasher.VerifyHashedPassword(user, hashedPassword, providedPassword);
        }

        var parts = hashedPassword.Split('$');
        if (parts.Length != 4
            || !int.TryParse(parts[1], NumberStyles.None, CultureInfo.InvariantCulture, out var iterations)
            || iterations is < 1 or > MaximumIterations)
        {
            return PasswordVerificationResult.Failed;
        }

        try
        {
            var expected = Convert.FromBase64String(AddBase64Padding(parts[3]));
            if (expected.Length == 0)
            {
                return PasswordVerificationResult.Failed;
            }

            var actual = Rfc2898DeriveBytes.Pbkdf2(
                Encoding.UTF8.GetBytes(providedPassword),
                Encoding.UTF8.GetBytes(parts[2]),
                iterations,
                HashAlgorithmName.SHA256,
                expected.Length);

            return CryptographicOperations.FixedTimeEquals(actual, expected)
                ? PasswordVerificationResult.SuccessRehashNeeded
                : PasswordVerificationResult.Failed;
        }
        catch (FormatException)
        {
            return PasswordVerificationResult.Failed;
        }
    }

    private static string AddBase64Padding(string value) =>
        value + new string('=', (4 - value.Length % 4) % 4);
}
