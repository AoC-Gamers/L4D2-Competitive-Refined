# Competitive profile startup CPU

Local benchmark, 2026-12-18. The sum of per-profile median process CPU times fell from 59.872 to 49.917 seconds across 25 profiles (16.63%). The mean saving was 398.2 ms of CPU per activation. These numbers measure an empty server changing profiles. They do not predict round performance or elapsed time for a player.

Confogl labels 5.0.0 through 5.4.0 below identify local test builds leading up to 3.0.0. They match the original measurements. For installation requirements, see the [Confogl changelog](../plugins/confoglcompmod/CHANGELOG.md).

## Measurement

- Linux SRCDS, L4D2 build 10097, SourceMod 1.12.0.7255, 100 tick, Versus on `c1m1_hotel`, no players. Four local processes on separate physical cores of an Intel i5-12450H. Each used its own server files.
- Sort the 25 Match Vote profile IDs alphabetically. Assign successive IDs round-robin to four servers, preserving order. Run `sm_forcematch` for the first profile per server and `sm_forcechangematch` for the rest. Each repeat starts four fresh processes. Starting the process itself is outside the sample.
- Take Linux `CLOCK_PROCESS_CPUTIME_ID` immediately before the command and again at a 1.25-second SourceMod timer after `LGO_OnMatchModeReady`. The window includes plugin replacement, the initial map reload and early timers. Check map data, active profile, voting configuration and tracking counts after each transition. Reset the last match.
- Compare the same installations with only Confogl 5.0.0 → 5.1.0, ReadyUp 10.3.3 → 10.4.0, Melee in the Saferoom 3.0 → 3.1.0 and [the protected list](../cfg/protectedplugins.cfg) replaced. All other SMX files were held constant. Measure three complete runs before and three after with callback profiling disabled. Totals in seconds were 61.658, 58.790, 60.180 before and 49.703, 49.677, 50.618 after. Each profile's result includes the cost of leaving its predecessor, so compare identical sequences. Small differences are subject to run-to-run variation.

## Where CPU time went

A separate diagnostic run used SourcePawn's profiling interface and Linux `CLOCK_THREAD_CPUTIME_ID` on the main thread. Entries below sum exclusive callback CPU across the full sequence in milliseconds. Nested callback time is excluded. These diagnostic totals include profiling overhead and should not be added to the process timings.

| Plugin | Callback group | Before | After |
| --- | --- | ---: | ---: |
| Console Spam | Plugin startup | 6087.4 | 0.0 |
| BaseCommands | Configs executed | 4353.1 | 1948.6 |
| ReadyUp | Map start, configs executed and match ready | 444.8 | 234.6 |
| Melee in the Saferoom | Map start, configs executed and match ready | 82.4 | 33.0 |

Console Spam still applies its engine patches on process startup. BaseCommands still reads the map list on map changes. Both stay resident during profile switches. Keep explicit loads so Plugin Manager can recover failed plugins. Custom protected lists must include both entries to receive these savings.

ReadyUp defers sounds and NextMod avoids precaching melee assets on the outgoing map. NextMod keeps the Scout precache early on normal map starts. The optional provider check also covers a profile switch when the previous Confogl has gone away and the new one is still loading. Entity hooks, gameplay start listeners and core providers keep their original timing.

## Validation

All 25 profiles passed the map and profile checks. ReadyUp and Melee in the Saferoom also ran without Confogl, and NextMod passed the map check with `confogl_match_restart 0`.

Cold starts of `amrv2v2` and `amrv3v3` each reported one pending ConVar in both builds. Those profiles set `sm_survivor_mvp_brevity` without loading Survivor MVP. A previous profile can leave this ConVar registered. Both measurements used the same profile CFGs. A subsequent [profile correction](../cfg/README.md#mvp-reports) loads Survivor MVP in both variants. Fresh starts now register 284 server ConVars in 2v2 and 288 in 3v3 with none pending. The CPU figures below describe the original measurements.

## Per-profile process CPU

Values are medians in milliseconds. Positive savings indicate lower CPU cost.

| Profile | Before | After | Saved | Saved (%) |
| --- | ---: | ---: | ---: | ---: |
| `acemodrv` | 2110.8 | 1839.9 | 270.9 | 12.8 |
| `amrv1v1` | 2044.3 | 1883.3 | 161.1 | 7.9 |
| `amrv2v2` | 2115.9 | 1903.7 | 212.2 | 10.0 |
| `amrv3v3` | 2034.6 | 1913.4 | 121.1 | 6.0 |
| `apex` | 2222.1 | 1783.0 | 439.1 | 19.8 |
| `deadman` | 1976.7 | 1533.7 | 443.1 | 22.4 |
| `eq` | 2218.3 | 1798.9 | 419.4 | 18.9 |
| `eq1v1` | 2175.8 | 1768.3 | 407.5 | 18.7 |
| `eq2v2` | 2258.9 | 1793.3 | 465.6 | 20.6 |
| `eq3v3` | 2177.4 | 1717.9 | 459.5 | 21.1 |
| `neomod` | 2462.5 | 2053.4 | 409.2 | 16.6 |
| `nextmod` | 2216.3 | 1760.5 | 455.8 | 20.6 |
| `nextmod1v1` | 2252.0 | 1821.1 | 430.9 | 19.1 |
| `nextmod2v2` | 2201.3 | 1758.8 | 442.6 | 20.1 |
| `nextmod3v3` | 2194.0 | 1749.0 | 445.0 | 20.3 |
| `pmelite` | 2303.0 | 1830.5 | 472.5 | 20.5 |
| `zh1v1` | 2822.9 | 2383.7 | 439.2 | 15.6 |
| `zh2v2` | 2583.8 | 2169.8 | 414.0 | 16.0 |
| `zh3v3` | 2715.0 | 2320.5 | 394.5 | 14.5 |
| `zm1v1` | 2770.0 | 2309.8 | 460.2 | 16.6 |
| `zm2v2` | 2975.4 | 2566.6 | 408.8 | 13.7 |
| `zm3v3` | 2522.6 | 2242.9 | 279.7 | 11.1 |
| `zonehunters` | 2998.6 | 2465.1 | 533.5 | 17.8 |
| `zonemod` | 3037.0 | 2480.5 | 556.5 | 18.3 |
| `zoneretro` | 2482.2 | 2069.8 | 412.4 | 16.6 |

## Profile changes in Confogl 5.3.1

On 2026-12-18 we repeated the four-server sequence above with Confogl 5.3.0 and 5.3.1. Each pass exercised 25 profiles. We excluded the four initial loads from switch metrics because they had no previous profile to unload.

A test extension sampled `CLOCK_THREAD_CPUTIME_ID` at the entry of `RM_CMD_ChangeMatch`, after each validation and cleanup step, around the unload forwards and after queuing the off configuration. The table shows medians across 21 switches per build. Each row has its own median.

| Main-thread CPU in the command | 5.3.0 (ms) | 5.3.1 (ms) |
| --- | ---: | ---: |
| Entire synchronous handler | 110.562 | 0.307 |
| Bot flag and plugin enabled state | 110.194 | <0.001 |
| Request arguments and Plugin Manager check | 0.112 | 0.108 |
| Profile validation | 0.013 | 0.012 |
| Clear previous profile | 0.042 | 0.051 |
| ClientSettings cleanup | 0.004 | 0.005 |
| Original unload forward | 0.114 | 0.106 |

Setting `sb_all_bot_game` to 0 during unload put the empty server into hibernation. The next profile immediately woke it again. This step accounted for 99.7% of the combined handler CPU in 5.3.0. Keeping the flag active during `LGO_Unload_Change` eliminated all 21 intermediate sleep/wake cycles. All four final resets still allowed hibernation in both builds. The temporary markers and CPU extension stay outside the release package.

### Full switch cost

For a separate process CPU comparison, we swapped only the packaged `confoglcompmod.smx` in the same installations. We disabled callback profiling and removed the in-command markers. The measurement window still ended 1.25 seconds after `LGO_OnMatchModeReady`.

| Pass in execution order | Mean process CPU per switch (ms) | Intermediate hibernations | Final resets with hibernation |
| --- | ---: | ---: | ---: |
| 5.3.0 A | 2014.03 | 21 | 4 |
| 5.3.1 A | 1968.02 | 0 | 4 |
| 5.3.1 B | 1850.65 | 0 | 4 |
| 5.3.0 B | 2045.08 | 21 | 4 |

Mean CPU across 42 switches per version fell from 2029.56 to 1909.34 ms, a saving of 120.22 ms (5.92%). All 21 route averages improved over the two passes. Individual runs varied, and the full window includes work outside the command. These empty-server results do not establish a saving with players connected.

For a failure check, a disposable server loaded `zonemod`. A test listener temporarily renamed the `zm1v1` directory during `LGO_OnMatchModeUnloadedEx` after the change to `zm1v1 c9m1_alleys` had passed validation. Confogl reported the missing destination, cleared the profile and map markers and set `sb_all_bot_game` to 0. The server hibernated and successfully loaded a fresh `zm1v1` match after the directory was restored.

A separate runtime pass checked 6,966 server ConVar entries across 25 competitive profiles against the previous baseline. All 59 client rules matched in order, zero server rules were pending, and the two map changes and three resets passed.

## Final unload and hibernation in Confogl 5.4.0

In 5.3.1, releasing `sb_all_bot_game` inside the unload handler let an empty server hibernate before the unload forwards and off CFG. The engine changed `z_jockey_ride_damage` from 2 to 4 and `z_ghost_delay_max` from 24 to 30. The now-retired `refined` test profile declared no balance rules. The same result occurred when loading it directly or after `zoneretro`. Blocking sleep until after plugin refresh isolated the engine reset. The server retained its Versus values until it slept, including a test with custom values 6 and 31.

To check teardown on an empty Versus lab, protect a test listener across refreshes. Record the unload reason and `sb_all_bot_game` in `LGO_OnMatchModeUnloadedEx`. In `L4D2_OnHibernationEnter_Pre` record the match state and the two server values, then return `Plugin_Continue`. Check the following order on `sm_resetmatch`.

1. The unload forward runs with `sb_all_bot_game` still set to 1.
2. The off CFG resets ConVars and Plugin Manager refreshes the plugin set.
3. The replacement Confogl instance returns to `LGO_Match_Unloaded` and releases the flag. The pre-hibernation listener sees the server's Versus values.
4. The engine enters vanilla hibernation. Values sampled at this point can reflect engine defaults. A profile switch must skip this sleep cycle entirely.

The 5.4.0 lab run covered 25 competitive profiles plus `refined`, 6,966 competitive server rules, 59 client checks, two map changes and 23 profile switches. Each of the three final resets reached the pre-hibernation callback with Confogl unloaded and the two values at 2 and 24. A separate `zm1v1` listener requested sleep during the unload forward. Hibernation Manager deferred the attempt, Confogl restored 24/1 to 2/24, and sleep followed plugin refresh. An external block preserved 6/31 until it was lifted. A server without the extension also completed the normal reset before sleep.
