using SkiaSharp;
using ServiceHubApi.Middleware;

namespace ServiceHubApi.Services;

public sealed class MediaStorageService(IConfiguration configuration, IWebHostEnvironment environment)
{
    private const long MaximumImageBytes = 5 * 1024 * 1024;
    private static readonly Dictionary<string, string> AllowedTypes = new(StringComparer.OrdinalIgnoreCase)
    {
        ["image/jpeg"] = ".jpg",
        ["image/png"] = ".png",
        ["image/webp"] = ".webp",
    };

    private readonly string root = Path.GetFullPath(
        Path.IsPathRooted(configuration["Media:Root"] ?? "media")
            ? configuration["Media:Root"]!
            : Path.Combine(environment.ContentRootPath, configuration["Media:Root"] ?? "media"));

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
        var destination = Path.GetFullPath(Path.Combine(root, relativePath.Replace('/', Path.DirectorySeparatorChar)));
        if (!destination.StartsWith(root + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
        {
            throw new InvalidOperationException("The configured media path is invalid.");
        }

        Directory.CreateDirectory(Path.GetDirectoryName(destination)!);
        await using var output = File.Create(destination);
        await using var input = file.OpenReadStream();
        await input.CopyToAsync(output, cancellationToken);

        return relativePath;
    }

    public string? GetUrl(string? relativePath, HttpRequest? request = null, bool absolute = false)
    {
        if (string.IsNullOrEmpty(relativePath))
        {
            return null;
        }

        var path = "/media/" + relativePath.Replace('\\', '/').TrimStart('/');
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
