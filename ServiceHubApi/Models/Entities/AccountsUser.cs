using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class AccountsUser
{
    public long Id { get; set; }

    public string Password { get; set; } = null!;

    public DateTime? LastLogin { get; set; }

    public bool IsSuperuser { get; set; }

    public string? Phone { get; set; }

    public string? Email { get; set; }

    public string Name { get; set; } = null!;

    public string Role { get; set; } = null!;

    public bool IsActive { get; set; }

    public bool IsStaff { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual ICollection<JobsJob> JobsJob { get; set; } = new List<JobsJob>();

    public virtual ICollection<OffersOffer> OffersOffer { get; set; } = new List<OffersOffer>();

    public virtual ICollection<PaymentsPayment> PaymentsPaymentCustomer { get; set; } = new List<PaymentsPayment>();

    public virtual ICollection<PaymentsPayment> PaymentsPaymentWorker { get; set; } = new List<PaymentsPayment>();

    public virtual ICollection<ReviewsReview> ReviewsReviewReviewer { get; set; } = new List<ReviewsReview>();

    public virtual ICollection<ReviewsReview> ReviewsReviewWorker { get; set; } = new List<ReviewsReview>();

    public virtual WalletWallet? WalletWallet { get; set; }

    public virtual WorkersWorkerprofile? WorkersWorkerprofile { get; set; }
}
