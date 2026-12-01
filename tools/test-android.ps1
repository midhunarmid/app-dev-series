# Builds and unit-tests Android projects. Usage:
#   .\tools\test-android.ps1                 # every android/*/solution
#   .\tools\test-android.ps1 s12-state       # one session (solution)
#   .\tools\test-android.ps1 s12-state -Starter
param([string[]]$Sessions, [switch]$Starter)
$root = Split-Path -Parent $PSScriptRoot
if (-not $env:ANDROID_HOME) { $env:ANDROID_HOME = Join-Path $env:LOCALAPPDATA "Android\Sdk" }
$kind = if ($Starter) { "starter" } else { "solution" }
$dirs = if ($Sessions) { $Sessions | ForEach-Object { Join-Path $root "android\$_\$kind" } }
        else { Get-ChildItem (Join-Path $root "android") -Directory -Filter "s*" | ForEach-Object { Join-Path $_.FullName $kind } }
$failed = @()
foreach ($d in $dirs) {
  if (-not (Test-Path (Join-Path $d "gradlew.bat"))) { continue }
  Write-Host "== $d"
  Push-Location $d
  & .\gradlew.bat testDebugUnitTest assembleDebug --console=plain -q
  if ($LASTEXITCODE -ne 0) { $failed += $d }
  Pop-Location
}
if ($failed) { Write-Host "FAILED:`n$($failed -join "`n")"; exit 1 } else { Write-Host "ALL PASSED" }
