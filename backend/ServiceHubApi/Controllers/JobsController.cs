using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Auth;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;
using ServiceHubApi.Services;

namespace ServiceHubApi.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/jobs")]
public sealed class JobsController(
    CurrentUserContext currentUser,
    ServiceHubDbContext db,
    JobLifecycleService jobs) : ControllerBase
{
    private static readonly JsonSerializerOptions RequestJsonOptions = new(JsonSerializerDefaults.Web)
    {
        PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower,
    };

    [HttpPost("/api/v1/jobs/")]
    public async Task<IActionResult> Create(CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        RequireCustomer(customer);
        var input = await ReadCreateInputAsync(cancellationToken);
        var response = await jobs.CreateAsync(customer, input, Request, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, response);
    }

    [HttpGet("mine/")]
    public async Task<IActionResult> Mine(CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        RequireCustomer(customer);
        return Ok(await jobs.GetCustomerJobsAsync(customer, Request, cancellationToken));
    }

    [HttpGet("feed/")]
    public async Task<IActionResult> Feed(CancellationToken cancellationToken)
    {
        var worker = await currentUser.GetRequiredAsync(cancellationToken);
        if (worker.Role != "worker")
        {
            throw ApiException.Forbidden(
                "Your worker account must be verified by an administrator to access this feature.");
        }

        // IsVerifiedWorker rejects users with no profile as well as profiles not yet verified.
        // The service-layer query is kept here so the permission fails before listing any jobs.
        var verified = await db.WorkersWorkerprofile
            .AnyAsync(
                profile => profile.UserId == worker.Id && profile.VerificationStatus == "verified",
                cancellationToken);
        if (!verified)
        {
            throw ApiException.Forbidden(
                "Your worker account must be verified by an administrator to access this feature.");
        }

        return Ok(await jobs.GetWorkerFeedAsync(worker, Request, cancellationToken));
    }

    [HttpGet("{id:long}/")]
    public async Task<IActionResult> Detail(long id, CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(new
        {
            success = true,
            job = await jobs.GetDetailAsync(id, user, Request, cancellationToken),
        });
    }

    [HttpPost("{id:long}/cancel/")]
    public async Task<IActionResult> Cancel(long id, CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        RequireCustomer(customer);
        return Ok(await jobs.CancelAsync(id, customer, cancellationToken));
    }

    [HttpPost("{id:long}/start/")]
    public async Task<IActionResult> Start(long id, CancellationToken cancellationToken)
    {
        var worker = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await jobs.StartAsync(id, worker, cancellationToken));
    }

    [HttpPost("{id:long}/complete/")]
    public async Task<IActionResult> Complete(long id, CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        RequireCustomer(customer);
        return Ok(await jobs.CompleteAsync(id, customer, cancellationToken));
    }

    private async Task<JobCreateInput> ReadCreateInputAsync(CancellationToken cancellationToken)
    {
        var mediaType = Request.ContentType?
            .Split(';', 2)[0]
            .Trim()
            .ToLowerInvariant();

        if (mediaType == "application/json" || mediaType?.EndsWith("+json", StringComparison.Ordinal) == true)
        {
            JobCreateJsonDto? dto;
            try
            {
                dto = await JsonSerializer.DeserializeAsync<JobCreateJsonDto>(
                    Request.Body,
                    RequestJsonOptions,
                    cancellationToken);
            }
            catch (JsonException)
            {
                throw ApiException.BadRequest("JSON parse error.");
            }

            if (dto is null)
            {
                throw ApiException.BadRequest("JSON parse error.");
            }

            var imagesWereSentAsJson = dto.Images.ValueKind is not (JsonValueKind.Undefined or JsonValueKind.Null);
            if (dto.Images.ValueKind == JsonValueKind.Array && dto.Images.GetArrayLength() == 0)
            {
                imagesWereSentAsJson = false;
            }

            var jsonNullFields = new HashSet<string>(StringComparer.Ordinal);
            AddNullField(dto.Category, "category", jsonNullFields);
            AddNullField(dto.Area, "area", jsonNullFields);
            AddNullField(dto.Title, "title", jsonNullFields);
            AddNullField(dto.Description, "description", jsonNullFields);
            AddNullField(dto.AddressText, "address_text", jsonNullFields);
            AddNullField(dto.PreferredTime, "preferred_time", jsonNullFields);
            AddNullField(dto.Images, "images", jsonNullFields);

            return new JobCreateInput(
                ReadText(dto.Category),
                ReadText(dto.Area),
                ReadText(dto.Title),
                ReadText(dto.Description),
                ReadText(dto.AddressText),
                ReadText(dto.PreferredTime),
                ReadText(dto.BudgetMin),
                ReadText(dto.BudgetMax),
                [],
                imagesWereSentAsJson,
                jsonNullFields);
        }

        if (mediaType is "multipart/form-data" or "application/x-www-form-urlencoded")
        {
            var form = await Request.ReadFormAsync(cancellationToken);
            string? Field(string key) => form[key].LastOrDefault();
            var images = form.Files
                .Where(file => string.Equals(file.Name, "images", StringComparison.Ordinal))
                .ToArray();
            return new JobCreateInput(
                Field("category"),
                Field("area"),
                Field("title"),
                Field("description"),
                Field("address_text"),
                Field("preferred_time"),
                Field("budget_min"),
                Field("budget_max"),
                images);
        }

        throw new ApiException(
            StatusCodes.Status415UnsupportedMediaType,
            "UnsupportedMediaType",
            "Unsupported media type.");
    }

    private static string? ReadText(JsonElement value) =>
        value.ValueKind switch
        {
            JsonValueKind.String => value.GetString(),
            JsonValueKind.Number => value.GetRawText(),
            JsonValueKind.Undefined or JsonValueKind.Null => null,
            _ => null,
        };

    private static void AddNullField(
        JsonElement value,
        string field,
        HashSet<string> nullFields)
    {
        if (value.ValueKind == JsonValueKind.Null)
        {
            nullFields.Add(field);
        }
    }

    private static void RequireCustomer(AccountsUser user)
    {
        if (user.Role != "customer")
        {
            throw ApiException.Forbidden("Only customer accounts are allowed to perform this action.");
        }
    }
}
