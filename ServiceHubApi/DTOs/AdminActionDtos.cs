namespace ServiceHubApi.DTOs;

public sealed class AdminDecisionInput
{
    public string? Reason { get; set; }
}

public sealed class AdminIdempotencyInput
{
    public string? IdempotencyKey { get; set; }
}

public sealed class AdminWalletAdjustmentInput
{
    public decimal Amount { get; set; }

    public string? Reason { get; set; }

    public string? IdempotencyKey { get; set; }
}
