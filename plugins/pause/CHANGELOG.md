# Pause plugin changelog

## 6.12.13 — 2026-12-26

- Distinguish the countdown to a pause from the countdown to resuming play. Install the updated phrase files with the plugin.

## 6.12.12 — 2026-12-26

- Add 27 languages for all 50 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 6.12.11 — 2026-12-26

- Distinguish the pause initiator, team readiness and the countdown to resume play. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 6.12.10 — 2026-12-26

- Clarify who paused the match, who is ready and when play resumes. Restore the color tags in the panel notices. Install the updated Spanish phrase file with the plugin.

## 6.12.9 — 2026-12-26

- Complete the Simplified Chinese, Simplified Chinese, Spanish, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin. Use the localized team argument in Chinese pause notices.

## 6.12.8 — 2026-12-26

- Localize pause panels, initiator labels and team names for each viewer. Use the infected message when the infected team withdraws its ready status. Install the base and Spanish phrase files with the plugin.

## 6.12.7 — 2026-12-26

- Define `PAUSE_LIBRARY_ONLY` before including `pause.inc` to import only `PAUSE_LIBRARY`. SourcePawn 1.12 reads the header once, so consumers that need the full API must omit this flag on the first include. Document public API parameters in the include.
- Use `READYUP_LIBRARY` for ReadyUp detection on initial load, reload and removal.

## 6.12.6 — 2026-12-21

- Require the `callvote_core` library from the updated Call Vote Core provider.

## 6.12.5 — 2026-12-21

- Read the request snapshot from Call Vote Core 2.0.

## 6.12.4 — 2026-12-21

- Compile against the standalone Call Vote Core headers without renaming the client index helper.

## 6.12.3 — 2026-12-21

- Use the Core request target while pause listeners are active. Preserve the spectator transition timer and SourceMod admin targeting rules. Load [Core](../callvote_core/README.md) and [Manager](../callvote_manager/README.md) first.

## 6.12.2 — 2026-12-17

- Announce a server-initiated resume without naming Console as an administrator. Keep the player's name for admin commands.

## 6.12.1 — 2026-12-17

- Resolve the ReadyUp server name on each pause panel refresh, including automatic pauses and servers running without ReadyUp.

## 6.12.0 — 2026-12-17

- Hide elapsed time when the owner provides a countdown or play is resuming. Use neutral labels for server pauses.

## 6.11.1 — 2026-12-17

- Release the engine pause if a Versus half ends during plugin recovery. Preserve the round reset notification without announcing a live round. Keep map teardown free of client commands.

## 6.11.0 — 2026-12-17

- Resolve the panel limit using match, server and human capacity in order. Preserve other votes and menus and show the active ReadyUp configuration.
- Allow owners to publish status text and server pauses to display their trigger. Clear details on takeover or resume.

## 6.10.0 — 2026-12-17

- Add exclusive plugin pauses, caller-bound IDs, type queries and ownership loss notifications.
- Preserve the existing pause forwards and team-ready flow. Allow an admin to override a plugin pause even during its release countdown.
- Clear delayed pauses and countdowns on round and map resets. Start the release countdown when the owner unloads.
