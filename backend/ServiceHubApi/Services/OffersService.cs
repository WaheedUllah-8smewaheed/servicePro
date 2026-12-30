using System.Globalization;
using System.Diagnostics.CodeAnalysis;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.WebUtilities;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Services;

public sealed class OffersService(
    ServiceHubDbContext db,
    JobLifecycleService jobs,
    MediaStorageService media,
    IConfiguration configuration)
{
    private static readonly JsonSerializerOptions RequestJsonOptions = new(JsonSerializerDefaults.Web)
    {
        PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower,
    };

    private const string Pending = "pending";
    private const string Accepted = "accepted";
    private const string Rejected = "rejected";
    private const string Withdrawn = "withdrawn";

    public async Task<object> GetJobOffersAsync(
        long jobId,
        AccountsUser user,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var job = await db.JobsJob.AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == jobId, cancellationToken)
            ?? throw ApiException.NotFound();

        var isOwnerOrAdmin = job.CustomerId == user.Id || IsAdmin(user);
        var offers = db.OffersOffer.AsNoTracking()
            .Where(offer => offer.JobId == jobId
                && offer.Worker.WorkersWorkerprofile != null
                && offer.Worker.WorkersWorkerprofile.VerificationStatus == "verified");

        if (!isOwnerOrAdmin)
        {
            offers = offers.Where(offer => offer.WorkerId == user.Id);
        }

        var matchingOffers = await offers
            .Include(offer => offer.Worker)
                .ThenInclude(worker => worker.WorkersWorkerprofile)
            .Include(offer => offer.Job)
            .OrderBy(offer => offer.Price)
            .ToListAsync(cancellationToken);

        return new
        {
            success = true,
            count = matchingOffers.Count,
            offers = matchingOffers.Select(offer =>
                ToOfferResponse(offer, user, request)).ToArray(),
        };
    }

    public async Task<object> CreateAsync(
        long jobId,
        AccountsUser worker,
        HttpRequest httpRequest,
        CancellationToken cancellationToken)
    {
        var profile = await db.WorkersWorkerprofile
            .SingleOrDefaultAsync(item => item.UserId == worker.Id, cancellationToken);
        if (worker.Role != "worker" || profile?.VerificationStatus != "verified")
        {
            throw ApiException.Forbidden(
                "Your worker account must be verified by an administrator to access this feature.");
        }

        worker.WorkersWorkerprofile = profile;

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var job = await jobs.LockJobForUpdateAsync(jobId, cancellationToken)
            ?? throw ApiException.NotFound();

        if (!JobLifecycleService.IsOpenForOffers(job.Status))
        {
            throw ApiException.BadRequest(
                $"Job #{job.Id} is currently '{job.Status}' and is not accepting new offers.");
        }

        if (await db.OffersOffer.AnyAsync(
                offer => offer.JobId == job.Id && offer.WorkerId == worker.Id,
                cancellationToken))
        {
            throw ApiException.BadRequest("You have already submitted an offer for this job.");
        }

        var maximumOffers = configuration.GetValue<int?>("MAX_OFFERS_PER_JOB") ?? 5;
        var activeOffers = await db.OffersOffer.CountAsync(
            offer => offer.JobId == job.Id && offer.Status != Withdrawn,
            cancellationToken);
        if (activeOffers >= maximumOffers)
        {
            throw ApiException.BadRequest(
                $"This job has reached the maximum limit of {maximumOffers} offers.");
        }

        var request = await ReadCreateRequestAsync(httpRequest, cancellationToken);
        var input = ParseCreateRequest(request);
        var enforceBidCredits = configuration.GetValue<bool>("ENFORCE_BID_CREDITS");
        var bidFee = configuration.GetValue<decimal?>("BID_FEE") ?? 10m;
        if (enforceBidCredits && bidFee > 0m)
        {
            await jobs.ChargeBidFeeAsync(worker.Id, job.Id, bidFee, cancellationToken);
        }

        var offer = new OffersOffer
        {
            JobId = job.Id,
            WorkerId = worker.Id,
            Job = job,
            Worker = worker,
            Price = input.Price,
            EtaText = input.EtaText,
            Message = input.Message,
            Status = Pending,
            CreatedAt = DateTime.UtcNow,
        };
        db.OffersOffer.Add(offer);

        if (job.Status == JobLifecycleService.Posted)
        {
            await jobs.TransitionJobStatusAsync(
                job,
                JobLifecycleService.OffersReceived,
                cancellationToken);
        }
        else
        {
            await db.SaveChangesAsync(cancellationToken);
        }

        await transaction.CommitAsync(cancellationToken);

        var message = enforceBidCredits && bidFee > 0m
            ? $"Offer placed successfully! {bidFee.ToString(CultureInfo.InvariantCulture)} bid credits deducted from your wallet."
            : "Offer placed successfully!";
        return new
        {
            success = true,
            message,
            offer = ToOfferResponse(offer, worker, httpRequest),
        };
    }

    public async Task<object> AcceptAsync(
        long offerId,
        AccountsUser customer,
        CancellationToken cancellationToken)
    {
        RequireCustomer(customer);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var jobId = await db.OffersOffer.AsNoTracking()
            .Where(offer => offer.Id == offerId)
            .Select(offer => (long?)offer.JobId)
            .SingleOrDefaultAsync(cancellationToken)
            ?? throw ApiException.NotFound();

        var job = await jobs.LockJobForUpdateAsync(jobId, cancellationToken)
            ?? throw ApiException.NotFound();
        var offer = await db.OffersOffer
            .Include(item => item.Worker)
            .SingleOrDefaultAsync(item => item.Id == offerId, cancellationToken)
            ?? throw ApiException.NotFound();

        if (job.CustomerId != customer.Id)
        {
            throw ApiException.Forbidden("Only the job owner can accept offers for this job.");
        }

        if (offer.Status != Pending)
        {
            throw ApiException.BadRequest($"Cannot accept offer with status '{offer.Status}'.");
        }

        if (!JobLifecycleService.IsOpenForOffers(job.Status))
        {
            throw ApiException.BadRequest(
                $"Cannot accept offer because job is already '{job.Status}'.");
        }

        offer.Status = Accepted;
        await db.OffersOffer
            .Where(item => item.JobId == job.Id
                && item.Id != offer.Id
                && item.Status == Pending)
            .ExecuteUpdateAsync(
                setters => setters.SetProperty(item => item.Status, Rejected),
                cancellationToken);

        job.AcceptedOfferId = offer.Id;
        await jobs.TransitionJobStatusAsync(
            job,
            JobLifecycleService.Accepted,
            cancellationToken,
            save: false);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new
        {
            success = true,
            message = $"Offer #{offer.Id} accepted. You can now contact the worker to coordinate.",
            job_id = job.Id,
            worker_phone = offer.Worker.Phone,
            worker_name = offer.Worker.Name,
            agreed_price = FormatMoney(offer.Price),
        };
    }

    public async Task<object> WithdrawAsync(
        long offerId,
        AccountsUser worker,
        CancellationToken cancellationToken)
    {
        RequireWorker(worker);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var jobId = await db.OffersOffer.AsNoTracking()
            .Where(offer => offer.Id == offerId)
            .Select(offer => (long?)offer.JobId)
            .SingleOrDefaultAsync(cancellationToken)
            ?? throw ApiException.NotFound();

        var job = await jobs.LockJobForUpdateAsync(jobId, cancellationToken)
            ?? throw ApiException.NotFound();
        var offer = await db.OffersOffer
            .SingleOrDefaultAsync(item => item.Id == offerId, cancellationToken)
            ?? throw ApiException.NotFound();

        if (offer.WorkerId != worker.Id)
        {
            throw ApiException.Forbidden("Only the worker who placed this offer can perform this action.");
        }

        if (offer.Status != Pending)
        {
            throw ApiException.BadRequest($"Cannot withdraw offer with status '{offer.Status}'.");
        }

        if (!JobLifecycleService.IsOpenForOffers(job.Status))
        {
            throw ApiException.BadRequest("Cannot withdraw offer after the job has already been awarded.");
        }

        offer.Status = Withdrawn;
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new
        {
            success = true,
            message = $"Offer #{offer.Id} has been withdrawn.",
            status = offer.Status,
        };
    }

    public async Task<object> GetMyOffersAsync(
        AccountsUser worker,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        RequireWorker(worker);
        var query = db.OffersOffer.AsNoTracking()
            .Where(offer => offer.WorkerId == worker.Id);
        var count = await query.CountAsync(cancellationToken);
        var pageCount = Math.Max(1, (int)Math.Ceiling(count / 20d));
        var pageText = request.Query["page"].FirstOrDefault();
        var page = 1;
        if (pageText == "last")
        {
            page = pageCount;
        }
        else if (pageText is not null
            && !int.TryParse(
                pageText,
                NumberStyles.None,
                CultureInfo.InvariantCulture,
                out page))
        {
            throw ApiException.NotFound("Invalid page.");
        }

        if (page < 1 || page > pageCount)
        {
            throw ApiException.NotFound("Invalid page.");
        }

        var offers = await query
            .Include(offer => offer.Job)
                .ThenInclude(job => job.Category)
            .Include(offer => offer.Job)
                .ThenInclude(job => job.Area)
            .Include(offer => offer.Job)
                .ThenInclude(job => job.Customer)
            .OrderByDescending(offer => offer.CreatedAt)
            .Skip((page - 1) * 20)
            .Take(20)
            .ToListAsync(cancellationToken);

        var results = offers.Select(offer => new OfferMineResponseDto(
            offer.Id,
            offer.JobId,
            offer.Job.Title,
            offer.Job.Status,
            offer.Job.Category.Name,
            offer.Job.Area.Name,
            offer.Job.Customer.Name,
            offer.Status == Accepted ? offer.Job.Customer.Phone : null,
            FormatMoney(offer.Price),
            offer.EtaText,
            offer.Message,
            offer.Status,
            NormalizeUtc(offer.CreatedAt))).ToArray();

        return new
        {
            count,
            next = page < pageCount ? BuildPageUrl(request, page + 1) : null,
            previous = page > 1 ? BuildPageUrl(request, page - 1) : null,
            results,
        };
    }

    private static OfferCreateInput ParseCreateRequest(OfferCreateRequest request)
    {
        var priceText = request.Price.ValueKind switch
        {
            JsonValueKind.Number => request.Price.GetRawText(),
            JsonValueKind.String => request.Price.GetString(),
            _ => null,
        };
        if (priceText is null)
        {
            FieldError("price", request.Price.ValueKind == JsonValueKind.Undefined
                ? "This field is required."
                : request.Price.ValueKind == JsonValueKind.Null
                    ? "This field may not be null."
                    : "A valid number is required.");
        }

        if (!decimal.TryParse(
                priceText,
                NumberStyles.Float,
                CultureInfo.InvariantCulture,
                out var price))
        {
            FieldError("price", "A valid number is required.");
        }

        var decimalPlaces = (decimal.GetBits(price)[3] >> 16) & 0x7F;
        if (decimalPlaces > 2)
        {
            FieldError("price", "Ensure that there are no more than 2 decimal places.");
        }

        if (price < 1m)
        {
            FieldError("price", "Ensure this value is greater than or equal to 1.");
        }

        if (price > 99_999_999.99m)
        {
            FieldError("price", "Ensure that there are no more than 10 digits in total.");
        }

        var etaText = ReadCharField(request.EtaText, "eta_text", required: true);
        if (etaText.Length > 100)
        {
            FieldError("eta_text", "Ensure this field has no more than 100 characters.");
        }

        var message = request.Message.ValueKind == JsonValueKind.Undefined
            ? string.Empty
            : ReadCharField(request.Message, "message", required: false);
        return new OfferCreateInput(price, etaText, message);
    }

    private static async Task<OfferCreateRequest> ReadCreateRequestAsync(
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var mediaType = request.ContentType?
            .Split(';', 2)[0]
            .Trim()
            .ToLowerInvariant();
        if (mediaType == "application/json"
            || mediaType?.EndsWith("+json", StringComparison.Ordinal) == true)
        {
            try
            {
                return await JsonSerializer.DeserializeAsync<OfferCreateRequest>(
                    request.Body,
                    RequestJsonOptions,
                    cancellationToken) ?? new OfferCreateRequest();
            }
            catch (JsonException)
            {
                throw ApiException.BadRequest("JSON parse error.");
            }
        }

        if (mediaType is "multipart/form-data" or "application/x-www-form-urlencoded")
        {
            var form = await request.ReadFormAsync(cancellationToken);
            JsonElement Field(string name) => form.ContainsKey(name)
                ? JsonSerializer.SerializeToElement(form[name].LastOrDefault())
                : default;
            return new OfferCreateRequest
            {
                Price = Field("price"),
                EtaText = Field("eta_text"),
                Message = Field("message"),
            };
        }

        throw new ApiException(
            StatusCodes.Status415UnsupportedMediaType,
            "UnsupportedMediaType",
            "Unsupported media type.");
    }

    private static string ReadCharField(JsonElement value, string field, bool required)
    {
        if (value.ValueKind == JsonValueKind.Undefined)
        {
            if (required)
            {
                FieldError(field, "This field is required.");
            }

            return string.Empty;
        }

        if (value.ValueKind == JsonValueKind.Null)
        {
            FieldError(field, "This field may not be null.");
        }

        var text = value.ValueKind switch
        {
            JsonValueKind.String => value.GetString(),
            JsonValueKind.Number => value.GetRawText(),
            _ => null,
        };
        if (text is null)
        {
            FieldError(field, "Not a valid string.");
        }

        text = text.Trim();
        if (required && text.Length == 0)
        {
            FieldError(field, "This field may not be blank.");
        }

        return text;
    }

    private OfferResponseDto ToOfferResponse(
        OffersOffer offer,
        AccountsUser requestingUser,
        HttpRequest request)
    {
        var worker = offer.Worker;
        var profile = worker.WorkersWorkerprofile;
        var exposePhone = worker.Id == requestingUser.Id
            || IsAdmin(requestingUser)
            || (offer.Status == Accepted && offer.Job.CustomerId == requestingUser.Id);
        return new OfferResponseDto(
            offer.Id,
            offer.JobId,
            worker.Id,
            worker.Name,
            exposePhone ? worker.Phone : null,
            media.GetUrl(profile?.ProfilePhoto, request, absolute: true),
            profile?.Tier ?? "new",
            profile?.RatingAvg.ToString("F2", CultureInfo.InvariantCulture) ?? "0.00",
            profile?.RatingCount ?? 0,
            profile?.JobsCompleted ?? 0,
            FormatMoney(offer.Price),
            offer.EtaText,
            offer.Message,
            offer.Status,
            NormalizeUtc(offer.CreatedAt));
    }

    private static void RequireCustomer(AccountsUser user)
    {
        if (user.Role != "customer")
        {
            throw ApiException.Forbidden("Only customer accounts are allowed to perform this action.");
        }
    }

    private static void RequireWorker(AccountsUser user)
    {
        if (user.Role != "worker")
        {
            throw ApiException.Forbidden("Only worker accounts are allowed to perform this action.");
        }
    }

    private static bool IsAdmin(AccountsUser user) =>
        user.Role == "admin" || user.IsStaff || user.IsSuperuser;

    private static string BuildPageUrl(HttpRequest request, int page)
    {
        var parameters = QueryHelpers.ParseQuery(request.QueryString.Value ?? string.Empty)
            .ToDictionary(
                parameter => parameter.Key,
                parameter => (string?)parameter.Value.ToString(),
                StringComparer.OrdinalIgnoreCase);
        parameters["page"] = page.ToString(CultureInfo.InvariantCulture);
        var pathAndQuery = QueryHelpers.AddQueryString(
            $"{request.PathBase}{request.Path}",
            parameters);
        return $"{request.Scheme}://{request.Host}{pathAndQuery}";
    }

    private static string FormatMoney(decimal amount) =>
        amount.ToString("F2", CultureInfo.InvariantCulture);

    private static DateTime NormalizeUtc(DateTime value) =>
        value.Kind == DateTimeKind.Unspecified
            ? DateTime.SpecifyKind(value, DateTimeKind.Utc)
            : value.ToUniversalTime();

    [DoesNotReturn]
    private static void FieldError(string field, string message)
    {
        throw ApiException.BadRequest(
            $"{field}: {message}",
            new Dictionary<string, string[]> { [field] = [message] });
    }
}
