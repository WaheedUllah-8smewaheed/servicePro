using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class OffersOffer
{
    public long Id { get; set; }

    public decimal Price { get; set; }

    public string EtaText { get; set; } = null!;

    public string Message { get; set; } = null!;

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public long JobId { get; set; }

    public long WorkerId { get; set; }

    public virtual JobsJob Job { get; set; } = null!;

    public virtual ICollection<JobsJob> JobsJob { get; set; } = new List<JobsJob>();

    public virtual ICollection<PaymentsPayment> PaymentsPayment { get; set; } = new List<PaymentsPayment>();

    public virtual AccountsUser Worker { get; set; } = null!;
}
