namespace ServiceHubApi.DTOs;

public sealed record ReviewCreateInput(short Rating, string Comment);

public sealed record ReviewResponseDto(
    long Id,
    long JobId,
    string ReviewerName,
    string WorkerName,
    short Rating,
    string Comment,
    DateTime CreatedAt);

public sealed record JobReviewCreateResponseDto(
    bool Success,
    string Message,
    ReviewResponseDto Review,
    string? WorkerUpdatedRating,
    string? WorkerTier);
