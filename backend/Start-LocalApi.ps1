# VS Code runs this task before opening the Flutter web client.
$ErrorActionPreference = 'Stop'
$base = 'http://localhost:8000'
$origin = 'http://localhost:5173'
$listeners = [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
if ($listeners.Port -contains 8000) {
    $headers = @{
        Origin = $origin
        'Access-Control-Request-Method' = 'POST'
        'Access-Control-Request-Headers' = 'content-type,authorization'
    }
    $result = Invoke-WebRequest -UseBasicParsing -Method Options -Uri "$base/api/v1/auth/login/" -Headers $headers -TimeoutSec 5 -MaximumRedirection 0
    if ($result.StatusCode -notin 200,204 -or
        $result.Headers['Access-Control-Allow-Origin'] -notin '*',$origin -or
        $result.Headers['Access-Control-Allow-Methods'] -notmatch '\bPOST\b' -or
        $result.Headers['Access-Control-Allow-Headers'] -notmatch '\bcontent-type\b' -or
        $result.Headers['Access-Control-Allow-Headers'] -notmatch '\bauthorization\b') {
        throw 'Port 8000 is occupied but the login preflight failed. Check the existing service and its allowed origins.'
    }
    Write-Output "Reusing API at $base"
    exit 0
}

$env:Cors__AllowedOrigins__0 = $origin
[Environment]::SetEnvironmentVariable('Logging__LogLevel__Microsoft.Hosting.Lifetime', 'Information', 'Process')
dotnet run --project (Join-Path $PSScriptRoot 'ServiceHubApi/ServiceHubApi.csproj') --launch-profile http
exit $LASTEXITCODE
