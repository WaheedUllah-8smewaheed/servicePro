namespace ServiceHubApi.DTOs;

public sealed class PaymentInitiateInput
{
    public string? Method { get; set; }

    public string? PayerMobile { get; set; }
}

public sealed class PaymentProofSubmitInput
{
    [Microsoft.AspNetCore.Mvc.FromForm(Name = "proof_image")]
    public IFormFile? ProofImage { get; set; }

    [Microsoft.AspNetCore.Mvc.FromForm(Name = "submitted_txn_id")]
    public string? SubmittedTxnId { get; set; }
}

public sealed class PaymentCancelInput
{
    public string? Reason { get; set; }
}

public sealed class DevPaymentFailInput
{
    public string? Reason { get; set; }
}

public sealed record PaymentMethodResponseDto(
    string Code,
    string Name,
    string Type,
    string IconKey,
    bool Enabled,
    string HelperText);

public sealed record PlatformAccountResponseDto(
    long Id,
    string Method,
    string MethodDisplay,
    string AccountTitle,
    string AccountIdentifier,
    string BankName,
    string Instructions,
    bool IsActive);

public sealed record PaymentEventResponseDto(
    long Id,
    string FromStatus,
    string ToStatus,
    string Actor,
    string Note,
    DateTime CreatedAt);

public sealed record PaymentResponseDto(
    Guid Id,
    long JobId,
    long OfferId,
    long CustomerId,
    string CustomerName,
    long WorkerId,
    string WorkerName,
    string Amount,
    string PlatformFee,
    string WorkerPayout,
    string Method,
    string MethodDisplay,
    string Status,
    string StatusDisplay,
    bool IsDigital,
    bool IsTerminal,
    string ReferenceCode,
    string ProviderTxnId,
    string PayerAccount,
    string? ProofImage,
    string? SubmittedTxnId,
    string FailureReason,
    DateTime? ReadyAt,
    bool CashCustomerConfirmed,
    bool CashWorkerConfirmed,
    DateTime CreatedAt,
    DateTime UpdatedAt,
    DateTime? HeldAt,
    DateTime? ReleasedAt,
    DateTime? RefundedAt,
    IReadOnlyList<PaymentEventResponseDto> Events);

public sealed record PaymentPageResponseDto(
    long Count,
    string? Next,
    string? Previous,
    IReadOnlyList<PaymentResponseDto> Results);
