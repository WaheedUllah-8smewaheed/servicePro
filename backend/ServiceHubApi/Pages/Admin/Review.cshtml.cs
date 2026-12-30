using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Auth;
using ServiceHubApi.Data;
using ServiceHubApi.Middleware;
using ServiceHubApi.Services;

namespace ServiceHubApi.Pages.Admin;

public class ReviewModel(ServiceHubDbContext db, CurrentUserContext currentUser, MediaStorageService media,
    WorkerProfileService workers, PaymentService payments, WalletService wallets, ILogger<ReviewModel> logger) : PageModel
{
    public string Kind { get; private set; } = "";
    public string Queue { get; private set; } = "";
    public string Section { get; private set; } = "";
    public string Title { get; private set; } = "";
    public string State { get; private set; } = "";
    public string Version { get; private set; } = "";
    public bool CanDecide { get; private set; }
    public List<(string Label, string? Value)> Details { get; } = [];
    public List<(string Label, string Field, bool Present)> Documents { get; } = [];
    private readonly Dictionary<string, (string Path, string Type)> images = [];

    private void Document(string label, string field, string? path, string prefix)
    {
        var name = path?.Replace('\\', '/') ?? "";
        var type = Path.GetExtension(name).ToLowerInvariant() switch
        {
            ".jpg" or ".jpeg" => "image/jpeg",
            ".png" => "image/png",
            ".webp" => "image/webp",
            _ => null,
        };
        if (type != null && name.StartsWith(prefix, StringComparison.Ordinal)
            && !name.Contains(':') && !name.Split('/').Any(s => s is "." or ".." or ""))
        {
            var full = Path.GetFullPath(name, media.Root);
            if (!media.IsOutsideRoot(full) && System.IO.File.Exists(full))
                images[field] = (full, type);
        }
        Documents.Add((label, field, images.ContainsKey(field)));
    }

    private async Task<bool> LoadAsync(string kind, string id, CancellationToken ct)
    {
        Kind = kind;
        long.TryParse(id, out var number);
        switch (kind)
        {
            case "worker" when number > 0:
                var worker = await db.WorkersWorkerprofile.AsNoTracking().Include(p => p.User)
                    .SingleOrDefaultAsync(p => p.Id == number, ct);
                if (worker == null) return false;
                Section = "Worker verification";
                Queue = "/admin/workers/workerprofile/";
                Title = $"Worker profile #{worker.Id}";
                State = worker.VerificationStatus;
                Version = WorkerProfileService.ReviewVersion(worker);
                CanDecide = true;
                Details.AddRange([("Worker", worker.User.Name), ("Phone", worker.User.Phone),
                    ("Email", worker.User.Email), ("CNIC", worker.CnicNumber), ("Experience", $"{worker.ExperienceYears} years"),
                    ("Bio", worker.Bio), ("Tier", worker.Tier), ("Last rejection", worker.RejectionReason)]);
                Document("CNIC front", "front", worker.CnicFront, "workers/cnic/");
                Document("CNIC back", "back", worker.CnicBack, "workers/cnic/");
                Document("Business photo", "business", worker.BusinessPhoto, "workers/business/");
                break;
            case "payment" when Guid.TryParse(id, out var paymentId):
                var payment = await db.PaymentsPayment.AsNoTracking().Include(p => p.Customer).Include(p => p.Worker)
                    .SingleOrDefaultAsync(p => p.Id == paymentId, ct);
                if (payment == null) return false;
                Section = "Payments";
                Queue = "/admin/finance/payments";
                Title = "Payment " + payment.ReferenceCode;
                State = payment.Status;
                Version = payment.UpdatedAt.Ticks.ToString();
                CanDecide = State is "initiated" or "awaiting_approval" or "awaiting_verification";
                Details.AddRange([("Job", $"#{payment.JobId}"), ("Customer", payment.Customer.Name),
                    ("Worker", payment.Worker.Name), ("Amount", $"PKR {payment.Amount:N2}"),
                    ("Method", payment.Method), ("Payer", payment.PayerAccount), ("Transaction ID", payment.SubmittedTxnId),
                    ("Received (UTC)", payment.CreatedAt.ToString("u")), ("Failure", payment.FailureReason)]);
                Document("Payment proof", "proof", payment.ProofImage, "payments/proofs/");
                break;
            case "topup" when number > 0:
                var topup = await db.WalletTopUpRequests.AsNoTracking().SingleOrDefaultAsync(t => t.Id == number, ct);
                if (topup == null) return false;
                var wallet = await db.WalletWallet.AsNoTracking().Include(w => w.Worker).SingleAsync(w => w.Id == topup.WalletId, ct);
                Section = "Wallet top-ups";
                Queue = "/admin/finance/topups";
                Title = $"Wallet top-up #{number}";
                State = topup.Status;
                CanDecide = State == "pending";
                Details.AddRange([("Worker", wallet.Worker.Name), ("Phone", wallet.Worker.Phone),
                    ("Balance", $"PKR {wallet.Balance:N2}"), ("Amount", $"PKR {topup.Amount:N2}"),
                    ("Method", topup.Method), ("Destination", topup.AccountIdentifier),
                    ("Transaction ID", topup.SubmittedTxnId), ("Received (UTC)", topup.CreatedAt.ToString("u")),
                    ("Review note", topup.ReviewNote)]);
                Document("Transfer proof", "proof", topup.ProofImage, "wallet/topups/");
                break;
            default: return false;
        }
        return true;
    }

    public async Task<IActionResult> OnGetAsync(string kind, string id, CancellationToken ct) =>
        await LoadAsync(kind, id, ct) ? Page() : NotFound();

    public async Task<IActionResult> OnGetImageAsync(string kind, string id, string field, CancellationToken ct)
    {
        if (string.IsNullOrEmpty(field) || !await LoadAsync(kind, id, ct) || !images.TryGetValue(field, out var image))
            return NotFound();
        return PhysicalFile(image.Path, image.Type);
    }

    public async Task<IActionResult> OnPostAsync(string kind, string id, string? decision, string? reason,
        string? version, CancellationToken ct)
    {
        if (decision is not ("approve" or "reject")) return BadRequest();
        if (!await LoadAsync(kind, id, ct)) return NotFound();
        var approve = decision == "approve";
        var reviewer = await currentUser.GetRequiredAsync(ct);
        if (!StaffPortal.CanSignIn(reviewer)) return Forbid(StaffPortal.Scheme);
        try
        {
            if (!CanDecide || (Version.Length > 0 && version != Version))
                throw ApiException.BadRequest("This submission has changed. Check its latest status before deciding.");
            if (approve && Documents.Any(d => !d.Present))
                throw ApiException.BadRequest("A required document is unavailable. Check the uploads folder or request a new submission.");

            switch (kind)
            {
                case "worker":
                    await workers.ReviewVerificationAsync(long.Parse(id), approve, reason, ct, Version);
                    break;
                case "payment":
                    await payments.ReviewAsAdminAsync(Guid.Parse(id), reviewer, approve, reason, ct, long.Parse(Version));
                    break;
                case "topup":
                    await wallets.ReviewTopUpRequestAsync(long.Parse(id), reviewer.Id, approve, reason, ct);
                    break;
            }
            logger.LogInformation("Staff {ReviewerId} applied {Decision} to {Kind} {RecordId}", reviewer.Id, decision, kind, id);
            TempData["Notice"] = $"{Title} {(approve ? "approved" : "rejected")}.";
            return LocalRedirect(Queue);
        }
        catch (ApiException error)
        {
            ModelState.AddModelError("", error.Message);
            return Page();
        }
    }
}
