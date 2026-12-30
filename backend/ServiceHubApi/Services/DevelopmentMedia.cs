using Microsoft.Extensions.FileProviders;

namespace ServiceHubApi.Services;

internal static class DevelopmentMedia
{
    public static void UseDevelopmentMedia(this WebApplication app)
    {
        if (!app.Environment.IsDevelopment())
        {
            return;
        }

        PhysicalFileProvider OpenDirectory(string path)
        {
            var provider = new PhysicalFileProvider(path);
            app.Lifetime.ApplicationStopped.Register(provider.Dispose);
            return provider;
        }

        var media = app.Services.GetRequiredService<MediaStorageService>();
        if (!media.IsOutsideRoot(app.Environment.ContentRootPath))
        {
            throw new InvalidOperationException("The media directory must not contain the application root.");
        }

        Directory.CreateDirectory(media.Root);
        var files = OpenDirectory(media.Root);

        app.Map("/media", branch =>
        {
            branch.Use(async (context, next) =>
            {
                var name = context.Request.Path.Value?.TrimStart('/') ?? "";
                if (!media.CanPreview(name, context.Request.Query["preview"].ToString()))
                {
                    context.Response.StatusCode = StatusCodes.Status404NotFound;
                    return;
                }
                if (context.Request.Query.ContainsKey("preview"))
                    context.Response.Headers.CacheControl = "private, no-store";
                await next();
            });
            branch.UseStaticFiles(new StaticFileOptions { FileProvider = files });
            branch.Run(context =>
            {
                context.Response.StatusCode = StatusCodes.Status404NotFound;
                return Task.CompletedTask;
            });
        });
    }
}

