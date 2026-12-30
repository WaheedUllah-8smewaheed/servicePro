using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class PaymentsPaymentevent
{
    public long Id { get; set; }

    public string FromStatus { get; set; } = null!;

    public string ToStatus { get; set; } = null!;

    public string Actor { get; set; } = null!;

    public string Note { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public Guid PaymentId { get; set; }

    public virtual PaymentsPayment Payment { get; set; } = null!;
}
