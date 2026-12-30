namespace ServiceHubApi.Models.Entities;

public sealed class WalletTopUpRequest
{
    public long Id { get; set; }

    public string Method { get; set; } = null!;

    public string AccountTitle { get; set; } = null!;

    public string AccountIdentifier { get; set; } = null!;

    public decimal Amount { get; set; }

    public string SubmittedTxnId { get; set; } = null!;

    public string ProofImage { get; set; } = null!;

    public string Status { get; set; } = "pending";

    public string ReviewNote { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime? ReviewedAt { get; set; }

    public long PlatformAccountId { get; set; }

    public long? ReviewedById { get; set; }

    public long WalletId { get; set; }
}
