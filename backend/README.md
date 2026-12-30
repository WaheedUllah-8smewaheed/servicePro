# ASP.NET Core API

Use the .NET 10 SDK. The solution contains the HTTP API and a separate offline contract checker. The application uses Npgsql to connect directly to PostgreSQL. Existing password hashes remain supported in C#.

## Build and check

```powershell
dotnet build ServiceHubApi.sln -c Release
dotnet run --project ContractChecks -c Release --no-build -- --frontend ../frontend/lib
dotnet publish ServiceHubApi/ServiceHubApi.csproj -c Release -o out/api
```

Omit `--frontend ../frontend/lib` when working with the backend alone. ContractChecks compares compiled routes, public access declarations, tables, columns, types and nullability with a frozen contract in `ContractChecks/contracts.json`. It also checks selected DTO, multipart, JWT and password behaviors. These checks make no database or HTTP calls.

## Local use

Restore an isolated PostgreSQL database first. Supply `ConnectionStrings__ServiceHub` and `Jwt__SigningKey` using your environment or .NET user secrets. The signing key must contain at least 32 UTF-8 bytes. Keep credentials out of Git. Use the same JWT signing secret only when continuity with existing tokens is required and approved.

Development selects `ConnectionStrings:ServiceHubLocal` from `appsettings.Development.json` by default. Set `Database:UseLocalPostgres` to false and restart to use `ConnectionStrings:ServiceHub` from `appsettings.json`, the default in other environments. The hosted JSON setting uses a placeholder password. Supply the full connection string including credentials through user secrets or the matching environment variable (`ConnectionStrings__ServiceHubLocal` or `ConnectionStrings__ServiceHub`). These overrides replace the entire JSON string.

Check the signup database configuration without starting the web server or creating an account.

```powershell
dotnet run --project ServiceHubApi --launch-profile http -- check_signup
```

The diagnostic uses a read-only transaction to validate mapped columns and table INSERT grants for accounts, worker profiles and wallets. It reads no account records. PostgreSQL code `28P01` indicates rejected database credentials. A timeout indicates that the database endpoint could not be reached in time.

Start the API after the check succeeds.

```powershell
dotnet run --project ServiceHubApi --launch-profile http
```

The local API listens at http://localhost:8000 with docs at /api/docs/, /api/redoc/ and /api/schema/. Development serves uploads from ServiceHubApi/media by default. The optional development-only seed_data command modifies demo accounts and wallet balances. Never use it on a deployment database.

## Staff portal

The same server hosts the API and the [staff dashboard](http://localhost:8000/admin/). If the API is already running, use that server. Otherwise run this command from `servicehub/backend` after completing the local configuration above.

```powershell
dotnet run --project ServiceHubApi --launch-profile admin
```

Sign in with the phone number or email stored for an active staff member or superuser and that account's password. A role label alone does not grant access. The portal supports existing PBKDF2-SHA256 passwords. An account that only uses OTP needs a usable password before staff sign-in. The portal creates no accounts.

- [Worker verification](http://localhost:8000/admin/workers/workerprofile/) opens the pending queue. Search by name, phone or profile ID. Open Review, inspect both CNIC sides and the business photo, then approve or reject with a reason. Open an image in a new tab to inspect it at full size. Missing files block approval. Check the configured media directory before asking a worker to upload again.
- [Payments](http://localhost:8000/admin/finance/payments) and [wallet top-ups](http://localhost:8000/admin/finance/topups) show proofs and transaction IDs. Confirm receipt independently before approving. Payment approval holds funds. Top-up approval credits the wallet. Both use the same transaction services as the API.
- In [Accounts](http://localhost:8000/admin/records/accounts), choose **Create user** to add a customer or worker with an email and password. Workers start with a pending profile and an empty wallet. Open an unused account and enter its ID under **Delete user** to permanently remove it. For accounts with linked records, choose **Suspend account** to block access while keeping jobs and payments intact. Staff and superuser accounts are excluded.
- Jobs, offers and reviews are searchable and read-only. Job details link to related payments and accounts. Customer and worker decisions remain in their existing workflows.

The portal uses a separate staff cookie with a 30-minute sliding expiration. Sign out when finished. Production requires HTTPS. Keep the original host and scheme available to ASP.NET Core behind a trusted proxy. Persist and protect ASP.NET Core Data Protection keys across replicas. Never expose private upload directories through an unrestricted web server. In Development the API supplies expiring links for private Flutter previews. Staff image requests go through the authenticated review page.

Offline contract checks inspect compiled portal routes, access policies, document preview rules and SQL generation. Before enabling real approvals, use an isolated database and test media to verify login, rejection, resubmission, stale decisions, duplicate top-ups and logout.

## Deployment

Run `dotnet ServiceHubApi.dll` from the published output with the ASP.NET Core 10 runtime. Choose publish options appropriate to the target OS. Configure `Media__Root` as an absolute, persistent uploads directory, and `Cors__AllowedOrigins__0` as the exact web origin. Provide controlled media delivery outside Development. Identity and payment files require private access. Review payment configuration and block simulation routes before any real transactions. The live payment provider and SMS delivery are unverified.

The development settings and uploads are excluded from publish. Keep the server data separate when replacing the application. See the [database guide](../database/README.md).
