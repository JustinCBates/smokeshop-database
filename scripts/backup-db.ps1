param(
  [string]$ComposeFile = "docker-compose.local.yml",
  [string]$Service = "postgres",
  [string]$DbUser = "smokeshop",
  [string]$DbName = "smokeshop",
  [string]$OutputDir = ""
)

$ErrorActionPreference = "Stop"

$workspaceRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$composePath = Join-Path $workspaceRoot $ComposeFile
if (-not (Test-Path $composePath)) {
  throw "Compose file not found: $composePath"
}

if ([string]::IsNullOrWhiteSpace($OutputDir)) {
  $OutputDir = Join-Path (Split-Path $PSScriptRoot -Parent) "backups"
}
if (-not (Test-Path $OutputDir)) {
  New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupFile = Join-Path $OutputDir ("{0}-{1}.sql" -f $DbName, $timestamp)

Write-Host "Creating backup: $backupFile"
$dumpCommand = "docker compose -f `"$composePath`" exec -T $Service pg_dump -U $DbUser -d $DbName --no-owner --no-privileges"
cmd /c "$dumpCommand > `"$backupFile`""

if (-not (Test-Path $backupFile) -or ((Get-Item $backupFile).Length -eq 0)) {
  throw "Backup failed or empty file: $backupFile"
}

Write-Host "Backup created successfully: $backupFile"
