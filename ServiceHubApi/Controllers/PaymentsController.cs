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
public sealed class PaymentsController(
    CurrentUserContext currentUser,
    PaymentService payments) : ControllerBase
{
    [HttpGet("payments/methods/")]
    public IActionResult GetMethods() => Ok(payments.GetPaymentMethods());

    [HttpGet("payments/platform-accounts/")]
    public async Task<IActionResult> GetPlatformAccounts(
        [FromQuery] string? method,
        CancellationToken cancellationToken) =>
        Ok(await payments.GetPlatformAccountsAsync(method, cancellationToken));

    [HttpPost("jobs/{jobId:long}/pay/")]
    public async Task<IActionResult> InitiateForJob(
        long jobId,
        [FromBody] PaymentInitiateInput? input,
        CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        RequireCustomer(customer);
        var result = await payments.InitiateForJobAsync(
            jobId,
            customer,
            input,
            cancellationToken);

        return StatusCode(StatusCodes.Status201Created, result);
    }

    [HttpPost("payments/{id:guid}/submit-proof/")]
    [Consumes("multipart/form-data", "application/x-www-form-urlencoded", "application/json")]
    public async Task<IActionResult> SubmitProof(
        Guid id,
        [FromForm] PaymentProofSubmitInput input,
        CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        RequireCustomer(customer);
        return Ok(await payments.SubmitProofAsync(
            id,
            customer,
            input.ProofImage,
            input.SubmittedTxnId,
            Request,
            cancellationToken));
    }

    [HttpGet("payments/{id:guid}/")]
    public async Task<IActionResult> GetPayment(Guid id, CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await payments.GetPaymentAsync(id, user, Request, cancellationToken));
    }

    [HttpGet("payments/mine/")]
    public async Task<IActionResult> GetMine(CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await payments.GetMineAsync(user, Request, cancellationToken));
    }

    [HttpPost("payments/{id:guid}/cancel/")]
    public async Task<IActionResult> Cancel(
        Guid id,
        [FromBody] PaymentCancelInput? input,
        CancellationToken cancellationToken)
    {
        var customer = await currentUser.GetRequiredAsync(cancellationToken);
        RequireCustomer(customer);
        return Ok(await payments.CancelAsync(
            id,
            customer,
            input?.Reason,
            Request,
            cancellationToken));
    }

    [HttpPost("jobs/{jobId:long}/cash/worker-confirm/")]
    public async Task<IActionResult> ConfirmCashAsWorker(
        long jobId,
        CancellationToken cancellationToken)
    {
        var worker = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await payments.ConfirmCashForWorkerAsync(
            jobId,
            worker,
            Request,
            cancellationToken));
    }

    [HttpPost("payments/{id:guid}/dev/approve/")]
    public async Task<IActionResult> DevApprove(Guid id, CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await payments.DevApproveAsync(id, user, Request, cancellationToken));
    }

    [HttpPost("payments/{id:guid}/dev/fail/")]
    public async Task<IActionResult> DevFail(
        Guid id,
        [FromBody] DevPaymentFailInput? input,
        CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        return Ok(await payments.DevFailAsync(
            id,
            user,
            input?.Reason,
            Request,
            cancellationToken));
    }

    private static void RequireCustomer(AccountsUser user)
    {
        if (user.Role != "customer")
        {
            throw ApiException.Forbidden("Only customer accounts are allowed to perform this action.");
        }
    }
}
