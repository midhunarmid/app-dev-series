# Analyzes and tests Flutter/Dart projects. Usage:
#   .\tools\test-flutter.ps1                    # every flutter/*/solution
#   .\tools\test-flutter.ps1 s22-state-mgmt     # one session
#   .\tools\test-flutter.ps1 s22-state-mgmt -Starter
param([string[]]$Sessions, [switch]$Starter)
$root = Split-Path -Parent $PSScriptRoot
$kind = if ($Starter) { "starter" } else { "solution" }
$dirs = if ($Sessions) { $Sessions | ForEach-Object { Join-Path $root "flutter\$_\$kind" } }
        else { Get-ChildItem (Join-Path $root "flutter") -Directory -Filter "s*" | ForEach-Object { Join-Path $_.FullName $kind } }
$failed = @()
foreach ($d in $dirs) {
  if (-not (Test-Path (Join-Path $d "pubspec.yaml"))) { continue }
  Write-Host "== $d"
  Push-Location $d
  $isFlutter = (Get-Content pubspec.yaml -Raw) -match "sdk: flutter"
  if ($isFlutter) {
    flutter pub get | Out-Null
    flutter analyze --no-fatal-infos; $a = $LASTEXITCODE
    flutter test; $t = $LASTEXITCODE
  } else {
    dart pub get | Out-Null
    dart analyze --fatal-warnings; $a = $LASTEXITCODE
    dart test; $t = $LASTEXITCODE
  }
  if ($a -ne 0 -or $t -ne 0) { $failed += $d }
  Pop-Location
}
if ($failed) { Write-Host "FAILED:`n$($failed -join "`n")"; exit 1 } else { Write-Host "ALL PASSED" }
