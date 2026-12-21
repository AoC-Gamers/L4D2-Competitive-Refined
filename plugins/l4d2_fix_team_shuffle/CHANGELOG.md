# L4D2 - Fix team shuffle changelog

## 1.1.2 — 2026-12-21

- Restore teams only after a completed second half and a change of map. Stop when both teams are ready. Cancel pending work at live start, on restart or when a survivor leaves the safe area.
- Defer corrections until the engine finishes changing teams. Report absent players before updating the saved rosters so Vanilla Autofill can fill vacancies during the transition.
- Keep the existing API and configuration. The 30-second default now caps the entire transition from round start. Set it to zero to skip organization.

## 1.1.1 — 2026-12-15

- Restore saved teams after transitions while respecting survivor bots reserved for idle players. Avoid a second join attempt when taking over a bot fails.
- Added translated notices, a configurable organization window and the `L4D2FixTeamShuffle_*` API for blocked joins, team snapshots and abandoned players. Review `cfg/sourcemod/l4d2_fix_team_shuffle.cfg`.
