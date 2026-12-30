using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class PaymentsPayment
{
    public Guid Id { get; set; }

    public decimal Amount { get; set; }

    public decimal PlatformFee { get; set; }

    public decimal WorkerPayout { get; set; }

    public string Method { get; set; } = null!;

    public string Status { get; set; } = null!;

    public string ReferenceCode { get; set; } = null!;

    public string ProviderTxnId { get; set; } = null!;

    public string PayerAccount { get; set; } = null!;

    public string? ProofImage { get; set; }

    public string? SubmittedTxnId { get; set; }

    public string FailureReason { get; set; } = null!;

    public DateTime? ReadyAt { get; set; }

    public string SimulationOutcome { get; set; } = null!;

    public bool CashCustomerConfirmed { get; set; }

    public bool CashWorkerConfirmed { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public DateTime? HeldAt { get; set; }

    public DateTime? ReleasedAt { get; set; }

    public DateTime? RefundedAt { get; set; }

    public long CustomerId { get; set; }

    public long JobId { get; set; }

    public long OfferId { get; set; }

    public long WorkerId { get; set; }

    public virtual AccountsUser Customer { get; set; } = null!;

    public virtual JobsJob Job { get; set; } = null!;

    public virtual OffersOffer Offer { get; set; } = null!;

    public virtual ICollection<PaymentsPaymentevent> PaymentsPaymentevent { get; set; } = new List<PaymentsPaymentevent>();

    public virtual AccountsUser Worker { get; set; } = null!;
}
