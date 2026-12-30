using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class WalletTransaction
{
    public long Id { get; set; }

    public string Type { get; set; } = null!;

    public decimal Amount { get; set; }

    public decimal BalanceAfter { get; set; }

    public string Reference { get; set; } = null!;

    public string Note { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public long WalletId { get; set; }

    public virtual WalletWallet Wallet { get; set; } = null!;
}
