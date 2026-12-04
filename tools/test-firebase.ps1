# Tests the Firebase module (sessions 32-43). Usage:
#   .\tools\test-firebase.ps1                  # every solution + the backend
#   .\tools\test-firebase.ps1 -Starter         # every starter (backend skipped)
#   .\tools\test-firebase.ps1 s35-firestore-app
param([string[]]$Sessions, [switch]$Starter, [switch]$SkipBackend, [switch]$SkipFlutter)
$root = Split-Path -Parent $PSScriptRoot
$fire = Join-Path $root "firebase"
# The real profile folder, even if LOCALAPPDATA was redirected (for example for the Dart analyzer).
$localData = [Environment]::GetFolderPath('LocalApplicationData')
if (-not $env:ANDROID_HOME) { $env:ANDROID_HOME = Join-Path $localData "Android\Sdk" }
# The emulators need Java 21; Android Studio's bundled JDK works.
$jbr = "C:\Program Files\Android\Android Studio\jbr"
if (-not (Get-Command java -ErrorAction SilentlyContinue) -and (Test-Path $jbr)) {
  $env:JAVA_HOME = $jbr; $env:PATH = "$jbr\bin;$env:PATH"
}
$kind = if ($Starter) { "starter" } else { "solution" }
$dirs = if ($Sessions) { $Sessions | ForEach-Object { Join-Path $fire $_ } }
        else { Get-ChildItem $fire -Directory -Filter "s*" | ForEach-Object FullName }
$failed = @()

foreach ($s in $dirs) {
  $f = Join-Path $s "flutter\$kind"
  if (-not $SkipFlutter -and (Test-Path (Join-Path $f "pubspec.yaml"))) {
    Write-Host "== $f"
    Push-Location $f
    flutter pub get | Out-Null
    flutter analyze --no-fatal-infos; $a = $LASTEXITCODE
    flutter test; $t = $LASTEXITCODE
    if ($a -ne 0 -or $t -ne 0) { $failed += $f }
    Pop-Location
  }
  $k = Join-Path $s "android\$kind"
  if (Test-Path (Join-Path $k "gradlew.bat")) {
    Write-Host "== $k"
    Push-Location $k
    & .\gradlew.bat testDebugUnitTest assembleDebug --console=plain -q
    if ($LASTEXITCODE -ne 0) { $failed += $k }
    Pop-Location
  }
}

if (-not $Starter -and -not $SkipBackend -and -not $Sessions) {
  $b = Join-Path $fire "backend"
  Write-Host "== $b"
  Push-Location $b
  if (-not (Test-Path node_modules)) { npm ci | Out-Null }
  if (-not (Test-Path functions\node_modules)) { npm --prefix functions ci | Out-Null }
  npm run test:emulators
  if ($LASTEXITCODE -ne 0) { $failed += $b }
  Pop-Location
}

if ($failed) { Write-Host "FAILED:`n$($failed -join "`n")"; exit 1 } else { Write-Host "ALL PASSED" }
