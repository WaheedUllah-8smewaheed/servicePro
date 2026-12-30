using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Http;

namespace ServiceHubApi.DTOs;

public sealed class JobCreateJsonDto
{
    [JsonPropertyName("category")]
    public JsonElement Category { get; init; }

    [JsonPropertyName("area")]
    public JsonElement Area { get; init; }

    [JsonPropertyName("title")]
    public JsonElement Title { get; init; }

    [JsonPropertyName("description")]
    public JsonElement Description { get; init; }

    [JsonPropertyName("address_text")]
    public JsonElement AddressText { get; init; }

    [JsonPropertyName("preferred_time")]
    public JsonElement PreferredTime { get; init; }

    [JsonPropertyName("budget_min")]
    public JsonElement BudgetMin { get; init; }

    [JsonPropertyName("budget_max")]
    public JsonElement BudgetMax { get; init; }

    [JsonPropertyName("images")]
    public JsonElement Images { get; init; }
}

public sealed record JobCreateInput(
    string? Category,
    string? Area,
    string? Title,
    string? Description,
    string? AddressText,
    string? PreferredTime,
    string? BudgetMin,
    string? BudgetMax,
    IReadOnlyList<IFormFile> Images,
    bool ImagesWereSentAsJson = false,
    IReadOnlySet<string>? JsonNullFields = null);

public sealed record JobImageResponseDto(long Id, string Image, DateTime UploadedAt);

public sealed record JobCategoryResponseDto(
    long Id,
    string Name,
    string NameUr,
    string Slug,
    string? Icon,
    bool IsActive);

public sealed record JobAreaResponseDto(long Id, string City, string Name, bool IsActive);

public sealed record AcceptedWorkerResponseDto(
    long WorkerId,
    string Name,
    string? Phone,
    string Tier,
    string RatingAvg,
    int RatingCount,
    string AgreedPrice,
    string EtaText);

public sealed record JobReviewResponseDto(long Id, short Rating, string Comment, DateTime CreatedAt);

public sealed record JobResponseDto(
    long Id,
    string CustomerName,
    string? CustomerPhone,
    JobCategoryResponseDto Category,
    JobAreaResponseDto Area,
    string Title,
    string Description,
    string AddressText,
    string PreferredTime,
    string? BudgetMin,
    string? BudgetMax,
    string Status,
    int OffersCount,
    long? AcceptedOfferId,
    AcceptedWorkerResponseDto? AcceptedWorker,
    JobReviewResponseDto? Review,
    IReadOnlyList<JobImageResponseDto> Images,
    DateTime CreatedAt,
    DateTime UpdatedAt,
    DateTime? CompletedAt);

public sealed record JobPageResponseDto(
    long Count,
    string? Next,
    string? Previous,
    IReadOnlyList<JobResponseDto> Results);
