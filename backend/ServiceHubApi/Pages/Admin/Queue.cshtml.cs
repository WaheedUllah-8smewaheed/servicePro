using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Pages.Admin;

public class QueueModel(ServiceHubDbContext db) : PageModel
{
    public record Row(string Id, string Title, string? Detail, string Context, string State, string? Link);
    public string Kind { get; private set; } = "";
    public string Title { get; private set; } = "";
    public string[] States { get; private set; } = [];
    public string[] Labels { get; private set; } = [];
    public List<Row> Rows { get; private set; } = [];
    public string Q { get; private set; } = "";
    public string Status { get; private set; } = "";
    public int Number { get; private set; }
    public int Total { get; private set; }
    public const int Size = 20;

    public static IQueryable<PaymentsPayment> PendingPayments(ServiceHubDbContext db) =>
        db.PaymentsPayment.Where(p => p.Status == "initiated" || p.Status == "awaiting_approval" || p.Status == "awaiting_verification");

    public string PageUrl(int n) => Request.Path + QueryString.Create(new Dictionary<string, string?>
        { ["q"] = Q, ["status"] = Status, ["number"] = n.ToString() });

    public async Task<IActionResult> OnGetAsync(string? q, string? status, int number, CancellationToken ct)
    {
        if (q?.Length > 120) return BadRequest();
        var kind = RouteData.Values["kind"]?.ToString()?.ToLowerInvariant() ?? "workers";
        var query = BuildQuery(kind, q, status);
        if (query == null) return NotFound();
        Total = await query.CountAsync(ct);
        Number = Math.Clamp(number, 1, Math.Max(1, (int)Math.Ceiling(Total / (double)Size)));
        Rows = await query.Skip((Number - 1) * Size).Take(Size).ToListAsync(ct);
        return Page();
    }

    public IQueryable<Row>? BuildQuery(string kind, string? q, string? status)
    {
        Kind = kind;
        Q = q?.Trim() ?? "";
        var term = Q.ToLowerInvariant();
        long.TryParse(term.TrimStart('#'), out var id);
        Status = status ?? (Kind is "workers" or "payments" or "topups" ? "pending" : "all");
        switch (Kind)
        {
            case "workers":
                Title = "Worker verification";
                Labels = ["Worker", "Experience", "Status"];
                States = ["pending", "verified", "rejected"];
                var workers = db.WorkersWorkerprofile.AsNoTracking();
                if (Status != "all") workers = workers.Where(p => p.VerificationStatus == Status);
                if (term != "") workers = workers.Where(p => p.Id == id || p.User.Name.ToLower().Contains(term)
                    || (p.User.Phone != null && p.User.Phone.Contains(term)));
                return workers.OrderByDescending(p => p.Id).Select(p => new Row(
                    p.Id.ToString(), p.User.Name, p.User.Phone, p.ExperienceYears + " years",
                    p.VerificationStatus, "/admin/review/worker/" + p.Id));

            case "payments":
                Title = "Payments";
                Labels = ["Reference", "Amount", "Status"];
                States = ["pending", "held", "failed", "released", "refunded", "cash_pending", "cash_collected"];
                var payments = Status == "pending" ? PendingPayments(db) : db.PaymentsPayment.AsQueryable();
                if (Status is not ("pending" or "all")) payments = payments.Where(p => p.Status == Status);
                if (term != "") payments = payments.Where(p => p.JobId == id || p.ReferenceCode.ToLower().Contains(term)
                    || p.Customer.Name.ToLower().Contains(term) || (p.SubmittedTxnId != null && p.SubmittedTxnId.ToLower().Contains(term)));
                return payments.OrderByDescending(p => p.CreatedAt).ThenBy(p => p.Id).Select(p => new Row(
                    "Job " + p.JobId, p.ReferenceCode, p.Customer.Name, "PKR " + p.Amount, p.Status,
                    "/admin/review/payment/" + p.Id));

            case "topups":
                Title = "Wallet top-ups";
                Labels = ["Worker", "Amount", "Status"];
                States = ["pending", "approved", "rejected"];
                var requests = from t in db.WalletTopUpRequests join w in db.WalletWallet on t.WalletId equals w.Id
                               select new { Item = t, w.Worker.Name };
                if (Status != "all") requests = requests.Where(x => x.Item.Status == Status);
                if (term != "") requests = requests.Where(x => x.Item.Id == id || x.Name.ToLower().Contains(term)
                    || x.Item.SubmittedTxnId.ToLower().Contains(term));
                return requests.OrderByDescending(x => x.Item.Id).Select(x => new Row(
                    x.Item.Id.ToString(), x.Name, x.Item.SubmittedTxnId, "PKR " + x.Item.Amount, x.Item.Status,
                    "/admin/review/topup/" + x.Item.Id));

            case "accounts":
                Title = "Accounts";
                Labels = ["Account", "Role", "Access"];
                States = ["customer", "worker", "active", "inactive"];
                var users = db.AccountsUser.Where(u => !u.IsStaff && !u.IsSuperuser && (u.Role == "worker" || u.Role == "customer"));
                if (Status is "active" or "inactive") users = users.Where(u => u.IsActive == (Status == "active"));
                else if (Status != "all") users = users.Where(u => u.Role == Status);
                if (term != "") users = users.Where(u => u.Id == id || u.Name.ToLower().Contains(term)
                    || (u.Email != null && u.Email.ToLower().Contains(term)) || (u.Phone != null && u.Phone.Contains(term)));
                return users.OrderByDescending(u => u.Id).Select(u => new Row(
                    u.Id.ToString(), u.Name, u.Phone ?? u.Email, u.Role, u.IsActive ? "active" : "inactive",
                    "/admin/account/" + u.Id));

            case "jobs":
                Title = "Jobs";
                Labels = ["Job", "Customer", "Status"];
                States = ["posted", "offers_received", "accepted", "in_progress", "completed", "cancelled", "disputed"];
                var jobs = db.JobsJob.AsQueryable();
                if (Status != "all") jobs = jobs.Where(j => j.Status == Status);
                if (term != "") jobs = jobs.Where(j => j.Id == id || j.Title.ToLower().Contains(term) || j.Customer.Name.ToLower().Contains(term));
                return jobs.OrderByDescending(j => j.Id).Select(j => new Row(j.Id.ToString(),
                    j.Title, j.Area.Name, j.Customer.Name, j.Status, "/admin/job/" + j.Id));

            case "offers":
                Title = "Offers";
                Labels = ["Worker", "Price", "Status"];
                States = ["pending", "accepted", "rejected", "withdrawn"];
                var offers = db.OffersOffer.AsQueryable();
                if (Status != "all") offers = offers.Where(o => o.Status == Status);
                if (term != "") offers = offers.Where(o => o.JobId == id || o.Id == id || o.Worker.Name.ToLower().Contains(term)
                    || o.Job.Title.ToLower().Contains(term));
                return offers.OrderByDescending(o => o.Id).Select(o => new Row(o.Id.ToString(), o.Worker.Name,
                    o.Job.Title, "PKR " + o.Price, o.Status, "/admin/job/" + o.JobId));

            case "reviews":
                Title = "Reviews";
                Labels = ["Review", "Worker", "Rating"];
                States = ["5", "4", "3", "2", "1"];
                var reviews = db.ReviewsReview.AsQueryable();
                if (Status != "all") reviews = reviews.Where(r => r.Rating.ToString() == Status);
                if (term != "") reviews = reviews.Where(r => r.Id == id || r.JobId == id || r.Worker.Name.ToLower().Contains(term)
                    || r.Comment.ToLower().Contains(term) || r.Reviewer.Name.ToLower().Contains(term));
                return reviews.OrderByDescending(r => r.Id).Select(r => new Row(r.Id.ToString(),
                    r.Reviewer.Name, r.Comment, r.Worker.Name, r.Rating + " / 5", "/admin/job/" + r.JobId));

            default: return null;
        }
    }
}
