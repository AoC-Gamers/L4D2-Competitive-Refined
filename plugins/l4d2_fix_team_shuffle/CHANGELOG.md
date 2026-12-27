# L4D2 - Fix team shuffle changelog

## 1.1.10 — 2026-12-26

- Use European Portuguese spelling and terminology in player messages. Install the updated phrase files with the plugin.

## 1.1.9 — 2026-12-26

- Add 27 languages for all 7 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 1.1.8 — 2026-12-26

- Clarify messages about where players should wait while teams are being arranged. Install the updated Brazilian Portuguese phrase file with the plugin.

## 1.1.7 — 2026-12-26

- Revise the Spanish wording for where players should wait while teams are being arranged. Install the updated Spanish phrase file with the plugin.

## 1.1.6 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 1.1.5 — 2026-12-26

- Move Spanish messages to `translations/es/`. Install the language folder with the English base file.

## 1.1.4 — 2026-12-26

- Check `OnRoundIsLive` against the ReadyUp include. ReadyUp remains optional at runtime.
- Expose the registered name through `L4D2_FIX_TEAM_SHUFFLE_LIBRARY` for consumers that check whether the fix is loaded.

## 1.1.3 — 2026-12-26

- Expose `L4D2_FIX_TEAM_SHUFFLE_LIBRARY` for library lookups. Document public API parameters in the include.

## 1.1.2 — 2026-12-21

- Restore teams only after a completed second half and a change of map. Stop when both teams are ready. Cancel pending work at live start, on restart or when a survivor leaves the safe area.
- Defer corrections until the engine finishes changing teams. Report absent players before updating the saved rosters so Vanilla Autofill can fill vacancies during the transition.
- Keep the existing API and configuration. The 30-second default now caps the entire transition from round start. Set it to zero to skip organization.

## 1.1.1 — 2026-12-15

- Restore saved teams after transitions while respecting survivor bots reserved for idle players. Avoid a second join attempt when taking over a bot fails.
- Added translated notices, a configurable organization window and the `L4D2FixTeamShuffle_*` API for blocked joins, team snapshots and abandoned players. Review `cfg/sourcemod/l4d2_fix_team_shuffle.cfg`.
