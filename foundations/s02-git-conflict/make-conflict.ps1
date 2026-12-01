# Session 2 exercise (Windows PowerShell version of make-conflict.sh).
# Usage: .\make-conflict.ps1 [-Dir conflict-practice]
param([string]$Dir = "conflict-practice")
$ErrorActionPreference = "Stop"
if (Test-Path $Dir) { Remove-Item $Dir -Recurse -Force }
New-Item -ItemType Directory $Dir | Out-Null
Push-Location $Dir
git init -q -b main
git config user.name "Practice"; git config user.email "practice@example.com"

@'
fun shippingFee(totalMinor: Long): Long =
    if (totalMinor >= 50_000) 0 else 4_900

fun greeting(name: String) = "Hello, $name"
'@ | Set-Content checkout.kt -NoNewline
git add .; git commit -qm "Add checkout rules"

# Teammate A: free shipping threshold lowered, on a feature branch
git switch -qc feature/free-shipping
(Get-Content checkout.kt -Raw).Replace("50_000", "30_000") | Set-Content checkout.kt -NoNewline
git commit -qam "Lower free-shipping threshold to 300"

# Teammate B: fee changed on main, same line
git switch -q main
(Get-Content checkout.kt -Raw).Replace("50_000) 0 else 4_900", "50_000) 0 else 5_900") | Set-Content checkout.kt -NoNewline
git commit -qam "Raise shipping fee to 59"
Pop-Location

Write-Host "`nReady in .\$Dir. Now try:"
Write-Host "  cd $Dir; git merge feature/free-shipping     # conflict!"
Write-Host "  git status; open checkout.kt; decide; git add checkout.kt; git commit"
Write-Host "Or practise rebasing:  git switch feature/free-shipping; git rebase main"
