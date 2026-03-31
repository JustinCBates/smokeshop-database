param(
  [int]$RetentionDays = 14,
  [string]$BackupDir = ""
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($BackupDir)) {
  $BackupDir = Join-Path (Split-Path $PSScriptRoot -Parent) "backups"
}
if (-not (Test-Path $BackupDir)) {
  Write-Host "Backup directory does not exist: $BackupDir"
  exit 0
}

$threshold = (Get-Date).AddDays(-$RetentionDays)
$oldFiles = Get-ChildItem -Path $BackupDir -File | Where-Object { $_.LastWriteTime -lt $threshold }

if (-not $oldFiles) {
  Write-Host "No backups older than $RetentionDays days."
  exit 0
}

$oldFiles | Remove-Item -Force
Write-Host "Deleted $($oldFiles.Count) backup file(s) older than $RetentionDays days from $BackupDir"
