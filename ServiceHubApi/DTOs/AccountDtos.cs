using System.ComponentModel.DataAnnotations;

namespace ServiceHubApi.DTOs;

public sealed class RequestOtpDto
{
    [Required]
    [StringLength(20)]
    public string Phone { get; init; } = string.Empty;
}

public sealed class VerifyOtpDto
{
    [Required]
    [StringLength(20)]
    public string Phone { get; init; } = string.Empty;

    [Required]
    [StringLength(10)]
    public string Code { get; init; } = string.Empty;

    [StringLength(150)]
    public string? Name { get; init; }

    [RegularExpression("^(customer|worker)$")]
    public string Role { get; init; } = "customer";
}

public sealed class EmailSignUpDto
{
    [Required]
    [EmailAddress]
    [StringLength(254)]
    public string Email { get; init; } = string.Empty;

    [Required]
    [StringLength(150)]
    public string Name { get; init; } = string.Empty;

    [Required]
    [StringLength(128, MinimumLength = 8)]
    public string Password { get; init; } = string.Empty;

    [RegularExpression("^(customer|worker)$")]
    public string Role { get; init; } = "customer";
}

public sealed class EmailLoginDto
{
    [Required]
    [EmailAddress]
    [StringLength(254)]
    public string Email { get; init; } = string.Empty;

    [Required]
    public string Password { get; init; } = string.Empty;
}

public sealed class RefreshTokenDto
{
    [Required]
    public string Refresh { get; init; } = string.Empty;
}

public sealed class UserUpdateDto
{
    [StringLength(150)]
    public string? Name { get; init; }

    [RegularExpression("^(customer|worker)$")]
    public string? Role { get; init; }
}

public sealed record UserResponseDto(
    long Id,
    string? Phone,
    string? Email,
    string Name,
    string Role,
    bool IsActive,
    DateTime CreatedAt);
