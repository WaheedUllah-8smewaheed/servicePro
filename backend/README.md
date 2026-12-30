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

```powershell
dotnet run --project ServiceHubApi --launch-profile http
```

The local API listens at http://localhost:8000 with docs at /api/docs/, /api/redoc/ and /api/schema/. Development serves uploads from ServiceHubApi/media by default. The optional development-only seed_data command modifies demo accounts and wallet balances. Never use it on a deployment database.

## Deployment

Run `dotnet ServiceHubApi.dll` from the published output with the ASP.NET Core 10 runtime. Choose publish options appropriate to the target OS. Configure `Media__Root` as an absolute, persistent uploads directory, and `Cors__AllowedOrigins__0` as the exact web origin. Provide controlled media delivery outside Development. Identity and payment files require private access. Review payment configuration and block simulation routes before any real transactions. The live payment provider and SMS delivery are unverified.

The development settings and uploads are excluded from publish. Keep the server data separate when replacing the application. See the [database guide](../database/README.md).
