param(
  [Parameter(Mandatory = $true)]
  [string]$BackupFile,
  [string]$ComposeFile = "docker-compose.local.yml",
  [string]$Service = "postgres",
  [string]$DbUser = "smokeshop",
  [string]$DbName = "smokeshop"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $BackupFile)) {
  throw "Backup file not found: $BackupFile"
}

$workspaceRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$composePath = Join-Path $workspaceRoot $ComposeFile
if (-not (Test-Path $composePath)) {
  throw "Compose file not found: $composePath"
}

$containerId = docker compose -f $composePath ps -q $Service
if ([string]::IsNullOrWhiteSpace($containerId)) {
  throw "Service '$Service' is not running. Start it before restore."
}

$containerTmp = "/tmp/restore.sql"
Write-Host "Copying backup into container..."
docker cp $BackupFile "$containerId`:$containerTmp"

Write-Host "Restoring database '$DbName' from '$BackupFile'..."
docker compose -f $composePath exec -T $Service psql -v ON_ERROR_STOP=1 -U $DbUser -d $DbName -f $containerTmp

Write-Host "Cleaning up temporary file in container..."
docker compose -f $composePath exec -T $Service rm -f $containerTmp

Write-Host "Restore completed successfully."
