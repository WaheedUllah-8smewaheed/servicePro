namespace ServiceHubApi.DTOs;

public sealed record WalletTransactionResponseDto(
    long Id,
    string Type,
    string TypeDisplay,
    string Amount,
    string BalanceAfter,
    string Reference,
    string Note,
    DateTime CreatedAt);

public sealed record WalletResponseDto(
    long Id,
    string WorkerName,
    string Balance,
    IReadOnlyList<WalletTransactionResponseDto> Transactions);

public sealed record WalletTopUpRequestResponseDto(
    long Id,
    string Amount,
    string Method,
    string MethodDisplay,
    string AccountTitle,
    string AccountIdentifier,
    string SubmittedTxnId,
    string Status,
    string ReviewNote,
    DateTime CreatedAt,
    DateTime? ReviewedAt);

public sealed class WalletTopUpCreateInput
{
    [Microsoft.AspNetCore.Mvc.FromForm(Name = "amount")]
    public string? Amount { get; set; }

    [Microsoft.AspNetCore.Mvc.FromForm(Name = "platform_account_id")]
    public string? PlatformAccountId { get; set; }

    [Microsoft.AspNetCore.Mvc.FromForm(Name = "submitted_txn_id")]
    public string? SubmittedTxnId { get; set; }

    [Microsoft.AspNetCore.Mvc.FromForm(Name = "proof_image")]
    public IFormFile? ProofImage { get; set; }
}
