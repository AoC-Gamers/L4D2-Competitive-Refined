# [L4D2] Boss Percents/Vote Boss Hybrid changelog

## 3.4.5 — 2026-12-26

- Clarify fixed boss spawns in Traditional Chinese. Install the updated phrase files with the plugin.

## 3.4.4 — 2026-12-26

- Add 27 languages for all 21 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 3.4.3 — 2026-12-26

- Clarify fixed spawn positions and map progress. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 3.4.2 — 2026-12-26

- Distinguish fixed, disabled and absent Tank and Witch spawns. Install the updated Spanish phrase file with the plugin.

## 3.4.1 — 2026-12-26

- Make `!cur` and `!current` aliases of `!boss`. All five commands show enabled bosses and private survivor progress. During setup they can show progress before boss data is ready.
- Register commands and natives directly in their startup callbacks. Reset encounter state in `ResetRound()` and handle Dark Carnival Remix messages in the chat event.
- Read display ConVars when preparing chat replies and the ReadyUp footer. Changing team visibility only affects chat.
- Complete the Japanese and Korean translations. Install the full translations directory with the plugin.

## 3.4.0 — 2026-12-23

- Expose `L4D2_BOSS_PERCENTS_LIBRARY` and use the public library names to track Confogl, ReadyUp and Tankifier.
- Mark Versus flow predictions as pending immediately after an update request. Keep observations and static bosses visible and notify waiting consumers when the new sample is ready.
- Limit chat commands, progress queries and encounter monitoring to Coop and Versus. Resume on a supported mode change without reloading the plugin.
- Register the three boss forwards alongside the natives in `AskPluginLoad2`.
- Allow changes in the Linux and Windows server module sizes while retaining the Director and NAV offset checks for Coop predictions.
- Show pending, living and dead encounters together in standalone Versus boss commands, including multiple Witches on Sugarmill. Keep the scheduled display for competitive matches, Remix, automatic announcements and ReadyUp.
- Track pending Director spawns independently of observed bosses in standalone Versus. Reuse the stored schedule for ready Confogl profiles and Dark Carnival: Remix.
- Expose survivor progress, encounter counts, individual rows, the next prediction and prediction status in Coop and Versus. Add `L4D2_OnBossPredictionChanged` and `L4D2_OnBossEncounterChanged` while retaining the original Versus getters and forward.
- Recover standalone setup missed during a pause. Discard stale percentages, encounters and NAV data when resuming on a different map.
- Refresh display ConVars and recover map setup if Confogl became ready during a pause.
- Keep the scheduled Versus sample after early update requests. Cancel timers on pause and resume sampling or Coop activation work after checking the mode and providers.
- Remove stale Director percentages from chat, stored values and ReadyUp when Tankifier clears a static boss during a delayed rebuild.
- Refresh cached Versus percentages and the ReadyUp footer when Tankifier completes a paused round adjustment after the first sample.
- Refresh stored Versus percentages and ReadyUp when Tankifier applies a standalone force or reset command. Honor explicit zeroes even after the round announcement.
- Handle `!cur` and `!current` in `l4d_boss_percent.sp`. Replace the [archived Current plugin](../current/README.md) in all bundled profiles. Append one private progress line to boss commands without dispatching a second command. Keep the Versus buffer out of Coop.
- Display Coop predictions as `[68%, ~82%]` for activation and estimated spawn location. Show `~82%` alone when activation is unavailable.
- Strike through only the digits of recorded Tank and Witch percentages on confirmed Coop deaths, including static encounters.
- Keep the original Coop spawn percentage for each recorded Witch. Read live flow only for Witches without a valid spawn record.
- Assign Coop roster slots in predicted Active Area Set activation order. Fall back to spawn order for all remaining markers if any activation estimate is unavailable.
- Follow optional Tankifier reservations across Coop roster changes. Keep the next activation per type and stop at the first unavailable order. Update both plugins to enable the preview.
- Identify the Witch bride on `c6m1_riverbank` in both modes and the Versus ReadyUp footer. Merge her live entity with the static entry after a late load.
- Show the map-specific train Tank percentage with a localized static label in Coop chat, Versus chat and the Versus ReadyUp footer on `c7m1_docks`. Keep independent Director encounters separate.
- Show one sorted percentage line per boss in Coop. Merge recorded spawns and living Witches by entity reference. Keep distinct encounters at the same percentage.
- Highlight one pending encounter per boss. Update all four translations with the plugin.
- Keep the last activation estimate for each pending NAV area while recalculating routes in the same Coop attempt. Remove it when the new search finds no qualifying route.
- Use the optional Coop decision from Witch and Tankifier 2.5.0 to skip a rejected Tank and reuse its area for the next roster entry. Older versions retain the roster estimate.
- Reset percentages, timers and Coop observations when switching modes on the same map. Respect Confogl profile changes and support standalone servers without ReadyUp or Witch and Tankifier.
- Read each Versus half independently, retain known percentages after a spawn and ignore malformed Dark Carnival Remix messages.
- Update the SMX and all four translations together. Remove separate `current.smx` loads from custom profiles. Existing commands, settings and public natives remain compatible.

## 3.3.0 — 2026-12-15

- Notify listeners through `L4D2_OnBossPercentsUpdated` when stored Tank or Witch percentages change. Keep single-digit Dark Carnival Remix percentages and validate callers before replying.
