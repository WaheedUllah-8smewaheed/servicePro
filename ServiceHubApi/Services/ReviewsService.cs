using System.Globalization;
using System.Text.Json;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Services;

public sealed class ReviewsService(ServiceHubDbContext db)
{
    private const string DuplicateReviewMessage = "A review has already been submitted for this job.";
    private const string Completed = "completed";

    public async Task<JobReviewCreateResponseDto> CreateForJobAsync(
        long jobId,
        AccountsUser customer,
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var job = await db.JobsJob
            .Include(item => item.AcceptedOffer)
                .ThenInclude(offer => offer!.Worker)
                    .ThenInclude(worker => worker.WorkersWorkerprofile)
            .SingleOrDefaultAsync(item => item.Id == jobId, cancellationToken)
            ?? throw ApiException.NotFound();

        if (job.CustomerId != customer.Id)
        {
            throw ApiException.Forbidden("Only the job creator can submit a review.");
        }

        if (job.Status != Completed)
        {
            throw ApiException.BadRequest(
                $"Reviews can only be submitted after the job is completed. Current status: '{job.Status}'.");
        }

        if (await db.ReviewsReview.AnyAsync(review => review.JobId == job.Id, cancellationToken))
        {
            throw ApiException.BadRequest(DuplicateReviewMessage);
        }

        var worker = job.AcceptedOffer?.Worker;
        if (worker is null)
        {
            throw ApiException.BadRequest("This job does not have an assigned worker to review.");
        }

        var input = await ReadAndValidateInputAsync(request, cancellationToken);
        var profile = worker.WorkersWorkerprofile;
        var review = new ReviewsReview
        {
            JobId = job.Id,
            ReviewerId = customer.Id,
            WorkerId = worker.Id,
            Rating = input.Rating,
            Comment = input.Comment,
            CreatedAt = DateTime.UtcNow,
        };

        try
        {
            await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
            db.ReviewsReview.Add(review);
            await db.SaveChangesAsync(cancellationToken);

            string? updatedRating = null;
            string? updatedTier = null;
            if (profile is not null)
            {
                var stats = await db.ReviewsReview
                    .Where(item => item.WorkerId == worker.Id)
                    .GroupBy(_ => 1)
                    .Select(group => new
                    {
                        Average = group.Average(item => (decimal)item.Rating),
                        Count = group.Count(),
                    })
                    .SingleAsync(cancellationToken);

                profile.RatingAvg = decimal.Round(stats.Average, 2, MidpointRounding.ToEven);
                profile.RatingCount = stats.Count;
                profile.JobsCompleted = await db.JobsJob
                    .CountAsync(
                        item => item.Status == Completed
                            && item.AcceptedOffer != null
                            && item.AcceptedOffer.WorkerId == worker.Id,
                        cancellationToken);

                if (profile.RatingAvg >= 4.80m && profile.JobsCompleted >= 20)
                {
                    profile.Tier = "pro";
                }
                else if (profile.RatingAvg >= 4.50m && profile.JobsCompleted >= 5)
                {
                    profile.Tier = "top_rated";
                }
                else if (profile.VerificationStatus == "verified" && profile.Tier == "new")
                {
                    profile.Tier = "verified";
                }

                updatedRating = profile.RatingAvg.ToString("0.00", CultureInfo.InvariantCulture);
                updatedTier = profile.Tier;
                await db.SaveChangesAsync(cancellationToken);
            }

            await transaction.CommitAsync(cancellationToken);

            return new JobReviewCreateResponseDto(
                true,
                "Thank you! Your review and rating have been recorded.",
                new ReviewResponseDto(
                    review.Id,
                    review.JobId,
                    customer.Name,
                    worker.Name,
                    review.Rating,
                    review.Comment,
                    review.CreatedAt),
                updatedRating,
                updatedTier);
        }
        catch (DbUpdateException exception) when (IsDuplicateJobReview(exception))
        {
            // The one-to-one database index is the final guard when two requests race
            // past the source-compatible pre-insert duplicate check.
            throw ApiException.BadRequest(DuplicateReviewMessage);
        }
    }

    private static async Task<ReviewCreateInput> ReadAndValidateInputAsync(
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        var mediaType = request.ContentType?
            .Split(';', 2)[0]
            .Trim()
            .ToLowerInvariant();

        JsonElement rating = default;
        JsonElement comment = default;
        var hasRating = false;
        var hasComment = false;
        string? formRating = null;
        string? formComment = null;
        var isForm = mediaType is "multipart/form-data" or "application/x-www-form-urlencoded";

        if (mediaType == "application/json"
            || mediaType?.EndsWith("+json", StringComparison.Ordinal) == true)
        {
            JsonDocument document;
            try
            {
                document = await JsonDocument.ParseAsync(
                    request.Body,
                    cancellationToken: cancellationToken);
            }
            catch (JsonException)
            {
                throw ApiException.BadRequest("JSON parse error.");
            }

            using (document)
            {
                if (document.RootElement.ValueKind != JsonValueKind.Object)
                {
                    var receivedType = document.RootElement.ValueKind == JsonValueKind.Number
                        && (document.RootElement.GetRawText().Contains('.')
                            || HasExponent(document.RootElement.GetRawText()))
                        ? "float"
                        : JsonTypeName(document.RootElement.ValueKind);
                    throw Validation(new Dictionary<string, List<string>>(StringComparer.Ordinal)
                    {
                        ["non_field_errors"] =
                        [
                            $"Invalid data. Expected a dictionary, but got {receivedType}.",
                        ],
                    });
                }

                hasRating = document.RootElement.TryGetProperty("rating", out rating);
                hasComment = document.RootElement.TryGetProperty("comment", out comment);
                return ValidateValues(hasRating, rating, hasComment, comment, null, null, isForm: false);
            }
        }

        if (isForm)
        {
            var form = await request.ReadFormAsync(cancellationToken);
            formRating = form["rating"].LastOrDefault();
            formComment = form["comment"].LastOrDefault();
            hasRating = form.ContainsKey("rating");
            hasComment = form.ContainsKey("comment");
            return ValidateValues(hasRating, default, hasComment, default, formRating, formComment, isForm: true);
        }

        throw new ApiException(
            StatusCodes.Status415UnsupportedMediaType,
            "UnsupportedMediaType",
            "Unsupported media type.");
    }

    private static ReviewCreateInput ValidateValues(
        bool hasRating,
        JsonElement rating,
        bool hasComment,
        JsonElement comment,
        string? formRating,
        string? formComment,
        bool isForm)
    {
        var errors = new Dictionary<string, List<string>>(StringComparer.Ordinal);
        int? parsedRating = null;
        if (!hasRating)
        {
            AddError(errors, "rating", "This field is required.");
        }
        else if (!isForm && rating.ValueKind == JsonValueKind.Null)
        {
            AddError(errors, "rating", "This field may not be null.");
        }
        else if (isForm
            ? !TryParseInteger(formRating, out parsedRating)
            : !TryParseInteger(rating, out parsedRating))
        {
            AddError(errors, "rating", "A valid integer is required.");
        }
        else if (parsedRating < 1)
        {
            AddError(errors, "rating", "Ensure this value is greater than or equal to 1.");
        }
        else if (parsedRating > 5)
        {
            AddError(errors, "rating", "Ensure this value is less than or equal to 5.");
        }

        var parsedComment = string.Empty;
        if (hasComment)
        {
            if (isForm)
            {
                parsedComment = (formComment ?? string.Empty).Trim();
            }
            else if (comment.ValueKind == JsonValueKind.Null)
            {
                AddError(errors, "comment", "This field may not be null.");
            }
            else if (comment.ValueKind == JsonValueKind.String)
            {
                parsedComment = (comment.GetString() ?? string.Empty).Trim();
            }
            else if (comment.ValueKind == JsonValueKind.Number)
            {
                parsedComment = JsonNumberAsString(comment).Trim();
            }
            else
            {
                AddError(errors, "comment", "Not a valid string.");
            }
        }

        if (errors.Count > 0)
        {
            throw Validation(errors);
        }

        return new ReviewCreateInput((short)parsedRating!.Value, parsedComment);
    }

    private static bool TryParseInteger(JsonElement value, out int? parsed)
    {
        parsed = null;
        switch (value.ValueKind)
        {
            case JsonValueKind.Number:
                return TryParseInteger(value.GetRawText(), out parsed);
            case JsonValueKind.String:
                return TryParseInteger(value.GetString(), out parsed);
            default:
                return false;
        }
    }

    private static bool TryParseInteger(string? value, out int? parsed)
    {
        parsed = null;
        var normalized = value?.Trim();
        if (normalized is null)
        {
            return false;
        }

        var decimalPoint = normalized.LastIndexOf('.');
        if (decimalPoint >= 0
            && normalized[(decimalPoint + 1)..].All(character => character == '0'))
        {
            normalized = normalized[..decimalPoint];
        }

        if (!int.TryParse(normalized, NumberStyles.Integer, CultureInfo.InvariantCulture, out var result))
        {
            return false;
        }

        parsed = result;
        return true;
    }

    private static string JsonNumberAsString(JsonElement value)
    {
        var raw = value.GetRawText();
        if (!raw.Contains('.')
            && !HasExponent(raw))
        {
            return raw;
        }

        var formatted = value.GetDouble().ToString("R", CultureInfo.InvariantCulture);
        return formatted.Contains('.')
            || HasExponent(formatted)
            ? formatted
            : $"{formatted}.0";
    }

    private static bool HasExponent(string value) =>
        value.Contains('e') || value.Contains('E');

    private static string JsonTypeName(JsonValueKind kind) =>
        kind switch
        {
            JsonValueKind.Null => "NoneType",
            JsonValueKind.Array => "list",
            JsonValueKind.String => "str",
            JsonValueKind.Number => "int",
            JsonValueKind.True or JsonValueKind.False => "bool",
            _ => "NoneType",
        };

    private static bool IsDuplicateJobReview(DbUpdateException exception) =>
        exception.InnerException is PostgresException
        {
            SqlState: PostgresErrorCodes.UniqueViolation,
            ConstraintName: "reviews_review_job_id_key",
        };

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
        return ApiException.BadRequest(
            $"{firstError.Key}: {firstError.Value[0]}",
            errors.ToDictionary(item => item.Key, item => item.Value.ToArray()));
    }
}
