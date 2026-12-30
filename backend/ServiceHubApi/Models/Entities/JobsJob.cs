using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class JobsJob
{
    public long Id { get; set; }

    public string Title { get; set; } = null!;

    public string Description { get; set; } = null!;

    public string AddressText { get; set; } = null!;

    public string PreferredTime { get; set; } = null!;

    public decimal? BudgetMin { get; set; }

    public decimal? BudgetMax { get; set; }

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public DateTime? CompletedAt { get; set; }

    public long? AcceptedOfferId { get; set; }

    public long AreaId { get; set; }

    public long CategoryId { get; set; }

    public long CustomerId { get; set; }

    public virtual OffersOffer? AcceptedOffer { get; set; }

    public virtual WorkersArea Area { get; set; } = null!;

    public virtual WorkersCategory Category { get; set; } = null!;

    public virtual AccountsUser Customer { get; set; } = null!;

    public virtual ICollection<JobsJobimage> JobsJobimage { get; set; } = new List<JobsJobimage>();

    public virtual ICollection<OffersOffer> OffersOffer { get; set; } = new List<OffersOffer>();

    public virtual ICollection<PaymentsPayment> PaymentsPayment { get; set; } = new List<PaymentsPayment>();

    public virtual ReviewsReview? ReviewsReview { get; set; }
}
