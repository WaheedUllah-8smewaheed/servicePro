using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceHubApi.Auth;
using ServiceHubApi.Services;

namespace ServiceHubApi.Controllers;

[ApiController]
[Authorize]
[Route("api/v1")]
public sealed class OffersController(
    CurrentUserContext currentUser,
    OffersService offers) : ControllerBase
{
    [HttpGet("jobs/{jobId:long}/offers/")]
    public async Task<IActionResult> GetJobOffers(long jobId, CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await offers.GetJobOffersAsync(jobId, user, Request, cancellationToken));
    }

    [HttpPost("jobs/{jobId:long}/offers/")]
    public async Task<IActionResult> Create(
        long jobId,
        CancellationToken cancellationToken)
    {
        var worker = await currentUser.GetRequiredAsync(cancellationToken);
        return StatusCode(
            StatusCodes.Status201Created,
            await offers.CreateAsync(jobId, worker, Request, cancellationToken));
    }

    [HttpPost("offers/{offerId:long}/accept/")]
    public async Task<IActionResult> Accept(long offerId, CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await offers.AcceptAsync(offerId, customer, cancellationToken));
    }

    [HttpPost("offers/{offerId:long}/withdraw/")]
    public async Task<IActionResult> Withdraw(long offerId, CancellationToken cancellationToken)
    {
        var worker = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await offers.WithdrawAsync(offerId, worker, cancellationToken));
    }

    [HttpGet("offers/mine/")]
    public async Task<IActionResult> Mine(CancellationToken cancellationToken)
    {
        var worker = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await offers.GetMyOffersAsync(worker, Request, cancellationToken));
    }
}
