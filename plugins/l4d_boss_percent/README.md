# [L4D2] Boss Percents/Vote Boss Hybrid

Shows Tank and Witch encounters in Coop and standalone Versus. Competitive profiles display their scheduled percentages. The plugin leaves placement to the game or other plugins.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d_boss_percent.smx` under `competitive/`.

## Commands and settings

`!boss`, `!tank`, `!witch`, `!cur` and `!current` are aliases. Each shows the enabled bosses and sends one private progress line to the caller. Progress remains available during Confogl setup and while the first boss sample is pending. Automatic boss announcements and the ReadyUp footer omit progress.

The [progress calculation](scripting/l4d_boss_percent/l4d2_survivor_progress.sp) follows the leading living survivor, including bots. Backtracking or losing the leader can lower the value. Only Versus adds `versus_boss_buffer`. Progress stays between 0% and 100%. Missing survivor or navigation data, or a missing buffer in Versus, gives an unavailable reply.

When upgrading, install the full set of Boss Percents translations with the SMX. The ZIP excludes standalone Current. Remove any separate `current.smx` load from custom profiles so only one plugin handles the commands.

| ConVar | Default | Effect |
| --- | --- | --- |
| `l4d_global_percent` | `0` | Set to `1` to share the boss lines with the caller's survivor or infected team. Spectators get private replies. |
| `l4d_tank_percent` | `1` | Show the Tank in chat and on the ReadyUp panel. |
| `l4d_witch_percent` | `1` | Show the Witch in chat and on the ReadyUp panel. |

## Standalone Versus chat

In normal Versus, all five commands list encounters in order of increasing percentage. The chat uses the same snapshot as the encounter API. Sorting the display preserves API indexes and keeps separate encounters at the same percentage.

- Red marks a pending encounter. The chat library can substitute its fallback color when no infected player can supply red.
- Green marks an observed spawn. Its location can differ from the scheduled percentage. A confirmed death strikes through the digits only.
- Map spawns and the Director's next spawn can coexist. On `c4m2_sugarmill_a`, a pending Witch at 36% and two living Witches at 46% and 58% appear as `<Witch> 36%, 46%, 58%`. Killing the first Witch changes the line to `<Witch> 3̶6̶%, 46%, 58%`.

Each half starts with its own encounters. Confogl matches, Dark Carnival Remix, automatic announcements and the ReadyUp footer keep the scheduled display. Loading Confogl without activating a profile leaves standalone reporting available.

## Static map encounters

On `c7m1_docks`, Coop and Versus chat identify the train encounter with a localized suffix, for example `<Tank> 75% (Static)`. The Versus ReadyUp footer uses the same percentage and label in the server language. Other Tanks keep their own percentages. The plugin does not change the Director's schedule, the public percentage natives or the conditions for showing ReadyUp.

The [static encounter module](scripting/l4d_boss_percent/static_spawns.sp) reads the origin of `spawn_train_tank_coop` or `spawn_train_tank_versus`, depending on the current mode. The percentage is the spawn location on the navigation mesh. The door interaction starts the encounter. Reaching the displayed percentage alone does not trigger it.

The plugin checks the area under the spawn point, then the nearest area within 100 units. If neither yields valid flow, the label appears alone and the next query retries. If a map modification removes the spawn entity before it is found, normal reporting applies. The plugin clears its cached location on round, map and mode changes.

In Coop and standalone Versus, the first Tank spawning within 64 units of the train spawn point replaces the pending entry with an observed one. A Tank elsewhere at the same rounded flow stays separate.

On `c6m1_riverbank`, the `bridewitch` spawner defines the Witch bride's position for Coop, Versus and the Versus ReadyUp panel. The map creates her at mode start. The plugin checks the bride model and tracks her entity reference on spawn or on the first live query after a late load. Her static entry remains at the map position, and ordinary Witches at the same percentage retain their own entries.

## Coop

In Coop and Realism, all five commands show one sorted line per enabled boss. For example, a player might see the following lines.

```text
<Tank> [68%, ~82%]
<Witch> 2̶6̶%, [32%, ~53%], 38%, 46%, 59%
<Current> 23%
```

- Green values show observed positions. The plugin keeps the last ten valid spawn locations per type for the current attempt. A recorded Witch keeps her original percentage even if she moves or dies.
- A confirmed death strikes through the digits of the original percentage, leaving the percent sign and any static label untouched. The chat uses the Unicode combining long stroke overlay (U+0336). Its appearance depends on the client font.
- A red pair such as `[68%, ~82%]` shows the predicted activation at 68% survivor progress and the estimated spawn location near 82% of the route. The two values describe different positions. The pair sorts by activation. When activation is unavailable, only `~82%` appears. The chat library uses its fallback color when there is no infected client to supply red.
- An empty line shows the localized equivalent of `None`. It means the plugin has no usable observation or prediction for that boss. Zero percent is valid. A disabled boss still shows its disabled state.

The plugin matches `witch_killed` by Witch entity reference and `player_death` by Tank user ID and class. A disappearing entity alone does not confirm death. Different bosses at the same percentage remain separate. Living Witches that predate a late load are included while alive. The report lists up to twenty observed positions per type and reserves room for one prediction. A new attempt clears all observations.

At `witch_spawn`, the plugin records the percentage at the spawn origin using `L4D2Direct_GetTerrorNavArea`. Only living Witches without a valid record use `L4D_GetInfectedFlowDistance`. If that flow is unavailable or outside the map range, the plugin checks the area under the Witch. These fallback percentages can change as the Witch moves and are never saved as spawn locations. Survivor progress uses the same unadjusted flow scale in Coop.

### Activation and location

For an encounter near 30%, a survivor at 21% progress might bring its marked area into the Active Area Set. The line then shows `[21%, ~30%]`. After a successful spawn the recorded location replaces the pair. Any survivor can trigger the encounter. A detour, a different elevation or a blocked passage can change the entry point. The estimate describes the earliest qualifying route area. It can be behind the current leader if that player took another path.

The [Active Area Set calculation](scripting/l4d_boss_percent/active_area.sp) reads the effective `ZombieSpawnRange` with `z_spawn_range` as the default. A reverse shortest-path search filters potential origins on `NAV_SPAWN_ESCAPE_ROUTE`. Starting at the lowest flow, a forward search confirms whether the marked area enters the active set. The search uses the distance from the origin center to each NAV rectangle in XY, a strict path limit of 1.5 times the range, first discovery in distance order, ground links in both directions, directed ladders and elevator landings. Blocked areas and `STOP_SCAN` are excluded.

The plugin processes up to 96 areas or 256 search nodes per frame in Coop. When a NAV blocking event or `UpdateBossPercents()` triggers a rebuild, reports keep the last activation estimate for each pending NAV area ID. A door can change the route, so this estimate may be stale until the search reaches that area. Each completed search replaces its estimate or removes it if no route qualifies. A consumed marker drops out of the report even during a rebuild.

A new attempt, map, mode or Confogl profile clears the estimates. A change in spawn range or maximum map flow also invalidates them. Before the first result, or if graph validation fails, reports show only the possible spawn location. This fallback also applies when a map exceeds 16,384 areas, 65,536 links, 32 markers or a local adjacency limit. Observed positions remain available during the search.

### How estimates work

The [Coop module](scripting/l4d_boss_percent/coop.sp) caches marked area IDs per attempt. Each request checks which areas still carry `NAV_SPAWN_THREAT` and reads the live Director roster, cursor and Tank eligibility. A gap spends a marker. A script exclusion, an ineligible Tank or a rejected Tank roll spends only a roster slot. This applies even when Tank display is off.

When every remaining marker has a valid Active Area Set estimate, the simulation orders markers by unrounded activation distance. Ties use spawn distance, then NAV area ID. For example, on one Riverbank route the marker at 54% activated around 22%, before the marker at 43% activated around 31%. Both were gaps in that run.

If any estimate is missing or outside the map's flow range, the entire set uses spawn distance and then NAV area ID. Chat still shows each selected marker's valid activation estimate, including 0%. The simulation checks the remaining markers again on the next request.

[Witch and Tankifier](../witch_and_tankifier/README.md#coop-threat-rosters) supplies two optional queries. `GetCoopTankDecision()` covers the current Tank slot. `GetCoopThreatRoster()` previews up to 32 subsequent orders and their Tank rolls. If the final slot is skipped, the next order starts on the same marker. If a Tank takes the final slot, the next order uses the after-Tank permutation. The simulation assumes successful placement and excludes further ordinary Tanks after the first. Each additional Witch still spends a marker, but only the first pending prediction per type appears in chat.

For example, on Riverbank the script excludes random Witches. With an initial order of Witch, gap, Tank and a rejected Tank roll, only the gap spends a marker. If the next order is gap, Witch, Tank and the Tank roll passes, the Tank prediction uses the third marker's activation. The static bride remains independent.

Update both SMX files together to enable this preview. The plugin checks each native independently. Without the current decision it uses the live roster estimate. If the preview is missing, exhausted or invalid, the estimate stops at that boundary and keeps earlier results. Requests never advance the queue or draw random numbers.

Passing the random check still leaves eligibility, script restrictions and placement to the Director. Activation order or a displaced spawn can change later results. Scripted encounters can occur independently. Active finales, forced spawns and prohibited bosses suppress estimates.

On Linux and Windows x86, the plugin checks three field displacements at known positions in the server module before reading the Director. A change in file size alone does not disable predictions. An unreadable module, a mismatched displacement or an invalid roster, index or Tank flag disables estimates. Living Witches and recorded spawns remain available. The Active Area Set has separate NAV checks. If those fail, predictions use spawn distance without an activation estimate.

The [Director reference](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/server/terror/director.cpp#L6756-L7004) shows that an encounter can produce a Tank, a Witch or neither, and placement can move. The [Versus schedule](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/server/terror/director_versus.cpp#L676-L699) is specific to that mode. Coop chat replies are on demand. The plugin skips ReadyUp predictions and automatic announcements. Both stored percentage natives return `-1`. Observations use the encounter forwards and leave the Versus update forward unchanged.

## Map setup and mode changes

Standalone Coop and Versus initialize in `OnConfigsExecuted`. With Confogl, [LGO_CanInitializeMap](../confoglcompmod/scripting/include/confogl.inc) handles a profile replacement or a late load. A pending profile waits for `LGO_OnMatchModeReady`. Unloading the profile cancels deferred work and clears saved percentages.

Once the map is configured, `L4D_OnGameModeChange` handles base mode changes without a map reload. A switch clears the previous percentages, timers, Coop observations and cached threat areas. Only the Coop and Versus base modes reported by Left 4 DHooks are supported. Realism uses Coop. In Survival, Scavenge and unknown modes the plugin stays loaded, stops encounter monitoring and leaves all five chat commands silent. Progress and stored percentages return `-1`, encounter counts return zero and prediction status is `Prediction_Unavailable`. Returning to Coop or Versus reactivates the plugin. Mode changes during Confogl setup cannot start a sample before the profile is ready.

On resume, Boss Percent checks the map name and the newest SourceMod map history entry. A level change clears the previous spawns, percentages and NAV data. Detecting a reload of the same map requires map history. If the pause covered standalone configuration, the plugin starts the Coop NAV search or schedules the first Versus sample on the active map. During Confogl setup it waits for profile readiness.

## Versus round timing

- The normal sample runs five seconds after both map setup and round start, allowing Tankifier to adjust spawns. A late load or a switch into Versus schedules a sample after one second if round start was missed. A new round replaces that sample with the normal five-second delay. Each half reads its own spawn flags and flow. A boss that already spawned may have lost its pending flag, so a fresh load cannot always recover its percentage.
- `UpdateBossPercents()` coalesces refresh requests over 0.1 seconds. The scheduled round or mode-switch sample still runs after an early refresh. A live countdown reads pending changes immediately.
- Pausing Boss Percent cancels its timers. On resume it checks the current mode and providers. Chat replies and the ReadyUp footer read the current display settings when rendered, including changes made during a pause. The plugin recovers a missed Confogl ready signal, preserving the normal round delay. An already configured Versus map gets a fresh sample after one second. A pending announcement still runs once in the same round. In Coop it restarts the NAV search while retaining recorded spawns.
- A passive Tankifier rebuild can clear inherited Director percentages for static bosses. `L4D2_OnStaticBossFlowsCleared(tank, witch)` invalidates only those cached percentages and refreshes ReadyUp. The other boss keeps its recorded value even after it spawns.
- After a standalone force or reset command, Tankifier signals `L4D2_OnBossFlowsForced()`. Boss Percent rereads both flows, including disabled bosses, and updates ReadyUp and subscribers. Ordinary samples still preserve announced percentages when the Director clears a flag after a spawn.
- If Tankifier finishes an interrupted Versus round adjustment after Boss Percent has sampled the Director, `L4D2_OnBossFlowsResumed()` refreshes both stored values and the existing ReadyUp footer. If the first sample is still pending and no values have been read, the normal timer handles it.
- ReadyUp displays a single footer line and announces the result when the round goes live. Without ReadyUp, survivors leaving the start area trigger the announcement. Without Tankifier the plugin skips static spawn detection.
- Dark Carnival Remix supplies percentages through map messages. A malformed message leaves the last valid value intact. Values carry over to the second half and clear at map end.

## Integration

The [public API](scripting/include/l4d2_boss_percents.inc) keeps the original Versus schedule separate from [observed encounters and predictions](scripting/l4d_boss_percent/encounters.sp). `GetStoredTankPercent()`, `GetStoredWitchPercent()` and `L4D2_OnBossPercentsUpdated` retain their previous semantics. Both getters return `-1` in Coop. `UpdateBossPercents()` invalidates cached Coop area IDs or requests a Versus refresh. The footer index stays at `-1` until ReadyUp accepts the line.

### Encounter queries

| Native | Result |
| --- | --- |
| `L4D2_GetSurvivorProgress()` | The same 0–100 value as `!cur`, or `-1` when unavailable. This works before boss setup completes. |
| `L4D2_GetBossCount(type)` | Number of observations and predictions for `Boss_Tank` or `Boss_Witch`. Invalid types return zero. |
| `L4D2_GetBossEncounter(type, index, row)` | Copies the zero-based row into a `BossEncounter`. Invalid arguments return false and leave the output unchanged. |
| `L4D2_GetNextBoss(type, row)` | Copies the first predicted encounter, ordered by activation or spawn percentage. An unlocated static encounter comes last. Returns false without modifying the output if none is known. |
| `L4D2_GetBossPredictionStatus(type)` | Availability of the prediction for this type. Check this before interpreting an empty result. |

`Prediction_Unavailable` covers unsupported modes, invalid types and unavailable sources. `Prediction_Pending` indicates setup, an initial sample or a requested flow refresh in progress. `Prediction_Partial` indicates incomplete coverage, for example a missing activation estimate or an unconfirmed Tank roll. `Prediction_Ready` can have zero pending encounters. Even a complete estimate remains subject to Director placement and map scripts.

```sourcepawn
#include <sourcemod>
#include <l4d2_boss_percents>

public void L4D2_OnBossPredictionChanged(BossType type)
{
    BossEncounter row;
    if (L4D2_GetNextBoss(type, row))
        PrintToServer("Boss %d, activation %d, spawn %d, estimated %d",
            type, row.activationPercent, row.spawnPercent, row.estimated);
}
```

Each row carries `type`, `state`, `activationPercent`, `spawnPercent`, `isStatic` and `estimated`. Unknown percentages use `-1`. A recorded spawn at 0% is valid. `Boss_Predicted` includes both map encounters and scheduled bosses. In Coop the Director location is estimated. A live fallback for an unrecorded Witch is also estimated. `Boss_Alive` means the plugin observed the boss without confirming its death. `Boss_Dead` requires a death event. A Tank controller change keeps the recorded position.

Observations precede predictions. The snapshot retains ten recorded positions per type and can include live Witches up to twenty non-static observations, plus a static encounter and one Director prediction. Matching percentages can belong to different bosses. Use a fresh count when enumerating. Indices belong to one snapshot and can change between updates.

After the first Versus sample, each new standalone snapshot checks the Director's pending flags for the current half. A pending Tank or Witch keeps its own predicted row even if other bosses of the same type are alive or dead. When the flag clears, the row disappears even if the plugin missed the spawn event. The legacy getters retain their announced percentages.

With a ready Confogl profile, snapshots reuse the percentages sampled after configuration and explicit updates. A non-static observation replaces the scheduled row for its type. Dark Carnival: Remix uses the same rule with its scripted percentages. Confogl without an active profile follows the standalone path. Snapshots wait during profile transitions.

In Versus, `UpdateBossPercents()` immediately marks both flow predictions as `Prediction_Pending` because it requests a single sample for Tank and Witch. The encounter API omits the previous flow predictions until the sample completes. Recorded encounters and independent map spawns remain visible, including the static Tank on Docks. The legacy percentage getters keep their last values during the refresh.

### Change notifications

- `L4D2_OnBossPredictionChanged(type)` reports a change in availability or predicted rows. If a consumer reads a pending snapshot and the refresh finishes before the next frame, the forward signals completion even when the percentage stays the same. Moving a prediction to another index alone does not trigger this forward.
- `L4D2_OnBossEncounterChanged(type, index, state)` reports a new or changed row. `Boss_Unknown` indicates that the index disappeared. Consumers may read the updated list inside either callback.

Read the initial snapshot when joining an active round. Events invalidate the cached result and coalesce notifications on the next frame. Getters share a snapshot for up to 0.25 seconds between invalidations. With subscribers, a half-second check also detects changes without spawn events, such as a consumed gap. Reading the snapshot never advances the roster. No chat or ReadyUp output is generated by these queries.

Older builds also report version 3.4.0. Consumers that support those builds should include the API with `REQUIRE_PLUGIN` undefined, track `LibraryExists("l4d_boss_percent")` and check the availability of the new natives with `GetFeatureStatus` before calling them.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `confoglcompmod.smx`, `readyup.smx`, `witch_and_tankifier.smx`.

The package includes [translations](translations/).

[Changelog](CHANGELOG.md)

## Credits and source code

Spoon, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_boss_percent.sp).

CanadaRox and Visor wrote the [original survivor progress plugin at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/current.sp). Refined shares the adapted calculation with [standalone Current](../current/README.md).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/l4d_boss_percent.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
