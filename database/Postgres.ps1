[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('Tools','Backup','Verify','Restore')][string]$Action,
    [ValidatePattern('^[a-zA-Z_][a-zA-Z0-9_-]{0,62}$')][string]$Database,
    [string]$Server = 'localhost',
    [ValidateRange(1,65535)][int]$Port = 5432,
    [string]$User = 'postgres',
    [string]$Folder,
    [string]$PgBin = $env:PG_BIN,
    [string]$MediaRoot
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Find-PostgresTool([string]$Name) {
    if ($PgBin) { return (Get-Item -LiteralPath (Join-Path $PgBin "$Name.exe")).FullName }
    $command = Get-Command "$Name.exe" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { return $command.Source }
    $path = Join-Path $env:ProgramFiles "PostgreSQL/16/bin/$Name.exe"
    if (!(Test-Path -LiteralPath $path)) { throw "Set -PgBin to your PostgreSQL bin directory." }
    return $path
}

function Invoke-PostgresTool([string]$Name, [string[]]$Options) {
    $tool = Find-PostgresTool $Name
    & $tool @Options
    if ($LASTEXITCODE -ne 0) { throw "$Name failed with exit code $LASTEXITCODE." }
}

function Test-BackupFiles([string]$Path) {
    foreach ($file in 'database.dump','media.zip') {
        $target = Join-Path $Path $file
        $expected = (Get-Content -LiteralPath "$target.sha256" -Raw).Trim()
        if (!$expected -or (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $expected) {
            throw "Checksum mismatch for $file."
        }
    }
    $dump = Join-Path $Path 'database.dump'
    $entries = Invoke-PostgresTool 'pg_restore' @('--list', $dump)
    foreach ($table in 'accounts_user','jobs_job','wallet_wallet','payments_payment','workers_workerprofile') {
        if (!($entries -match " TABLE DATA public $table ")) { throw "Expected table data absent for $table." }
    }
    $archive = [IO.Compression.ZipFile]::OpenRead((Join-Path $Path 'media.zip'))
    try { Write-Output "Checksums and archive listings verified. Media entries: $($archive.Entries.Count)." }
    finally { $archive.Dispose() }
}

if ($Action -eq 'Tools') {
    foreach ($name in 'pg_dump','pg_restore','createdb') { Invoke-PostgresTool $name @('--version') }
    return
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
if ($Action -in 'Backup','Restore' -and !$Database) { throw 'Specify -Database.' }
$connection = @("--host=$Server", "--port=$Port", "--username=$User", '--no-password')
if ($Action -eq 'Backup') {
    if (!$MediaRoot) { $MediaRoot = Join-Path $PSScriptRoot '../backend/ServiceHubApi/media' }
    if (!$Folder) { $Folder = Join-Path $PSScriptRoot 'backups' }
    $media = (Get-Item -LiteralPath $MediaRoot).FullName
    $parent = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Folder)
    if (($parent + '\').StartsWith($media.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Choose a backup location outside the media folder.'
    }
    $name = "$Database-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff')"
    $destination = Join-Path $parent $name
    $null = New-Item -ItemType Directory -Path $destination
    $dump = Join-Path $destination 'database.dump'
    Invoke-PostgresTool 'pg_dump' ($connection + @('--format=custom', "--file=$dump", "--dbname=$Database"))
    [IO.Compression.ZipFile]::CreateFromDirectory($media, (Join-Path $destination 'media.zip'))
    foreach ($file in 'database.dump','media.zip') {
        $target = Join-Path $destination $file
        (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash | Set-Content -LiteralPath "$target.sha256" -Encoding ASCII
    }
    Test-BackupFiles $destination
    Write-Output "Backup ready at $destination"
    return
}

if (!$Folder) { throw 'Specify the timestamped backup directory with -Folder.' }
$backup = (Get-Item -LiteralPath $Folder).FullName
Test-BackupFiles $backup
if ($Action -eq 'Verify') { return }

# createdb fails if the name already exists. Never clean or overwrite an existing database.
Invoke-PostgresTool 'createdb' ($connection + @('--template=template0', $Database))
Invoke-PostgresTool 'pg_restore' ($connection + @("--dbname=$Database", '--single-transaction',
    '--exit-on-error', '--no-owner', '--no-privileges', (Join-Path $backup 'database.dump')))
Write-Output "Restored $Database. Extract media.zip separately into a new private uploads directory."
