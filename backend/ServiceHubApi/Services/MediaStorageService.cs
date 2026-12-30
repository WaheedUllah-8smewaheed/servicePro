using Microsoft.AspNetCore.DataProtection;
using SkiaSharp;
using ServiceHubApi.Middleware;

namespace ServiceHubApi.Services;

public sealed class MediaStorageService(IConfiguration configuration, IWebHostEnvironment environment,
    IDataProtectionProvider protection)
{
    private readonly ITimeLimitedDataProtector preview = protection
        .CreateProtector("ServiceHub.MediaPreview.v1").ToTimeLimitedDataProtector();

    private static bool IsPublicPath(string name) =>
        !name.Contains('\\') && !name.Split('/').Any(part => part is "." or ".." or "") &&
        (name.StartsWith("workers/profiles/", StringComparison.Ordinal) ||
         name.StartsWith("workers/business/", StringComparison.Ordinal) ||
         name.StartsWith("jobs/images/", StringComparison.Ordinal) ||
         name.StartsWith("categories/icons/", StringComparison.Ordinal));

    public bool CanPreview(string name, string token)
    {
        if (IsPublicPath(name)) return true;
        if (string.IsNullOrEmpty(token)) return false;
        try
        {
            return preview.Unprotect(token) == name;
        }
        catch (System.Security.Cryptography.CryptographicException)
        {
            return false;
        }
    }
    private const long MaximumImageBytes = 5 * 1024 * 1024;
    private static readonly Dictionary<string, string> AllowedTypes = new(StringComparer.OrdinalIgnoreCase)
    {
        ["image/jpeg"] = ".jpg",
        ["image/png"] = ".png",
        ["image/webp"] = ".webp",
    };

    internal string Root { get; } = Path.TrimEndingDirectorySeparator(Path.GetFullPath(
        configuration["Media:Root"] ?? configuration["MEDIA_ROOT"] ?? "media",
        environment.ContentRootPath));

    internal bool IsOutsideRoot(string destination)
    {
        var relative = Path.GetRelativePath(Root, destination);
        return Path.IsPathRooted(relative) || relative == ".."
            || relative.StartsWith(".." + Path.DirectorySeparatorChar, StringComparison.Ordinal);
    }

    public async Task ValidateImageAsync(IFormFile file, CancellationToken cancellationToken = default)
    {
        if (file.Length > MaximumImageBytes)
        {
            throw ImageValidation("Image file size cannot exceed 5MB.");
        }

        if (!AllowedTypes.ContainsKey(file.ContentType))
        {
            throw ImageValidation(
                $"Unsupported image type '{file.ContentType}'. Allowed types: JPG, PNG, WEBP.");
        }

        try
        {
            await using var stream = file.OpenReadStream();
            using var image = SKBitmap.Decode(stream);
            if (image is null)
            {
                throw ImageValidation("Uploaded file is not a valid image.");
            }
        }
        catch (Exception exception) when (exception is IOException or ArgumentException)
        {
            throw ImageValidation("Uploaded file is not a valid image.");
        }
    }

    public async Task<string> SaveImageAsync(
        IFormFile file,
        string relativeDirectory,
        CancellationToken cancellationToken = default)
    {
        await ValidateImageAsync(file, cancellationToken);

        var extension = AllowedTypes[file.ContentType];
        var fileName = $"{Guid.NewGuid():N}{extension}";
        var normalizedDirectory = relativeDirectory.Replace('\\', '/').Trim('/');
        var relativePath = $"{normalizedDirectory}/{fileName}";
        var destination = Path.GetFullPath(Path.Combine(Root, relativePath.Replace('/', Path.DirectorySeparatorChar)));
        if (IsOutsideRoot(destination))
        {
            throw new InvalidOperationException("The configured media path is invalid.");
        }

        Directory.CreateDirectory(Path.GetDirectoryName(destination)!);
        await using var output = File.Create(destination);
        await using var input = file.OpenReadStream();
        await input.CopyToAsync(output, cancellationToken);

        return relativePath;
    }

    public void DeleteImage(string? relativePath)
    {
        if (string.IsNullOrWhiteSpace(relativePath))
        {
            return;
        }

        var normalizedPath = relativePath.Replace('\\', '/').Trim('/');
        var destination = Path.GetFullPath(
            Path.Combine(Root, normalizedPath.Replace('/', Path.DirectorySeparatorChar)));
        if (IsOutsideRoot(destination))
        {
            return;
        }

        try
        {
            File.Delete(destination);
        }
        catch (IOException)
        {
            // A failed database write must not replace its original error with
            // a best-effort cleanup failure.
        }
        catch (UnauthorizedAccessException)
        {
            // Cleanup is best effort; the original database error is preserved.
        }
    }

    public string? GetUrl(string? relativePath, HttpRequest? request = null, bool absolute = false)
    {
        if (string.IsNullOrEmpty(relativePath))
        {
            return null;
        }

        var name = relativePath.Replace('\\', '/').TrimStart('/');
        var path = "/media/" + name;
        if (environment.IsDevelopment() && !IsPublicPath(name))
            path += "?preview=" + preview.Protect(name, TimeSpan.FromMinutes(30));
        return absolute && request is not null
            ? $"{request.Scheme}://{request.Host}{path}"
            : path;
    }

    private static ApiException ImageValidation(string message) =>
        ApiException.BadRequest(message, new Dictionary<string, string[]>
        {
            ["image"] = [message],
        });
}
