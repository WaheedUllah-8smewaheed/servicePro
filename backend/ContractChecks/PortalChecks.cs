using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Pages.Admin;
using ServiceHubApi.Data;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using ServiceHubApi.Auth;
using ServiceHubApi.Models.Entities;
using ServiceHubApi.Services;

internal static class PortalChecks
{
    public static async Task RunAsync(Action<bool, string> check)
    {
        var user = new AccountsUser { Id = 10, Role = "admin", IsActive = true, Password = "fixture" };
        check(!StaffPortal.CanSignIn(user), "An admin role alone must not grant staff access");
        user.IsStaff = true;
        check(StaffPortal.CanSignIn(user), "Active staff access");
        user.IsStaff = false;
        user.IsSuperuser = true;
        check(StaffPortal.Principal(user).HasClaim("staff", "yes"), "Superuser access");
        user.IsActive = false;
        check(!StaffPortal.CanSignIn(user), "Inactive staff access");

        var worker = new WorkersWorkerprofile { Id = 11, VerificationStatus = "pending", CnicFront = "a.jpg" };
        var stamp = WorkerProfileService.ReviewVersion(worker);
        worker.CnicFront = "b.jpg";
        check(stamp != WorkerProfileService.ReviewVersion(worker), "A changed document must invalidate the review");

        // Discover the compiled Razor pages without starting a listener or running the API.
        var builder = WebApplication.CreateBuilder(new WebApplicationOptions
        {
            ApplicationName = typeof(StaffPortal).Assembly.GetName().Name,
            ContentRootPath = AppContext.BaseDirectory,
            EnvironmentName = "Development",
        });
        builder.Services.AddStaffPortal(false);
        await using var app = builder.Build();
        app.UseRouting();
        app.MapRazorPages();
        app.UseEndpoints(_ => { });
        var routes = ((IEndpointRouteBuilder)app).DataSources.SelectMany(d => d.Endpoints).OfType<RouteEndpoint>().ToList();
        foreach (var route in routes)
        {
            var page = route.Metadata.GetMetadata<PageActionDescriptor>()!;
            var anonymous = route.Metadata.GetMetadata<IAllowAnonymous>() != null;
            check(anonymous == (page.ViewEnginePath == "/Admin/Login"), $"Anonymous policy on {page.ViewEnginePath}");
            check(route.Metadata.GetOrderedMetadata<IAuthorizeData>().Any(a => a.Policy == StaffPortal.Scheme),
                $"Staff policy on {page.ViewEnginePath}");
        }
        var paths = routes.Select(r => r.RoutePattern.RawText!.Trim('/').ToLowerInvariant()).ToArray();
        foreach (var path in new[] { "admin", "admin/login", "admin/workers/workerprofile", "admin/job/{id:long}",
            "admin/account/new", "admin/account/{id:long}", "admin/review/{kind}/{id}", "admin/records/", "admin/finance/" })
            check(paths.Any(p => p == path || (path.EndsWith('/') && p.StartsWith(path))), "Missing portal route " + path);
        var links = app.Services.GetRequiredService<LinkGenerator>();
        check(links.GetPathByPage("/Admin/Index") == "/admin", "Dashboard link");
        check(links.GetPathByPage("/Admin/Login") == "/admin/login", "Login link");
        Console.WriteLine($"Checked {routes.Count} staff portal route declarations.");
        var media = new MediaStorageService(builder.Configuration, app.Environment, new EphemeralDataProtectionProvider());
        const string document = "workers/cnic/fixture.jpg";
        var preview = media.GetUrl(document)!.Split("?preview=")[1];
        check(media.CanPreview(document, preview), "Document preview");
        check(!media.CanPreview(document, "") && !media.CanPreview(document, "malformed")
            && !media.CanPreview("payments/proofs/other.jpg", preview), "Private file access");
        check(media.GetUrl("workers/business/shop.jpg") == "/media/workers/business/shop.jpg", "Public photo URL");

        using var db = new ServiceHubDbContext(new DbContextOptionsBuilder<ServiceHubDbContext>().UseNpgsql().Options);
        var deletionSql = AccountModel.Deletable(db).ToQueryString();
        foreach (var table in new[] { "jobs_job", "offers_offer", "payments_payment", "reviews_review",
            "wallet_wallet", "wallet_transaction", "wallet_wallettopuprequest", "workers_workerprofile" })
            check(deletionSql.Contains(table), "Account deletion guard for " + table);
        var count = 0;
        foreach (var section in new[] { "workers", "payments", "topups", "accounts", "jobs", "offers", "reviews" })
        {
            var queue = new QueueModel(db);
            queue.BuildQuery(section, null, null);
            foreach (var filter in queue.States.Append("all"))
            {
                var sql = queue.BuildQuery(section, "fixture", filter)!.Skip(20).Take(20).ToQueryString();
                check(sql.Contains("SELECT") && sql.Contains("LIMIT"), $"Query translation for {section}/{filter}");
                count++;
            }
        }
        Console.WriteLine($"Translated {count} portal filter queries without executing them.");
    }
}

