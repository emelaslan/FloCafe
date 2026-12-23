param(
  [switch]$RestartStoreApp
)

$ErrorActionPreference = 'Stop'

$storeRoot = Join-Path $env:LOCALAPPDATA 'Packages\CodifyAppsPrivateLimited.FloCafe_yqc4v4hyx8cvw\LocalCache\Roaming\flo-desktop'
$targetRoot = Join-Path $env:APPDATA 'flo-desktop'
$backupBase = 'C:\Users\POS\.gemini\antigravity\scratch\FloCafe-backups'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupDir = Join-Path $backupBase "store-backup-$timestamp"

if (-not (Test-Path -LiteralPath $storeRoot)) {
  throw "Microsoft Store FloCafe data folder not found: $storeRoot"
}

Write-Output "=== 1. Stopping Microsoft Store FloCafe cleanly (if running) ==="
$storeProcs = Get-Process -ErrorAction SilentlyContinue | Where-Object {
  $_.ProcessName -eq 'Flo Cafe' -and $_.Path -like '*CodifyAppsPrivateLimited.FloCafe*'
}
$wasRunning = $false
if ($storeProcs) {
  $wasRunning = $true
  foreach ($proc in $storeProcs) {
    if ($proc.MainWindowHandle -ne 0) {
      [void]$proc.CloseMainWindow()
    }
  }
  Start-Sleep -Seconds 5
  $remaining = Get-Process -ErrorAction SilentlyContinue | Where-Object {
    $_.ProcessName -eq 'Flo Cafe' -and $_.Path -like '*CodifyAppsPrivateLimited.FloCafe*'
  }
  foreach ($proc in $remaining) {
    Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
  }
  Start-Sleep -Seconds 2
}

Write-Output "=== 2. Creating timestamped backup: $backupDir ==="
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null

$filesToCopy = @(
  'flo.db',
  'flo.db-wal',
  'flo.db-shm',
  '.flo-db-initialized',
  'jwt-secret.enc',
  'master-pin.enc',
  'usb-printer-approvals.json',
  'google-drive-installation.marker'
)

foreach ($name in $filesToCopy) {
  $src = Join-Path $storeRoot $name
  if (Test-Path -LiteralPath $src) {
    Copy-Item -LiteralPath $src -Destination (Join-Path $backupDir $name) -Force
    Copy-Item -LiteralPath $src -Destination (Join-Path $targetRoot $name) -Force
    $size = (Get-Item -LiteralPath $src).Length
    Write-Output "  Copied $name ($size bytes)"
  }
}

$backupsSrc = Join-Path $storeRoot 'backups'
if (Test-Path -LiteralPath $backupsSrc) {
  Copy-Item -LiteralPath $backupsSrc -Destination (Join-Path $backupDir 'backups') -Recurse -Force
  Copy-Item -LiteralPath $backupsSrc -Destination (Join-Path $targetRoot 'backups') -Recurse -Force
  Write-Output "  Copied backups folder"
}

if ($RestartStoreApp -and $wasRunning) {
  Write-Output "=== 3. Restarting Microsoft Store FloCafe ==="
  Start-Process 'explorer.exe' -ArgumentList 'shell:AppsFolder\CodifyAppsPrivateLimited.FloCafe_yqc4v4hyx8cvw!FloCafe'
  Start-Sleep -Seconds 4
}

Write-Output "=== DONE ==="
Write-Output "Backup: $backupDir"
Write-Output "Target (%APPDATA%): $targetRoot"
