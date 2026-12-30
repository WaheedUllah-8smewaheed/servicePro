using System.Globalization;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Services;

/// <summary>
/// Owns wallet locking and ledger writes. Callers that need to combine wallet
/// mutations with other state changes can use the existing EF transaction;
/// standalone writes create and commit their own transaction.
/// </summary>
public sealed class WalletService(
    ServiceHubDbContext db,
    MediaStorageService media)
{
    private const string Pending = "pending";
    private const string Approved = "approved";
    private const string Rejected = "rejected";
    private const decimal MaximumMoneyValue = 9_999_999_999.99m;

    public async Task<WalletResponseDto> GetWalletAsync(
        AccountsUser worker,
        CancellationToken cancellationToken)
    {
        return await InTransactionAsync(async () =>
        {
            var wallet = await GetOrCreateWalletForUpdateAsync(worker.Id, cancellationToken);
            var transactionRows = await db.WalletTransaction
                .AsNoTracking()
                .Where(transaction => transaction.WalletId == wallet.Id)
                .OrderByDescending(transaction => transaction.CreatedAt)
                .ToListAsync(cancellationToken);
            var transactions = transactionRows
                .Select(transaction => new WalletTransactionResponseDto(
                    transaction.Id,
                    transaction.Type,
                    TransactionTypeDisplay(transaction.Type),
                    Money(transaction.Amount),
                    Money(transaction.BalanceAfter),
                    transaction.Reference,
                    transaction.Note,
                    AsUtc(transaction.CreatedAt)))
                .ToArray();

            return new WalletResponseDto(
                wallet.Id,
                worker.Name,
                Money(wallet.Balance),
                transactions);
        }, cancellationToken);
    }

    public static WalletTopUpRequestResponseDto ToTopUpResponseDto(
        WalletTopUpRequest request) =>
        new(
            request.Id,
            Money(request.Amount),
            request.Method,
            PlatformMethodDisplay(request.Method),
            request.AccountTitle,
            request.AccountIdentifier,
            request.SubmittedTxnId,
            request.Status,
            request.ReviewNote,
            AsUtc(request.CreatedAt),
            request.ReviewedAt is DateTime reviewedAt ? AsUtc(reviewedAt) : null);

    public async Task<IReadOnlyList<WalletTopUpRequestResponseDto>> GetTopUpRequestsAsync(
        long workerId,
        CancellationToken cancellationToken)
    {
        return await InTransactionAsync(async () =>
        {
            var wallet = await GetOrCreateWalletForUpdateAsync(workerId, cancellationToken);
            var requests = await db.WalletTopUpRequests
                .AsNoTracking()
                .Where(request => request.WalletId == wallet.Id)
                .OrderByDescending(request => request.CreatedAt)
                .ToListAsync(cancellationToken);
            return requests.Select(ToTopUpResponseDto).ToArray();
        }, cancellationToken);
    }

    public async Task<WalletTopUpRequest> CreateTopUpRequestAsync(
        long workerId,
        string? rawAmount,
        string? rawPlatformAccountId,
        string? rawSubmittedTxnId,
        IFormFile? proofImage,
        CancellationToken cancellationToken)
    {
        var amount = ParseAmount(rawAmount);
        var platformAccountId = ParsePlatformAccountId(rawPlatformAccountId);
        var transactionId = (rawSubmittedTxnId ?? string.Empty).Trim();
        if (transactionId.Length == 0)
        {
            throw ValidationError(
                "submitted_txn_id",
                "Transfer transaction ID is required.");
        }

        if (transactionId.Length > 100)
        {
            throw ValidationError(
                "submitted_txn_id",
                "Ensure this field has no more than 100 characters.");
        }

        var platformAccount = await db.PaymentsPlatformaccount
            .AsNoTracking()
            .SingleOrDefaultAsync(account =>
                    account.Id == platformAccountId
                    && account.IsActive
                    && (account.Method == "bank_transfer" || account.Method == "raast"),
                cancellationToken)
            ?? throw ValidationError(
                "platform_account_id",
                $"Invalid pk \"{platformAccountId}\" - object does not exist.");

        if (await db.WalletTopUpRequests.AnyAsync(request =>
                request.PlatformAccountId == platformAccountId
                && request.SubmittedTxnId == transactionId,
                cancellationToken))
        {
            throw DuplicateTransferError();
        }

        if (proofImage is null || proofImage.Length == 0)
        {
            throw ValidationError("proof_image", "This field is required.");
        }

        string proofPath;
        try
        {
            proofPath = await media.SaveImageAsync(
                proofImage,
                "wallet/topups",
                cancellationToken);
        }
        catch (ApiException exception) when (exception.StatusCode == StatusCodes.Status400BadRequest)
        {
            var message = exception.Message;
            var separator = message.IndexOf(": ", StringComparison.Ordinal);
            if (separator >= 0)
            {
                message = message[(separator + 2)..];
            }

            throw ValidationError("proof_image", message);
        }

        try
        {
            return await InTransactionAsync(async () =>
            {
                var wallet = await GetOrCreateWalletForUpdateAsync(workerId, cancellationToken);
                var request = new WalletTopUpRequest
                {
                    WalletId = wallet.Id,
                    PlatformAccountId = platformAccount.Id,
                    Method = platformAccount.Method,
                    AccountTitle = platformAccount.AccountTitle,
                    AccountIdentifier = platformAccount.AccountIdentifier,
                    Amount = amount,
                    SubmittedTxnId = transactionId,
                    ProofImage = proofPath,
                    Status = Pending,
                    ReviewNote = string.Empty,
                    CreatedAt = DateTime.UtcNow,
                };
                db.WalletTopUpRequests.Add(request);

                try
                {
                    await db.SaveChangesAsync(cancellationToken);
                }
                catch (DbUpdateException exception) when (IsDuplicateTransfer(exception))
                {
                    throw DuplicateTransferError();
                }

                return request;
            }, cancellationToken);
        }
        catch
        {
            media.DeleteImage(proofPath);
            throw;
        }
    }

    /// <summary>
    /// Shared review boundary for the admin migration unit. It is safe to call
    /// once per request: the pending row is locked and transitioned atomically
    /// with any approved credit and its immutable ledger entry.
    /// </summary>
    public async Task<WalletTopUpRequest> ReviewTopUpRequestAsync(
        long requestId,
        long reviewerId,
        bool approve,
        string? note,
        CancellationToken cancellationToken)
    {
        var cleanedNote = (note ?? string.Empty).Trim();
        if (!approve && cleanedNote.Length == 0)
        {
            throw ApiException.BadRequest(
                "A reason is required when rejecting a top-up request.");
        }

        if (cleanedNote.Length > 1000)
        {
            throw ValidationError(
                "review_note",
                "Ensure this field has no more than 1000 characters.");
        }

        var reviewer = await db.AccountsUser
            .AsNoTracking()
            .SingleOrDefaultAsync(user => user.Id == reviewerId && user.IsActive, cancellationToken)
            ?? throw ApiException.NotFound("Reviewer not found.");
        if (!reviewer.IsStaff && !reviewer.IsSuperuser)
        {
            throw ApiException.Forbidden("Only staff or superusers can review wallet top-up requests.");
        }

        return await InTransactionAsync(async () =>
        {
            var lockedRequest = await db.WalletTopUpRequests
                .FromSqlInterpolated(
                    $"SELECT * FROM wallet_wallettopuprequest WHERE id = {requestId} FOR UPDATE")
                .AsNoTracking()
                .SingleOrDefaultAsync(cancellationToken)
                ?? throw ApiException.NotFound();
            if (lockedRequest.Status != Pending)
            {
                var requestedStatus = approve ? Approved : Rejected;
                if (lockedRequest.Status == requestedStatus
                    && lockedRequest.ReviewedById == reviewerId
                    && lockedRequest.ReviewNote == cleanedNote)
                {
                    return lockedRequest;
                }

                throw ApiException.BadRequest("This top-up request has already been reviewed.");
            }

            var request = db.WalletTopUpRequests.Local
                .SingleOrDefault(item => item.Id == requestId);
            if (request is null)
            {
                db.WalletTopUpRequests.Attach(lockedRequest);
                request = lockedRequest;
            }
            else if (db.Entry(request).State == EntityState.Unchanged)
            {
                db.Entry(request).CurrentValues.SetValues(lockedRequest);
            }

            if (approve)
            {
                var wallet = await LockWalletByIdAsync(request.WalletId, cancellationToken);
                await AddTransactionToLockedWalletAsync(
                    wallet,
                    request.Amount,
                    "topup",
                    $"WALLET-TOPUP-{request.Id}",
                    $"Top-up approved. Transfer ID: {request.SubmittedTxnId}",
                    allowNegative: true,
                    cancellationToken);
                request.Status = Approved;
            }
            else
            {
                request.Status = Rejected;
            }

            request.ReviewNote = cleanedNote;
            request.ReviewedById = reviewerId;
            request.ReviewedAt = DateTime.UtcNow;
            await db.SaveChangesAsync(cancellationToken);
            return request;
        }, cancellationToken);
    }

    /// <summary>
    /// Applies one of the audited Django admin wallet actions. A caller-supplied
    /// idempotency key is persisted in the existing ledger reference field, so
    /// retries cannot duplicate credits or debits without a schema change.
    /// </summary>
    public async Task<(WalletTransaction Transaction, bool Replayed)> ApplyAdminWalletActionAsync(
        long workerId,
        long reviewerId,
        decimal amount,
        bool topUp,
        string? reason,
        string? idempotencyKey,
        CancellationToken cancellationToken)
    {
        var cleanedReason = (reason ?? string.Empty).Trim();
        if (topUp)
        {
            if (amount is not (100m or 500m))
            {
                throw ValidationError("amount", "Admin top-ups must be exactly 100 or 500 credits.");
            }
        }
        else
        {
            if (amount == 0m)
            {
                throw ValidationError("amount", "Adjustment amount cannot be zero.");
            }

            if (cleanedReason.Length == 0)
            {
                throw ApiException.BadRequest("An audit reason is required for wallet adjustments.");
            }

            if (cleanedReason.Length > 500)
            {
                throw ValidationError("reason", "Ensure this field has no more than 500 characters.");
            }
        }

        ValidateMoney(amount, "amount");
        var key = (idempotencyKey ?? string.Empty).Trim();
        if (key.Length is < 1 or > 32
            || key.Any(character =>
                !(char.IsAsciiLetterOrDigit(character) || character is '-' or '_')))
        {
            throw ValidationError(
                "idempotency_key",
                "Enter 1 to 32 ASCII letters, digits, hyphens, or underscores.");
        }

        var reviewer = await db.AccountsUser
            .AsNoTracking()
            .SingleOrDefaultAsync(user => user.Id == reviewerId && user.IsActive, cancellationToken)
            ?? throw ApiException.Forbidden("Only active staff or administrators can adjust wallets.");
        if (!IsAdmin(reviewer))
        {
            throw ApiException.Forbidden("Only active staff or administrators can adjust wallets.");
        }

        var transactionType = topUp ? "topup" : "adjustment";
        var referencePrefix = topUp ? "ADMIN-TOPUP" : "ADMIN-ADJUST";
        var reference = $"{referencePrefix}-{reviewerId}-{workerId}-{key}";
        var reviewerLabel = reviewer.Name.Trim();
        if (reviewerLabel.Length == 0)
        {
            reviewerLabel = reviewer.Phone ?? $"user:{reviewerId}";
        }

        var note = topUp
            ? $"Admin top-up by {reviewerLabel} (admin:{reviewerId})"
            : $"{cleanedReason} (admin:{reviewerId})";

        return await InTransactionAsync(async () =>
        {
            var wallet = await LockWalletByWorkerIdAsync(workerId, cancellationToken)
                ?? throw ApiException.NotFound("Worker wallet not found.");
            var existing = await db.WalletTransaction
                .AsNoTracking()
                .SingleOrDefaultAsync(
                    item => item.WalletId == wallet.Id && item.Reference == reference,
                    cancellationToken);
            if (existing is not null)
            {
                if (existing.Type != transactionType
                    || existing.Amount != amount
                    || existing.Note != note)
                {
                    throw ApiException.BadRequest(
                        "This idempotency key was already used for a different wallet action.");
                }

                return (existing, true);
            }

            var ledgerTransaction = await AddTransactionToLockedWalletAsync(
                wallet,
                amount,
                transactionType,
                reference,
                note,
                allowNegative: amount > 0m,
                cancellationToken);
            return (ledgerTransaction, false);
        }, cancellationToken);
    }

    /// <summary>
    /// Applies a transaction for an owning service that already holds the
    /// database transaction. The wallet is acquired by worker ID and row-locked.
    /// </summary>
    public async Task<WalletTransaction> CreateWalletTransactionAsync(
        long workerId,
        decimal amount,
        string type,
        string reference,
        string note,
        bool allowNegative,
        CancellationToken cancellationToken)
    {
        return await InTransactionAsync(async () =>
        {
            var wallet = await GetOrCreateWalletForUpdateAsync(workerId, cancellationToken);
            return await AddTransactionToLockedWalletAsync(
                wallet,
                amount,
                type,
                reference,
                note,
                allowNegative,
                cancellationToken);
        }, cancellationToken);
    }

    /// <summary>
    /// Shared ledger primitive for lifecycle/payment operations that already
    /// locked the wallet as part of their wider transaction.
    /// </summary>
    public async Task<WalletTransaction> AddTransactionToLockedWalletAsync(
        WalletWallet wallet,
        decimal amount,
        string type,
        string reference,
        string note,
        bool allowNegative,
        CancellationToken cancellationToken)
    {
        if (db.Database.CurrentTransaction is null)
        {
            throw new InvalidOperationException(
                "Wallet ledger mutations require an active database transaction.");
        }

        ValidateMoney(amount, "amount");
        var newBalance = wallet.Balance + amount;
        ValidateMoney(newBalance, "balance");
        if (!allowNegative && newBalance < 0m)
        {
            throw ApiException.BadRequest(
                $"Insufficient wallet credits. Action requires {FormatMoney(Math.Abs(amount))} credits, "
                + $"but current balance is {FormatMoney(wallet.Balance)} credits. Please top up your wallet.");
        }

        wallet.Balance = newBalance;
        var transaction = new WalletTransaction
        {
            WalletId = wallet.Id,
            Type = type,
            Amount = amount,
            BalanceAfter = newBalance,
            Reference = reference,
            Note = note,
            CreatedAt = DateTime.UtcNow,
        };
        db.WalletTransaction.Add(transaction);
        await db.SaveChangesAsync(cancellationToken);
        return transaction;
    }

    /// <summary>
    /// Gets (or creates) and locks the worker wallet. The caller must hold an
    /// EF transaction so the FOR UPDATE lock covers its associated state writes.
    /// </summary>
    public async Task<WalletWallet> GetOrCreateWalletForUpdateAsync(
        long workerId,
        CancellationToken cancellationToken)
    {
        if (db.Database.CurrentTransaction is null)
        {
            throw new InvalidOperationException(
                "Wallet row locking requires an active database transaction.");
        }

        var wallet = await LockWalletByWorkerIdAsync(workerId, cancellationToken);
        if (wallet is not null)
        {
            return wallet;
        }

        await db.Database.ExecuteSqlInterpolatedAsync(
            $"INSERT INTO wallet_wallet (worker_id, balance) VALUES ({workerId}, 0.00) ON CONFLICT (worker_id) DO NOTHING",
            cancellationToken);
        return await LockWalletByWorkerIdAsync(workerId, cancellationToken)
            ?? throw new InvalidOperationException("Wallet creation did not produce a wallet row.");
    }

    private async Task<WalletWallet?> LockWalletByWorkerIdAsync(
        long workerId,
        CancellationToken cancellationToken)
    {
        var wallet = await db.WalletWallet
            .FromSqlInterpolated(
                $"SELECT * FROM wallet_wallet WHERE worker_id = {workerId} FOR UPDATE")
            .AsNoTracking()
            .SingleOrDefaultAsync(cancellationToken);
        return wallet is null ? null : TrackLockedWallet(wallet);
    }

    private async Task<WalletWallet> LockWalletByIdAsync(
        long walletId,
        CancellationToken cancellationToken)
    {
        var wallet = await db.WalletWallet
            .FromSqlInterpolated(
                $"SELECT * FROM wallet_wallet WHERE id = {walletId} FOR UPDATE")
            .AsNoTracking()
            .SingleOrDefaultAsync(cancellationToken)
            ?? throw ApiException.NotFound("Wallet not found.");
        return TrackLockedWallet(wallet);
    }

    private WalletWallet TrackLockedWallet(WalletWallet lockedWallet)
    {
        var tracked = db.WalletWallet.Local
            .SingleOrDefault(wallet => wallet.Id == lockedWallet.Id);
        if (tracked is null)
        {
            db.WalletWallet.Attach(lockedWallet);
            return lockedWallet;
        }

        if (db.Entry(tracked).State == EntityState.Unchanged)
        {
            db.Entry(tracked).CurrentValues.SetValues(lockedWallet);
        }

        return tracked;
    }

    private async Task<T> InTransactionAsync<T>(
        Func<Task<T>> operation,
        CancellationToken cancellationToken)
    {
        if (db.Database.CurrentTransaction is not null)
        {
            return await operation();
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var result = await operation();
        await transaction.CommitAsync(cancellationToken);
        return result;
    }

    private static decimal ParseAmount(string? rawAmount)
    {
        if (!decimal.TryParse(
                rawAmount?.Trim(),
                NumberStyles.AllowLeadingSign | NumberStyles.AllowDecimalPoint,
                CultureInfo.InvariantCulture,
                out var amount))
        {
            throw ValidationError("amount", "A valid number is required.");
        }

        if (amount < 0.01m)
        {
            throw ValidationError(
                "amount",
                "Ensure this value is greater than or equal to 0.01.");
        }

        ValidateMoney(amount, "amount");
        return decimal.Round(amount, 2) == amount
            ? amount
            : throw ValidationError("amount", "Ensure that there are no more than 2 decimal places.");
    }

    private static long ParsePlatformAccountId(string? rawPlatformAccountId)
    {
        if (!long.TryParse(
                rawPlatformAccountId?.Trim(),
                NumberStyles.None,
                CultureInfo.InvariantCulture,
                out var platformAccountId)
            || platformAccountId <= 0)
        {
            throw ValidationError("platform_account_id", "A valid account is required.");
        }

        return platformAccountId;
    }

    private static void ValidateMoney(decimal amount, string field)
    {
        if (decimal.Round(amount, 2) != amount
            || amount > MaximumMoneyValue
            || amount < -MaximumMoneyValue)
        {
            throw ValidationError(
                field,
                "Ensure that there are no more than 12 digits in total and no more than 2 decimal places.");
        }
    }

    private static string TransactionTypeDisplay(string type) => type switch
    {
        "topup" => "Top-up",
        "bid_fee" => "Bid Fee",
        "payout" => "Payout",
        "commission" => "Platform Fee",
        "refund" => "Refund",
        "bonus" => "Bonus",
        "adjustment" => "Admin Adjustment",
        _ => type,
    };

    private static string PlatformMethodDisplay(string method) => method switch
    {
        "bank_transfer" => "Bank Transfer",
        "raast" => "Raast",
        _ => method,
    };

    private static string Money(decimal amount) =>
        amount.ToString("0.00", CultureInfo.InvariantCulture);

    private static string FormatMoney(decimal amount) =>
        amount.ToString("0.##", CultureInfo.InvariantCulture);

    private static DateTime AsUtc(DateTime value) =>
        value.Kind == DateTimeKind.Unspecified
            ? DateTime.SpecifyKind(value, DateTimeKind.Utc)
            : value.ToUniversalTime();

    private static ApiException ValidationError(string field, string message) =>
        ApiException.BadRequest(
            $"{field}: {message}",
            new Dictionary<string, string[]> { [field] = [message] });

    private static ApiException DuplicateTransferError() =>
        ValidationError("submitted_txn_id", "This transfer has already been submitted.");

    private static bool IsDuplicateTransfer(DbUpdateException exception) =>
        exception.GetBaseException() is PostgresException
        {
            SqlState: PostgresErrorCodes.UniqueViolation,
            ConstraintName: "wallet_topup_account_txn_unique",
        };

    private static bool IsAdmin(AccountsUser user) =>
        user.IsStaff || user.IsSuperuser;
}
