# Tank and Witch ifier! changelog

## 2.5.6 — 2026-12-27

- Wait for L4D2Lib through SourceMod library events when a server wakes from hibernation or switches to Versus. Resume pending work without a game mode loader dependency. Preserve Confogl readiness checks.
- Refresh Versus intervals when flow settings change. Cancel stale force commands on a rules change and prevent an old round roll from carrying into a new variant or a live game.

## 2.5.5 — 2026-12-26

- Add 27 languages for all 6 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 2.5.4 — 2026-12-26

- Clarify messages about Tank spawn thresholds and Coop rules. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 2.5.3 — 2026-12-26

- Revise the Spanish wording for Tank spawn thresholds and Coop rules. Install the updated Spanish phrase file with the plugin.

## 2.5.2 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 2.5.1 — 2026-12-26

- Provide English and Spanish messages about Tank spawn thresholds and Coop rules. Install the base and Spanish phrase files with the plugin.

## 2.5.0 — 2026-12-24

- Read static Tank and Witch flags from each competitive profile’s `mapinfo.txt` alongside standalone Versus rules. The `static_tank_map` and `static_witch_map` commands remain available to custom profiles. Use the bundled L4D2Lib 3.4.5 for cross-map queries.
- Rebuild stale flow intervals after static registrations change. Keep static Witches excluded when the Tank percentage changes.
- Expose `WITCH_AND_TANKIFIER_LIBRARY` and track profile readiness and MapInfo availability through `CONFOGL_LIBRARY` and `L4D2LIB_LIBRARY`.
- Restrict automatic flow adjustments and spawn vetoes to Versus. Stay idle outside Coop and Versus and preserve deferred initialization through unknown modes during Confogl setup.
- Register the three boss flow forwards alongside the natives in `AskPluginLoad2`.
- Install `gamedata/witch_and_tankifier.txt` with the updated SMX. Coop now checks the Director functions and patch sites independently of the server file size, CRC and distance between functions.
- Recover standalone setup missed during a pause. Drop pending adjustments, map rules and Coop reservations if the map changed while paused.
- Defer expired adjustments during Confogl setup, recover readiness missed while paused and restore Coop hooks after deferred resumption.
- Restore percentage writes when a Versus to Coop to Versus switch finishes during Confogl setup. Rebuild intervals at readiness and ignore round starts from the intermediate mode.
- Notify consumers through `L4D2_OnStaticBossFlowsCleared` when an interval rebuild clears inherited static boss flows or flags.
- Reject Versus percentage changes during profile setup, including zero-percent requests with cached intervals.
- Refresh L4D2Lib and Confogl availability on resume. Wait for profile readiness and signal `L4D2_OnBossFlowsResumed` when an interrupted Versus round adjustment completes.
- Cancel pending force commands on a path change or successful rules reload while preserving round adjustments and interval rebuilds.
- Apply changes to `sm_tankifier_config_path` missed during a plugin pause before resuming standalone Versus. Keep pending overrides only when the path is unchanged.
- Resume an interrupted Versus flow adjustment once after a plugin pause. Discard pending work on mode, map or profile reset.
- Fire `L4D2_OnBossFlowsForced` after applying standalone force and reset commands to both bosses.
- Expose reserved Coop orders and Tank rolls through the optional read-only `GetCoopThreatRoster` native. Rebuild consumers with the updated include.
- Keep the initial Coop roster and reserve the next 32 orders and Tank checks on supported Linux servers. Preserve the original shuffle probabilities, the consecutive Tank restriction and the 75% acceptance rule. Install the Coop gamedata and Source Scramble 0.8.2 to enable this path.
- Apply reserved orders on roster exhaustion, including nested selection after a rejected final slot. Preview the next order with `sm_tank_witch_debug_info`.
- Allow Coop to load without L4D2Lib. Versus still requires L4D2Lib for map-specific boss flow adjustments.
- Expose the pending check through `GetCoopTankDecision`. Keep the Director in control of actual spawns and prevent Versus flow settings and spawn vetoes from affecting Coop.
- Add opt-in standalone Versus map rules through `sm_tankifier_config_path`. Support static and forced spawns, inclusive flow bans and reload commands. Keep Confogl profiles independent of the file.
- Preserve map restrictions when a standalone Tank moves and restore a blocked Witch only when the Tank caused the block.
- Rebuild Versus intervals without rerolling on late load, profile reload or same-map mode changes. Clear the Director's flow and spawn flag in both halves for static bosses only, before applying Tank exclusions to Witch intervals.
- Recover missing intervals on first use when L4D2Lib arrives late. Reapply map bans after a profile reload before validating or moving either boss.
- Preserve the Coop queue position, all 32 reservations and the pending Tank check across Coop pauses and same-map visits to Versus, Survival and Scavenge when the Director, roster and index still match. This includes pauses in Survival and Scavenge and delayed hook reactivation after Confogl setup.
