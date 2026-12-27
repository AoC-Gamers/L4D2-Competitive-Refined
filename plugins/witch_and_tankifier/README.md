# Tank and Witch ifier!

Controls Versus boss flow and preselects Coop threat rosters and Tank checks.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/witch_and_tankifier.smx` under `competitive/`.

Debug builds also provide `sm_tank_witch_debug_profiler` and `sm_tank_witch_debug_test`.

Admin commands include `sm_tank_witch_debug_info`.

Server commands include `reset_static_maps`, `static_tank_map`, `static_witch_map`.

Public API files include [witch_and_tankifier.inc](scripting/include/witch_and_tankifier.inc).

Required providers include Left 4 DHooks, DHooks, SDK Hooks and SDK Tools. Confogl is optional. Tankifier does not require a game mode loader or its API. Standalone maps initialize after server configuration. Competitive profiles wait for Confogl readiness.

Only the Coop and Versus base modes reported by Left 4 DHooks are supported. Realism uses Coop. In Survival, Scavenge and unknown modes, Tankifier stays loaded with its API registered. It detaches Coop hooks, cancels pending adjustments and leaves spawns and Director flows untouched, even when L4D2Lib is present and both spawn toggles are off. Boss queries and setters return false. Confogl can still stage static map settings during profile loading and clear them on unload.

A switch back to Coop or Versus resumes the corresponding logic on the same map once configuration permits it. Only a Versus round start can trigger a fresh automatic roll.

## Versus settings and library changes

Tankifier tracks L4D2Lib through SourceMod library events. It watches `mp_gamemode`, `sm_tankifier_config_path`, `versus_boss_flow_min`, `versus_boss_flow_max`, `sm_tank_can_spawn`, `sm_witch_can_spawn` and `sm_witch_avoid_tank_spawn`. This also covers changes between variants with the same Versus base mode. A mode change discards the previous variant's pending roll. Changing the rules path cancels pending force commands and keeps any round adjustment for the same mode.

Library registration can precede the provider's own map initialization. Tankifier batches changes until `OnGameFrame` and reads the final values once, even when a profile clears and reapplies a path. While that work is queued, flow validation and percentage setters return false. An explicit rules command in the same CFG can read the new file immediately. With no queued changes the frame callback only checks a flag.

A standalone server can apply boss settings independently of other plugins. An unrelated profile failure does not block Tankifier. Confogl retains authority over competitive setup, including the temporary absence of its library during plugin replacement.

## L4D2Lib by mode

Coop runs without `l4d2lib.smx`. The build still uses its header. Versus needs [L4D2Lib](../l4d2lib/README.md) for map-specific limits and bans. If the adjustment timer expires before the library loads, Tankifier leaves the Director untouched and keeps the pending round or rebuild. Enable `sm_tank_witch_debug` to log the wait. Library registration resumes the work even if no ConVar changes. Once survivors have left the starting area, a delayed automatic roll becomes a passive rebuild. The second half never receives a fresh roll.

A late load in Versus or a standalone same-map switch into Versus schedules an interval rebuild after 0.5 seconds. A `round_start` observed in Coop belongs to that mode alone. For each boss marked static, Tankifier clears the Director's flow percentage and spawn flag in both halves. The map still controls the static spawn. A static Tank therefore leaves the full set of map-allowed Witch percentages available. All other bosses keep their existing percentages and spawn flags in each half. A Versus `round_start` replaces a pending rebuild with the usual round adjustment. Confogl readiness still gates initialization.

When Confogl configuration spans several mode changes on the same map, Tankifier tracks the last mode and discards round starts from previous modes. On returning to Versus, it keeps percentage writes blocked until the profile is ready. If no new Versus round has started, it rebuilds the intervals at readiness without rerolling either boss. If L4D2Lib is still missing, its arrival queues a rebuild.

A pause cancels the timer and preserves the pending adjustment. If the timer expires during profile setup, Tankifier also defers the adjustment until readiness. On resume it checks L4D2Lib and Confogl again to recover missed callbacks. Once the map is ready, Tankifier reattaches Coop hooks or resumes pending Versus work. Completed adjustments never run twice.

On resume, Tankifier checks the map name and the newest SourceMod map history entry. A level change discards the previous rules, pending commands and Coop reservations. Detecting a reload of the same map requires map history. If the pause covered standalone configuration, Tankifier initializes on the active map and rebuilds Versus intervals without rerolling live percentages. A profile still loading through Confogl must first reach readiness.

Standalone Versus compares the mode and rules path with their values before the pause. A change reloads the rules before the next adjustment. An empty path disables file rules. Unchanged settings preserve overrides. Flow limits are refreshed on resume.

## Static bosses in Versus

Tankifier reads `static_tank_map` and `static_witch_map` from the selected [L4D2Lib MapInfo](../l4d2lib/README.md#querying-other-maps). Set the appropriate flag to `1` inside an existing map section. For example, add the first flag to `c7m1_docks` and the second to `c6m1_riverbank`. Keep the existing saferoom coordinates, distances and other keys in each section.

- `IsStaticTankMap()` and `IsStaticWitchMap()` use the active map. Passing a different map name uses `L4D2_GetMapValueIntByName` from L4D2Lib 3.4.0 without selecting a new map. Older providers still support active-map lookups. Named queries on those providers only see command registrations and standalone rules.
- A command registration, a standalone static flag or a nonzero MapInfo flag marks that boss as static. A missing or zero flag never cancels another source. Existing competitive CFGs can keep using `static_tank_map <map>` and `static_witch_map <map>`.
- During Confogl setup, commands can register maps while MapInfo reads wait for the profile to be ready. Outside Versus, static queries retain their existing behavior without reading MapInfo.
- `reset_static_maps` clears command registrations and applicable standalone overrides. Flags in MapInfo remain in effect. Changes affecting the active map invalidate flow intervals for the next flow query or adjustment. A rebuild clears a static boss in both halves without rerolling the other boss. Moving the Tank cannot restore a dynamic Witch on a static Witch map.

## Optional standalone Versus rules

The default value of `sm_tankifier_config_path` is empty. Standalone Versus then uses MapInfo and server commands. Coop and competitive matches managed by Confogl ignore the standalone file even if the path is set. Existing competitive CFGs need no changes.

To opt in, install your own KeyValues file under SourceMod and set the path before the first half starts. Refined does not install a standalone rules file. With Game Mode Loader, put this line in the Versus profile after loading L4D2Lib and Tankifier.

```cfg
gml_addcvar sm_tankifier_config_path "configs/witch_and_tankifier.cfg"
```

For a server without Game Mode Loader, use `sm_tankifier_config_path "configs/witch_and_tankifier.cfg"` in the server configuration. An example file follows.

```text
"Maps"
{
    "c1m1_hotel"
    {
        "tank_ban_flow"
        {
            "opening" { "min" "0"  "max" "80" }
            "closing" { "min" "85" "max" "100" }
        }
        "force_witch_map" "0"
    }
    "c4m2_sugarmill_a"
    {
        "tank_ban_flow"  { "min" "77" "max" "100" }
        "witch_ban_flow" { "min" "77" "max" "100" }
    }
    "c4m5_milltown_escape"
    {
        "static_tank_map" "1"
        "static_witch_map" "1"
    }
}
```

Repeated map sections combine. The spawn toggles and static flags take priority. A static flag disables the corresponding flow spawn. A force value of 0 disables it, 1 through 100 overrides the roll and -1 restores normal selection. Each ban includes both endpoints and adds to MapInfo restrictions. An empty set of allowed percentages disables the roll. Moving the Tank rebuilds Witch eligibility from the original map intervals. Removing a Tank exclusion can restore a blocked Witch while preserving a manual disable.

The server command `reload_tankifier_config` and admin command `sm_reload_tankifier` (config access) reload the file. A successful reload or a path change cancels pending force commands from the old rules. A failed manual reload keeps both the last valid rules and any pending command. Setting the path to an empty string disables file rules.

Reapplying a profile can temporarily clear the path. Tankifier rebuilds the map intervals and the current Tank exclusion from the final settings before the next query or percentage change. Map bans still apply when a caller ignores the Tank exclusion. Reloading rules preserves any pending round adjustment and clears only the flows marked static during the rebuild.

With a file active, the server commands `force_tank_map <percent>`, `force_witch_map <percent>` and `reset_force_spawns` override the current map until reload or mode or map change. They schedule a fresh adjustment of both bosses during the first half only. `reset_static_maps` also clears the loaded static flags and force values, keeping the ban intervals.

After a successful command adjustment, `L4D2_OnBossFlowsForced()` signals that both flows and spawn flags are ready to read. A disabled boss has a cleared flag. Regular round starts, passive interval rebuilds and failed adjustments do not fire this forward.

When Tankifier finishes a Versus round adjustment deferred by a plugin pause, profile setup or a late map provider, it fires `L4D2_OnBossFlowsResumed()` after writing both bosses. A force command applied in the same adjustment fires only `L4D2_OnBossFlowsForced()`. Neither forward fires for an interval rebuild or a failed adjustment.

A passive rebuild fires `L4D2_OnStaticBossFlowsCleared(bool tank, bool witch)` once if it clears a nonzero Director flow or a pending spawn flag for a static boss in either half. The two arguments identify the affected bosses. Listeners can keep the other boss's cached percentage. This also applies when the first query after a rules reload triggers the rebuild.

Versus flow queries and setters require a configured Versus map, L4D2Lib and a ready or unloaded Confogl profile. This includes requests to disable a boss with a zero percentage.

## Coop threat rosters

Tankifier uses the Coop base mode reported by Left 4 DHooks. It keeps the Director's initial order of Witch (7), Tank (8) and gap (9), including on late load. It plans the current pending Tank check and reserves the next 32 rosters. Each consumed entry is replaced at the back of the queue. This is a rolling window, so longer maps can continue using it.

Each reservation holds two Fisher–Yates choices, a potential swap and a Tank check. Rejection sampling gives 48 equally likely combinations from the plugin's own random stream. Each of the six orders is equally likely. When the previous encounter was a Tank, a leading Tank swaps with either remaining slot with equal probability. This leaves four equally likely orders. The Tank check passes in three out of four cases independently of the order.

### Director integration

- Initialization and round resets can shuffle more than once. Tankifier accepts the engine's new order and starts a fresh queue. A following round start keeps that plan.
- During play both exhaustion paths advance the cursor to 3. Tankifier verifies the Director and previous roster, lets the native shuffle run, then replaces only the three class entries after verifying a valid result at index 0. The engine retains its random calls, cursor and eligibility flag.
- When a rejected or excluded final entry exhausts the roster inside `GetThreatType`, selection continues in the same area. Tankifier restores the original threshold of 75 before the shuffle and applies the new pending decision immediately if reachable. A temporary threshold of 100 or 0 controls only the Tank roll. The original comparison is restored on return.
- A gap consumes a zone. A rejected or excluded candidate consumes only a slot. The Director retains script vetoes, forced encounters, placement and eligibility. A failed placement can generate a new Tank check for the same slot without replacing the remaining queue. Active finales bypass roster writes and Tank checks.

When Coop pauses or switches to Versus, Survival or Scavenge on the same map, Tankifier saves the current roster unless selection or a placement retry is in progress. The snapshot survives switches between these modes, pauses in Survival or Scavenge and delayed Coop initialization during profile setup.

When the Coop hooks return, Tankifier reuses the pending Tank check, all 32 reservations and the queue position without drawing again only if the Director pointer, roster order and index still match. A Coop or Versus round start, map end, match unload, unknown mode or pause in Versus invalidates the snapshot. A shuffle that restores the same order and index while the hooks are detached is indistinguishable from an unchanged roster.

The admin command `sm_tank_witch_debug_info` shows the current pending Tank check and previews the next reserved order, the alternative following a Tank and the reserved check. A reservation alone does not imply that a corresponding NAV marker exists. Versus percentage setters return false in Coop. Versus spawn toggles do not suppress Coop spawns.

### Reading decisions and reservations

`GetCoopTankDecision(int &slot, bool &accepted)` returns true for a pending random decision. The slot is zero-based. A false return means no decision is available. An accepted check does not guarantee a Tank spawn. Queries never draw again or invoke the selector. Query again after a roster change or placement attempt. Consumers supporting older versions should check native availability.

`GetCoopThreatRoster(int ahead, int lastThreat, int roster[3], bool &accepted)` previews a reservation relative to the current queue head. Pass 1 for the next order or up to 32 for later orders. Pass the class that consumed the final slot of the preceding order, or 9 if the selector skipped that slot. This lets the provider resolve the consecutive Tank restriction using the same choices as the live shuffle.

The query returns false for invalid inputs, an unstable or mismatched roster, a placement retry, an active finale or inactive Coop hooks. On success the three classes and the Tank check are available even if Tank eligibility has expired. The caller must apply eligibility and script restrictions. Each preview is read-only and expires when the queue advances or resets. [Boss Percents](../l4d_boss_percent/README.md#how-estimates-work) reads reservations on demand.

### Installation and compatibility

Install [Source Scramble 0.8.2](../../extensions/sourcescramble/README.md) and [witch_and_tankifier.txt](gamedata/witch_and_tankifier.txt) under the server's SourceMod extensions and gamedata directories respectively. Both are included in the Refined Linux package. Update the SMX and gamedata together. Load the plugin in the desired profile. No auxiliary extension is needed.

On Linux x86, the plugin resolves both Director functions independently. A change in server file size, CRC or function spacing alone does not disable Coop preselection. The plugin checks the roster, index and eligibility offsets at `0x444`, `0x450` and `0x4F5`, the shuffle operands for the three roster entries and cursor, and the comparison at selector offset `0x7E`. Recheck these bindings after game updates. Keep other writers off both function pages while the detours are installed. If a check fails or a required capability or file is missing, the Director keeps its native random check. Check the SourceMod log for initialization failures.

See the [changelog](CHANGELOG.md).

## Credits and source code

CanadaRox, Sir, devilesk, Derpduck, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/witch_and_tankifier.sp).

Standalone Versus rules and dynamic Witch adjustment adapted from [lechuga and contributors in AoC-L4D2-Vanilla at revision 8c40a63b](https://github.com/AoC-Gamers/AoC-L4D2-Vanilla/blob/8c40a63b90c9f8f1c175e0d5091cee20cbee7328/left4dead2/addons/sourcemod/scripting/witch_and_tankifier.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
