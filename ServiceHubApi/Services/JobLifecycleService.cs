using System.Globalization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Services;

public sealed class JobLifecycleService(
    ServiceHubDbContext db,
    MediaStorageService media,
    IConfiguration configuration,
    WalletService walletService)
{
    public const string Posted = "posted";
    public const string OffersReceived = "offers_received";
    public const string Accepted = "accepted";
    private const string InProgress = "in_progress";
    private const string Completed = "completed";
    private const string Cancelled = "cancelled";
    private const string Disputed = "disputed";

    private const string Initiated = "initiated";
    private const string AwaitingApproval = "awaiting_approval";
    private const string AwaitingVerification = "awaiting_verification";
    private const string Held = "held";
    private const string Failed = "failed";
    private const string Released = "released";
    private const string Refunded = "refunded";
    private const string CashPending = "cash_pending";
    private const string CashCollected = "cash_collected";

    // Offer operations share the same row lock and transition validator as job lifecycle
    // endpoints so award/offer races cannot create conflicting job state.
    public Task<JobsJob?> LockJobForUpdateAsync(long id, CancellationToken cancellationToken) =>
        LockJobAsync(id, cancellationToken);

    public async Task<PaymentsPayment?> LockPaymentForUpdateAsync(
        Guid id,
        CancellationToken cancellationToken)
    {
        var payment = await db.PaymentsPayment
            .FromSqlInterpolated(
                $"SELECT * FROM payments_payment WHERE id = {id} FOR UPDATE")
            .AsNoTracking()
            .SingleOrDefaultAsync(cancellationToken);
        return payment is null ? null : TrackLockedPayment(payment);
    }

    public Task<PaymentsPayment?> LockLatestActivePaymentForJobAsync(
        long jobId,
        CancellationToken cancellationToken) =>
        LockLatestActivePaymentAsync(jobId, cancellationToken);

    public static bool IsOpenForOffers(string status) =>
        status == Posted || status == OffersReceived;

    public Task TransitionJobStatusAsync(
        JobsJob job,
        string target,
        CancellationToken cancellationToken,
        bool save = true) =>
        TransitionJobAsync(job, target, cancellationToken, save);

    public async Task ChargeBidFeeAsync(
        long workerId,
        long jobId,
        decimal bidFee,
        CancellationToken cancellationToken)
    {
        await walletService.CreateWalletTransactionAsync(
            workerId,
            -bidFee,
            "bid_fee",
            $"JOB-{jobId}",
            $"Bid credit fee for placing an offer on Job #{jobId}",
            false,
            cancellationToken);
    }

    public async Task<PaymentsPayment> ConfirmCashReceiptForWorkerAsync(
        long jobId,
        long workerId,
        CancellationToken cancellationToken)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var job = await LockJobAsync(jobId, cancellationToken)
            ?? throw ApiException.NotFound();
        await db.Entry(job).Reference(item => item.AcceptedOffer).LoadAsync(cancellationToken);
        if (job.AcceptedOffer is null || job.AcceptedOffer.WorkerId != workerId)
        {
            throw ApiException.Forbidden("Only the accepted worker can confirm cash receipt.");
        }

        if (job.Status is not (InProgress or Completed))
        {
            throw ApiException.BadRequest(
                $"Cannot confirm cash receipt when job status is '{job.Status}'.");
        }

        var lockedPayment = await db.PaymentsPayment
            .FromSqlInterpolated($"""
                SELECT * FROM payments_payment
                WHERE job_id = {job.Id}
                  AND method = 'cash'
                  AND status <> 'failed'
                ORDER BY created_at DESC
                LIMIT 1 FOR UPDATE
                """)
            .AsNoTracking()
            .SingleOrDefaultAsync(cancellationToken);
        if (lockedPayment is null)
        {
            throw ApiException.BadRequest(
                "No active Cash on Completion payment found for this job.");
        }

        var payment = TrackLockedPayment(lockedPayment);
        payment = await SettleCashPaymentAsync(
            payment,
            byCustomer: false,
            actor: $"worker:{workerId}",
            cancellationToken,
            byWorker: true);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return payment;
    }

    private static readonly HashSet<string> ActivePaymentStatuses =
    [
        Initiated,
        AwaitingApproval,
        AwaitingVerification,
        Held,
        Released,
        CashPending,
        CashCollected,
    ];

    private static readonly HashSet<string> DigitalPaymentMethods =
    [
        "easypaisa",
        "jazzcash",
        "bank_transfer",
        "raast",
    ];

    private static readonly HashSet<string> KnownPaymentMethods =
    [
        "easypaisa",
        "jazzcash",
        "bank_transfer",
        "raast",
        "cash",
    ];

    public async Task<object> CreateAsync(
        AccountsUser customer,
        JobCreateInput input,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, List<string>>(StringComparer.Ordinal);
        var nullFields = input.JsonNullFields ?? new HashSet<string>(StringComparer.Ordinal);
        var categoryId = ParseRequiredId(
            input.Category, "category", errors, nullFields.Contains("category"));
        var areaId = ParseRequiredId(input.Area, "area", errors, nullFields.Contains("area"));
        var title = ValidateRequiredText(input.Title, "title", errors, 200, nullFields.Contains("title"));
        var description = ValidateRequiredText(
            input.Description, "description", errors, explicitNull: nullFields.Contains("description"));
        var address = ValidateRequiredText(
            input.AddressText, "address_text", errors, explicitNull: nullFields.Contains("address_text"));
        var preferredTime = ValidateOptionalText(
            input.PreferredTime,
            "preferred_time",
            150,
            errors,
            nullFields.Contains("preferred_time"));
        var budgetMin = ParseBudget(input.BudgetMin, "budget_min", errors);
        var budgetMax = ParseBudget(input.BudgetMax, "budget_max", errors);

        if (nullFields.Contains("images"))
        {
            AddError(errors, "images", "This field may not be null.");
        }
        else if (input.ImagesWereSentAsJson)
        {
            AddError(
                errors,
                "images",
                "The submitted data was not a file. Check the encoding type.");
        }
        else if (input.Images.Count > 5)
        {
            AddError(errors, "images", "Ensure this field has no more than 5 elements.");
        }
        else
        {
            foreach (var image in input.Images)
            {
                try
                {
                    await media.ValidateImageAsync(image, cancellationToken);
                }
                catch (ApiException exception)
                {
                    AddError(errors, "images", exception.Message);
                }
            }
        }

        if (categoryId is long validCategoryId
            && !errors.ContainsKey("category")
            && !await db.WorkersCategory.AnyAsync(
                item => item.Id == validCategoryId,
                cancellationToken))
        {
            AddError(
                errors,
                "category",
                $"Invalid pk \"{input.Category}\" - object does not exist.");
        }

        if (areaId is long validAreaId
            && !errors.ContainsKey("area")
            && !await db.WorkersArea.AnyAsync(
                item => item.Id == validAreaId,
                cancellationToken))
        {
            AddError(
                errors,
                "area",
                $"Invalid pk \"{input.Area}\" - object does not exist.");
        }

        if (errors.Count > 0)
        {
            throw Validation(errors);
        }

        var now = DateTime.UtcNow;
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var job = new JobsJob
        {
            CustomerId = customer.Id,
            CategoryId = categoryId!.Value,
            AreaId = areaId!.Value,
            Title = title,
            Description = description,
            AddressText = address,
            PreferredTime = preferredTime,
            BudgetMin = budgetMin,
            BudgetMax = budgetMax,
            Status = Posted,
            CreatedAt = now,
            UpdatedAt = now,
        };
        db.JobsJob.Add(job);
        await db.SaveChangesAsync(cancellationToken);

        foreach (var image in input.Images)
        {
            var imagePath = await media.SaveImageAsync(image, "jobs/images", cancellationToken);
            db.JobsJobimage.Add(new JobsJobimage
            {
                JobId = job.Id,
                Image = imagePath,
                UploadedAt = DateTime.UtcNow,
            });
        }

        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        var responseJob = await ResponseQuery()
            .SingleAsync(item => item.Id == job.Id, cancellationToken);
        return new
        {
            success = true,
            message = "Job posted successfully.",
            job = ToResponse(responseJob, customer, request),
        };
    }

    public async Task<JobPageResponseDto> GetCustomerJobsAsync(
        AccountsUser customer,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var query = ResponseQuery().Where(job => job.CustomerId == customer.Id);
        return await PaginateAsync(query, customer, request, cancellationToken);
    }

    public async Task<JobPageResponseDto> GetWorkerFeedAsync(
        AccountsUser worker,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var query = ResponseQuery().Where(job =>
            job.Status == Posted || job.Status == OffersReceived);
        return await PaginateAsync(query, worker, request, cancellationToken);
    }

    public async Task<JobResponseDto> GetDetailAsync(
        long id,
        AccountsUser user,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var job = await ResponseQuery()
            .SingleOrDefaultAsync(item => item.Id == id, cancellationToken)
            ?? throw ApiException.NotFound();

        if (job.CustomerId != user.Id
            && user.Role != "worker"
            && !IsAdmin(user))
        {
            throw ApiException.Forbidden("You do not have permission to view this job.");
        }

        return ToResponse(job, user, request);
    }

    public async Task<object> CancelAsync(
        long id,
        AccountsUser customer,
        CancellationToken cancellationToken)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var job = await LockJobAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        if (job.CustomerId != customer.Id)
        {
            throw ApiException.Forbidden("Only the creator of this job can perform this action.");
        }

        await TransitionJobAsync(job, Cancelled, cancellationToken);
        var payment = await HandleJobCancellationPaymentAsync(job, customer.Id, cancellationToken);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        var response = new Dictionary<string, object?>
        {
            ["success"] = true,
            ["message"] = $"Job #{job.Id} has been cancelled successfully.",
            ["status"] = job.Status,
        };
        if (payment is not null)
        {
            response["payment_status"] = payment.Status;
        }

        return response;
    }

    public async Task<object> StartAsync(
        long id,
        AccountsUser worker,
        CancellationToken cancellationToken)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var job = await LockJobAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        await db.Entry(job).Reference(item => item.AcceptedOffer).LoadAsync(cancellationToken);
        if (job.AcceptedOffer is not null)
        {
            await db.Entry(job.AcceptedOffer).Reference(offer => offer.Worker).LoadAsync(cancellationToken);
        }

        if (job.AcceptedOffer is null || job.AcceptedOffer.WorkerId != worker.Id)
        {
            throw ApiException.Forbidden("Only the accepted worker can start this job.");
        }

        if (job.Status != Accepted)
        {
            await TransitionJobAsync(job, InProgress, cancellationToken);
        }

        var payment = await EnsureJobCanStartAsync(job.Id, cancellationToken);
        await TransitionJobAsync(job, InProgress, cancellationToken);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new
        {
            success = true,
            message = $"Job #{job.Id} is now in progress.",
            status = job.Status,
            payment_status = payment.Status,
        };
    }

    public async Task<object> CompleteAsync(
        long id,
        AccountsUser customer,
        CancellationToken cancellationToken)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var job = await LockJobAsync(id, cancellationToken)
            ?? throw ApiException.NotFound();
        if (job.CustomerId != customer.Id)
        {
            throw ApiException.Forbidden("Only the creator of this job can perform this action.");
        }

        await TransitionJobAsync(job, Completed, cancellationToken);
        await db.Entry(job).Reference(item => item.AcceptedOffer).LoadAsync(cancellationToken);
        if (job.AcceptedOffer is null)
        {
            throw ApiException.BadRequest("Cannot complete a job that has no accepted offer.");
        }

        await db.Entry(job.AcceptedOffer).Reference(offer => offer.Worker).LoadAsync(cancellationToken);
        var worker = job.AcceptedOffer.Worker;
        await db.Entry(worker).Reference(item => item.WorkersWorkerprofile).LoadAsync(cancellationToken);
        if (worker.WorkersWorkerprofile is not null)
        {
            worker.WorkersWorkerprofile.JobsCompleted += 1;
        }

        var (payment, feeDeducted) =
            await HandleJobCompletionPaymentAsync(job.Id, customer.Id, cancellationToken);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        var fee = FormatMoney(feeDeducted);
        return new
        {
            success = true,
            message = $"Job #{job.Id} marked as completed successfully.",
            status = job.Status,
            payment_status = payment.Status,
            worker_payout = FormatMoney(payment.WorkerPayout),
            platform_fee_deducted = fee,
            commission_deducted = fee,
        };
    }

    private async Task<JobPageResponseDto> PaginateAsync(
        IQueryable<JobsJob> query,
        AccountsUser user,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        const int pageSize = 20;
        var count = await query.LongCountAsync(cancellationToken);
        var page = ParsePage(request, count, pageSize);
        var jobs = await query
            .OrderByDescending(job => job.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .AsSplitQuery()
            .ToListAsync(cancellationToken);

        var lastPage = Math.Max(1, (int)Math.Ceiling(count / (double)pageSize));
        return new JobPageResponseDto(
            count,
            page < lastPage ? PageUrl(request, page + 1) : null,
            page > 1 ? PageUrl(request, page - 1) : null,
            jobs.Select(job => ToResponse(job, user, request)).ToArray());
    }

    private IQueryable<JobsJob> ResponseQuery() =>
        db.JobsJob
            .AsNoTracking()
            .Include(job => job.Customer)
            .Include(job => job.Category)
            .Include(job => job.Area)
            .Include(job => job.AcceptedOffer)
                .ThenInclude(offer => offer!.Worker)
                    .ThenInclude(worker => worker.WorkersWorkerprofile)
            .Include(job => job.JobsJobimage)
            .Include(job => job.OffersOffer)
                .ThenInclude(offer => offer.Worker)
                    .ThenInclude(worker => worker.WorkersWorkerprofile)
            .Include(job => job.ReviewsReview)
            .AsSplitQuery();

    private JobResponseDto ToResponse(JobsJob job, AccountsUser user, HttpRequest request)
    {
        var acceptedOffer = job.AcceptedOffer;
        var acceptedWorker = acceptedOffer?.Worker;
        var acceptedProfile = acceptedWorker?.WorkersWorkerprofile;
        var isAdmin = IsAdmin(user);
        var canSeeCustomerPhone = user.Id == job.CustomerId
            || isAdmin
            || (acceptedWorker is not null && acceptedWorker.Id == user.Id);
        var canSeeWorkerPhone = acceptedWorker is not null
            && (user.Id == job.CustomerId || isAdmin || acceptedWorker.Id == user.Id);
        var review = job.ReviewsReview;

        return new JobResponseDto(
            job.Id,
            job.Customer.Name,
            canSeeCustomerPhone ? job.Customer.Phone : null,
            new JobCategoryResponseDto(
                job.Category.Id,
                job.Category.Name,
                job.Category.NameUr,
                job.Category.Slug,
                media.GetUrl(job.Category.Icon, request, absolute: true),
                job.Category.IsActive),
            new JobAreaResponseDto(
                job.Area.Id,
                job.Area.City,
                job.Area.Name,
                job.Area.IsActive),
            job.Title,
            job.Description,
            job.AddressText,
            job.PreferredTime,
            job.BudgetMin is decimal min ? FormatMoney(min) : null,
            job.BudgetMax is decimal max ? FormatMoney(max) : null,
            job.Status,
            job.OffersOffer.Count(offer =>
                offer.Worker.WorkersWorkerprofile?.VerificationStatus == "verified"),
            job.AcceptedOfferId,
            acceptedOffer is null || acceptedWorker is null
                ? null
                : new AcceptedWorkerResponseDto(
                    acceptedWorker.Id,
                    acceptedWorker.Name,
                    canSeeWorkerPhone ? acceptedWorker.Phone : null,
                    acceptedProfile?.Tier ?? "new",
                    FormatMoney(acceptedProfile?.RatingAvg ?? 0m),
                    acceptedProfile?.RatingCount ?? 0,
                    FormatMoney(acceptedOffer.Price),
                    acceptedOffer.EtaText),
            review is null
                ? null
                : new JobReviewResponseDto(
                    review.Id,
                    review.Rating,
                    review.Comment,
                    NormalizeUtc(review.CreatedAt)),
            job.JobsJobimage
                .OrderBy(image => image.UploadedAt)
                .Select(image => new JobImageResponseDto(
                    image.Id,
                    media.GetUrl(image.Image, request, absolute: true)!,
                    NormalizeUtc(image.UploadedAt)))
                .ToArray(),
            NormalizeUtc(job.CreatedAt),
            NormalizeUtc(job.UpdatedAt),
            job.CompletedAt is DateTime completedAt ? NormalizeUtc(completedAt) : null);
    }

    private async Task<JobsJob?> LockJobAsync(long id, CancellationToken cancellationToken)
    {
        var job = await db.JobsJob
            .FromSqlInterpolated($"SELECT * FROM jobs_job WHERE id = {id} FOR UPDATE")
            .AsNoTracking()
            .SingleOrDefaultAsync(cancellationToken);
        if (job is not null)
        {
            db.JobsJob.Attach(job);
        }

        return job;
    }

    private async Task TransitionJobAsync(
        JobsJob job,
        string target,
        CancellationToken cancellationToken,
        bool save = true)
    {
        if (job.Status == target)
        {
            return;
        }

        var allowed = job.Status switch
        {
            Posted => new[] { OffersReceived, Accepted, Cancelled },
            OffersReceived => new[] { Accepted, Cancelled },
            Accepted => new[] { InProgress, Cancelled, Disputed },
            InProgress => new[] { Completed, Disputed },
            Completed => Array.Empty<string>(),
            Cancelled => Array.Empty<string>(),
            Disputed => new[] { Completed, Cancelled },
            _ => Array.Empty<string>(),
        };
        if (!allowed.Contains(target, StringComparer.Ordinal))
        {
            if ((job.Status == InProgress || job.Status == Completed) && target == Cancelled)
            {
                throw ApiException.BadRequest(
                    $"Cannot cancel job #{job.Id} because it is already '{job.Status}'. Jobs can only be cancelled before starting work.");
            }

            throw ApiException.BadRequest(
                $"Invalid status transition from '{job.Status}' to '{target}' for job #{job.Id}.");
        }

        job.Status = target;
        job.UpdatedAt = DateTime.UtcNow;
        if (target == Completed)
        {
            job.CompletedAt = DateTime.UtcNow;
        }

        if (save)
        {
            await db.SaveChangesAsync(cancellationToken);
        }
    }

    private async Task<PaymentsPayment?> LockLatestActivePaymentAsync(
        long jobId,
        CancellationToken cancellationToken)
    {
        var payment = await db.PaymentsPayment
            .FromSqlInterpolated($"""
                SELECT * FROM payments_payment
                WHERE job_id = {jobId}
                  AND status IN (
                    'initiated', 'awaiting_approval', 'awaiting_verification',
                    'held', 'released', 'cash_pending', 'cash_collected'
                  )
                ORDER BY created_at DESC
                LIMIT 1 FOR UPDATE
                """)
            .AsNoTracking()
            .SingleOrDefaultAsync(cancellationToken);
        if (payment is not null)
        {
            db.PaymentsPayment.Attach(payment);
        }

        return payment;
    }

    private PaymentsPayment TrackLockedPayment(PaymentsPayment lockedPayment)
    {
        var tracked = db.PaymentsPayment.Local
            .SingleOrDefault(payment => payment.Id == lockedPayment.Id);
        if (tracked is null)
        {
            db.PaymentsPayment.Attach(lockedPayment);
            return lockedPayment;
        }

        if (db.Entry(tracked).State == EntityState.Unchanged)
        {
            db.Entry(tracked).CurrentValues.SetValues(lockedPayment);
        }

        return tracked;
    }

    private async Task<PaymentsPayment> EnsureJobCanStartAsync(
        long jobId,
        CancellationToken cancellationToken)
    {
        var payment = await LockLatestActivePaymentAsync(jobId, cancellationToken);
        if (payment is null)
        {
            throw ApiException.BadRequest(
                "Payment is required before starting this job. The customer must complete digital payment or select Cash on Completion.");
        }

        payment = await SyncPaymentStatusAsync(payment, cancellationToken);
        if (DigitalPaymentMethods.Contains(payment.Method))
        {
            if (payment.Status != Held)
            {
                throw ApiException.BadRequest(
                    $"Cannot start job while payment {payment.ReferenceCode} is '{payment.Status}'. Digital payment must be held in escrow before starting.");
            }
        }
        else if (payment.Method == "cash")
        {
            if (payment.Status != CashPending && payment.Status != CashCollected)
            {
                throw ApiException.BadRequest(
                    $"Cannot start job with cash payment in status '{payment.Status}'.");
            }
        }

        return payment;
    }

    private async Task<(PaymentsPayment Payment, decimal FeeDeducted)> HandleJobCompletionPaymentAsync(
        long jobId,
        long customerId,
        CancellationToken cancellationToken)
    {
        var payment = await LockLatestActivePaymentAsync(jobId, cancellationToken);
        if (payment is null)
        {
            throw ApiException.BadRequest(
                "Cannot complete job without a held digital payment or Cash on Completion selection.");
        }

        payment = await SyncPaymentStatusAsync(payment, cancellationToken);
        if (payment.Status == Held)
        {
            payment = await ReleaseEscrowPaymentAsync(payment, $"customer:{customerId}", cancellationToken);
            return (payment, payment.PlatformFee);
        }

        if (payment.Status == Released)
        {
            return (payment, payment.PlatformFee);
        }

        if (payment.Method == "cash"
            && (payment.Status == CashPending || payment.Status == CashCollected))
        {
            var wasCollected = payment.Status == CashCollected;
            payment = await SettleCashPaymentAsync(
                payment,
                byCustomer: true,
                actor: $"customer:{customerId}",
                cancellationToken);
            var deducted = !wasCollected && payment.Status == CashCollected
                ? payment.PlatformFee
                : 0m;
            return (payment, deducted);
        }

        throw ApiException.BadRequest(
            $"Cannot complete job while payment {payment.ReferenceCode} is '{payment.Status}'.");
    }

    private async Task<PaymentsPayment?> HandleJobCancellationPaymentAsync(
        JobsJob job,
        long customerId,
        CancellationToken cancellationToken)
    {
        var payment = await LockLatestActivePaymentAsync(job.Id, cancellationToken);
        if (payment is null)
        {
            return null;
        }

        payment = await SyncPaymentStatusAsync(payment, cancellationToken);
        if (payment.Status == Held)
        {
            return await RefundPaymentAsync(
                payment,
                $"customer:{customerId}",
                $"Job #{job.Id} cancelled by customer",
                cancellationToken);
        }

        if (payment.Status is Initiated or AwaitingApproval or AwaitingVerification or CashPending)
        {
            return await TransitionPaymentStatusAsync(
                payment,
                Failed,
                actor: $"customer:{customerId}",
                note: $"Payment cancelled because Job #{job.Id} was cancelled.",
                failureReason: $"Job #{job.Id} cancelled by customer",
                clearReadyAt: true,
                cancellationToken: cancellationToken);
        }

        return payment;
    }

    public async Task<PaymentsPayment> SyncPaymentStatusAsync(
        PaymentsPayment payment,
        CancellationToken cancellationToken)
    {
        if (payment.Status is not (AwaitingApproval or AwaitingVerification))
        {
            return payment;
        }

        var mode = (configuration["PAYMENT_MODE"] ?? "dummy").Trim().ToLowerInvariant();
        if (mode == "live")
        {
            throw ApiException.BadRequest("Live payment providers are not yet configured on this server.");
        }

        if (mode != "dummy")
        {
            throw ApiException.BadRequest($"Unsupported PAYMENT_MODE: '{mode}'.");
        }

        if (!KnownPaymentMethods.Contains(payment.Method))
        {
            throw ApiException.BadRequest($"Unsupported payment method: '{payment.Method}'.");
        }

        if ((payment.Status == AwaitingApproval && payment.Method is not ("easypaisa" or "jazzcash"))
            || (payment.Status == AwaitingVerification
                && payment.Method is not ("bank_transfer" or "raast")))
        {
            return payment;
        }

        if (payment.ReadyAt is null || NormalizeUtc(payment.ReadyAt.Value) > DateTime.UtcNow)
        {
            return payment;
        }

        if (payment.Status == AwaitingApproval)
        {
            if (payment.SimulationOutcome == "fail_insufficient")
            {
                return await TransitionPaymentStatusAsync(
                    payment, Failed, "system",
                    "Simulated wallet push failed due to insufficient balance.",
                    "Insufficient balance", cancellationToken: cancellationToken);
            }

            if (payment.SimulationOutcome == "fail_timeout")
            {
                return await TransitionPaymentStatusAsync(
                    payment, Failed, "system",
                    "Simulated wallet push timed out waiting for approval.",
                    "Request expired", cancellationToken: cancellationToken);
            }

            if (payment.SimulationOutcome == "hold")
            {
                var display = payment.Method == "jazzcash" ? "JazzCash" : "Easypaisa";
                return await TransitionPaymentStatusAsync(
                    payment,
                    Held,
                    "system",
                    $"Simulated {display} wallet approval completed; funds held in escrow.",
                    providerTxnId: payment.ProviderTxnId,
                    clearReadyAt: true,
                    cancellationToken: cancellationToken);
            }

            return payment;
        }

        if (payment.SimulationOutcome == "reject")
        {
            return await TransitionPaymentStatusAsync(
                payment,
                Failed,
                "system",
                "Simulated verification rejected proof (TXN ended with 000).",
                "Transaction not found",
                clearReadyAt: true,
                cancellationToken: cancellationToken);
        }

        var providerName = payment.Method == "raast" ? "Raast" : "Bank Transfer";
        return await TransitionPaymentStatusAsync(
            payment,
            Held,
            "system",
            $"Simulated {providerName} transfer verified; funds held in escrow.",
            providerTxnId: payment.SubmittedTxnId ?? payment.ProviderTxnId,
            clearReadyAt: true,
            cancellationToken: cancellationToken);
    }

    public async Task<PaymentsPayment> TransitionPaymentStatusAsync(
        PaymentsPayment payment,
        string target,
        string actor,
        string note,
        string failureReason = "",
        string providerTxnId = "",
        bool clearReadyAt = false,
        CancellationToken cancellationToken = default,
        DateTime? readyAt = null,
        string? simulationOutcome = null)
    {
        var current = payment.Status;
        if (current == target)
        {
            return payment;
        }

        var allowed = current switch
        {
            Initiated => new[] { AwaitingApproval, AwaitingVerification, Held, Failed, CashPending },
            AwaitingApproval or AwaitingVerification => new[] { Held, Failed },
            Held => new[] { Released, Refunded },
            CashPending => new[] { CashCollected, Failed },
            _ => Array.Empty<string>(),
        };
        if (!allowed.Contains(target, StringComparer.Ordinal))
        {
            throw ApiException.BadRequest(
                $"Invalid payment transition from '{current}' to '{target}' for reference {payment.ReferenceCode}.");
        }

        var now = DateTime.UtcNow;
        payment.Status = target;
        payment.UpdatedAt = now;
        if (failureReason.Length > 0)
        {
            payment.FailureReason = failureReason;
        }

        if (providerTxnId.Length > 0)
        {
            payment.ProviderTxnId = providerTxnId;
        }

        if (clearReadyAt)
        {
            payment.ReadyAt = null;
        }
        else if (readyAt is not null)
        {
            payment.ReadyAt = readyAt;
        }

        if (simulationOutcome is not null)
        {
            payment.SimulationOutcome = simulationOutcome;
        }

        if (target == Held && payment.HeldAt is null)
        {
            payment.HeldAt = now;
        }
        else if (target == Released && payment.ReleasedAt is null)
        {
            payment.ReleasedAt = now;
        }
        else if (target == Refunded && payment.RefundedAt is null)
        {
            payment.RefundedAt = now;
        }

        db.PaymentsPaymentevent.Add(new PaymentsPaymentevent
        {
            PaymentId = payment.Id,
            FromStatus = current,
            ToStatus = target,
            Actor = actor,
            Note = note,
            CreatedAt = now,
        });
        await db.SaveChangesAsync(cancellationToken);
        return payment;
    }

    private async Task<PaymentsPayment> ReleaseEscrowPaymentAsync(
        PaymentsPayment payment,
        string actor,
        CancellationToken cancellationToken)
    {
        var released = await TransitionPaymentStatusAsync(
            payment,
            Released,
            actor,
            $"Escrow released for Job #{payment.JobId}: gross Rs. {FormatMoney(payment.Amount)}, platform fee Rs. {FormatMoney(payment.PlatformFee)}, worker payout Rs. {FormatMoney(payment.WorkerPayout)}.",
            cancellationToken: cancellationToken);
        var wallet = await GetOrCreateWalletAsync(released.WorkerId, cancellationToken);
        await AddWalletTransactionAsync(
            wallet,
            released.Amount,
            "payout",
            released.ReferenceCode,
            $"Job #{released.JobId} earnings ({PaymentMethodDisplay(released.Method)}, net payout Rs. {FormatMoney(released.WorkerPayout)})",
            allowNegative: false,
            cancellationToken);

        if (released.PlatformFee > 0m)
        {
            await AddWalletTransactionAsync(
                wallet,
                -released.PlatformFee,
                "commission",
                released.ReferenceCode,
                $"Platform fee ({configuration["COMMISSION_PERCENT"] ?? "3"}%) for Job #{released.JobId}",
                allowNegative: true,
                cancellationToken);
        }

        return released;
    }

    public async Task<PaymentsPayment> RefundPaymentAsync(
        PaymentsPayment payment,
        string actor,
        string reason,
        CancellationToken cancellationToken)
    {
        if (payment.Status != Held)
        {
            throw ApiException.BadRequest(
                $"Only held payments can be refunded (current status: '{payment.Status}').");
        }

        var mode = (configuration["PAYMENT_MODE"] ?? "dummy").Trim().ToLowerInvariant();
        if (mode == "live")
        {
            throw ApiException.BadRequest("Live payment providers are not yet configured on this server.");
        }

        if (mode != "dummy")
        {
            throw ApiException.BadRequest($"Unsupported PAYMENT_MODE: '{mode}'.");
        }

        if (!DigitalPaymentMethods.Contains(payment.Method))
        {
            throw ApiException.BadRequest(payment.Method == "cash"
                ? "Cash on Completion payments cannot be refunded digitally."
                : $"Unsupported payment method: '{payment.Method}'.");
        }

        var display = PaymentMethodDisplay(payment.Method);
        var note = reason.Length > 0
            ? reason
            : payment.Method is "bank_transfer" or "raast"
                ? $"Simulated {display} refund recorded."
                : $"Simulated {display} refund issued.";
        return await TransitionPaymentStatusAsync(
            payment,
            Refunded,
            actor,
            note,
            providerTxnId: $"REF-{payment.ReferenceCode}",
            cancellationToken: cancellationToken);
    }

    private async Task<PaymentsPayment> SettleCashPaymentAsync(
        PaymentsPayment payment,
        bool byCustomer,
        string actor,
        CancellationToken cancellationToken,
        bool byWorker = false)
    {
        if (payment.Method != "cash")
        {
            throw ApiException.BadRequest(
                "Cash settlement is only valid for Cash on Completion payments.");
        }

        if (payment.Status == CashCollected)
        {
            return payment;
        }

        if (byCustomer && !payment.CashCustomerConfirmed)
        {
            payment.CashCustomerConfirmed = true;
            payment.UpdatedAt = DateTime.UtcNow;
        }

        if (byWorker && !payment.CashWorkerConfirmed)
        {
            payment.CashWorkerConfirmed = true;
            payment.UpdatedAt = DateTime.UtcNow;
        }

        if (payment.CashCustomerConfirmed && payment.CashWorkerConfirmed)
        {
            payment = await TransitionPaymentStatusAsync(
                payment,
                CashCollected,
                actor,
                $"Cash collected (Rs. {FormatMoney(payment.Amount)}) confirmed by customer and worker; deducting platform fee Rs. {FormatMoney(payment.PlatformFee)}.",
                cancellationToken: cancellationToken);
            if (payment.PlatformFee > 0m)
            {
                var wallet = await GetOrCreateWalletAsync(payment.WorkerId, cancellationToken);
                await AddWalletTransactionAsync(
                    wallet,
                    -payment.PlatformFee,
                    "commission",
                    payment.ReferenceCode,
                    $"Platform fee ({configuration["COMMISSION_PERCENT"] ?? "3"}%) for Cash Job #{payment.JobId} (Amount: Rs. {FormatMoney(payment.Amount)})",
                    allowNegative: true,
                    cancellationToken);
            }
        }
        else if (byCustomer || byWorker)
        {
            await db.SaveChangesAsync(cancellationToken);
        }

        return payment;
    }

    private Task<WalletWallet> GetOrCreateWalletAsync(
        long workerId,
        CancellationToken cancellationToken) =>
        walletService.GetOrCreateWalletForUpdateAsync(workerId, cancellationToken);

    private async Task AddWalletTransactionAsync(
        WalletWallet wallet,
        decimal amount,
        string type,
        string reference,
        string note,
        bool allowNegative,
        CancellationToken cancellationToken) =>
        await walletService.AddTransactionToLockedWalletAsync(
            wallet,
            amount,
            type,
            reference,
            note,
            allowNegative,
            cancellationToken);

    private static bool IsAdmin(AccountsUser user) =>
        user.Role == "admin" || user.IsSuperuser || user.IsStaff;

    private static long? ParseRequiredId(
        string? value,
        string field,
        Dictionary<string, List<string>> errors,
        bool explicitNull)
    {
        if (value is null)
        {
            AddError(errors, field, explicitNull ? "This field may not be null." : "This field is required.");
            return null;
        }

        var normalized = value.Trim();
        if (normalized.Length == 0)
        {
            AddError(errors, field, "This field may not be blank.");
            return null;
        }

        if (!long.TryParse(normalized, NumberStyles.Integer, CultureInfo.InvariantCulture, out var id))
        {
            AddError(errors, field, $"Invalid pk \"{value}\" - object does not exist.");
            return null;
        }

        return id;
    }

    private static string ValidateRequiredText(
        string? value,
        string field,
        Dictionary<string, List<string>> errors,
        int? maximumLength = null,
        bool explicitNull = false)
    {
        if (value is null)
        {
            AddError(errors, field, explicitNull ? "This field may not be null." : "This field is required.");
            return string.Empty;
        }

        var normalized = value.Trim();
        if (normalized.Length == 0)
        {
            AddError(errors, field, "This field may not be blank.");
        }

        if (maximumLength is int limit && normalized.Length > limit)
        {
            AddError(errors, field, $"Ensure this field has no more than {limit} characters.");
        }

        return normalized;
    }

    private static string ValidateOptionalText(
        string? value,
        string field,
        int maximumLength,
        Dictionary<string, List<string>> errors,
        bool explicitNull)
    {
        if (explicitNull)
        {
            AddError(errors, field, "This field may not be null.");
        }

        var normalized = value?.Trim() ?? string.Empty;
        if (normalized.Length > maximumLength)
        {
            AddError(errors, field, $"Ensure this field has no more than {maximumLength} characters.");
        }

        return normalized;
    }

    private static decimal? ParseBudget(
        string? value,
        string field,
        Dictionary<string, List<string>> errors)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            return null;
        }

        var normalized = value.Trim();
        if (!decimal.TryParse(
                normalized,
                NumberStyles.AllowLeadingSign
                    | NumberStyles.AllowDecimalPoint
                    | NumberStyles.AllowExponent,
                CultureInfo.InvariantCulture,
                out var amount))
        {
            AddError(errors, field, "A valid number is required.");
            return null;
        }

        var scale = (decimal.GetBits(amount)[3] >> 16) & 0x7F;
        if (scale > 2)
        {
            AddError(errors, field, "Ensure that there are no more than 2 decimal places.");
        }

        var decimalText = amount.ToString(CultureInfo.InvariantCulture);
        var digitCount = decimalText
            .TrimStart('-')
            .Replace(".", string.Empty, StringComparison.Ordinal)
            .Split('E', 'e')[0]
            .TrimStart('0')
            .Length;
        if (digitCount > 10)
        {
            AddError(errors, field, "Ensure that there are no more than 10 digits in total.");
        }

        return amount;
    }

    private static void AddError(
        Dictionary<string, List<string>> errors,
        string field,
        string message)
    {
        if (!errors.TryGetValue(field, out var messages))
        {
            messages = [];
            errors[field] = messages;
        }

        messages.Add(message);
    }

    private static ApiException Validation(Dictionary<string, List<string>> errors)
    {
        var firstError = errors.First();
        var details = errors.ToDictionary(item => item.Key, item => item.Value.ToArray());
        return ApiException.BadRequest(
            $"{firstError.Key}: {firstError.Value[0]}",
            details);
    }

    private static int ParsePage(HttpRequest request, long count, int pageSize)
    {
        var value = request.Query["page"].LastOrDefault();
        if (string.Equals(value, "last", StringComparison.OrdinalIgnoreCase))
        {
            return Math.Max(1, (int)Math.Ceiling(count / (double)pageSize));
        }

        if (value is null)
        {
            return 1;
        }

        if (!int.TryParse(value, NumberStyles.Integer, CultureInfo.InvariantCulture, out var page)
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
        var baseUrl = $"{request.Scheme}://{request.Host}{request.PathBase}{request.Path}";
        var query = request.Query.ToDictionary(
            item => item.Key,
            item => (string?)item.Value.ToString(),
            StringComparer.OrdinalIgnoreCase);
        query["page"] = page.ToString(CultureInfo.InvariantCulture);
        return QueryHelpers.AddQueryString(baseUrl, query);
    }

    private static string FormatMoney(decimal amount) =>
        amount.ToString("0.00", CultureInfo.InvariantCulture);

    private static string PaymentMethodDisplay(string method) => method switch
    {
        "easypaisa" => "Easypaisa",
        "jazzcash" => "JazzCash",
        "bank_transfer" => "Bank Transfer",
        "raast" => "Raast",
        "cash" => "Cash on Completion",
        _ => method,
    };

    private static DateTime NormalizeUtc(DateTime value) =>
        value.Kind == DateTimeKind.Unspecified
            ? DateTime.SpecifyKind(value, DateTimeKind.Utc)
            : value.ToUniversalTime();
}
