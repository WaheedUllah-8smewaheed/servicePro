using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class PaymentsPlatformaccount
{
    public long Id { get; set; }

    public string Method { get; set; } = null!;

    public string AccountTitle { get; set; } = null!;

    public string AccountIdentifier { get; set; } = null!;

    public string BankName { get; set; } = null!;

    public string Instructions { get; set; } = null!;

    public bool IsActive { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
