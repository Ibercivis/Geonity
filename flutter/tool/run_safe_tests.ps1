param([string]$Flutter = 'flutter', [string]$Output = '')
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
  if ($Output) {
    if (Test-Path -LiteralPath $Output) { throw 'Output must be a fresh directory' }
    New-Item -ItemType Directory -Path $Output | Out-Null
  }
  # Production defaults stay unchanged. Only the reviewed MockClient/in-memory
  # queue suite needs sync enabled. Never run the normal application here.
  $files = Get-ChildItem -LiteralPath 'test' -Filter '*_test.dart' |
    Where-Object { $_.Name -ne 'offline_integrity_test.dart' } |
    Sort-Object Name | ForEach-Object { 'test/' + $_.Name }
  if (!$files) { throw 'No tests found' }
  Get-Command -Name $Flutter -ErrorAction Stop | Out-Null
  # Windows PowerShell wraps native stderr as nonterminating records; preserve
  # the real exit status and still run the second isolated suite after failures.
  $ErrorActionPreference = 'Continue'
  if ($Output) {
    & $Flutter test --no-pub --dart-define=GEONITY_DISABLE_SYNC=true --reporter expanded @files > "$Output/safe-suite.txt" 2>&1
  } else {
    & $Flutter test --no-pub --dart-define=GEONITY_DISABLE_SYNC=true --reporter expanded @files
  }
  $generalExit = $LASTEXITCODE
  if ($Output) {
    & $Flutter test --no-pub --reporter expanded test/offline_integrity_test.dart > "$Output/mock-offline.txt" 2>&1
  } else {
    & $Flutter test --no-pub --reporter expanded test/offline_integrity_test.dart
  }
  $offlineExit = $LASTEXITCODE
  Write-Output "General sync-disabled suite exit: $generalExit; mocked offline suite exit: $offlineExit"
  if ($generalExit -ne 0 -or $offlineExit -ne 0) { exit 1 }
} finally { Pop-Location }
