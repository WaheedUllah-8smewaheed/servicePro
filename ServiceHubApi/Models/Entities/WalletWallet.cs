using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class WalletWallet
{
    public long Id { get; set; }

    public decimal Balance { get; set; }

    public long WorkerId { get; set; }

    public virtual ICollection<WalletTransaction> WalletTransaction { get; set; } = new List<WalletTransaction>();

    public virtual AccountsUser Worker { get; set; } = null!;
}
