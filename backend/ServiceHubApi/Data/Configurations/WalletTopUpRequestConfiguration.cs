using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Data.Configurations;

public sealed class WalletTopUpRequestConfiguration : IEntityTypeConfiguration<WalletTopUpRequest>
{
    public void Configure(EntityTypeBuilder<WalletTopUpRequest> entity)
    {
        entity.HasKey(request => request.Id)
            .HasName("wallet_wallettopuprequest_pkey");

        entity.ToTable("wallet_wallettopuprequest");

        entity.HasIndex(request => request.CreatedAt)
            .HasDatabaseName("wallet_wallettopuprequest_created_at_992cd633");
        entity.HasIndex(request => request.PlatformAccountId)
            .HasDatabaseName("wallet_wallettopupre_platform_account_id_ef80940e");
        entity.HasIndex(request => request.ReviewedById)
            .HasDatabaseName("wallet_wallettopupre_reviewed_by_id_fe36891d");
        entity.HasIndex(request => request.Status)
            .HasDatabaseName("wallet_wallettopuprequest_status_5c88971d");
        entity.HasIndex(request => request.Status)
            .HasDatabaseName("wallet_wallettopuprequest_status_5c88971d_like")
            .HasOperators(new[] { "varchar_pattern_ops" });
        entity.HasIndex(request => request.WalletId)
            .HasDatabaseName("wallet_wallettopuprequest_wallet_id_f814f475");
        entity.HasIndex(request => new { request.PlatformAccountId, request.SubmittedTxnId })
            .IsUnique()
            .HasDatabaseName("wallet_topup_account_txn_unique");

        entity.Property(request => request.Id)
            .HasColumnName("id")
            .ValueGeneratedOnAdd();
        entity.Property(request => request.AccountIdentifier)
            .HasMaxLength(100)
            .HasColumnName("account_identifier");
        entity.Property(request => request.AccountTitle)
            .HasMaxLength(120)
            .HasColumnName("account_title");
        entity.Property(request => request.Amount)
            .HasPrecision(12, 2)
            .HasColumnName("amount");
        entity.Property(request => request.CreatedAt)
            .HasColumnName("created_at");
        entity.Property(request => request.Method)
            .HasMaxLength(25)
            .HasColumnName("method");
        entity.Property(request => request.PlatformAccountId)
            .HasColumnName("platform_account_id");
        entity.Property(request => request.ProofImage)
            .HasMaxLength(100)
            .HasColumnName("proof_image");
        entity.Property(request => request.ReviewedAt)
            .HasColumnName("reviewed_at");
        entity.Property(request => request.ReviewedById)
            .HasColumnName("reviewed_by_id");
        entity.Property(request => request.ReviewNote)
            .HasColumnName("review_note");
        entity.Property(request => request.Status)
            .HasMaxLength(20)
            .HasColumnName("status");
        entity.Property(request => request.SubmittedTxnId)
            .HasMaxLength(100)
            .HasColumnName("submitted_txn_id");
        entity.Property(request => request.WalletId)
            .HasColumnName("wallet_id");

        entity.HasOne<PaymentsPlatformaccount>()
            .WithMany()
            .HasForeignKey(request => request.PlatformAccountId)
            .OnDelete(DeleteBehavior.NoAction)
            .HasConstraintName(
                "wallet_wallettopupre_platform_account_id_ef80940e_fk_payments_");

        entity.HasOne<AccountsUser>()
            .WithMany()
            .HasForeignKey(request => request.ReviewedById)
            .OnDelete(DeleteBehavior.ClientSetNull)
            .HasConstraintName(
                "wallet_wallettopupre_reviewed_by_id_fe36891d_fk_accounts_");

        entity.HasOne<WalletWallet>()
            .WithMany()
            .HasForeignKey(request => request.WalletId)
            .OnDelete(DeleteBehavior.ClientCascade)
            .HasConstraintName(
                "wallet_wallettopupre_wallet_id_f814f475_fk_wallet_wa");
    }
}
