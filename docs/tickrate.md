# Tickrate and NextBot scheduling in Left 4 Dead 2

[Documentation](../README.md#documentation) · [Server configuration](server-configuration.md) · [Rate presets](../templates/cfg/server_rate/)

Changing tickrate changes the time available for each simulation step. At 100 ticks per second, the server has 10 ms per tick. At 120 it has 8.33 ms. A horde that consumes 5 ms of CPU time per tick would use half of the first interval and 60% of the second. This is why Refined sets the NextBot budget alongside the network rates.

The four presets are starting points for testing. The tick intervals follow from the engine calculation. The CPU budgets, bandwidth limits and door speeds are tuning choices. The 128-tick examples explain a historical recommendation and have no corresponding preset in Refined.

## Changing the server tickrate

For a 60-tick server, start SRCDS with `-tickrate 60` and put exactly one rate preset in the active per-map CFG.

```cfg
exec "server_rate/T60.cfg"
```

Restart the process after changing the launch option. The bundled [Tickrate Enabler](../vsp/tickrate_enabler/src/tickrate_enabler.cpp#L77-L90) returns a tick interval of `1 / 30` second by default. It reads `-tickrate` and returns `1 / T` for a requested rate `T` above 10. This check alone does not establish that an arbitrary rate is playable.

The [server template](../templates/cfg/server.cfg) selects T100 as an example. Executing a different CFG changes the associated settings while the process keeps its original simulation interval. When upgrading, remove the three old `nb_update_*` assignments from the per-map CFG. A later assignment would undo the preset on every map change. Keep `fps_max` in [autoexec.cfg](../templates/cfg/autoexec.cfg). Setting it to zero removes a frame cap and leaves the tick interval under Tickrate Enabler's control.

## From seconds to ticks

Let `T` be the simulation tickrate in Hz and `F` the value of `nb_update_frequency` in **seconds**. Despite its name, this ConVar specifies an interval. Lowering it requests more frequent AI updates until the interval rounds to zero.

```text
tick_seconds = 1 / T
tick_ms      = 1000 / T
N            = max(0, floor(F / tick_seconds + 0.5))
bot_hz       = T / N    (only when N >= 1)
```

[NextBotManager::Update](https://binaries.l4d2node.org/b/server_srv.so/f/0x00759cd0) rounds the interval to whole ticks and distributes work across frames. For a positive interval, the manager aims to schedule roughly `ceil(active bots / N)` updates per frame. Bots can be deferred when they compete for CPU time.

### Presets and the previous shared interval

| Preset | Tick length (ms) | Ticks at the old `0.01` | `nb_update_frequency` (s) | `nb_update_maxslide` (ticks) | `nb_update_framelimit` (ms) | Budget / tick |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [T30](../templates/cfg/server_rate/T30.cfg) | 33.333 | 0 | 0.033333 | 1 | 15 | 45% |
| [T60](../templates/cfg/server_rate/T60.cfg) | 16.667 | 1 | 0.016667 | 1 | 8 | 48% |
| [T100](../templates/cfg/server_rate/T100.cfg) | 10.000 | 1 | 0.010000 | 1 | 5 | 50% |
| [T120](../templates/cfg/server_rate/T120.cfg) | 8.333 | 1 | 0.008333 | 1 | 4 | 48% |
| 128 (calculation only) | 7.813 | 1 | 0.0078125 | 1 | 4 | 51.2% |

All four presets request **one tick between updates**. At 60, 100 and 120 ticks, the old `0.01` already rounded to one tick. Writing the reciprocal makes the intended interval explicit. The budget changes for T60 and T120. T100 retains [SirPlease's settings](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/cfg/server.cfg#L82-L88).

**T30 changes how the scheduler runs.** At 30 ticks, `0.01 × 30 = 0.3`, which rounds to zero. [ShouldUpdate](https://binaries.l4d2node.org/b/server_srv.so/f/0x00758d10) immediately permits an update when `N < 1`, bypassing its usual budget and deferral checks. Zero therefore does not disable AI. With `0.033333`, the interval rounds to one tick and those checks apply again.

### How the CPU budget works

The [reference server defaults](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/server/nextbot/nextbotmanager.cpp#L23-L26) are a 0.1-second interval, two ticks of deferral and a 15 ms budget on a release PC build. Use SourceMod BaseCommands to query the effective values on the target server.

- `nb_update_framelimit` is a shared target in milliseconds per frame. [NotifyEndUpdate](https://binaries.l4d2node.org/b/server_srv.so/f/0x00758e70) adds elapsed time across bot updates. A scheduled bot normally runs while the accumulated time remains below the positive limit.
- `nb_update_maxslide` is the number of extra ticks after the scheduled interval at which a delayed bot becomes eligible for catch-up. With `N = 1` and `maxslide = 1`, this path becomes available two ticks after the last update.
- The [catch-up check](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/server/nextbot/nextbotmanager.cpp#L625-L661) can admit late work beyond the ordinary budget. For a scheduled bot it compares the measured time with twice the limit. Execution can overrun either threshold. Neither the budget nor the slide setting guarantees a precise completion time.

Refined starts near half a tick of CPU time, rounded to whole milliseconds, and keeps the 15 ms reference budget at T30. For example, `1000 / 120 / 2 ≈ 4.17 ms` gives a 4 ms starting point. These values have not been benchmarked on a loaded server.

If horde frame times are poor, test a two-tick interval while keeping the other settings fixed. At 120 ticks, `0.016667` requests 60 updates per second. At 128 ticks, `0.015625` requests 64. Measure the effect on movement and collisions as well as CPU time.

## Network rates and gameplay

The [AoC presets](../cfg/README.md#credits-and-source-code) use the following conventions. See the [per-map settings table](server-configuration.md#per-map-settings) for exact values.

| Setting | What changes with the preset | What to verify |
| --- | --- | --- |
| `sv_minrate`, `sv_maxrate`, `net_splitpacket_maxrate` | Each uses `1000 × T` bytes/s. This is a bandwidth policy. Actual traffic depends on the game state. | [Tickrate Enabler removes the stock upper bounds](../vsp/tickrate_enabler/src/tickrate_enabler.cpp#L141-L143). Check plugin loading if rates stay at 30000. |
| `sv_minupdaterate`, `sv_maxupdaterate`, `sv_mincmdrate`, `sv_maxcmdrate` | The templates set snapshot and command rate bounds to `T`. | Check player and spectator rates separately. [SpecRates](../plugins/specrates/scripting/specrates.sp#L106-L199) can change the minimums during a match. |
| Interpolation and network pacing | Both server interpolation ratio bounds stay at 0. `net_maxcleartime` stays at 0.0001 seconds. | Check actual client interpolation and choke. These settings alone do not establish the client's interpolation delay. |
| `tick_door_speed` | [Tickrate Fixes](../plugins/TickrateFixes/scripting/TickrateFixes.sp#L68-L79) applies a [multiplier to the original door speed](../plugins/TickrateFixes/scripting/TickrateFixes.sp#L144-L149). T30 and T60 use 1.0, T100 uses 1.67 and T120 uses 2.0. | Compare the same door on the same map. See [rotating door speed](door-speed.md) for the VPhysics step and simulated timings across all four presets. |

A delay expressed in ticks also changes duration. Five ticks span about 167 ms at 30 Hz and 50 ms at 100 Hz. Review plugins that assume a fixed number of ticks represents a duration. To measure the configured tickrate in SourcePawn, use `1.0 / GetTickInterval()`, as [SpecHUD does](../plugins/spechud/scripting/spechud.sp#L592). A busy server can still fall behind that target.

### Gravity and landing speed

Refined leaves `sv_gravity` at the server's configured value across all four presets. The engine integrates acceleration over elapsed time, while the velocity used for fall damage is sampled on simulation ticks. See [gravity and fall damage](gravity.md) for the effect on jumping, the damage calculation and the limits of the model.

### Common infected and Witches

Low values of `nb_update_frequency` have been associated with common infected and Witches getting stuck at corners and commons pushing one another aside. Ben [added Resolve Collision Fix to Rework on 25 September 2023](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/6a03258db3c705e92103d49b50ba2a874d1923a9) to address those symptoms.

SirPlease [reverted a later update on 10 January 2026](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/500f40e942a7c32afac32a67cf86ef5af3d712a9) after further reports involving common infected. Refined bundles [BHaType's Resolve Collision Fix 1.8](../extensions/l4d2_resolve_collision_fix/README.md) with matching gamedata. Check the extension and test locomotion at the selected rate. A successful load alone cannot establish that a problem has disappeared.

## Why old 128-tick guides mention 0.037

The historical launch arguments addressed **Boomer vomit range**. The game uses frame time in [CVomit::UpdateAbility](https://binaries.l4d2node.org/b/server_srv.so/f/0x004e5f20). The historical and bundled plugins handle those reads differently.

1. On 19 October 2017, Sir Please published the [Server4Dead launch example](https://github.com/SirPlease/Server4Dead-Project/blob/1a919974a25d25434f1f16ca9560598809317b9e/Dedicated%20Server%20Fresh%20Start/srcds1#L15-L20). Its [Tickrate Enabler README](https://github.com/SirPlease/Server4Dead-Project/blob/1a919974a25d25434f1f16ca9560598809317b9e/Tickrate%20Enabler/README.md#L16) links `-frametime 0.037 -frametime_override 0.037` to vomit range above 100 ticks.
2. On 4 October 2020, [Craicered brought the advice into Rework](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/9f3eb41c19fd81bfd50645e4cfdddfdf8d8e051e). The [referenced script](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/Dedicated%20Server%20Install%20Guide/srcds1#L17-L40) keeps those arguments in comments. Its active example launches at 100 ticks.
3. On 8 November 2024, [Rework updated Tickrate Enabler for rates above 100](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/f832b7255a750ec857dc9227479b29865a43b371). Refined uses [jensewe's revision `aaabd7f0`](../vsp/tickrate_enabler/README.md).

Static inspection of the [2017 Linux HyperV plugin](https://github.com/SirPlease/Server4Dead-Project/blob/1a919974a25d25434f1f16ca9560598809317b9e/Tickrate%20Enabler/addons/tickrate_enabler.so) gives the following fallback calculation for its Boomer patch. The inspected file has SHA-256 `a12601dbb326ea02c81b04c09ad62eb64accf59bf9202effaef87effdc0ee1f6`.

```text
historical Boomer frame time (seconds) = (T / 100) / 30
```

| Ticks/s | Simulation interval (s) | Historical Boomer fallback (s) | Refined Boomer patch (s) |
| ---: | ---: | ---: | ---: |
| 30 | 0.033333 | 0.010000 | 0.033333 |
| 60 | 0.016667 | 0.020000 | 0.033333 |
| 100 | 0.010000 | 0.033333 | 0.033333 |
| 120 | 0.008333 | 0.040000 | 0.033333 |
| 128 | 0.0078125 | 0.042667 | 0.033333 |

At 128 ticks the old plugin accepted `-frametime` to replace its calculated 0.042667 seconds with 0.037, about 13.28% lower. No reader for `-frametime_override` was found in that binary. The available sources do not establish who chose 0.037 or how they derived it.

**Omit both arguments with Refined.** The bundled [Boomer patch](../vsp/tickrate_enabler/src/boomervomitpatch.cpp#L36-L109) supplies a fixed 0.033333333 seconds to the affected reads, approximating the original 30 Hz behavior. The bundled plugin reads neither historical flag. The server still simulates at `1 / T`. Entering 0.037 as `nb_update_frequency` at 128 ticks would instead request one AI update every five ticks, or 25.6 Hz.

## Verification on a development server

1. Record the server build, OS, map, game mode, player count, launch arguments and preset. Check `plugin_print`, `sm plugins list` and `sm exts list` for Tickrate Enabler, BaseCommands, Tickrate Fixes and Resolve Collision Fix. Check the logs for failed patches, missing gamedata or unknown commands.
2. Confirm the tick interval separately from the network settings. Query `sm_cvar nb_update_frequency`, `sm_cvar nb_update_maxslide` and `sm_cvar nb_update_framelimit` without values. Recheck after a map change, both Versus halves and a match reset. Follow the [profile verification steps](server-configuration.md#verify-on-a-development-server) for player and spectator rates.
3. Repeat a quiet section, a horde and a Tank fight under comparable conditions. Record server frame times, CPU usage and client choke. Compare high frame times with `1000 / T` ms. For a short diagnostic sample, record the original `nb_update_debug` value, enable it with `sm_cvar nb_update_debug 1`, inspect deferred updates and budget messages, then restore the original value. Disable diagnostic logging during timing comparisons.
4. Observe common infected in crowds, corners, low openings and ledge climbs. Check Witch movement, door timings and Boomer range from fixed positions against a 30-tick reference. Repeat with the same player roles and map geometry.
5. Change one setting at a time. If results regress, restore the previous preset and launch option together, restart and repeat the checks. Keep observed results separate from the calculated targets above.

## Evidence and limits

The review on 15 December 2026 compared the [historical 3kh0 mirror](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/server/nextbot/nextbotmanager.cpp#L530-L697) with the Linux `server_srv.so` functions published by [L4D2Node](https://binaries.l4d2node.org/). The mirror is unofficial and incomplete. L4D2Node refreshes its decompilations after game updates, so function addresses can change. The inspected export did not identify an exact server build. These findings describe the code paths reviewed. Windows behavior, patch loading and performance on a particular host require independent verification.
