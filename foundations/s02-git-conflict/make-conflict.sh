#!/usr/bin/env bash
# Session 2 exercise: creates a small repo with two branches that conflict.
# Usage: bash make-conflict.sh [folder]   (default: ./conflict-practice)
set -euo pipefail
dir="${1:-conflict-practice}"
rm -rf "$dir" && mkdir -p "$dir" && cd "$dir"
git init -q -b main
git config user.name "Practice" && git config user.email "practice@example.com"

cat > checkout.kt <<'EOF'
fun shippingFee(totalMinor: Long): Long =
    if (totalMinor >= 50_000) 0 else 4_900

fun greeting(name: String) = "Hello, $name"
EOF
git add . && git commit -qm "Add checkout rules"

# Teammate A: free shipping threshold lowered, on a feature branch
git switch -qc feature/free-shipping
sed -i.bak 's/50_000/30_000/' checkout.kt && rm -f checkout.kt.bak
git commit -qam "Lower free-shipping threshold to 300"

# Teammate B: fee changed on main, same line
git switch -q main
sed -i.bak 's/50_000) 0 else 4_900/50_000) 0 else 5_900/' checkout.kt && rm -f checkout.kt.bak
git commit -qam "Raise shipping fee to 59"

echo
echo "Ready in ./$dir. Now try:"
echo "  cd $dir && git merge feature/free-shipping      # conflict!"
echo "  git status ; open checkout.kt ; decide ; git add checkout.kt ; git commit"
echo "Or practise rebasing instead:  git switch feature/free-shipping && git rebase main"
