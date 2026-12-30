using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceHubApi.Auth;
using ServiceHubApi.DTOs;
using ServiceHubApi.Middleware;
using ServiceHubApi.Models.Entities;
using ServiceHubApi.Services;

namespace ServiceHubApi.Controllers;

[ApiController]
[Authorize]
[Route("api/v1")]
public sealed class WalletController(
    CurrentUserContext currentUser,
    WalletService wallets) : ControllerBase
{
    [HttpGet("wallet/")]
    public async Task<IActionResult> GetWallet(CancellationToken cancellationToken)
    {
        var worker = await RequireWorkerAsync(cancellationToken);
        return Ok(new
        {
            success = true,
            wallet = await wallets.GetWalletAsync(worker, cancellationToken),
        });
    }

    [HttpGet("wallet/top-ups/")]
    public async Task<IActionResult> GetTopUpRequests(CancellationToken cancellationToken)
    {
        var worker = await RequireWorkerAsync(cancellationToken);
        return Ok(new
        {
            success = true,
            requests = await wallets.GetTopUpRequestsAsync(worker.Id, cancellationToken),
        });
    }

    [HttpPost("wallet/top-ups/")]
    public async Task<IActionResult> CreateTopUpRequest(
        [FromForm] WalletTopUpCreateInput input,
        CancellationToken cancellationToken)
    {
        var worker = await RequireWorkerAsync(cancellationToken);
        var topUpRequest = await wallets.CreateTopUpRequestAsync(
            worker.Id,
            input.Amount,
            input.PlatformAccountId,
            input.SubmittedTxnId,
            input.ProofImage,
            cancellationToken);

        return StatusCode(StatusCodes.Status201Created, new
        {
            success = true,
            message = "Top-up request submitted for review.",
            request = WalletService.ToTopUpResponseDto(topUpRequest),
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
