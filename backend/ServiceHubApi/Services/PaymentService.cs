using System.Globalization;
using System.Security.Cryptography;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Services;

/// <summary>
/// Implements the public payments API while routing shared payment state
/// transitions and cash settlement through JobLifecycleService.
/// </summary>
public sealed class PaymentService(
    ServiceHubDbContext db,
    JobLifecycleService jobs,
    MediaStorageService media,
    IConfiguration configuration)
{
    private const string Initiated = "initiated";
    private const string AwaitingApproval = "awaiting_approval";
    private const string AwaitingVerification = "awaiting_verification";
    private const string Held = "held";
    private const string Failed = "failed";
    private const string Released = "released";
    private const string Refunded = "refunded";
    private const string CashPending = "cash_pending";
    private const string CashCollected = "cash_collected";

    private static readonly string[] ActivePaymentStatuses =
    [
        Initiated,
        AwaitingApproval,
        AwaitingVerification,
        Held,
        Released,
        CashPending,
        CashCollected,
    ];

    private static readonly PaymentMethodResponseDto[] DummyMethods =
    [
        new(
            "easypaisa",
            "Easypaisa",
            "wallet",
            "wallet_easypaisa",
            true,
            "Approve simulated wallet push on your mobile number (test mode)."),
        new(
            "jazzcash",
            "JazzCash",
            "wallet",
            "wallet_jazzcash",
            true,
            "Approve simulated wallet push on your JazzCash number (test mode)."),
        new(
            "bank_transfer",
            "Bank Transfer",
            "manual",
            "bank_transfer",
            true,
            "Transfer to the demo bank IBAN with your reference code and upload proof."),
        new(
            "raast",
            "Raast",
            "manual",
            "raast",
            true,
            "Send via dummy Raast ID with your reference code and upload proof."),
        new(
            "cash",
            "Cash on Completion",
            "cash",
            "cash",
            true,
            "Pay the worker directly after job completion. No upfront payment."),
    ];

    public object GetPaymentMethods()
    {
        var mode = GetPaymentMode();
        return new
        {
            success = true,
            payment_mode = mode,
            methods = mode == "dummy" ? DummyMethods : [],
        };
    }

    /// <summary>
    /// Applies the source-backed Django admin verify/hold or reject action.
    /// The payment row lock, status event, and state mutation share one transaction.
    /// </summary>
    public async Task<PaymentsPayment> ReviewAsAdminAsync(
        Guid paymentId,
        AccountsUser reviewer,
        bool approve,
        string? reason,
        CancellationToken cancellationToken,
        long? expectedUpdateTicks = null)
    {
        if (!IsAdmin(reviewer))
        {
            throw ApiException.Forbidden("Only active staff or administrators can review payments.");
        }

        var cleanedReason = (reason ?? string.Empty).Trim();
        if (!approve && cleanedReason.Length == 0)
        {
            throw ApiException.BadRequest("A reason is required when rejecting a payment.");
        }

        if (cleanedReason.Length > 1000)
        {
            throw ApiException.BadRequest(
                "reason: Ensure this field has no more than 1000 characters.",
                new Dictionary<string, string[]> { ["reason"] = ["Ensure this field has no more than 1000 characters."] });
        }

        var actor = $"admin:{reviewer.Id}";
        var target = approve ? Held : Failed;
        var note = approve
            ? cleanedReason.Length == 0
                ? "Verified and held via Django admin action."
                : $"Verified and held via Django admin action. {cleanedReason}"
            : $"Payment rejected via Django admin action. Reason: {cleanedReason}";

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var payment = await jobs.LockPaymentForUpdateAsync(paymentId, cancellationToken)
            ?? throw ApiException.NotFound("Payment not found.");

        if (expectedUpdateTicks != null && payment.UpdatedAt.Ticks != expectedUpdateTicks)
            throw ApiException.BadRequest("The payment changed. Review the latest details before deciding again.");

        if (payment.Status == target)
        {
            var alreadyApplied = await db.PaymentsPaymentevent
                .AsNoTracking()
                .AnyAsync(paymentEvent =>
                        paymentEvent.PaymentId == paymentId
                        && paymentEvent.ToStatus == target
                        && paymentEvent.Actor == actor
                        && paymentEvent.Note == note,
                    cancellationToken);
            if (alreadyApplied)
            {
                await transaction.CommitAsync(cancellationToken);
                return payment;
            }
        }

        if (payment.Status is not (Initiated or AwaitingApproval or AwaitingVerification))
        {
            throw ApiException.BadRequest(
                approve
                    ? "Payment cannot be verified from its current status."
                    : "Payment cannot be rejected from its current status.");
        }

        await jobs.TransitionPaymentStatusAsync(
            payment,
            target,
            actor,
            note,
            failureReason: approve ? string.Empty : "Rejected by admin",
            providerTxnId: approve
                ? payment.SubmittedTxnId ?? payment.ProviderTxnId
                : string.Empty,
            clearReadyAt: true,
            cancellationToken: cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return payment;
    }

    public async Task<object> GetPlatformAccountsAsync(
        string? method,
        CancellationToken cancellationToken)
    {
        var cleanedMethod = (method ?? string.Empty).Trim();
        var query = db.PaymentsPlatformaccount
            .AsNoTracking()
            .Where(account => account.IsActive);
        if (cleanedMethod.Length > 0)
        {
            query = query.Where(account => account.Method == cleanedMethod);
        }

        var accounts = await query
            .OrderBy(account => account.Method)
            .ThenBy(account => account.Id)
            .Select(account => new PlatformAccountResponseDto(
                account.Id,
                account.Method,
                MethodDisplay(account.Method),
                account.AccountTitle,
                account.AccountIdentifier,
                account.BankName,
                account.Instructions,
                account.IsActive))
            .ToArrayAsync(cancellationToken);

        return new { success = true, accounts };
    }

    public async Task<object> InitiateForJobAsync(
        long jobId,
        AccountsUser customer,
        PaymentInitiateInput? input,
        CancellationToken cancellationToken)
    {
        PaymentsPayment payment;
        string nextAction;

        await using (var transaction = await db.Database.BeginTransactionAsync(cancellationToken))
        {
            var job = await jobs.LockJobForUpdateAsync(jobId, cancellationToken)
                ?? throw ApiException.NotFound();
            if (job.CustomerId != customer.Id)
            {
                throw ApiException.Forbidden("Only the job owner can initiate payment for this job.");
            }

            if (job.Status != JobLifecycleService.Accepted)
            {
                throw ApiException.BadRequest(
                    $"Payment can only be initiated when job status is 'accepted' (current status: '{job.Status}').");
            }

            await db.Entry(job).Reference(item => item.AcceptedOffer).LoadAsync(cancellationToken);
            if (job.AcceptedOffer is null)
            {
                throw ApiException.BadRequest(
                    "Cannot initiate payment for a job without an accepted offer.");
            }

            var activePayment = await jobs.LockLatestActivePaymentForJobAsync(job.Id, cancellationToken);
            if (activePayment is not null)
            {
                throw ApiException.BadRequest(
                    $"An active payment ({activePayment.ReferenceCode}, status: '{activePayment.Status}') already exists for Job #{job.Id}.");
            }

            var method = ValidateMethod(input?.Method);
            var payerMobile = (input?.PayerMobile ?? string.Empty).Trim();
            if (payerMobile.Length > 32)
            {
                throw ValidationError(
                    "payer_mobile",
                    "Ensure this field has no more than 32 characters.");
            }

            EnsureProviderAvailable(method);
            if (method is "easypaisa" or "jazzcash" && payerMobile.Length == 0)
            {
                throw ApiException.BadRequest(
                    $"Payer mobile number is required for {MethodDisplay(method)}.");
            }

            var amount = decimal.Round(job.AcceptedOffer.Price, 2, MidpointRounding.AwayFromZero);
            var commissionPercent = ParseCommissionPercent();
            var platformFee = decimal.Round(
                amount * commissionPercent / 100m,
                2,
                MidpointRounding.AwayFromZero);
            var workerPayout = decimal.Round(
                amount - platformFee,
                2,
                MidpointRounding.AwayFromZero);

            payment = new PaymentsPayment
            {
                Id = Guid.NewGuid(),
                JobId = job.Id,
                OfferId = job.AcceptedOffer.Id,
                CustomerId = customer.Id,
                WorkerId = job.AcceptedOffer.WorkerId,
                Amount = amount,
                PlatformFee = platformFee,
                WorkerPayout = workerPayout,
                Method = method,
                Status = Initiated,
                ReferenceCode = await GenerateReferenceCodeAsync(cancellationToken),
                PayerAccount = payerMobile.Length == 0 ? string.Empty : MaskAccount(payerMobile),
                ProviderTxnId = string.Empty,
                FailureReason = string.Empty,
                SimulationOutcome = string.Empty,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            };
            db.PaymentsPayment.Add(payment);
            db.PaymentsPaymentevent.Add(new PaymentsPaymentevent
            {
                PaymentId = payment.Id,
                FromStatus = string.Empty,
                ToStatus = Initiated,
                Actor = $"customer:{customer.Id}",
                Note = $"Payment created via {MethodDisplay(method)} for Job #{job.Id}.",
                CreatedAt = DateTime.UtcNow,
            });
            await db.SaveChangesAsync(cancellationToken);

            var providerResult = InitiateDummyPayment(payment, payerMobile);
            if (providerResult.Status == Initiated)
            {
                if (providerResult.ProviderTxnId.Length > 0)
                {
                    payment.ProviderTxnId = providerResult.ProviderTxnId;
                    payment.UpdatedAt = DateTime.UtcNow;
                    await db.SaveChangesAsync(cancellationToken);
                }
            }
            else
            {
                payment = await jobs.TransitionPaymentStatusAsync(
                    payment,
                    providerResult.Status,
                    "system",
                    providerResult.Note,
                    providerTxnId: providerResult.ProviderTxnId,
                    cancellationToken: cancellationToken,
                    readyAt: providerResult.ReadyAt,
                    simulationOutcome: providerResult.SimulationOutcome);
            }

            nextAction = providerResult.NextAction;
            await transaction.CommitAsync(cancellationToken);
        }

        var responsePayment = await LoadPaymentAsync(payment.Id, cancellationToken)
            ?? throw ApiException.NotFound();
        return new
        {
            success = true,
            message = $"Payment {payment.ReferenceCode} initiated.",
            next_action = nextAction,
            payment = ToResponse(responsePayment, null),
        };
    }

    public async Task<object> SubmitProofAsync(
        Guid id,
        AccountsUser customer,
        IFormFile? proofImage,
        string? submittedTxnId,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var observed = await LoadPaymentAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        if (observed.CustomerId != customer.Id)
        {
            throw ApiException.Forbidden("Only the paying customer can submit transfer proof.");
        }

        var validationErrors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (proofImage is null)
        {
            validationErrors["proof_image"] = ["This field is required."];
        }
        else if (proofImage.Length == 0)
        {
            validationErrors["proof_image"] = ["The submitted file is empty."];
        }
        else
        {
            try
            {
                await media.ValidateImageAsync(proofImage, cancellationToken);
            }
            catch (ApiException exception) when (exception.StatusCode == StatusCodes.Status400BadRequest)
            {
                validationErrors["proof_image"] = [exception.Message];
            }
        }

        var cleanedTxnId = (submittedTxnId ?? string.Empty).Trim();
        if (submittedTxnId is null)
        {
            validationErrors["submitted_txn_id"] = ["This field is required."];
        }
        else if (cleanedTxnId.Length == 0)
        {
            validationErrors["submitted_txn_id"] = ["Transaction ID cannot be blank."];
        }
        else if (cleanedTxnId.Length > 100)
        {
            validationErrors["submitted_txn_id"] =
                ["Ensure this field has no more than 100 characters."];
        }
        if (validationErrors.Count > 0)
        {
            var firstError = validationErrors.First();
            throw ApiException.BadRequest(
                $"{firstError.Key}: {firstError.Value[0]}",
                validationErrors);
        }

        string? savedPath = null;
        try
        {
            await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
            var payment = await jobs.LockPaymentForUpdateAsync(id, cancellationToken)
                ?? throw ApiException.NotFound();
            if (payment.CustomerId != customer.Id)
            {
                throw ApiException.Forbidden("Only the paying customer can submit transfer proof.");
            }

            if (payment.Method is not ("bank_transfer" or "raast"))
            {
                throw ApiException.BadRequest(
                    "Proof upload is only valid for bank transfer or Raast payments.");
            }

            if (payment.Status != Initiated)
            {
                throw ApiException.BadRequest(
                    $"Cannot submit proof when payment status is '{payment.Status}'.");
            }

            EnsureProviderAvailable(payment.Method);
            savedPath = await media.SaveImageAsync(
                proofImage!,
                "payments/proofs",
                cancellationToken);
            payment.ProofImage = savedPath;
            payment.SubmittedTxnId = cleanedTxnId;
            payment.UpdatedAt = DateTime.UtcNow;
            await db.SaveChangesAsync(cancellationToken);

            var waitSeconds = int.TryParse(
                    configuration["DUMMY_VERIFY_DELAY_SECONDS"],
                    NumberStyles.Integer,
                    CultureInfo.InvariantCulture,
                    out var configuredDelay)
                ? configuredDelay
                : 15;
            var outcome = cleanedTxnId.EndsWith("000", StringComparison.Ordinal)
                ? "reject"
                : "hold";
            await jobs.TransitionPaymentStatusAsync(
                payment,
                AwaitingVerification,
                $"customer:{customer.Id}",
                $"Proof submitted with reference/TXN '{cleanedTxnId}'. Verification pending.",
                cancellationToken: cancellationToken,
                readyAt: DateTime.UtcNow.AddSeconds(waitSeconds),
                simulationOutcome: outcome);

            await transaction.CommitAsync(cancellationToken);
        }
        catch
        {
            media.DeleteImage(savedPath);
            throw;
        }

        var refreshed = await LoadPaymentAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        return new
        {
            success = true,
            message = "Transfer proof submitted for verification.",
            payment = ToResponse(refreshed, request),
        };
    }

    public async Task<object> GetPaymentAsync(
        Guid id,
        AccountsUser user,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var payment = await LoadPaymentAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        if (!IsParticipantOrStaff(user, payment))
        {
            throw ApiException.Forbidden("You do not have permission to view this payment.");
        }

        if (payment.Status is AwaitingApproval or AwaitingVerification)
        {
            await SynchronizePaymentAsync(id, cancellationToken);
            payment = await LoadPaymentAsync(id, cancellationToken)
                ?? throw ApiException.NotFound();
        }

        return new { success = true, payment = ToResponse(payment, request) };
    }

    public async Task<object> GetMineAsync(
        AccountsUser user,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        IQueryable<PaymentsPayment> query = db.PaymentsPayment
            .AsNoTracking()
            .Where(payment => payment.CustomerId == user.Id || payment.WorkerId == user.Id);

        var rawJobId = request.Query["job_id"].ToString();
        if (rawJobId.Length > 0)
        {
            if (!long.TryParse(rawJobId, NumberStyles.None, CultureInfo.InvariantCulture, out var jobId))
            {
                throw ValidationError("job_id", "Enter a number.");
            }

            query = query.Where(payment => payment.JobId == jobId);
        }

        var paymentStatus = request.Query["status"].ToString();
        if (paymentStatus.Length > 0)
        {
            query = query.Where(payment => payment.Status == paymentStatus);
        }

        var count = await query.LongCountAsync(cancellationToken);
        const int pageSize = 20;
        var page = ParsePage(request.Query["page"].ToString(), count, pageSize);
        var paymentIds = await query
            .OrderByDescending(payment => payment.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(payment => payment.Id)
            .ToArrayAsync(cancellationToken);

        foreach (var paymentId in paymentIds)
        {
            var item = await LoadPaymentAsync(paymentId, cancellationToken);
            if (item?.Status is AwaitingApproval or AwaitingVerification)
            {
                await SynchronizePaymentAsync(paymentId, cancellationToken);
            }
        }

        var refreshed = paymentIds.Length == 0
            ? []
            : await db.PaymentsPayment
                .AsNoTracking()
                .Where(payment => paymentIds.Contains(payment.Id))
                .Include(payment => payment.Customer)
                .Include(payment => payment.Worker)
                .Include(payment => payment.PaymentsPaymentevent.OrderBy(item => item.CreatedAt))
                .ToListAsync(cancellationToken);
        var byId = refreshed.ToDictionary(payment => payment.Id);
        var results = paymentIds
            .Where(byId.ContainsKey)
            .Select(id => ToResponse(byId[id], request))
            .ToArray();

        var lastPage = Math.Max(1, (int)Math.Ceiling(count / (double)pageSize));
        return new PaymentPageResponseDto(
            count,
            page < lastPage ? PageUrl(request, page + 1) : null,
            page > 1 ? PageUrl(request, page - 1) : null,
            results);
    }

    public async Task<object> CancelAsync(
        Guid id,
        AccountsUser customer,
        string? reason,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var observed = await LoadPaymentAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        if (observed.CustomerId != customer.Id)
        {
            throw ApiException.Forbidden("Only the paying customer can cancel this payment.");
        }

        PaymentsPayment payment;
        await using (var transaction = await db.Database.BeginTransactionAsync(cancellationToken))
        {
            var job = await jobs.LockJobForUpdateAsync(observed.JobId, cancellationToken)
                ?? throw ApiException.NotFound();
            var locked = await jobs.LockPaymentForUpdateAsync(id, cancellationToken)
                ?? throw ApiException.NotFound();
            if (locked.CustomerId != customer.Id)
            {
                throw ApiException.Forbidden("Only the paying customer can cancel this payment.");
            }

            if (job.Status is "in_progress" or "completed")
            {
                throw ApiException.BadRequest(
                    $"Cannot cancel payment once Job #{locked.JobId} is '{job.Status}'.");
            }

            if (locked.Status is AwaitingApproval or AwaitingVerification)
            {
                locked = await jobs.SyncPaymentStatusAsync(locked, cancellationToken);
            }

            var cleanedReason = (reason ?? string.Empty).Trim();
            if (cleanedReason.Length == 0)
            {
                cleanedReason = "Cancelled by customer";
            }

            if (locked.Status == Held)
            {
                payment = await jobs.RefundPaymentAsync(
                    locked,
                    $"customer:{customer.Id}",
                    cleanedReason,
                    cancellationToken);
            }
            else if (locked.Status is Initiated
                     or AwaitingApproval
                     or AwaitingVerification
                     or CashPending)
            {
                payment = await jobs.TransitionPaymentStatusAsync(
                    locked,
                    Failed,
                    $"customer:{customer.Id}",
                    $"Payment cancelled: {cleanedReason}.",
                    failureReason: cleanedReason,
                    clearReadyAt: true,
                    cancellationToken: cancellationToken);
            }
            else
            {
                throw ApiException.BadRequest(
                    $"Cannot cancel payment {locked.ReferenceCode} with status '{locked.Status}'.");
            }

            await transaction.CommitAsync(cancellationToken);
        }

        var refreshed = await LoadPaymentAsync(payment.Id, cancellationToken)
            ?? throw ApiException.NotFound();
        return new
        {
            success = true,
            message = $"Payment {refreshed.ReferenceCode} status is now '{refreshed.Status}'.",
            payment = ToResponse(refreshed, request),
        };
    }

    public async Task<object> ConfirmCashForWorkerAsync(
        long jobId,
        AccountsUser worker,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var payment = await jobs.ConfirmCashReceiptForWorkerAsync(
            jobId,
            worker.Id,
            cancellationToken);
        var refreshed = await LoadPaymentAsync(payment.Id, cancellationToken)
            ?? throw ApiException.NotFound();
        return new
        {
            success = true,
            message = refreshed.Status == CashCollected
                ? "Cash collection confirmed and platform commission settled."
                : "Worker cash receipt recorded; awaiting customer completion confirmation.",
            payment = ToResponse(refreshed, request),
        };
    }

    public async Task<object> DevApproveAsync(
        Guid id,
        AccountsUser user,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        EnsureDevPaymentMode();
        var observed = await LoadPaymentAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        if (!IsParticipantOrStaff(user, observed))
        {
            throw ApiException.Forbidden("You do not have permission to modify this payment.");
        }

        PaymentsPayment payment;
        await using (var transaction = await db.Database.BeginTransactionAsync(cancellationToken))
        {
            var locked = await jobs.LockPaymentForUpdateAsync(id, cancellationToken)
                ?? throw ApiException.NotFound();
            if (!IsParticipantOrStaff(user, locked))
            {
                throw ApiException.Forbidden("You do not have permission to modify this payment.");
            }

            if (locked.Status is not (Initiated or AwaitingApproval or AwaitingVerification))
            {
                throw ApiException.BadRequest(
                    $"Cannot dev-approve payment {locked.ReferenceCode} in status '{locked.Status}'.");
            }

            payment = await jobs.TransitionPaymentStatusAsync(
                locked,
                Held,
                $"dev:{user.Id}",
                "Manually approved via dev simulation endpoint.",
                providerTxnId: locked.ProviderTxnId.Length > 0
                    ? locked.ProviderTxnId
                    : $"DEV-OK-{locked.ReferenceCode}",
                clearReadyAt: true,
                cancellationToken: cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }

        var refreshed = await LoadPaymentAsync(payment.Id, cancellationToken)
            ?? throw ApiException.NotFound();
        return new
        {
            success = true,
            message = $"Payment {refreshed.ReferenceCode} approved (HELD).",
            payment = ToResponse(refreshed, request),
        };
    }

    public async Task<object> DevFailAsync(
        Guid id,
        AccountsUser user,
        string? reason,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        EnsureDevPaymentMode();
        var observed = await LoadPaymentAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        if (!IsParticipantOrStaff(user, observed))
        {
            throw ApiException.Forbidden("You do not have permission to modify this payment.");
        }

        PaymentsPayment payment;
        await using (var transaction = await db.Database.BeginTransactionAsync(cancellationToken))
        {
            var locked = await jobs.LockPaymentForUpdateAsync(id, cancellationToken)
                ?? throw ApiException.NotFound();
            if (!IsParticipantOrStaff(user, locked))
            {
                throw ApiException.Forbidden("You do not have permission to modify this payment.");
            }

            if (locked.Status is not (Initiated or AwaitingApproval or AwaitingVerification))
            {
                throw ApiException.BadRequest(
                    $"Cannot dev-fail payment {locked.ReferenceCode} in status '{locked.Status}'.");
            }

            var cleanedReason = (reason ?? string.Empty).Trim();
            if (cleanedReason.Length == 0)
            {
                cleanedReason = "Simulated failure via dev endpoint";
            }

            payment = await jobs.TransitionPaymentStatusAsync(
                locked,
                Failed,
                $"dev:{user.Id}",
                $"Manually failed via dev simulation endpoint: {cleanedReason}.",
                failureReason: cleanedReason,
                clearReadyAt: true,
                cancellationToken: cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }

        var refreshed = await LoadPaymentAsync(payment.Id, cancellationToken)
            ?? throw ApiException.NotFound();
        return new
        {
            success = true,
            message = $"Payment {refreshed.ReferenceCode} marked as FAILED.",
            payment = ToResponse(refreshed, request),
        };
    }

    private async Task SynchronizePaymentAsync(Guid id, CancellationToken cancellationToken)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var payment = await jobs.LockPaymentForUpdateAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        await jobs.SyncPaymentStatusAsync(payment, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
    }

    private Task<PaymentsPayment?> LoadPaymentAsync(
        Guid id,
        CancellationToken cancellationToken) =>
        db.PaymentsPayment
            .AsNoTracking()
            .Include(payment => payment.Customer)
            .Include(payment => payment.Worker)
            .Include(payment => payment.PaymentsPaymentevent.OrderBy(item => item.CreatedAt))
            .SingleOrDefaultAsync(payment => payment.Id == id, cancellationToken);

    private PaymentResponseDto ToResponse(PaymentsPayment payment, HttpRequest? request)
    {
        return new PaymentResponseDto(
            payment.Id,
            payment.JobId,
            payment.OfferId,
            payment.CustomerId,
            payment.Customer.Name,
            payment.WorkerId,
            payment.Worker.Name,
            Money(payment.Amount),
            Money(payment.PlatformFee),
            Money(payment.WorkerPayout),
            payment.Method,
            MethodDisplay(payment.Method),
            payment.Status,
            StatusDisplay(payment.Status),
            payment.Method is "easypaisa" or "jazzcash" or "bank_transfer" or "raast",
            payment.Status is Failed or Released or Refunded or CashCollected,
            payment.ReferenceCode,
            payment.ProviderTxnId,
            payment.PayerAccount,
            media.GetUrl(payment.ProofImage, request, absolute: true),
            payment.SubmittedTxnId,
            payment.FailureReason,
            payment.ReadyAt is DateTime readyAt ? AsUtc(readyAt) : null,
            payment.CashCustomerConfirmed,
            payment.CashWorkerConfirmed,
            AsUtc(payment.CreatedAt),
            AsUtc(payment.UpdatedAt),
            payment.HeldAt is DateTime heldAt ? AsUtc(heldAt) : null,
            payment.ReleasedAt is DateTime releasedAt ? AsUtc(releasedAt) : null,
            payment.RefundedAt is DateTime refundedAt ? AsUtc(refundedAt) : null,
            payment.PaymentsPaymentevent
                .OrderBy(item => item.CreatedAt)
                .Select(item => new PaymentEventResponseDto(
                    item.Id,
                    item.FromStatus,
                    item.ToStatus,
                    item.Actor,
                    item.Note,
                    AsUtc(item.CreatedAt)))
                .ToArray());
    }

    private static string ValidateMethod(string? method)
    {
        if (method is null)
        {
            throw ValidationError("method", "This field is required.");
        }

        if (method is not ("easypaisa" or "jazzcash" or "bank_transfer" or "raast" or "cash"))
        {
            throw ValidationError("method", $"\"{method}\" is not a valid choice.");
        }

        return method;
    }

    private string GetPaymentMode() =>
        (configuration["PAYMENT_MODE"] ?? "dummy").Trim().ToLowerInvariant();

    private void EnsureProviderAvailable(string method)
    {
        var mode = GetPaymentMode();
        if (mode == "live")
        {
            throw ApiException.BadRequest(
                "Live payment providers are not yet configured on this server.");
        }

        if (mode != "dummy")
        {
            throw ApiException.BadRequest($"Unsupported PAYMENT_MODE: '{mode}'.");
        }

        if (method is not ("easypaisa" or "jazzcash" or "bank_transfer" or "raast" or "cash"))
        {
            throw ApiException.BadRequest($"Unsupported payment method: '{method}'.");
        }
    }

    private void EnsureDevPaymentMode()
    {
        var debugValue = (configuration["DEBUG"] ?? string.Empty).Trim();
        var isDebug = bool.TryParse(debugValue, out var parsedDebug)
            ? parsedDebug
            : debugValue == "1";
        if (!isDebug && GetPaymentMode() != "dummy")
        {
            throw ApiException.Forbidden(
                "Dev payment simulation endpoints are only available when DEBUG is True or PAYMENT_MODE=dummy.");
        }
    }

    private ProviderResult InitiateDummyPayment(PaymentsPayment payment, string payerMobile)
    {
        if (payment.Method is "easypaisa" or "jazzcash")
        {
            return InitiateDummyWalletPayment(payment, payerMobile);
        }

        if (payment.Method is "bank_transfer" or "raast")
        {
            var display = MethodDisplay(payment.Method);
            return new ProviderResult(
                Initiated,
                "transfer_and_upload_proof",
                $"DUMMY-{payment.Method.ToUpperInvariant()}-{payment.ReferenceCode}",
                null,
                string.Empty,
                $"Awaiting manual {display} transfer and receipt upload.");
        }

        if (payment.Method == "cash")
        {
            return new ProviderResult(
                CashPending,
                "pay_cash_to_worker",
                $"CASH-{payment.ReferenceCode}",
                null,
                string.Empty,
                "Cash on Completion selected; worker may start immediately.");
        }

        throw ApiException.BadRequest($"Unsupported payment method: '{payment.Method}'.");
    }

    private static ProviderResult InitiateDummyWalletPayment(
        PaymentsPayment payment,
        string payerMobile)
    {
        var digits = new string(payerMobile.Where(char.IsDigit).ToArray());
        string outcome;
        DateTime? readyAt;
        if (digits.EndsWith("0000", StringComparison.Ordinal))
        {
            outcome = "fail_insufficient";
            readyAt = DateTime.UtcNow.AddSeconds(2);
        }
        else if (digits.EndsWith("1111", StringComparison.Ordinal))
        {
            outcome = "fail_timeout";
            readyAt = DateTime.UtcNow.AddSeconds(3);
        }
        else if (digits.EndsWith("2222", StringComparison.Ordinal))
        {
            outcome = "manual_wait";
            readyAt = null;
        }
        else
        {
            outcome = "hold";
            readyAt = DateTime.UtcNow.AddSeconds(4);
        }

        var display = MethodDisplay(payment.Method);
        return new ProviderResult(
            AwaitingApproval,
            "approve_on_phone",
            $"DUMMY-{payment.Method.ToUpperInvariant()}-{payment.ReferenceCode}",
            readyAt,
            outcome,
            $"Simulated {display} wallet push initiated.");
    }

    private async Task<string> GenerateReferenceCodeAsync(CancellationToken cancellationToken)
    {
        const string alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        for (var attempt = 0; attempt < 10; attempt++)
        {
            var suffix = new string(
                Enumerable.Range(0, 6)
                    .Select(_ => alphabet[RandomNumberGenerator.GetInt32(alphabet.Length)])
                    .ToArray());
            var candidate = $"SP-{suffix}";
            if (!await db.PaymentsPayment.AnyAsync(
                    payment => payment.ReferenceCode == candidate,
                    cancellationToken))
            {
                return candidate;
            }
        }

        return $"SP-{Guid.NewGuid():N}"[..9].ToUpperInvariant();
    }

    private decimal ParseCommissionPercent()
    {
        var configured = configuration["COMMISSION_PERCENT"] ?? "3";
        if (!decimal.TryParse(
                configured,
                NumberStyles.Number,
                CultureInfo.InvariantCulture,
                out var percent))
        {
            throw ApiException.BadRequest("Invalid COMMISSION_PERCENT configuration.");
        }

        return percent;
    }

    private static string MaskAccount(string rawAccount)
    {
        var cleaned = rawAccount.Trim();
        var digits = new string(cleaned.Where(char.IsDigit).ToArray());
        if (digits.Length >= 7)
        {
            return $"{digits[..4]}****{digits[^3..]}";
        }

        if (cleaned.Length <= 4)
        {
            return cleaned;
        }

        return $"{cleaned[..2]}****{cleaned[^2..]}";
    }

    private static int ParsePage(string rawPage, long count, int pageSize)
    {
        if (rawPage.Length == 0)
        {
            return 1;
        }

        if (rawPage == "last")
        {
            return Math.Max(1, (int)Math.Ceiling(count / (double)pageSize));
        }

        if (!int.TryParse(rawPage, NumberStyles.None, CultureInfo.InvariantCulture, out var page)
            || page < 1)
        {
            throw ApiException.NotFound("Invalid page.");
        }

        var lastPage = Math.Max(1, (int)Math.Ceiling(count / (double)pageSize));
        if (page > lastPage)
        {
            throw ApiException.NotFound("Invalid page.");
        }

        return page;
    }

    private static string PageUrl(HttpRequest request, int page)
    {
        var query = request.Query
            .Where(pair => pair.Key != "page")
            .Select(pair => new KeyValuePair<string, string?>(pair.Key, pair.Value.ToString()))
            .Append(new KeyValuePair<string, string?>("page", page.ToString(CultureInfo.InvariantCulture)));
        var queryString = QueryString.Create(query);
        return $"{request.Scheme}://{request.Host}{request.PathBase}{request.Path}{queryString}";
    }

    private static bool IsParticipantOrStaff(AccountsUser user, PaymentsPayment payment) =>
        user.Id == payment.CustomerId
        || user.Id == payment.WorkerId
        || user.Role == "admin"
        || user.IsStaff
        || user.IsSuperuser;

    private static string MethodDisplay(string method) => method switch
    {
        "easypaisa" => "Easypaisa",
        "jazzcash" => "JazzCash",
        "bank_transfer" => "Bank Transfer",
        "raast" => "Raast",
        "cash" => "Cash on Completion",
        _ => method,
    };

    private static string StatusDisplay(string status) => status switch
    {
        Initiated => "Initiated",
        AwaitingApproval => "Awaiting Approval",
        AwaitingVerification => "Awaiting Verification",
        Held => "Held",
        Failed => "Failed",
        Released => "Released",
        Refunded => "Refunded",
        CashPending => "Cash Pending",
        CashCollected => "Cash Collected",
        _ => status,
    };

    private static string Money(decimal amount) =>
        amount.ToString("0.00", CultureInfo.InvariantCulture);

    private static bool IsAdmin(AccountsUser user) =>
        user.IsStaff || user.IsSuperuser;

    private static DateTime AsUtc(DateTime value) =>
        value.Kind == DateTimeKind.Unspecified
            ? DateTime.SpecifyKind(value, DateTimeKind.Utc)
            : value.ToUniversalTime();

    private static ApiException ValidationError(string field, string message) =>
        ApiException.BadRequest(
            $"{field}: {message}",
            new Dictionary<string, string[]> { [field] = [message] });

    private sealed record ProviderResult(
        string Status,
        string NextAction,
        string ProviderTxnId,
        DateTime? ReadyAt,
        string SimulationOutcome,
        string Note);
}
