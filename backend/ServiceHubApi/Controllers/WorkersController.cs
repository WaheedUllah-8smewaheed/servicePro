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
[Route("api/v1")]
public sealed class WorkersController(
    ServiceHubDbContext db,
    CurrentUserContext currentUser,
    WorkerProfileService profiles,
    MediaStorageService media) : ControllerBase
{
    [AllowAnonymous]
    [HttpGet("categories/")]
    public async Task<IActionResult> Categories(CancellationToken cancellationToken)
    {
        var categories = await db.WorkersCategory
            .Where(category => category.IsActive)
            .OrderBy(category => category.Name)
            .ToListAsync(cancellationToken);
        return Ok(categories.Select(category =>
            WorkerDtoMapper.ToCategory(category, media, Request, absoluteIconUrl: true)));
    }

    [AllowAnonymous]
    [HttpGet("areas/")]
    public async Task<IActionResult> Areas([FromQuery] string? city, CancellationToken cancellationToken)
    {
        var query = db.WorkersArea.Where(area => area.IsActive);
        if (!string.IsNullOrWhiteSpace(city))
        {
            var exactCityPattern = city.Trim()
                .Replace("!", "!!", StringComparison.Ordinal)
                .Replace("%", "!%", StringComparison.Ordinal)
                .Replace("_", "!_", StringComparison.Ordinal);
            query = query.Where(area => EF.Functions.ILike(area.City, exactCityPattern, "!"));
        }

        var areas = await query
            .OrderBy(area => area.City)
            .ThenBy(area => area.Name)
            .ToListAsync(cancellationToken);
        return Ok(areas.Select(WorkerDtoMapper.ToArea));
    }

    [Authorize]
    [HttpGet("workers/me/profile/")]
    public async Task<IActionResult> GetMyProfile(CancellationToken cancellationToken)
    {
        var user = await RequireWorkerAsync(cancellationToken);
        var profile = await profiles.GetOrCreateAsync(user.Id, cancellationToken);
        return Ok(new { success = true, profile = await profiles.ToOwnerResponseAsync(profile, cancellationToken) });
    }

    [Authorize]
    [HttpPatch("workers/me/profile/")]
    [Consumes("application/json")]
    public async Task<IActionResult> UpdateMyProfileJson(
        [FromBody] WorkerProfileJsonUpdateDto request,
        CancellationToken cancellationToken)
    {
        return await UpdateMyProfileAsync(
            request,
            null,
            null,
            null,
            null,
            cancellationToken);
    }

    [Authorize]
    [HttpPatch("workers/me/profile/")]
    [Consumes("multipart/form-data", "application/x-www-form-urlencoded")]
    public async Task<IActionResult> UpdateMyProfileForm(
        [FromForm] WorkerProfileFormUpdateDto request,
        CancellationToken cancellationToken)
    {
        return await UpdateMyProfileAsync(
            request,
            request.ProfilePhoto,
            request.BusinessPhoto,
            request.CnicFront,
            request.CnicBack,
            cancellationToken);
    }

    [AllowAnonymous]
    [HttpGet("workers/{pk:long}/")]
    public async Task<IActionResult> PublicWorker(long pk, CancellationToken cancellationToken)
    {
        var profile = await db.WorkersWorkerprofile
            .SingleOrDefaultAsync(item => item.UserId == pk, cancellationToken)
            ?? await db.WorkersWorkerprofile
                .SingleOrDefaultAsync(item => item.Id == pk, cancellationToken);
        if (profile is null)
        {
            throw ApiException.NotFound();
        }

        return Ok(new
        {
            success = true,
            worker = await profiles.ToPublicResponseAsync(profile, cancellationToken),
        });
    }

    private async Task<IActionResult> UpdateMyProfileAsync(
        WorkerProfileUpdateFieldsDto request,
        IFormFile? profilePhoto,
        IFormFile? businessPhoto,
        IFormFile? cnicFront,
        IFormFile? cnicBack,
        CancellationToken cancellationToken)
    {
        var user = await RequireWorkerAsync(cancellationToken);
        var profile = await profiles.GetOrCreateAsync(user.Id, cancellationToken);
        var updated = await profiles.UpdateAsync(
            profile,
            request,
            profilePhoto,
            businessPhoto,
            cnicFront,
            cnicBack,
            cancellationToken);

        return Ok(new
        {
            success = true,
            message = "Profile updated successfully.",
            profile = updated,
        });
    }

    private async Task<AccountsUser> RequireWorkerAsync(CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        if (user.Role != "worker")
        {
            throw ApiException.Forbidden("Only worker accounts are allowed to perform this action.");
        }

        return user;
    }
}
