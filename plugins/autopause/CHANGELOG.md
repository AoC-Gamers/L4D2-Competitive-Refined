# L4D2 Auto-pause changelog

## 2.6.7 — 2026-12-26

- Polish the automatic pause and resume notices in regional translations. Install the updated phrase files with the plugin.

## 2.6.6 — 2026-12-26

- Add 27 languages for all 11 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 2.6.5 — 2026-12-26

- Clarify messages about the number of missing players and when play resumes. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 2.6.4 — 2026-12-26

- Revise the Spanish wording for the number of missing players and when play resumes. Install the updated Spanish phrase file with the plugin.

## 2.6.3 — 2026-12-26

- Complete the Japanese and Korean translations. Install the full translations directory with the plugin.

## 2.6.2 — 2026-12-26

- Expose `AUTOPAUSE_LIBRARY` for library lookups. Document public API parameters in the include.
- Track ReadyUp and Pause through `READYUP_LIBRARY` and `PAUSE_LIBRARY` at startup and when either provider loads or unloads.

## 2.6.1 — 2026-12-17

- Keep the disconnect classification in the API and server log. Show the reconnection deadline once and avoid repeating the triggering player’s name.

## 2.6.0 — 2026-12-17

- Confirm the actual team after the engine commits the change before restoring the spawn timer, reporting restoration or starting the countdown.
- Show the original player's name, team, disconnect cause, next recovery deadline and pending count on the Pause panel.

## 2.5.0 — 2026-12-17

- Publish the AutoPause library with an optional manager, per-player recovery queries and lifecycle forwards.
- Track authenticated SteamID64 values, individual deadlines and original teams across reconnects. Restore the infected spawn timer before reporting the return to the team.
- Limit automatic resume to owned pauses. End recovery safely on overrides, provider loss, manager unload and round resets.

## 2.4.2 — 2026-12-15

- Use the cached team during disconnects and read the infected spawn timer only while the player entity is available. This keeps timeout pauses working during teardown.
- Updated the Spanish pause message.
