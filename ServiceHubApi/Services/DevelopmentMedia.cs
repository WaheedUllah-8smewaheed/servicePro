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
        IFileProvider files = OpenDirectory(media.Root);

        // During migration, allow reads of old uploads only when using the default store.
        var legacy = Path.GetFullPath("../backend/media", app.Environment.ContentRootPath);
        if (app.Configuration["Media:Root"] is null && app.Configuration["MEDIA_ROOT"] is null
            && Directory.Exists(legacy))
        {
            files = new CompositeFileProvider(files, OpenDirectory(legacy));
        }

        app.Map("/media", branch =>
        {
            branch.UseStaticFiles(new StaticFileOptions { FileProvider = files });
            branch.Run(context =>
            {
                context.Response.StatusCode = StatusCodes.Status404NotFound;
                return Task.CompletedTask;
            });
        });
    }
}
