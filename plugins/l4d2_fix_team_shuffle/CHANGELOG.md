# L4D2 - Fix team shuffle changelog

## 1.1.1 — 2026-12-15

- Restore saved teams after transitions while respecting survivor bots reserved for idle players. Avoid a second join attempt when taking over a bot fails.
- Added translated notices, a configurable organization window and the `L4D2FixTeamShuffle_*` API for blocked joins, team snapshots and abandoned players. Review `cfg/sourcemod/l4d2_fix_team_shuffle.cfg`.
