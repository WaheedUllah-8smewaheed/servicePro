using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceHubApi.Auth;
using ServiceHubApi.Middleware;
using ServiceHubApi.Services;

namespace ServiceHubApi.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/jobs")]
public sealed class ReviewsController(
    CurrentUserContext currentUser,
    ReviewsService reviews) : ControllerBase
{
    [HttpPost("{jobId:long}/review/")]
    public async Task<IActionResult> Create(
        long jobId,
        CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        if (customer.Role != "customer")
        {
            throw ApiException.Forbidden("Only customer accounts are allowed to perform this action.");
        }

        var response = await reviews.CreateForJobAsync(
            jobId,
            customer,
            Request,
            cancellationToken);
        return StatusCode(StatusCodes.Status201Created, response);
    }
}
