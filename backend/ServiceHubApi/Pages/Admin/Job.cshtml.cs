using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Pages.Admin;

public class JobModel(ServiceHubDbContext db) : PageModel
{
    public JobsJob Job { get; private set; } = null!;

    public async Task<IActionResult> OnGetAsync(long id, CancellationToken ct)
    {
        var job = await db.JobsJob.AsNoTracking().AsSplitQuery()
            .Include(j => j.Customer).Include(j => j.Area).Include(j => j.Category)
            .Include(j => j.OffersOffer).ThenInclude(o => o.Worker)
            .Include(j => j.PaymentsPayment).Include(j => j.ReviewsReview)
            .SingleOrDefaultAsync(j => j.Id == id, ct);
        if (job == null) return NotFound();
        Job = job;
        return Page();
    }
}
