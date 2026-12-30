using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Auth;
using ServiceHubApi.Data;

namespace ServiceHubApi.Pages.Admin;

public class IndexModel(ServiceHubDbContext db) : PageModel
{
    public List<(string Label, int Count, string Link)> Cards { get; } = [];
    public List<(long Id, string Name, string Phone)> Workers { get; } = [];

    public async Task OnGetAsync(CancellationToken ct)
    {
        var workers = db.WorkersWorkerprofile.Where(p => p.VerificationStatus == "pending");
        Cards.Add(("Pending workers", await workers.CountAsync(ct), "/admin/workers/workerprofile/"));
        Cards.Add(("Payments to review", await QueueModel.PendingPayments(db).CountAsync(ct), "/admin/finance/payments"));
        Cards.Add(("Pending top-ups", await db.WalletTopUpRequests.CountAsync(t => t.Status == "pending", ct), "/admin/finance/topups"));
        Cards.Add(("Customers", await db.AccountsUser.CountAsync(u => u.Role == "customer", ct), "/admin/records/accounts?status=customer"));
        Cards.Add(("Worker accounts", await db.AccountsUser.CountAsync(u => u.Role == "worker", ct), "/admin/records/accounts?status=worker"));
        Cards.Add(("Total jobs", await db.JobsJob.CountAsync(ct), "/admin/records/jobs"));
        var rows = await workers.OrderByDescending(p => p.Id).Take(6)
            .Select(p => new { p.Id, p.User.Name, p.User.Phone }).ToListAsync(ct);
        Workers.AddRange(rows.Select(p => (p.Id, p.Name, p.Phone ?? "—")));
    }

    public async Task<IActionResult> OnPostLogoutAsync()
    {
        await HttpContext.SignOutAsync(StaffPortal.Scheme);
        return RedirectToPage("/Admin/Login");
    }
}
