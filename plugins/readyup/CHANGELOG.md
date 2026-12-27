# L4D2 Ready-Up with convenience fixes changelog

## 10.4.10 — 2026-12-26

- Clarify the ready toggle and show time units in the countdown. Install the updated phrase files with the plugin.

## 10.4.9 — 2026-12-26

- Add 27 languages for all 32 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 10.4.8 — 2026-12-26

- Translate the command argument hints on each player’s ready panel. Install the updated translations with the plugin.

## 10.4.7 — 2026-12-26

- Clarify ready status, countdowns and cancellation of forced starts. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 10.4.6 — 2026-12-26

- Clarify ready status, key bindings, countdowns and start cancellations. Install the updated Spanish phrase file with the plugin.

## 10.4.5 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 10.4.4 — 2026-12-26

- Localize the ReadyUp panel by viewer language and keep one player list per refresh. Install the base and Spanish phrase files with the plugin.

## 10.4.3 — 2026-12-26

- Expose `READYUP_LIBRARY` for library lookups. Document public API parameters in the include.
- Track Caster System and Confogl with `CASTER_SYSTEM_LIBRARY` and `CONFOGL_LIBRARY` during startup and profile changes.

## 10.4.2 — 2026-12-21

- Read vote state and team once per panel refresh. Keep per-player eligibility checks.

## 10.4.1 — 2026-12-19

- Skip zero and negative slot limits in the ReadyUp panel. Show only the player count when the engine also reports no positive limit.

## 10.4.0 — 2026-12-18

- Precache sounds once on the configured map. Wait for Confogl during profile replacement and skip playback until sounds are ready. Preserve standalone and late loading. Track caster and Confogl availability independently.

## 10.3.3 — 2026-12-17

- Share panel name lookup with Pause, pick up late providers and profile changes, and display names longer than 31 bytes.

## 10.3.2 — 2026-12-15

- Support cooperative readiness and restore `director_no_specials` when leaving preparation. Hide manual instructions during auto-ready and guard vote and footer operations.
- Resolve the displayed slot count through `mv_maxplayers`, `sv_maxplayers` and finally `GetMaxHumanPlayers()`. Use the AccountID caster API.
