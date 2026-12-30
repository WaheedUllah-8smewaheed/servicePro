using System.Text.Json;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ModelBinding;

namespace ServiceHubApi.Middleware;

public sealed record ApiErrorEnvelope(bool Success, ApiError Error);

public sealed record ApiError(string Type, string Message, object? Details);

public static class ApiErrorContract
{
    public static ApiErrorEnvelope Create(string type, string message, object? details) =>
        new(false, new ApiError(type, message, details));

    public static IActionResult InvalidModelStateResponse(ActionContext context)
    {
        var details = context.ModelState
            .Where(item => item.Value?.Errors.Count > 0)
            .ToDictionary(
                item => JsonNamingPolicy.SnakeCaseLower.ConvertName(item.Key),
                item => item.Value!.Errors
                    .Select(error => string.IsNullOrWhiteSpace(error.ErrorMessage)
                        ? "The submitted value is invalid."
                        : error.ErrorMessage)
                    .ToArray());
        var firstError = details.FirstOrDefault();
        var message = firstError.Key is null
            ? "Invalid request."
            : $"{firstError.Key}: {firstError.Value[0]}";

        return new BadRequestObjectResult(Create("ValidationError", message, details));
    }

    public static ApiErrorEnvelope Validation(string field, string message) =>
        Create("ValidationError", $"{field}: {message}", new Dictionary<string, string[]>
        {
            [field] = [message],
        });

    public static ApiErrorEnvelope Authentication(string message) =>
        Create("AuthenticationFailed", message, new Dictionary<string, object?>
        {
            ["detail"] = message,
        });
}

public sealed class ApiException(int statusCode, string type, string message, object? details = null)
    : Exception(message)
{
    public int StatusCode { get; } = statusCode;
    public string ErrorType { get; } = type;
    public object? Details { get; } = details;

    public static ApiException BadRequest(string message, object? details = null) =>
        new(StatusCodes.Status400BadRequest, "ValidationError", message,
            details ?? new Dictionary<string, object?> { ["detail"] = message });

    public static ApiException Forbidden(string message) =>
        new(StatusCodes.Status403Forbidden, "PermissionDenied", message,
            new Dictionary<string, object?> { ["detail"] = message });

    public static ApiException NotFound(string message = "Not found.") =>
        new(StatusCodes.Status404NotFound, "NotFound", message,
            new Dictionary<string, object?> { ["detail"] = message });

    public static ApiException Unauthorized(string message) =>
        new(StatusCodes.Status401Unauthorized, "AuthenticationFailed", message,
            new Dictionary<string, object?> { ["detail"] = message });
}

public sealed class ApiExceptionMiddleware(
    RequestDelegate next,
    ILogger<ApiExceptionMiddleware> logger)
{
    private static bool DatabaseUnavailable(Exception error)
    {
        // EF wraps connection failures in InvalidOperationException or DbUpdateException.
        for (Exception? current = error; current != null; current = current.InnerException)
        {
            if (current is Npgsql.PostgresException databaseError)
                return databaseError.SqlState.StartsWith("08", StringComparison.Ordinal)
                    || databaseError.SqlState is "28P01" or "28000" or "3D000" or "57P01" or "57P02" or "57P03" or "53300";
            if (current is Npgsql.NpgsqlException { IsTransient: true })
                return true;
        }
        return false;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await next(context);
        }
        catch (OperationCanceledException) when (context.RequestAborted.IsCancellationRequested)
        {
            throw;
        }
        catch (ApiException exception)
        {
            if (context.Response.HasStarted)
            {
                throw;
            }

            context.Response.Clear();
            context.Response.StatusCode = exception.StatusCode;
            await context.Response.WriteAsJsonAsync(
                ApiErrorContract.Create(exception.ErrorType, exception.Message, exception.Details));
        }
        catch (Exception exception) when (!context.Response.HasStarted && DatabaseUnavailable(exception))
        {
            logger.LogError(exception, "Database unavailable while processing a request.");
            context.Response.Clear();
            context.Response.StatusCode = StatusCodes.Status503ServiceUnavailable;
            await context.Response.WriteAsJsonAsync(ApiErrorContract.Create(
                "ServiceUnavailable", "The database is temporarily unavailable. Please try again later.", null));
        }
        catch (Exception exception)
        {
            if (context.Response.HasStarted)
            {
                throw;
            }

            logger.LogError(exception, "Unhandled API request failure.");
            context.Response.Clear();
            context.Response.StatusCode = StatusCodes.Status500InternalServerError;
            await context.Response.WriteAsJsonAsync(
                ApiErrorContract.Create(
                    "InternalServerError",
                    "An unexpected error occurred.",
                    null));
        }
    }
}
