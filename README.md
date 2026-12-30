# ServicePro

| Component | Directory | Output |
| --- | --- | --- |
| Flutter web and Android | [frontend](frontend/README.md) | `build/web/` or Android app bundle |
| .NET 10 API | [backend](backend/README.md) | `out/api/` |
| PostgreSQL | [database](database/README.md) | Timestamped dump, uploads and checksums |

## Staff approvals

Open the [admin dashboard](http://localhost:8000/admin/) or [worker verification queue](http://localhost:8000/admin/workers/workerprofile/) on the running .NET API. See [staff sign-in and review instructions](backend/README.md#staff-portal).

## Local Edge debugging on Windows

After setting the [local API configuration](backend/README.md#local-use), run the following from this directory in one terminal.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\backend\Start-LocalApi.ps1
```

Wait for the listening or reuse message. In a second terminal, run the following from this directory.

```powershell
Set-Location frontend
flutter run -d edge --web-hostname=localhost --web-port=5173
```

## Build from this directory

```powershell
dotnet publish backend/ServiceHubApi/ServiceHubApi.csproj -c Release -o backend/out/api
dotnet run --project backend/ContractChecks -c Release -- --frontend frontend/lib
Set-Location frontend
flutter pub get
flutter build web --release --dart-define=API_BASE_URL=https://api.example.com
```

Replace the example URL with your API origin. Flutter adds `/api/v1` itself. The checked local web build defaults to localhost on port 8000. Configure the API origin before building for deployment.

## Data and release

PostgreSQL runs as its own service. Use [the backup procedure](database/README.md) to transfer existing data and media. Keep backups outside both public build directories. Configure database credentials, JWT signing, media permissions and allowed frontend origins on the server. Publish only the intended output directories.

Release validation still needs an isolated restore rehearsal, authenticated API and Flutter workflow tests, and checks for payment settlement, SMS delivery and private uploads. Keep existing data and recovery copies until those checks pass. The archived client with the older selfie workflow is outside this project.
