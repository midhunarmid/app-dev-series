# Regenerates each app-track session's starter/ from the previous session's solution/,
# so "the starter is where the last session ended". Session folders listed in order.
# Sessions not listed here (s10, s11, s19, s20, s21) have hand-written starters.
param([switch]$WhatIf)
$root = Split-Path -Parent $PSScriptRoot
$chains = @{
  "android" = @("s11-compose", "s12-state", "s13-navigation", "s14-flow-search",
                "s15-networking", "s16-offline", "s17-hilt", "s18-background-sync")
  "flutter" = @("s21-adaptive", "s22-state-mgmt", "s23-go-router", "s24-dio-json", "s25-offline")
}
foreach ($track in $chains.Keys) {
  $list = $chains[$track]
  for ($i = 1; $i -lt $list.Count; $i++) {
    $from = Join-Path $root "$track\$($list[$i-1])\solution"
    $to = Join-Path $root "$track\$($list[$i])\starter"
    if (-not (Test-Path $from)) { Write-Warning "missing $from"; continue }
    Write-Host "${track}: $($list[$i-1])/solution -> $($list[$i])/starter"
    if ($WhatIf) { continue }
    if (Test-Path $to) { Remove-Item $to -Recurse -Force }
    # robocopy copes with long paths; build outputs and caches never belong in a starter
    robocopy $from $to /E /NFL /NDL /NJH /NJS /NP /XD build .gradle .dart_tool .idea /XF local.properties | Out-Null
  }
}
