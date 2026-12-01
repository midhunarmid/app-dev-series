# Session 2 — Git the way teams use it: a conflict on purpose

**Goal:** create a merge conflict deliberately, in pairs, and resolve it calmly.

## Run it

```bash
bash make-conflict.sh            # macOS, Linux, Git Bash
```

```powershell
.\make-conflict.ps1              # Windows PowerShell
```

This creates `conflict-practice/`, a tiny repo where `main` and `feature/free-shipping` both
changed the same line of `checkout.kt`.

## Exercise (from the deck)

1. Merge the feature branch: `git merge feature/free-shipping`. Read the conflict markers.
2. Decide with your partner: both changes are valid. The result should be threshold **30_000**
   *and* fee **5_900**.
3. Resolve, `git add checkout.kt`, `git commit`. Check `git log --oneline --graph --all`.
4. Reset and try again with a rebase: `bash make-conflict.sh`, then
   `git switch feature/free-shipping && git rebase main`. Resolve, `git rebase --continue`.
5. Undo a mistake: after the merge, run `git reset --hard HEAD~1`, then find the merge again
   with `git reflog` and bring it back.

**You're done when** both of you can explain the difference in the history between the merge
and the rebase, and you recovered a "lost" commit with the reflog.
