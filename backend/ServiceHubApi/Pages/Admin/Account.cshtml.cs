using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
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

    private IQueryable<AccountsUser> Members => db.AccountsUser.Where(u =>
        !u.IsStaff && !u.IsSuperuser && (u.Role == "customer" || u.Role == "worker"));

    public async Task<IActionResult> OnGetAsync(long id, CancellationToken ct)
    {
        var member = await Members.AsNoTracking().SingleOrDefaultAsync(u => u.Id == id, ct);
        if (member == null) return NotFound();
        Account = member;
        ProfileId = await db.WorkersWorkerprofile.Where(w => w.UserId == id).Select(w => (long?)w.Id).SingleOrDefaultAsync(ct);
        Balance = await db.WalletWallet.Where(w => w.WorkerId == id).Select(w => (decimal?)w.Balance).SingleOrDefaultAsync(ct);
        JobCount = await db.JobsJob.CountAsync(j => j.CustomerId == id, ct);
        OfferCount = await db.OffersOffer.CountAsync(o => o.WorkerId == id, ct);
        return Page();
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
