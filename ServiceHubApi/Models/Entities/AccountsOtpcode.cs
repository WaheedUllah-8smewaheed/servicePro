using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class AccountsOtpcode
{
    public long Id { get; set; }

    public string Phone { get; set; } = null!;

    public string Code { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime ExpiresAt { get; set; }

    public bool IsUsed { get; set; }

    public int Attempts { get; set; }
}
