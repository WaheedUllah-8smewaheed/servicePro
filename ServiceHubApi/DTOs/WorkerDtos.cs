using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Http;
using ServiceHubApi.Models.Entities;
using ServiceHubApi.Services;

namespace ServiceHubApi.DTOs;

public sealed record CategoryResponseDto(
    long Id,
    string Name,
    string NameUr,
    string Slug,
    string? Icon,
    bool IsActive);

public sealed record AreaResponseDto(long Id, string City, string Name, bool IsActive);

public sealed record WorkerPublicResponseDto(
    long Id,
    long WorkerId,
    string Name,
    string? ProfilePhoto,
    string? BusinessPhoto,
    string Bio,
    int ExperienceYears,
    string Tier,
    string RatingAvg,
    int RatingCount,
    int JobsCompleted,
    bool IsAvailable,
    bool IsVerified,
    IReadOnlyList<CategoryResponseDto> Categories,
    IReadOnlyList<AreaResponseDto> Areas);

public sealed record WorkerOwnerResponseDto(
    long Id,
    string Name,
    string Phone,
    string Bio,
    int ExperienceYears,
    string? ProfilePhoto,
    string? BusinessPhoto,
    IReadOnlyList<long> CategoryIds,
    IReadOnlyList<long> AreaIds,
    IReadOnlyList<CategoryResponseDto> Categories,
    IReadOnlyList<AreaResponseDto> Areas,
    string CnicNumber,
    string? CnicFront,
    string? CnicBack,
    string VerificationStatus,
    string RejectionReason,
    string Tier,
    string RatingAvg,
    int RatingCount,
    int JobsCompleted,
    bool IsAvailable);

public class WorkerProfileUpdateFieldsDto
{
    [StringLength(20)]
    public string? CnicNumber { get; init; }

    public string? Bio { get; init; }

    [Range(0, int.MaxValue)]
    public int? ExperienceYears { get; init; }

    public List<long>? CategoryIds { get; init; }

    public List<long>? AreaIds { get; init; }

    public bool? IsAvailable { get; init; }
}

public sealed class WorkerProfileJsonUpdateDto : WorkerProfileUpdateFieldsDto;

public sealed class WorkerProfileFormUpdateDto : WorkerProfileUpdateFieldsDto
{
    public IFormFile? ProfilePhoto { get; init; }

    public IFormFile? BusinessPhoto { get; init; }

    public IFormFile? CnicFront { get; init; }

    public IFormFile? CnicBack { get; init; }
}

public static class WorkerDtoMapper
{
    public static CategoryResponseDto ToCategory(
        WorkersCategory category,
        MediaStorageService media,
        HttpRequest? request = null,
        bool absoluteIconUrl = false) =>
        new(
            category.Id,
            category.Name,
            category.NameUr,
            category.Slug,
            media.GetUrl(category.Icon, request, absoluteIconUrl),
            category.IsActive);

    public static AreaResponseDto ToArea(WorkersArea area) =>
        new(area.Id, area.City, area.Name, area.IsActive);
}
