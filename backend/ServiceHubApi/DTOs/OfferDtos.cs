using System.Text.Json;

namespace ServiceHubApi.DTOs;

public sealed class OfferCreateRequest
{
    public JsonElement Price { get; init; }

    public JsonElement EtaText { get; init; }

    public JsonElement Message { get; init; }
}

public sealed record OfferCreateInput(decimal Price, string EtaText, string Message);

public sealed record OfferResponseDto(
    long Id,
    long JobId,
    long WorkerId,
    string WorkerName,
    string? WorkerPhone,
    string? WorkerPhoto,
    string WorkerTier,
    string WorkerRatingAvg,
    int WorkerRatingCount,
    int WorkerJobsCompleted,
    string Price,
    string EtaText,
    string Message,
    string Status,
    DateTime CreatedAt);

public sealed record OfferMineResponseDto(
    long Id,
    long JobId,
    string JobTitle,
    string JobStatus,
    string JobCategory,
    string JobArea,
    string CustomerName,
    string? CustomerPhone,
    string Price,
    string EtaText,
    string Message,
    string Status,
    DateTime CreatedAt);
