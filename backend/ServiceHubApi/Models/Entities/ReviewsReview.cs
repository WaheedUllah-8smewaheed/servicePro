using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class ReviewsReview
{
    public long Id { get; set; }

    public short Rating { get; set; }

    public string Comment { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public long JobId { get; set; }

    public long ReviewerId { get; set; }

    public long WorkerId { get; set; }

    public virtual JobsJob Job { get; set; } = null!;

    public virtual AccountsUser Reviewer { get; set; } = null!;

    public virtual AccountsUser Worker { get; set; } = null!;
}
