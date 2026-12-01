# Copies the shared Gradle files (wrapper, settings, root build, properties) from
# android/_common into every Android project folder (each starter/ and solution/).
# Run after changing anything in android/_common.
$root = Split-Path -Parent $PSScriptRoot
$common = Join-Path $root "android\_common"
Get-ChildItem (Join-Path $root "android") -Directory -Filter "s*" | ForEach-Object {
  foreach ($kind in "starter", "solution") {
    $proj = Join-Path $_.FullName $kind
    if (-not (Test-Path (Join-Path $proj "app"))) { continue }
    Copy-Item (Join-Path $common "*") $proj -Recurse -Force
    Write-Host "synced $($_.Name)/$kind"
  }
}
