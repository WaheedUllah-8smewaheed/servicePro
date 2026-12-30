using System.ComponentModel.DataAnnotations;

namespace ServiceHubApi.DTOs;

public sealed class RequestOtpDto
{
    [Required]
    [StringLength(20)]
    public string Phone { get; init; } = string.Empty;
}

public sealed class VerifyOtpDto : IValidatableObject
{
    private string? name;
    private bool nameWasProvided;

    [Required]
    [StringLength(20)]
    public string Phone { get; init; } = string.Empty;

    [Required]
    [StringLength(10)]
    public string Code { get; init; } = string.Empty;

    [StringLength(150)]
    public string? Name
    {
        get => name;
        init
        {
            name = value?.Trim();
            nameWasProvided = true;
        }
    }

    [Required]
    [RegularExpression("^(customer|worker)$")]
    public string Role { get; init; } = "customer";

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (nameWasProvided && name is null)
        {
            yield return new ValidationResult("This field may not be null.", [nameof(Name)]);
        }
    }
}

public sealed class EmailSignUpDto
{
    private string email = string.Empty;
    private string name = string.Empty;

    [Required]
    [EmailAddress]
    [StringLength(254)]
    public string Email
    {
        get => email;
        init => email = value?.Trim().ToLowerInvariant() ?? string.Empty;
    }

    [Required]
    [StringLength(150)]
    public string Name
    {
        get => name;
        init => name = value?.Trim() ?? string.Empty;
    }

    [Required(AllowEmptyStrings = true)]
    [MinLength(1, ErrorMessage = "This field may not be blank.")]
    public string Password { get; init; } = string.Empty;

    [Required]
    [RegularExpression("^(customer|worker)$")]
    public string Role { get; init; } = "customer";
}

public sealed class EmailLoginDto
{
    private string email = string.Empty;

    [Required]
    [EmailAddress]
    [StringLength(254)]
    public string Email
    {
        get => email;
        init => email = value?.Trim().ToLowerInvariant() ?? string.Empty;
    }

    [Required(AllowEmptyStrings = true)]
    [MinLength(1, ErrorMessage = "This field may not be blank.")]
    public string Password { get; init; } = string.Empty;
}

public sealed class RefreshTokenDto
{
    [Required]
    public string Refresh { get; init; } = string.Empty;
}

public sealed class UserUpdateDto : IValidatableObject
{
    private string? name;
    private string? role;
    private bool nameWasProvided;
    private bool roleWasProvided;

    [StringLength(150)]
    public string? Name
    {
        get => name;
        init
        {
            name = value?.Trim();
            nameWasProvided = true;
        }
    }

    [RegularExpression("^(customer|worker)$")]
    public string? Role
    {
        get => role;
        init
        {
            role = value;
            roleWasProvided = true;
        }
    }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (nameWasProvided && name is null)
        {
            yield return new ValidationResult("This field may not be null.", [nameof(Name)]);
        }
        else if (nameWasProvided && name is { Length: 0 })
        {
            yield return new ValidationResult("This field may not be blank.", [nameof(Name)]);
        }

        if (roleWasProvided && role is null)
        {
            yield return new ValidationResult("This field may not be null.", [nameof(Role)]);
        }
    }
}

public sealed record UserResponseDto(
    long Id,
    string? Phone,
    string? Email,
    string Name,
    string Role,
    bool IsActive,
    DateTime CreatedAt);
