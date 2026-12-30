using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using ServiceHubApi.Auth;
using ServiceHubApi.Data;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Pages.Admin;

public class AccountModel(ServiceHubDbContext db, CurrentUserContext current, ILogger<AccountModel> logger) : PageModel
{
    public AccountsUser Account { get; private set; } = null!;
    public long? ProfileId { get; private set; }
    public decimal? Balance { get; private set; }
    public int JobCount { get; private set; }
    public int OfferCount { get; private set; }
    public bool CanDelete { get; private set; }

    private IQueryable<AccountsUser> Members => db.AccountsUser.Where(u =>
        !u.IsStaff && !u.IsSuperuser && (u.Role == "customer" || u.Role == "worker"));

    public static IQueryable<AccountsUser> Deletable(ServiceHubDbContext db) =>
        db.AccountsUser.Where(u => !u.IsStaff && !u.IsSuperuser && (u.Role == "customer" || u.Role == "worker")
            && !u.JobsJob.Any() && !u.OffersOffer.Any()
            && !u.PaymentsPaymentCustomer.Any() && !u.PaymentsPaymentWorker.Any()
            && !u.ReviewsReviewReviewer.Any() && !u.ReviewsReviewWorker.Any()
            && !db.WalletTopUpRequests.Any(t => t.ReviewedById == u.Id || (u.WalletWallet != null && t.WalletId == u.WalletWallet.Id))
            && (u.WalletWallet == null || (u.WalletWallet.Balance == 0 && !u.WalletWallet.WalletTransaction.Any()))
            && (u.WorkersWorkerprofile == null || (
                u.WorkersWorkerprofile.VerificationStatus == "pending" && u.WorkersWorkerprofile.JobsCompleted == 0
                && u.WorkersWorkerprofile.CnicNumber == "" && u.WorkersWorkerprofile.CnicFront == null
                && u.WorkersWorkerprofile.CnicBack == null && u.WorkersWorkerprofile.Selfie == null
                && u.WorkersWorkerprofile.ProfilePhoto == null && u.WorkersWorkerprofile.BusinessPhoto == null
                && !u.WorkersWorkerprofile.WorkersWorkerprofileAreas.Any()
                && !u.WorkersWorkerprofile.WorkersWorkerprofileCategories.Any())));

    public async Task<IActionResult> OnGetAsync(long id, CancellationToken ct)
    {
        var member = await Members.AsNoTracking().SingleOrDefaultAsync(u => u.Id == id, ct);
        if (member == null) return NotFound();
        Account = member;
        CanDelete = await Deletable(db).AnyAsync(u => u.Id == id, ct);
        ProfileId = await db.WorkersWorkerprofile.Where(w => w.UserId == id).Select(w => (long?)w.Id).SingleOrDefaultAsync(ct);
        Balance = await db.WalletWallet.Where(w => w.WorkerId == id).Select(w => (decimal?)w.Balance).SingleOrDefaultAsync(ct);
        JobCount = await db.JobsJob.CountAsync(j => j.CustomerId == id, ct);
        OfferCount = await db.OffersOffer.CountAsync(o => o.WorkerId == id, ct);
        return Page();
    }

    public async Task<IActionResult> OnPostDeleteAsync([FromRoute] long id, [FromForm] string? confirmation, CancellationToken ct)
    {
        var reviewer = await current.GetRequiredAsync(ct);
        if (!StaffPortal.CanSignIn(reviewer) || reviewer.Id == id) return Forbid(StaffPortal.Scheme);
        if (confirmation != id.ToString(System.Globalization.CultureInfo.InvariantCulture))
        {
            TempData["Error"] = "The account ID did not match. Nothing was deleted.";
            return RedirectToPage("/Admin/Account", new { id });
        }

        try
        {
            await using var transaction = await db.Database.BeginTransactionAsync(System.Data.IsolationLevel.Serializable, ct);
            if (await Deletable(db).AnyAsync(u => u.Id == id, ct))
            {
                await db.WalletWallet.Where(w => w.WorkerId == id && w.Balance == 0).ExecuteDeleteAsync(ct);
                await db.WorkersWorkerprofile.Where(w => w.UserId == id).ExecuteDeleteAsync(ct);
                if (await Members.Where(u => u.Id == id).ExecuteDeleteAsync(ct) == 1)
                {
                    await transaction.CommitAsync(ct);
                    logger.LogInformation("Staff {ReviewerId} deleted account {Id}", reviewer.Id, id);
                    TempData["Notice"] = $"Account #{id} was permanently deleted.";
                    return Redirect("/admin/records/accounts");
                }
            }
        }
        catch (PostgresException e) when (e.SqlState is PostgresErrorCodes.ForeignKeyViolation
            or PostgresErrorCodes.SerializationFailure or PostgresErrorCodes.DeadlockDetected)
        {
            logger.LogWarning("Account {Id} deletion blocked by a linked record or concurrent change", id);
        }
        TempData["Error"] = "The account changed or has linked records. Refresh the list and use suspension to block access.";
        return Redirect("/admin/records/accounts");
    }

    public async Task<IActionResult> OnPostAsync(long id, string? decision, bool confirm, CancellationToken ct)
    {
        if (!confirm || decision is not ("activate" or "suspend")) return BadRequest();
        var reviewer = await current.GetRequiredAsync(ct);
        if (!StaffPortal.CanSignIn(reviewer) || reviewer.Id == id) return Forbid(StaffPortal.Scheme);
        var active = decision == "activate";
        var changed = await Members.Where(u => u.Id == id && u.IsActive != active)
            .ExecuteUpdateAsync(u => u.SetProperty(a => a.IsActive, active), ct);
        if (changed == 1)
        {
            logger.LogInformation("Staff {ReviewerId} changed access of account {Id} to {Decision}", reviewer.Id, id, decision);
            TempData["Notice"] = active ? "Account reactivated." : "Account suspended.";
        }
        else TempData["Error"] = "The account changed or is no longer eligible.";
        return RedirectToPage("/Admin/Account", new { id });
    }
}
