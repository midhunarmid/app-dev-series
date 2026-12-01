# Release plan: <app> <version>

**Release owner:** <name>  **Target start:** <day, date> (not a Friday)

## 1. Tracks

| Track | Who | How long | Exit criteria |
|---|---|---|---|
| Internal | | | |
| Closed (beta) | | | |
| Production | | | |

## 2. Rollout steps

| Step | % of users | Minimum time | Move on when |
|---|---|---|---|
| 1 | | | |
| 2 | | | |
| 3 | | | |
| 4 | 100% | | |

## 3. Halt criteria

Stop the rollout if any of these happen:

| Signal | Threshold | Where to look |
|---|---|---|
| Crash-free users | below __% | |
| ANR rate | above __% | |
| Key flow success (e.g. checkout) | drops by __% | |
| 1★ reviews / support tickets | | |

## 4. Flags

| Feature | Flag | Default if config fails | Kill switch tested? |
|---|---|---|---|
| | | | |

Minimum supported version after this release: <version> (force-update only if <reason>).

## 5. People

| Role | Who | Backup |
|---|---|---|
| Watches dashboards (first 48 h) | | |
| Decides halt / continue | | |
| Fixes and ships a hotfix | | |
| Talks to support / users | | |

**Rollback plan:** <halt the rollout, flip flag X off, ship hotfix from branch Y>.