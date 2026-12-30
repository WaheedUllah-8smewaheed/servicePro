using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Identity;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Auth;

public sealed class DjangoPasswordHasher : IPasswordHasher<AccountsUser>
{
    private const string DjangoAlgorithm = "pbkdf2_sha256";
    private const int DjangoIterations = 1_000_000;
    private const int SaltLength = 12;
    private const int HashLength = 32;
    private const int MaximumIterations = 10_000_000;
    private readonly PasswordHasher<AccountsUser> identityHasher = new();

    public string HashPassword(AccountsUser user, string password)
    {
        var salt = RandomNumberGenerator.GetString(
            "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789",
            SaltLength);
        var hash = Rfc2898DeriveBytes.Pbkdf2(
            Encoding.UTF8.GetBytes(password),
            Encoding.UTF8.GetBytes(salt),
            DjangoIterations,
            HashAlgorithmName.SHA256,
            HashLength);
        // Django compares the entire encoded string, including Base64 padding.
        return $"{DjangoAlgorithm}${DjangoIterations}${salt}${Convert.ToBase64String(hash)}";
    }

    public PasswordVerificationResult VerifyHashedPassword(
        AccountsUser user,
        string hashedPassword,
        string providedPassword)
    {
        if (hashedPassword is null)
        {
            return PasswordVerificationResult.Failed;
        }

        if (!hashedPassword.StartsWith($"{DjangoAlgorithm}$", StringComparison.Ordinal))
        {
            return identityHasher.VerifyHashedPassword(user, hashedPassword, providedPassword);
        }

        var parts = hashedPassword.Split('$');
        if (parts.Length != 4
            || !int.TryParse(parts[1], NumberStyles.None, CultureInfo.InvariantCulture, out var iterations)
            || iterations is < 1 or > MaximumIterations
            || string.IsNullOrEmpty(parts[2])
            || Encoding.UTF8.GetByteCount(parts[2]) > 128
            || parts[3].Length is < 43 or > 44)
        {
            return PasswordVerificationResult.Failed;
        }

        try
        {
            var expected = Convert.FromBase64String(AddBase64Padding(parts[3]));
            if (expected.Length != HashLength
                || !string.Equals(
                    Convert.ToBase64String(expected).TrimEnd('='),
                    parts[3].TrimEnd('='),
                    StringComparison.Ordinal))
            {
                return PasswordVerificationResult.Failed;
            }

            var actual = Rfc2898DeriveBytes.Pbkdf2(
                Encoding.UTF8.GetBytes(providedPassword),
                Encoding.UTF8.GetBytes(parts[2]),
                iterations,
                HashAlgorithmName.SHA256,
                expected.Length);

            if (!CryptographicOperations.FixedTimeEquals(actual, expected))
            {
                return PasswordVerificationResult.Failed;
            }

            return iterations < DjangoIterations
                ? PasswordVerificationResult.SuccessRehashNeeded
                : PasswordVerificationResult.Success;
        }
        catch (Exception exception) when (
            exception is FormatException or ArgumentException or CryptographicException)
        {
            return PasswordVerificationResult.Failed;
        }
    }

    private static string AddBase64Padding(string value) =>
        value + new string('=', (4 - value.Length % 4) % 4);
}
