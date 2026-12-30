using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Data;

public partial class ServiceHubDbContext : DbContext
{
    public ServiceHubDbContext(DbContextOptions<ServiceHubDbContext> options)
        : base(options)
    {
    }

    public virtual DbSet<AccountsOtpcode> AccountsOtpcode { get; set; }

    public virtual DbSet<AccountsUser> AccountsUser { get; set; }

    public virtual DbSet<JobsJob> JobsJob { get; set; }

    public virtual DbSet<JobsJobimage> JobsJobimage { get; set; }

    public virtual DbSet<OffersOffer> OffersOffer { get; set; }

    public virtual DbSet<PaymentsPayment> PaymentsPayment { get; set; }

    public virtual DbSet<PaymentsPaymentevent> PaymentsPaymentevent { get; set; }

    public virtual DbSet<PaymentsPlatformaccount> PaymentsPlatformaccount { get; set; }

    public virtual DbSet<ReviewsReview> ReviewsReview { get; set; }

    public virtual DbSet<WalletTransaction> WalletTransaction { get; set; }

    public virtual DbSet<WalletWallet> WalletWallet { get; set; }

    public virtual DbSet<WalletTopUpRequest> WalletTopUpRequests { get; set; }

    public virtual DbSet<WorkersArea> WorkersArea { get; set; }

    public virtual DbSet<WorkersCategory> WorkersCategory { get; set; }

    public virtual DbSet<WorkersWorkerprofile> WorkersWorkerprofile { get; set; }

    public virtual DbSet<WorkersWorkerprofileAreas> WorkersWorkerprofileAreas { get; set; }

    public virtual DbSet<WorkersWorkerprofileCategories> WorkersWorkerprofileCategories { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<AccountsOtpcode>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("accounts_otpcode_pkey");

            entity.ToTable("accounts_otpcode", table =>
                table.HasCheckConstraint("accounts_otpcode_attempts_check", "\"attempts\" >= 0"));

            entity.HasIndex(e => e.Phone, "accounts_otpcode_phone_43bd158b");

            entity.HasIndex(e => e.Phone, "accounts_otpcode_phone_43bd158b_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Attempts).HasColumnName("attempts");
            entity.Property(e => e.Code)
                .HasMaxLength(10)
                .HasColumnName("code");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.ExpiresAt).HasColumnName("expires_at");
            entity.Property(e => e.IsUsed).HasColumnName("is_used");
            entity.Property(e => e.Phone)
                .HasMaxLength(20)
                .HasColumnName("phone");
        });

        modelBuilder.Entity<AccountsUser>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("accounts_user_pkey");

            entity.ToTable("accounts_user");

            entity.HasIndex(e => e.Phone, "accounts_user_phone_c603acdd_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => e.Phone, "accounts_user_phone_key").IsUnique();

            entity.HasIndex(e => e.Email, "accounts_user_email_key").IsUnique();

            entity.HasIndex(e => e.Role, "accounts_user_role_57e97df0");

            entity.HasIndex(e => e.Role, "accounts_user_role_57e97df0_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.Email)
                .HasMaxLength(254)
                .HasColumnName("email");
            entity.Property(e => e.IsActive).HasColumnName("is_active");
            entity.Property(e => e.IsStaff).HasColumnName("is_staff");
            entity.Property(e => e.IsSuperuser).HasColumnName("is_superuser");
            entity.Property(e => e.LastLogin).HasColumnName("last_login");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .HasColumnName("name");
            entity.Property(e => e.Password)
                .HasMaxLength(128)
                .HasColumnName("password");
            entity.Property(e => e.Phone)
                .HasMaxLength(20)
                .HasColumnName("phone");
            entity.Property(e => e.Role)
                .HasMaxLength(20)
                .HasColumnName("role");
        });

        modelBuilder.Entity<JobsJob>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("jobs_job_pkey");

            entity.ToTable("jobs_job");

            entity.HasIndex(e => e.AcceptedOfferId, "jobs_job_accepted_offer_id_801246d4");

            entity.HasIndex(e => e.AreaId, "jobs_job_area_id_56425ade");

            entity.HasIndex(e => e.CategoryId, "jobs_job_category_id_fd8331ed");

            entity.HasIndex(e => e.CreatedAt, "jobs_job_created_at_45317293");

            entity.HasIndex(e => e.CustomerId, "jobs_job_customer_id_9e3fb186");

            entity.HasIndex(e => e.Status, "jobs_job_status_383f1641");

            entity.HasIndex(e => e.Status, "jobs_job_status_383f1641_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.AcceptedOfferId).HasColumnName("accepted_offer_id");
            entity.Property(e => e.AddressText).HasColumnName("address_text");
            entity.Property(e => e.AreaId).HasColumnName("area_id");
            entity.Property(e => e.BudgetMax)
                .HasPrecision(10, 2)
                .HasColumnName("budget_max");
            entity.Property(e => e.BudgetMin)
                .HasPrecision(10, 2)
                .HasColumnName("budget_min");
            entity.Property(e => e.CategoryId).HasColumnName("category_id");
            entity.Property(e => e.CompletedAt).HasColumnName("completed_at");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.CustomerId).HasColumnName("customer_id");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.PreferredTime)
                .HasMaxLength(150)
                .HasColumnName("preferred_time");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .HasColumnName("status");
            entity.Property(e => e.Title)
                .HasMaxLength(200)
                .HasColumnName("title");
            entity.Property(e => e.UpdatedAt).HasColumnName("updated_at");

            entity.HasOne(d => d.AcceptedOffer).WithMany(p => p.JobsJob)
                .HasForeignKey(d => d.AcceptedOfferId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("jobs_job_accepted_offer_id_801246d4_fk_offers_offer_id");

            entity.HasOne(d => d.Area).WithMany(p => p.JobsJob)
                .HasForeignKey(d => d.AreaId)
                .OnDelete(DeleteBehavior.NoAction)
                .HasConstraintName("jobs_job_area_id_56425ade_fk_workers_area_id");

            entity.HasOne(d => d.Category).WithMany(p => p.JobsJob)
                .HasForeignKey(d => d.CategoryId)
                .OnDelete(DeleteBehavior.NoAction)
                .HasConstraintName("jobs_job_category_id_fd8331ed_fk_workers_category_id");

            entity.HasOne(d => d.Customer).WithMany(p => p.JobsJob)
                .HasForeignKey(d => d.CustomerId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("jobs_job_customer_id_9e3fb186_fk_accounts_user_id");
        });

        modelBuilder.Entity<JobsJobimage>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("jobs_jobimage_pkey");

            entity.ToTable("jobs_jobimage");

            entity.HasIndex(e => e.JobId, "jobs_jobimage_job_id_dc79519f");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Image)
                .HasMaxLength(100)
                .HasColumnName("image");
            entity.Property(e => e.JobId).HasColumnName("job_id");
            entity.Property(e => e.UploadedAt).HasColumnName("uploaded_at");

            entity.HasOne(d => d.Job).WithMany(p => p.JobsJobimage)
                .HasForeignKey(d => d.JobId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("jobs_jobimage_job_id_dc79519f_fk_jobs_job_id");
        });

        modelBuilder.Entity<OffersOffer>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("offers_offer_pkey");

            entity.ToTable("offers_offer");

            entity.HasIndex(e => e.CreatedAt, "offers_offer_created_at_3846f31b");

            entity.HasIndex(e => e.JobId, "offers_offer_job_id_cdbca2cd");

            entity.HasIndex(e => new { e.JobId, e.WorkerId }, "offers_offer_job_id_worker_id_5949ba5c_uniq").IsUnique();

            entity.HasIndex(e => e.Status, "offers_offer_status_542e337e");

            entity.HasIndex(e => e.Status, "offers_offer_status_542e337e_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => e.WorkerId, "offers_offer_worker_id_9e87e55d");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.EtaText)
                .HasMaxLength(100)
                .HasColumnName("eta_text");
            entity.Property(e => e.JobId).HasColumnName("job_id");
            entity.Property(e => e.Message).HasColumnName("message");
            entity.Property(e => e.Price)
                .HasPrecision(10, 2)
                .HasColumnName("price");
            entity.Property(e => e.Status)
                .HasMaxLength(20)
                .HasColumnName("status");
            entity.Property(e => e.WorkerId).HasColumnName("worker_id");

            entity.HasOne(d => d.Job).WithMany(p => p.OffersOffer)
                .HasForeignKey(d => d.JobId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("offers_offer_job_id_cdbca2cd_fk_jobs_job_id");

            entity.HasOne(d => d.Worker).WithMany(p => p.OffersOffer)
                .HasForeignKey(d => d.WorkerId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("offers_offer_worker_id_9e87e55d_fk_accounts_user_id");
        });

        modelBuilder.Entity<PaymentsPayment>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("payments_payment_pkey");

            entity.ToTable("payments_payment");

            entity.HasIndex(e => e.CreatedAt, "payments_payment_created_at_149046d5");

            entity.HasIndex(e => e.CustomerId, "payments_payment_customer_id_8b4d6141");

            entity.HasIndex(e => e.JobId, "payments_payment_job_id_08318cb9");

            entity.HasIndex(e => e.Method, "payments_payment_method_67b28e8a");

            entity.HasIndex(e => e.Method, "payments_payment_method_67b28e8a_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => e.OfferId, "payments_payment_offer_id_4ab609dd");

            entity.HasIndex(e => e.ReferenceCode, "payments_payment_reference_code_742f8d58_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => e.ReferenceCode, "payments_payment_reference_code_key").IsUnique();

            entity.HasIndex(e => e.Status, "payments_payment_status_fc8cbda2");

            entity.HasIndex(e => e.Status, "payments_payment_status_fc8cbda2_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => e.WorkerId, "payments_payment_worker_id_ea95d5f8");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Amount)
                .HasPrecision(12, 2)
                .HasColumnName("amount");
            entity.Property(e => e.CashCustomerConfirmed).HasColumnName("cash_customer_confirmed");
            entity.Property(e => e.CashWorkerConfirmed).HasColumnName("cash_worker_confirmed");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.CustomerId).HasColumnName("customer_id");
            entity.Property(e => e.FailureReason).HasColumnName("failure_reason");
            entity.Property(e => e.HeldAt).HasColumnName("held_at");
            entity.Property(e => e.JobId).HasColumnName("job_id");
            entity.Property(e => e.Method)
                .HasMaxLength(25)
                .HasColumnName("method");
            entity.Property(e => e.OfferId).HasColumnName("offer_id");
            entity.Property(e => e.PayerAccount)
                .HasMaxLength(32)
                .HasColumnName("payer_account");
            entity.Property(e => e.PlatformFee)
                .HasPrecision(12, 2)
                .HasColumnName("platform_fee");
            entity.Property(e => e.ProofImage)
                .HasMaxLength(100)
                .HasColumnName("proof_image");
            entity.Property(e => e.ProviderTxnId)
                .HasMaxLength(100)
                .HasColumnName("provider_txn_id");
            entity.Property(e => e.ReadyAt).HasColumnName("ready_at");
            entity.Property(e => e.ReferenceCode)
                .HasMaxLength(20)
                .HasColumnName("reference_code");
            entity.Property(e => e.RefundedAt).HasColumnName("refunded_at");
            entity.Property(e => e.ReleasedAt).HasColumnName("released_at");
            entity.Property(e => e.SimulationOutcome)
                .HasMaxLength(40)
                .HasColumnName("simulation_outcome");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .HasColumnName("status");
            entity.Property(e => e.SubmittedTxnId)
                .HasMaxLength(100)
                .HasColumnName("submitted_txn_id");
            entity.Property(e => e.UpdatedAt).HasColumnName("updated_at");
            entity.Property(e => e.WorkerId).HasColumnName("worker_id");
            entity.Property(e => e.WorkerPayout)
                .HasPrecision(12, 2)
                .HasColumnName("worker_payout");

            entity.HasOne(d => d.Customer).WithMany(p => p.PaymentsPaymentCustomer)
                .HasForeignKey(d => d.CustomerId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("payments_payment_customer_id_8b4d6141_fk_accounts_user_id");

            entity.HasOne(d => d.Job).WithMany(p => p.PaymentsPayment)
                .HasForeignKey(d => d.JobId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("payments_payment_job_id_08318cb9_fk_jobs_job_id");

            entity.HasOne(d => d.Offer).WithMany(p => p.PaymentsPayment)
                .HasForeignKey(d => d.OfferId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("payments_payment_offer_id_4ab609dd_fk_offers_offer_id");

            entity.HasOne(d => d.Worker).WithMany(p => p.PaymentsPaymentWorker)
                .HasForeignKey(d => d.WorkerId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("payments_payment_worker_id_ea95d5f8_fk_accounts_user_id");
        });

        modelBuilder.Entity<PaymentsPaymentevent>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("payments_paymentevent_pkey");

            entity.ToTable("payments_paymentevent");

            entity.HasIndex(e => e.CreatedAt, "payments_paymentevent_created_at_d13851bc");

            entity.HasIndex(e => e.PaymentId, "payments_paymentevent_payment_id_1fde19d5");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Actor)
                .HasMaxLength(120)
                .HasColumnName("actor");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.FromStatus)
                .HasMaxLength(30)
                .HasColumnName("from_status");
            entity.Property(e => e.Note).HasColumnName("note");
            entity.Property(e => e.PaymentId).HasColumnName("payment_id");
            entity.Property(e => e.ToStatus)
                .HasMaxLength(30)
                .HasColumnName("to_status");

            entity.HasOne(d => d.Payment).WithMany(p => p.PaymentsPaymentevent)
                .HasForeignKey(d => d.PaymentId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("payments_paymenteven_payment_id_1fde19d5_fk_payments_");
        });

        modelBuilder.Entity<PaymentsPlatformaccount>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("payments_platformaccount_pkey");

            entity.ToTable("payments_platformaccount");

            entity.HasIndex(e => e.IsActive, "payments_platformaccount_is_active_fd651b1c");

            entity.HasIndex(e => e.Method, "payments_platformaccount_method_e9ae522a");

            entity.HasIndex(e => e.Method, "payments_platformaccount_method_e9ae522a_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.AccountIdentifier)
                .HasMaxLength(100)
                .HasColumnName("account_identifier");
            entity.Property(e => e.AccountTitle)
                .HasMaxLength(120)
                .HasColumnName("account_title");
            entity.Property(e => e.BankName)
                .HasMaxLength(120)
                .HasColumnName("bank_name");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.Instructions).HasColumnName("instructions");
            entity.Property(e => e.IsActive).HasColumnName("is_active");
            entity.Property(e => e.Method)
                .HasMaxLength(25)
                .HasColumnName("method");
            entity.Property(e => e.UpdatedAt).HasColumnName("updated_at");
        });

        modelBuilder.Entity<ReviewsReview>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("reviews_review_pkey");

            entity.ToTable("reviews_review", table =>
                table.HasCheckConstraint("reviews_review_rating_check", "\"rating\" >= 0"));

            entity.HasIndex(e => e.JobId, "reviews_review_job_id_key").IsUnique();

            entity.HasIndex(e => e.ReviewerId, "reviews_review_reviewer_id_29fc8a19");

            entity.HasIndex(e => e.WorkerId, "reviews_review_worker_id_4b7a6bb2");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Comment).HasColumnName("comment");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.JobId).HasColumnName("job_id");
            entity.Property(e => e.Rating).HasColumnName("rating");
            entity.Property(e => e.ReviewerId).HasColumnName("reviewer_id");
            entity.Property(e => e.WorkerId).HasColumnName("worker_id");

            entity.HasOne(d => d.Job).WithOne(p => p.ReviewsReview)
                .HasForeignKey<ReviewsReview>(d => d.JobId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("reviews_review_job_id_72401127_fk_jobs_job_id");

            entity.HasOne(d => d.Reviewer).WithMany(p => p.ReviewsReviewReviewer)
                .HasForeignKey(d => d.ReviewerId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("reviews_review_reviewer_id_29fc8a19_fk_accounts_user_id");

            entity.HasOne(d => d.Worker).WithMany(p => p.ReviewsReviewWorker)
                .HasForeignKey(d => d.WorkerId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("reviews_review_worker_id_4b7a6bb2_fk_accounts_user_id");
        });

        modelBuilder.Entity<WalletTransaction>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("wallet_transaction_pkey");

            entity.ToTable("wallet_transaction");

            entity.HasIndex(e => e.CreatedAt, "wallet_transaction_created_at_ca67b7e6");

            entity.HasIndex(e => e.Type, "wallet_transaction_type_40ed8165");

            entity.HasIndex(e => e.Type, "wallet_transaction_type_40ed8165_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => e.WalletId, "wallet_transaction_wallet_id_a0ff1b17");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Amount)
                .HasPrecision(12, 2)
                .HasColumnName("amount");
            entity.Property(e => e.BalanceAfter)
                .HasPrecision(12, 2)
                .HasColumnName("balance_after");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");
            entity.Property(e => e.Note).HasColumnName("note");
            entity.Property(e => e.Reference)
                .HasMaxLength(100)
                .HasColumnName("reference");
            entity.Property(e => e.Type)
                .HasMaxLength(20)
                .HasColumnName("type");
            entity.Property(e => e.WalletId).HasColumnName("wallet_id");

            entity.HasOne(d => d.Wallet).WithMany(p => p.WalletTransaction)
                .HasForeignKey(d => d.WalletId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("wallet_transaction_wallet_id_a0ff1b17_fk_wallet_wallet_id");
        });

        modelBuilder.Entity<WalletWallet>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("wallet_wallet_pkey");

            entity.ToTable("wallet_wallet");

            entity.HasIndex(e => e.WorkerId, "wallet_wallet_worker_id_key").IsUnique();

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Balance)
                .HasPrecision(12, 2)
                .HasColumnName("balance");
            entity.Property(e => e.WorkerId).HasColumnName("worker_id");

            entity.HasOne(d => d.Worker).WithOne(p => p.WalletWallet)
                .HasForeignKey<WalletWallet>(d => d.WorkerId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("wallet_wallet_worker_id_cd8498d4_fk_accounts_user_id");
        });

        modelBuilder.Entity<WorkersArea>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("workers_area_pkey");

            entity.ToTable("workers_area");

            entity.HasIndex(e => e.City, "workers_area_city_6a6d3eae");

            entity.HasIndex(e => e.City, "workers_area_city_6a6d3eae_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => new { e.City, e.Name }, "workers_area_city_name_c5c8b1d6_uniq").IsUnique();

            entity.HasIndex(e => e.IsActive, "workers_area_is_active_d1df2f12");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.City)
                .HasMaxLength(100)
                .HasColumnName("city");
            entity.Property(e => e.IsActive).HasColumnName("is_active");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .HasColumnName("name");
        });

        modelBuilder.Entity<WorkersCategory>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("workers_category_pkey");

            entity.ToTable("workers_category");

            entity.HasIndex(e => e.IsActive, "workers_category_is_active_fcdd3525");

            entity.HasIndex(e => e.Slug, "workers_category_slug_b5a28631_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => e.Slug, "workers_category_slug_key").IsUnique();

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Icon)
                .HasMaxLength(100)
                .HasColumnName("icon");
            entity.Property(e => e.IsActive).HasColumnName("is_active");
            entity.Property(e => e.Name)
                .HasMaxLength(100)
                .HasColumnName("name");
            entity.Property(e => e.NameUr)
                .HasMaxLength(100)
                .HasColumnName("name_ur");
            entity.Property(e => e.Slug)
                .HasMaxLength(120)
                .HasColumnName("slug");
        });

  

        modelBuilder.Entity<WorkersWorkerprofile>(entity =>
        {

                  entity.Property(e => e.BusinessPhoto)
         .HasMaxLength(100)
         .HasColumnName("business_photo");
            entity.HasKey(e => e.Id).HasName("workers_workerprofile_pkey");

            entity.ToTable("workers_workerprofile", table =>
            {
                table.HasCheckConstraint("workers_workerprofile_experience_years_check", "\"experience_years\" >= 0");
                table.HasCheckConstraint("workers_workerprofile_rating_count_check", "\"rating_count\" >= 0");
                table.HasCheckConstraint("workers_workerprofile_jobs_completed_check", "\"jobs_completed\" >= 0");
            });

            entity.HasIndex(e => e.IsAvailable, "workers_workerprofile_is_available_4f786e50");

            entity.HasIndex(e => e.Tier, "workers_workerprofile_tier_432f5ebd");

            entity.HasIndex(e => e.Tier, "workers_workerprofile_tier_432f5ebd_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.HasIndex(e => e.UserId, "workers_workerprofile_user_id_key").IsUnique();

            entity.HasIndex(e => e.VerificationStatus, "workers_workerprofile_verification_status_9410f9bc");

            entity.HasIndex(e => e.VerificationStatus, "workers_workerprofile_verification_status_9410f9bc_like").HasOperators(new[] { "varchar_pattern_ops" });

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Bio).HasColumnName("bio");
            entity.Property(e => e.CnicBack)
                .HasMaxLength(100)
                .HasColumnName("cnic_back");
            entity.Property(e => e.CnicFront)
                .HasMaxLength(100)
                .HasColumnName("cnic_front");
            entity.Property(e => e.CnicNumber)
                .HasMaxLength(20)
                .HasColumnName("cnic_number");
            entity.Property(e => e.ExperienceYears).HasColumnName("experience_years");
            entity.Property(e => e.IsAvailable).HasColumnName("is_available");
            entity.Property(e => e.JobsCompleted).HasColumnName("jobs_completed");
            entity.Property(e => e.ProfilePhoto)
                .HasMaxLength(100)
                .HasColumnName("profile_photo");
            entity.Property(e => e.RatingAvg)
                .HasPrecision(3, 2)
                .HasColumnName("rating_avg");
            entity.Property(e => e.RatingCount).HasColumnName("rating_count");
            entity.Property(e => e.RejectionReason).HasColumnName("rejection_reason");
            entity.Property(e => e.Selfie)
                .HasMaxLength(100)
                .HasColumnName("selfie");
            entity.Property(e => e.Tier)
                .HasMaxLength(20)
                .HasColumnName("tier");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.VerificationStatus)
                .HasMaxLength(20)
                .HasColumnName("verification_status");

            entity.HasOne(d => d.User).WithOne(p => p.WorkersWorkerprofile)
                .HasForeignKey<WorkersWorkerprofile>(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("workers_workerprofile_user_id_9d3f13b8_fk_accounts_user_id");
        });

        modelBuilder.Entity<WorkersWorkerprofileAreas>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("workers_workerprofile_areas_pkey");

            entity.ToTable("workers_workerprofile_areas");

            entity.HasIndex(e => new { e.WorkerprofileId, e.AreaId }, "workers_workerprofile_ar_workerprofile_id_area_id_2ed6f889_uniq").IsUnique();

            entity.HasIndex(e => e.AreaId, "workers_workerprofile_areas_area_id_7e1a3eaf");

            entity.HasIndex(e => e.WorkerprofileId, "workers_workerprofile_areas_workerprofile_id_754bc10d");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.AreaId).HasColumnName("area_id");
            entity.Property(e => e.WorkerprofileId).HasColumnName("workerprofile_id");

            entity.HasOne(d => d.Area).WithMany(p => p.WorkersWorkerprofileAreas)
                .HasForeignKey(d => d.AreaId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("workers_workerprofile_areas_area_id_7e1a3eaf_fk_workers_area_id");

            entity.HasOne(d => d.Workerprofile).WithMany(p => p.WorkersWorkerprofileAreas)
                .HasForeignKey(d => d.WorkerprofileId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("workers_workerprofil_workerprofile_id_754bc10d_fk_workers_w");
        });

        modelBuilder.Entity<WorkersWorkerprofileCategories>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("workers_workerprofile_categories_pkey");

            entity.ToTable("workers_workerprofile_categories");

            entity.HasIndex(e => new { e.WorkerprofileId, e.CategoryId }, "workers_workerprofile_ca_workerprofile_id_categor_1235b3a2_uniq").IsUnique();

            entity.HasIndex(e => e.CategoryId, "workers_workerprofile_categories_category_id_e4b6dbee");

            entity.HasIndex(e => e.WorkerprofileId, "workers_workerprofile_categories_workerprofile_id_5a77f619");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.CategoryId).HasColumnName("category_id");
            entity.Property(e => e.WorkerprofileId).HasColumnName("workerprofile_id");

            entity.HasOne(d => d.Category).WithMany(p => p.WorkersWorkerprofileCategories)
                .HasForeignKey(d => d.CategoryId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("workers_workerprofil_category_id_e4b6dbee_fk_workers_c");

            entity.HasOne(d => d.Workerprofile).WithMany(p => p.WorkersWorkerprofileCategories)
                .HasForeignKey(d => d.WorkerprofileId)
                .OnDelete(DeleteBehavior.ClientCascade)
                .HasConstraintName("workers_workerprofil_workerprofile_id_5a77f619_fk_workers_w");
        });

        modelBuilder.ApplyConfigurationsFromAssembly(typeof(ServiceHubDbContext).Assembly);
        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
