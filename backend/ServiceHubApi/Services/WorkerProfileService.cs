using System.Text.RegularExpressions;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Services;

public sealed class WorkerProfileService(
    ServiceHubDbContext db,
    MediaStorageService media)
{
    public static string ReviewVersion(WorkersWorkerprofile profile) =>
        Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(
            System.Text.Json.JsonSerializer.SerializeToUtf8Bytes(new
            {
                profile.Id,
                profile.UserId,
                profile.CnicNumber,
                profile.CnicFront,
                profile.CnicBack,
                profile.BusinessPhoto,
                profile.VerificationStatus,
                profile.RejectionReason,
            })));

    public async Task<WorkersWorkerprofile> ReviewVerificationAsync(
        long profileId,
        bool verify,
        string? reason,
        CancellationToken cancellationToken = default,
        string? expectedVersion = null)
    {
        var cleanedReason = (reason ?? string.Empty).Trim();
        if (!verify && cleanedReason.Length == 0)
        {
            throw ApiException.BadRequest("A reason is required when rejecting a worker profile.");
        }

        if (cleanedReason.Length > 1000)
        {
            throw ApiException.BadRequest(
                "reason: Ensure this field has no more than 1000 characters.",
                new Dictionary<string, string[]> { ["reason"] = ["Ensure this field has no more than 1000 characters."] });
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var lockedProfile = await db.WorkersWorkerprofile
            .FromSqlInterpolated(
                $"SELECT * FROM workers_workerprofile WHERE id = {profileId} FOR UPDATE")
            .AsNoTracking()
            .SingleOrDefaultAsync(cancellationToken)
            ?? throw ApiException.NotFound("Worker profile not found.");

        if (expectedVersion != null && expectedVersion != ReviewVersion(lockedProfile))
            throw ApiException.BadRequest("The profile changed. Review the current documents before deciding again.");

        var profile = db.WorkersWorkerprofile.Local
            .SingleOrDefault(item => item.Id == profileId);
        if (profile is null)
        {
            db.WorkersWorkerprofile.Attach(lockedProfile);
            profile = lockedProfile;
        }
        else if (db.Entry(profile).State == EntityState.Unchanged)
        {
            db.Entry(profile).CurrentValues.SetValues(lockedProfile);
        }

        if (verify)
        {
            if (!Regex.IsMatch(profile.CnicNumber, @"^\d{5}-\d{7}-\d$", RegexOptions.CultureInvariant)
                || string.IsNullOrWhiteSpace(profile.CnicFront)
                || string.IsNullOrWhiteSpace(profile.CnicBack)
                || string.IsNullOrWhiteSpace(profile.BusinessPhoto))
            {
                throw ApiException.BadRequest(
                    "Worker profile cannot be verified because required verification documents are missing.");
            }

            var changed = profile.VerificationStatus != "verified"
                || profile.RejectionReason.Length > 0
                || profile.Tier == "new";
            profile.VerificationStatus = "verified";
            if (profile.Tier == "new")
            {
                profile.Tier = "verified";
            }

            profile.RejectionReason = string.Empty;
            if (changed)
            {
                await db.SaveChangesAsync(cancellationToken);
            }
        }
        else if (profile.VerificationStatus != "rejected"
            || profile.RejectionReason != cleanedReason)
        {
            profile.VerificationStatus = "rejected";
            profile.RejectionReason = cleanedReason;
            await db.SaveChangesAsync(cancellationToken);
        }

        await transaction.CommitAsync(cancellationToken);
        return profile;
    }

    public async Task<WorkersWorkerprofile> GetOrCreateAsync(
        long userId,
        CancellationToken cancellationToken = default)
    {
        var profile = await db.WorkersWorkerprofile
            .SingleOrDefaultAsync(item => item.UserId == userId, cancellationToken);
        if (profile is not null)
        {
            return profile;
        }

        profile = NewProfile(userId);
        db.WorkersWorkerprofile.Add(profile);
        await db.SaveChangesAsync(cancellationToken);
        return profile;
    }

    public async Task<WorkerOwnerResponseDto> UpdateAsync(
        WorkersWorkerprofile profile,
        WorkerProfileUpdateFieldsDto fields,
        IFormFile? profilePhoto,
        IFormFile? businessPhoto,
        IFormFile? cnicFront,
        IFormFile? cnicBack,
        CancellationToken cancellationToken = default)
    {
        await ValidateReferencesAsync(profile, fields, cancellationToken);

        var cnicNumber = fields.CnicNumber is null
            ? profile.CnicNumber
            : NormalizeCnic(fields.CnicNumber);
        var verificationChanged =
            (fields.CnicNumber is not null && cnicNumber != profile.CnicNumber)
            || businessPhoto is not null
            || cnicFront is not null
            || cnicBack is not null;
        var hasVerificationDocuments =
            IsValidCnic(profile.CnicNumber)
            && !string.IsNullOrEmpty(profile.CnicFront)
            && !string.IsNullOrEmpty(profile.CnicBack)
            && !string.IsNullOrEmpty(profile.BusinessPhoto);
        var needsDocuments =
            (profile.VerificationStatus == "pending" && !hasVerificationDocuments)
            || verificationChanged;

        var suppliedFiles = new Dictionary<string, IFormFile?>
        {
            ["cnic_front"] = cnicFront,
            ["cnic_back"] = cnicBack,
            ["business_photo"] = businessPhoto,
        };
        var existingFiles = new Dictionary<string, string?>
        {
            ["cnic_front"] = profile.CnicFront,
            ["cnic_back"] = profile.CnicBack,
            ["business_photo"] = profile.BusinessPhoto,
        };

        if (needsDocuments)
        {
            var missing = suppliedFiles
                .Where(item => item.Value is null && string.IsNullOrEmpty(existingFiles[item.Key]))
                .Select(item => item.Key)
                .ToArray();
            if (missing.Length > 0)
            {
                throw FieldValidation(
                    missing,
                    "Upload this image to submit verification.");
            }
        }

        var cnicChanged = fields.CnicNumber is not null && cnicNumber != profile.CnicNumber;
        if (cnicChanged)
        {
            var missingNewSides = new List<string>();
            if (cnicFront is null) missingNewSides.Add("cnic_front");
            if (cnicBack is null) missingNewSides.Add("cnic_back");
            if (missingNewSides.Count > 0)
            {
                throw FieldValidation(missingNewSides, "Upload a new image after changing your CNIC.");
            }
        }

        if (profile.VerificationStatus == "rejected" && verificationChanged)
        {
            var missingResubmissionFiles = suppliedFiles
                .Where(item => item.Value is null)
                .Select(item => item.Key)
                .ToArray();
            if (missingResubmissionFiles.Length > 0)
            {
                throw FieldValidation(
                    missingResubmissionFiles,
                    "Upload updated verification images to resubmit.");
            }
        }

        foreach (var file in new[] { profilePhoto, businessPhoto, cnicFront, cnicBack }.Where(file => file is not null))
        {
            await media.ValidateImageAsync(file!, cancellationToken);
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (fields.CnicNumber is not null)
        {
            profile.CnicNumber = cnicNumber;
        }
        if (fields.Bio is not null) profile.Bio = fields.Bio;
        if (fields.ExperienceYears.HasValue) profile.ExperienceYears = fields.ExperienceYears.Value;
        if (fields.IsAvailable.HasValue) profile.IsAvailable = fields.IsAvailable.Value;

        if (profilePhoto is not null)
        {
            profile.ProfilePhoto = await media.SaveImageAsync(profilePhoto, "workers/profiles", cancellationToken);
        }
        if (businessPhoto is not null)
        {
            profile.BusinessPhoto = await media.SaveImageAsync(businessPhoto, "workers/business", cancellationToken);
        }
        if (cnicFront is not null)
        {
            profile.CnicFront = await media.SaveImageAsync(cnicFront, "workers/cnic", cancellationToken);
        }
        if (cnicBack is not null)
        {
            profile.CnicBack = await media.SaveImageAsync(cnicBack, "workers/cnic", cancellationToken);
        }

        if (verificationChanged)
        {
            profile.VerificationStatus = "pending";
            profile.RejectionReason = string.Empty;
        }

        if (fields.CategoryIds is not null)
        {
            var links = await db.WorkersWorkerprofileCategories
                .Where(link => link.WorkerprofileId == profile.Id)
                .ToListAsync(cancellationToken);
            db.WorkersWorkerprofileCategories.RemoveRange(links);
            db.WorkersWorkerprofileCategories.AddRange(
                fields.CategoryIds.Distinct().Select(id => new WorkersWorkerprofileCategories
                {
                    WorkerprofileId = profile.Id,
                    CategoryId = id,
                }));
        }

        if (fields.AreaIds is not null)
        {
            var links = await db.WorkersWorkerprofileAreas
                .Where(link => link.WorkerprofileId == profile.Id)
                .ToListAsync(cancellationToken);
            db.WorkersWorkerprofileAreas.RemoveRange(links);
            db.WorkersWorkerprofileAreas.AddRange(
                fields.AreaIds.Distinct().Select(id => new WorkersWorkerprofileAreas
                {
                    WorkerprofileId = profile.Id,
                    AreaId = id,
                }));
        }

        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return await ToOwnerResponseAsync(profile, cancellationToken);
    }

    public async Task<WorkerOwnerResponseDto> ToOwnerResponseAsync(
        WorkersWorkerprofile profile,
        CancellationToken cancellationToken = default)
    {
        var worker = await db.AccountsUser.SingleAsync(user => user.Id == profile.UserId, cancellationToken);
        var categories = await db.WorkersWorkerprofileCategories
            .Where(link => link.WorkerprofileId == profile.Id)
            .Select(link => link.Category)
            .OrderBy(category => category.Name)
            .ToListAsync(cancellationToken);
        var areas = await db.WorkersWorkerprofileAreas
            .Where(link => link.WorkerprofileId == profile.Id)
            .Select(link => link.Area)
            .OrderBy(area => area.City)
            .ThenBy(area => area.Name)
            .ToListAsync(cancellationToken);

        return new WorkerOwnerResponseDto(
            profile.Id,
            worker.Name,
            worker.Phone ?? string.Empty,
            profile.Bio,
            profile.ExperienceYears,
            media.GetUrl(profile.ProfilePhoto),
            media.GetUrl(profile.BusinessPhoto),
            categories.Select(item => item.Id).ToArray(),
            areas.Select(item => item.Id).ToArray(),
            categories.Select(item => WorkerDtoMapper.ToCategory(item, media)).ToArray(),
            areas.Select(WorkerDtoMapper.ToArea).ToArray(),
            profile.CnicNumber,
            media.GetUrl(profile.CnicFront),
            media.GetUrl(profile.CnicBack),
            profile.VerificationStatus,
            profile.RejectionReason,
            profile.Tier,
            profile.RatingAvg.ToString("0.00", System.Globalization.CultureInfo.InvariantCulture),
            profile.RatingCount,
            profile.JobsCompleted,
            profile.IsAvailable);
    }

    public async Task<WorkerPublicResponseDto> ToPublicResponseAsync(
        WorkersWorkerprofile profile,
        CancellationToken cancellationToken = default)
    {
        var worker = await db.AccountsUser.SingleAsync(user => user.Id == profile.UserId, cancellationToken);
        var categories = await db.WorkersWorkerprofileCategories
            .Where(link => link.WorkerprofileId == profile.Id)
            .Select(link => link.Category)
            .OrderBy(category => category.Name)
            .ToListAsync(cancellationToken);
        var areas = await db.WorkersWorkerprofileAreas
            .Where(link => link.WorkerprofileId == profile.Id)
            .Select(link => link.Area)
            .OrderBy(area => area.City)
            .ThenBy(area => area.Name)
            .ToListAsync(cancellationToken);

        return new WorkerPublicResponseDto(
            profile.Id,
            worker.Id,
            worker.Name,
            media.GetUrl(profile.ProfilePhoto),
            media.GetUrl(profile.BusinessPhoto),
            profile.Bio,
            profile.ExperienceYears,
            profile.Tier,
            profile.RatingAvg.ToString("0.00", System.Globalization.CultureInfo.InvariantCulture),
            profile.RatingCount,
            profile.JobsCompleted,
            profile.IsAvailable,
            profile.VerificationStatus == "verified",
            categories.Select(item => WorkerDtoMapper.ToCategory(item, media)).ToArray(),
            areas.Select(WorkerDtoMapper.ToArea).ToArray());
    }

    private async Task ValidateReferencesAsync(
        WorkersWorkerprofile profile,
        WorkerProfileUpdateFieldsDto fields,
        CancellationToken cancellationToken)
    {
        if (fields.CnicNumber is not null
            && !Regex.IsMatch(fields.CnicNumber, @"^(?:\d{13}|\d{5}-\d{7}-\d)$", RegexOptions.CultureInvariant))
        {
            throw FieldValidation(
                ["cnic_number"],
                "Enter a valid 13-digit CNIC (e.g. 37405-1234567-1).");
        }

        var cnicNumber = fields.CnicNumber is null
            ? profile.CnicNumber
            : NormalizeCnic(fields.CnicNumber);
        if (!IsValidCnic(cnicNumber))
        {
            throw FieldValidation(
                ["cnic_number"],
                "Enter a valid 13-digit CNIC (e.g. 37405-1234567-1).");
        }

        if (fields.CategoryIds is not null)
        {
            var found = await db.WorkersCategory
                .Where(category => category.IsActive && fields.CategoryIds.Contains(category.Id))
                .Select(category => category.Id)
                .ToListAsync(cancellationToken);
            if (found.Count != fields.CategoryIds.Distinct().Count())
            {
                throw FieldValidation(["category_ids"], "Invalid pk - object does not exist.");
            }
        }

        if (fields.AreaIds is not null)
        {
            var found = await db.WorkersArea
                .Where(area => area.IsActive && fields.AreaIds.Contains(area.Id))
                .Select(area => area.Id)
                .ToListAsync(cancellationToken);
            if (found.Count != fields.AreaIds.Distinct().Count())
            {
                throw FieldValidation(["area_ids"], "Invalid pk - object does not exist.");
            }
        }
    }

    private static string NormalizeCnic(string value)
    {
        var digits = value.Replace("-", string.Empty, StringComparison.Ordinal);
        return $"{digits[..5]}-{digits[5..12]}-{digits[12]}";
    }

    private static bool IsValidCnic(string value) =>
        Regex.IsMatch(value, @"^\d{5}-\d{7}-\d$", RegexOptions.CultureInvariant);

    private static WorkersWorkerprofile NewProfile(long userId) =>
        new()
        {
            UserId = userId,
            Bio = string.Empty,
            ExperienceYears = 0,
            CnicNumber = string.Empty,
            VerificationStatus = "pending",
            RejectionReason = string.Empty,
            Tier = "new",
            RatingAvg = 0m,
            RatingCount = 0,
            JobsCompleted = 0,
            IsAvailable = true,
        };

    private static ApiException FieldValidation(IEnumerable<string> fields, string message)
    {
        var details = fields.ToDictionary(field => field, _ => new[] { message });
        var first = details.First();
        return ApiException.BadRequest($"{first.Key}: {message}", details);
    }
}
