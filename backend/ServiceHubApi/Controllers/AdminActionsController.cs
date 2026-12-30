using System.Globalization;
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
[Route("api/v1/admin")]
public sealed class AdminActionsController(
    CurrentUserContext currentUser,
    WorkerProfileService workerProfiles,
    PaymentService payments,
    WalletService wallets) : ControllerBase
{
    [HttpPost("workers/{profileId:long}/verify/")]
    public async Task<IActionResult> VerifyWorker(
        long profileId,
        [FromBody] AdminDecisionInput input,
        CancellationToken cancellationToken)
    {
        await RequireStaffAsync(cancellationToken);
        var profile = await workerProfiles.ReviewVerificationAsync(
            profileId,
            verify: true,
            input.Reason,
            cancellationToken);
        return Ok(new
        {
            success = true,
            action = "worker_verified",
            worker_profile_id = profile.Id,
            verification_status = profile.VerificationStatus,
        });
    }

    [HttpPost("workers/{profileId:long}/reject/")]
    public async Task<IActionResult> RejectWorker(
        long profileId,
        [FromBody] AdminDecisionInput input,
        CancellationToken cancellationToken)
    {
        await RequireStaffAsync(cancellationToken);
        var profile = await workerProfiles.ReviewVerificationAsync(
            profileId,
            verify: false,
            input.Reason,
            cancellationToken);
        return Ok(new
        {
            success = true,
            action = "worker_rejected",
            worker_profile_id = profile.Id,
            verification_status = profile.VerificationStatus,
        });
    }

    [HttpPost("payments/{paymentId:guid}/approve/")]
    public async Task<IActionResult> ApprovePayment(
        Guid paymentId,
        [FromBody] AdminDecisionInput input,
        CancellationToken cancellationToken)
    {
        var reviewer = await RequireStaffAsync(cancellationToken);
        var payment = await payments.ReviewAsAdminAsync(
            paymentId,
            reviewer,
            approve: true,
            input.Reason,
            cancellationToken);
        return Ok(new
        {
            success = true,
            action = "payment_held",
            payment_id = payment.Id,
            status = payment.Status,
        });
    }

    [HttpPost("payments/{paymentId:guid}/reject/")]
    public async Task<IActionResult> RejectPayment(
        Guid paymentId,
        [FromBody] AdminDecisionInput input,
        CancellationToken cancellationToken)
    {
        var reviewer = await RequireStaffAsync(cancellationToken);
        var payment = await payments.ReviewAsAdminAsync(
            paymentId,
            reviewer,
            approve: false,
            input.Reason,
            cancellationToken);
        return Ok(new
        {
            success = true,
            action = "payment_rejected",
            payment_id = payment.Id,
            status = payment.Status,
        });
    }

    [HttpPost("wallet/top-ups/{requestId:long}/approve/")]
    public async Task<IActionResult> ApproveTopUp(
        long requestId,
        [FromBody] AdminDecisionInput input,
        CancellationToken cancellationToken)
    {
        var reviewer = await RequireStaffAsync(cancellationToken);
        var request = await wallets.ReviewTopUpRequestAsync(
            requestId,
            reviewer.Id,
            approve: true,
            input.Reason,
            cancellationToken);
        return Ok(new
        {
            success = true,
            action = "top_up_approved",
            top_up_request_id = request.Id,
            status = request.Status,
            reviewed_at = request.ReviewedAt,
        });
    }

    [HttpPost("wallet/top-ups/{requestId:long}/reject/")]
    public async Task<IActionResult> RejectTopUp(
        long requestId,
        [FromBody] AdminDecisionInput input,
        CancellationToken cancellationToken)
    {
        var reviewer = await RequireStaffAsync(cancellationToken);
        var request = await wallets.ReviewTopUpRequestAsync(
            requestId,
            reviewer.Id,
            approve: false,
            input.Reason,
            cancellationToken);
        return Ok(new
        {
            success = true,
            action = "top_up_rejected",
            top_up_request_id = request.Id,
            status = request.Status,
            reviewed_at = request.ReviewedAt,
        });
    }

    [HttpPost("wallets/{workerId:long}/top-ups/100/")]
    public Task<IActionResult> AddOneHundredCreditTopUp(
        long workerId,
        [FromBody] AdminIdempotencyInput input,
        CancellationToken cancellationToken) =>
        ApplyWalletAdminActionAsync(
            workerId,
            100m,
            topUp: true,
            reason: null,
            input.IdempotencyKey,
            cancellationToken);

    [HttpPost("wallets/{workerId:long}/top-ups/500/")]
    public Task<IActionResult> AddFiveHundredCreditTopUp(
        long workerId,
        [FromBody] AdminIdempotencyInput input,
        CancellationToken cancellationToken) =>
        ApplyWalletAdminActionAsync(
            workerId,
            500m,
            topUp: true,
            reason: null,
            input.IdempotencyKey,
            cancellationToken);

    [HttpPost("wallets/{workerId:long}/adjustments/")]
    public Task<IActionResult> AdjustWallet(
        long workerId,
        [FromBody] AdminWalletAdjustmentInput input,
        CancellationToken cancellationToken) =>
        ApplyWalletAdminActionAsync(
            workerId,
            input.Amount,
            topUp: false,
            input.Reason,
            input.IdempotencyKey,
            cancellationToken);

    private async Task<IActionResult> ApplyWalletAdminActionAsync(
        long workerId,
        decimal amount,
        bool topUp,
        string? reason,
        string? idempotencyKey,
        CancellationToken cancellationToken)
    {
        var reviewer = await RequireStaffAsync(cancellationToken);
        var result = await wallets.ApplyAdminWalletActionAsync(
            workerId,
            reviewer.Id,
            amount,
            topUp,
            reason,
            idempotencyKey,
            cancellationToken);
        return Ok(new
        {
            success = true,
            action = topUp ? "wallet_admin_top_up" : "wallet_adjusted",
            transaction_id = result.Transaction.Id,
            type = result.Transaction.Type,
            amount = result.Transaction.Amount.ToString("0.00", CultureInfo.InvariantCulture),
            idempotency_replayed = result.Replayed,
        });
    }

    private async Task<AccountsUser> RequireStaffAsync(CancellationToken cancellationToken)
    {
        var user = await currentUser.GetRequiredAsync(cancellationToken);
        if (!user.IsStaff && !user.IsSuperuser)
        {
            throw ApiException.Forbidden("Only staff or superusers can perform admin actions.");
        }

        return user;
    }
}
