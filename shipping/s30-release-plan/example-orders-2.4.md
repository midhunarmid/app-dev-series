# Release plan: Orders 2.4 (offline cancel + notifications)

**Release owner:** Asha  **Target start:** Tuesday

## 1. Tracks

| Track | Who | How long | Exit criteria |
|---|---|---|---|
| Internal | Team (8 people) | 2 days | No crashes; offline cancel tried on 3 devices |
| Closed (beta) | 200 opted-in customers | 5 days | Crash-free ≥ 99.5%, no P1 bugs |
| Production | Everyone | Staged, below | |

## 2. Rollout steps

| Step | % of users | Minimum time | Move on when |
|---|---|---|---|
| 1 | 1% | 24 h | Crash-free ≥ 99.5%, sync errors flat |
| 2 | 10% | 48 h | Same, and cancel success ≥ previous version |
| 3 | 50% | 48 h | Same |
| 4 | 100% | | |

## 3. Halt criteria

| Signal | Threshold | Where to look |
|---|---|---|
| Crash-free users | below 99.3% | Crashlytics, version 2.4 filter |
| ANR rate | above 0.3% | Play Console vitals |
| Cancel success | drops by 2% | Analytics `order_cancel_result` |
| Outbox items stuck > 1 h | above 0.5% of users | Server logs: idempotency keys seen twice |

## 4. Flags

| Feature | Flag | Default if config fails | Kill switch tested? |
|---|---|---|---|
| Offline cancel (outbox) | `offline_cancel_enabled` | off | Yes, on internal |
| Shipped notifications | `push_shipped_enabled` | off | Yes |

Minimum supported version stays 2.1.

## 5. People

| Role | Who | Backup |
|---|---|---|
| Watches dashboards (first 48 h) | Ravi | Mei |
| Decides halt / continue | Asha | Ravi |
| Fixes and ships a hotfix | Mei | Asha |
| Talks to support | Jo | |

**Rollback plan:** halt the rollout in Play Console, set `offline_cancel_enabled` off,
and ship 2.4.1 from `release/2.4` if the crash is in code the flag doesn't cover.