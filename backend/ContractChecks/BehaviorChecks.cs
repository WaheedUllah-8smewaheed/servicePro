using System.Reflection;
using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Configuration;
using ServiceHubApi.Auth;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;
using ServiceHubApi.Services;

internal static class BehaviorChecks
{
    public static async Task CheckDatabaseErrorsAsync(Action<bool, string> check)
    {
        var timeout = new Npgsql.NpgsqlException("internal database host", new TimeoutException());
        foreach (var (failure, expected) in new[]
        {
            (new InvalidOperationException("EF failure", timeout), 503),
            (new InvalidOperationException("Connection rejected",
                new Npgsql.PostgresException("internal database host", "FATAL", "FATAL", "28P01")), 503),
            (new InvalidOperationException("Unrelated failure"), 500),
        })
        {
            var context = new Microsoft.AspNetCore.Http.DefaultHttpContext();
            using var body = new MemoryStream();
            context.Response.Body = body;
            var handler = new ApiExceptionMiddleware(_ => throw failure,
                Microsoft.Extensions.Logging.Abstractions.NullLogger<ApiExceptionMiddleware>.Instance);
            await handler.InvokeAsync(context);
            check(context.Response.StatusCode == expected, $"Exception mapping to HTTP {expected}");
            var json = System.Text.Encoding.UTF8.GetString(body.ToArray());
            check(!json.Contains("internal database host"), "Database exception details exposed");
        }
    }

    public static void Run(Action<bool, string> check)
    {
        var user = new AccountsUser { Id = 42 };
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["Jwt:SigningKey"] = Convert.ToBase64String(RandomNumberGenerator.GetBytes(32)),
        }).Build();
        var jwt = new JwtTokenService(config);
        var tokens = jwt.CreateTokenPair(user);
        check(jwt.ValidateRefreshToken(tokens.Refresh) == user.Id, "Refresh token round trip");
        try
        {
            jwt.ValidateRefreshToken(tokens.Access);
            check(false, "Access token accepted as refresh token");
        }
        catch (ApiException e)
        {
            check(e.StatusCode == 401, "Wrong refresh failure status");
        }

        var hasher = new DjangoPasswordHasher();
        var password = Guid.NewGuid().ToString();
        var encoded = hasher.HashPassword(user, password);
        check(encoded.StartsWith("pbkdf2_sha256$") && encoded.EndsWith('='), "Django hash format");
        foreach (var stored in new[] { encoded, encoded.TrimEnd('=') })
            check(hasher.VerifyHashedPassword(user, stored, password) == PasswordVerificationResult.Success,
                "Password round trip");

        var json = new JsonSerializerOptions { PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower };
        var error = JsonSerializer.SerializeToElement(ApiErrorContract.Create("ValidationError", "Invalid", new { }), json);
        check(!error.GetProperty("success").GetBoolean() && error.GetProperty("error").GetProperty("type").GetString()
            == "ValidationError", "Error envelope");
        var topUp = WalletService.ToTopUpResponseDto(new WalletTopUpRequest
        {
            Amount = 12.5m,
            Method = "raast",
            CreatedAt = DateTime.UtcNow,
            ProofImage = "private.png",
        });
        var response = JsonSerializer.SerializeToElement(topUp, json);
        check(response.GetProperty("amount").GetString() == "12.50" && !response.TryGetProperty("proof_image", out _),
            "Wallet amount or proof disclosure");
        var fields = typeof(WorkerPublicResponseDto).GetProperties().Select(p => p.Name);
        check(!fields.Intersect(["CnicNumber", "CnicFront", "CnicBack", "Phone", "Selfie"]).Any(),
            "Private worker fields on public profile");

        void Form(Type type, params string[] required)
        {
            var names = type.GetProperties().Select(p => p.GetCustomAttribute<FromFormAttribute>()?.Name);
            foreach (var key in required) check(names.Contains(key), type.Name + " missing form field " + key);
        }
        Form(typeof(PaymentProofSubmitInput), "proof_image", "submitted_txn_id");
        Form(typeof(WalletTopUpCreateInput), "proof_image", "submitted_txn_id", "amount", "platform_account_id");
        Form(typeof(WorkerProfileFormUpdateDto), "profile_photo", "business_photo", "cnic_number", "cnic_front", "cnic_back");
    }
}
