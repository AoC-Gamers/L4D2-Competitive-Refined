# Rotating door speed at different tickrates

[Documentation](../README.md#documentation) · [Server configuration](server-configuration.md) · [Tickrate and NextBot scheduling](tickrate.md)

All four presets aim to preserve the travel time specified by the map. For a 90° door authored at 200°/s, the target is **450 ms**. In the isolated Linux physics experiment, the median travel time fell from 580 to 450 ms with [T100](../templates/cfg/server_rate/T100.cfg) at `1.67` and from 562.5 to 445.8 ms with [T120](../templates/cfg/server_rate/T120.cfg) at `2.0`. The time until a player can pass through the doorway still needs measurement in game.

On an existing server, update the active preset in `left4dead2/cfg/server_rate/`. Use `tick_door_speed "1.67"` in `T100.cfg` or `tick_door_speed "2.0"` in `T120.cfg`. Keep a single assignment and check `sm_cvar tick_door_speed` after a map change and after loading a match. The ZIP ships optional templates separately from `competitive/`. Copying only the competitive files leaves local presets untouched.

## From a map setting to a moving door

[Tickrate Fixes](../plugins/TickrateFixes/README.md) tracks `prop_door_rotating` and `prop_door_rotating_checkpoint`. It captures the speed of existing doors at plugin startup and [hooks newly spawned doors](../plugins/TickrateFixes/scripting/TickrateFixes.sp#L68-L121). Each [ConVar change](../plugins/TickrateFixes/scripting/TickrateFixes.sp#L123-L149) applies the multiplier to the [saved speed](../plugins/TickrateFixes/scripting/TickrateFixes.sp#L184-L189). Changing from 1.3 to 1.67 on a 200°/s door sets its speed to 334°/s. The previous 260°/s value does not compound.

[Tickrate Enabler](../vsp/tickrate_enabler/README.md) selects the simulation interval at startup. Tickrate Fixes accepts a multiplier and keeps its upstream default of 1.3. Each rate preset supplies its own multiplier. [General fixes](../cfg/generalfixes.cfg#L9) also loads the plugin for competitive play. Check the effective value if a profile reloads it. This setting has no direct effect on sliding doors, elevators or NextBot scheduling.

[BeginOpening](https://binaries.l4d2node.org/b/server_srv.so/f/0x007fbc30) and [BeginClosing](https://binaries.l4d2node.org/b/server_srv.so/f/0x007fc4f0) pass the door speed to [AngularMove](https://binaries.l4d2node.org/b/server_srv.so/f/0x007f6530). For a door rotating about a single axis, the calculation reduces to the following equations.

```text
A = remaining angle in degrees
S = saved speed in degrees per second
M = tick_door_speed
map travel time       = A / S
commanded speed       = S × M
commanded travel time = A / (S × M)
```

For a full 90° swing at T100, the new commanded duration is about 269.5 ms. Why would that give about 450 ms of travel? The answer depends on how much of the requested motion survives each physics update.

## Two clocks govern movement

1. **The server requests motion.** At tickrate `T`, a normal simulation tick lasts `1 / T` seconds. [PhysicsPusher](https://binaries.l4d2node.org/b/server_srv.so/f/0x007929e0) limits the move to the remaining travel time. [PhysicsPushRotate](https://binaries.l4d2node.org/b/server_srv.so/f/0x00791c70) advances the entity's local clock and can undo the advance when blocked.
2. **VPhysics follows the requested angle.** [Door initialization](https://binaries.l4d2node.org/b/server_srv.so/f/0x007f3750) creates a physics object with a shadow controller. The controller tries to move that object toward the angle requested by the game. In the inspected Linux export, [CPhysicsHook::LevelInitPreEntity](https://binaries.l4d2node.org/b/server_srv.so/f/0x00778630) sets the physics step to `0x3c888889` as a 32-bit float, about 0.016667 seconds or 60 Hz. [PhysFrame](https://binaries.l4d2node.org/b/server_srv.so/f/0x0077bec0) advances the environment using scaled game time. The experiment assumes normal time scale.
3. **The engine reconciles the two angles.** [VPhysicsUpdatePusher](https://binaries.l4d2node.org/b/server_srv.so/f/0x00614190) compares the physical orientation against the requested angle and controller target. For the single rotating object studied here, an angular difference above 0.5° triggers another check. A difference above 0.01° between the physical object and controller target can lead to a partial or full reversal of that tick's rotation and local time. The [historical source mirror](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/server/baseentity.cpp#L2803-L2984) helps identify these checks.

At 100 Hz, the server requests a new angle every 10 ms. The 60 Hz physics step takes about 16.67 ms. Some server ticks therefore see the previous physical angle. In the experiment this discrepancy was enough to undo motion even with an empty doorway.

### Estimating the multiplier

For the unobstructed doors tested here, a useful approximation is that about 60 of every 100 requested steps contribute to travel at T100. The fraction depends on angular speed, the physics checks above and the alignment of both clocks. The following estimate assumes that a missed physics step costs roughly one requested step.

```text
estimated speed = S × M × min(1, 60 / T)
estimated time  = A / estimated speed
M for map speed ≈ max(1, T / 60)
```

At T100, `100 / 60 = 1.666…`, rounded to `1.67`. The estimated speed is `200 × 1.67 × 0.6 = 200.4°/s`. At `1.3` it is only `156°/s`. The engine does not compute this multiplier automatically. Very slow doors, partial swings, collision responses and other physics steps can produce different results.

| Preset | Server tick | Multiplier for nominal speed, estimated | Configured multiplier |
| --- | ---: | ---: | ---: |
| [T30](../templates/cfg/server_rate/T30.cfg) | 33.33 ms | 1.00 | 1.0 |
| [T60](../templates/cfg/server_rate/T60.cfg) | 16.67 ms | 1.00 | 1.0 |
| [T100](../templates/cfg/server_rate/T100.cfg) | 10.00 ms | 1.67 | **1.67** |
| [T120](../templates/cfg/server_rate/T120.cfg) | 8.33 ms | 2.00 | **2.0** |

At T120, `120 / 60 = 2.0`. A door authored at 200°/s receives a command of 400°/s. With roughly half the requested steps contributing to travel, the estimated speed is 200°/s. The previous multiplier of 1.6 gave an estimate of 160°/s.

## Which doors the experiment represents

The local Left 4 Dead 2 installation reported version 2.2.4.3. The survey read entity lump 0 from 57 campaign files matching `update/maps/c*m*_l_0.lmp`. It counted the two tracked classes by their `distance` and `speed` keys before any game logic, Stripper changes or plugins ran.

| Door definitions | Count | Distance | Speed | Nominal travel |
| --- | ---: | ---: | ---: | ---: |
| Standard | 841 | 90° | 200°/s | 450 ms |
| Checkpoint | 96 | 90° | 200°/s | 450 ms |
| Standard | 49 | 102° | 200°/s | 510 ms |
| Other standard configurations | 12 | 90° to 180° | 1 to 200°/s | Varies |

The 90° example represents 937 of 998 definitions (93.9%). The two tested geometries together cover 986 definitions. Some doors start open or ajar. A full swing is only comparable when the initial and final angles match.

## Isolated experiment

The test used the local 32-bit Linux `vphysics_srv.so` through [HL2SDK for L4D2 at c2badaa4](https://github.com/alliedmodders/hl2sdk/blob/c2badaa4f7e763a92427ac11202c349385810cc2/public/vphysics_interface.h). The library's SHA-256 was `9666963c8c91a68d4c06492745c3a91120cefa49e88ce9c00fe50472341e353b`. The [L4D2Node exports](https://binaries.l4d2node.org/) used to interpret the server callbacks did not identify the exact server build. Function addresses can change when exports are refreshed.

### Method

The library simulated a single rectangular box, 48 × 4 × 100 Source units, with its pivot at the hinge. Each trial started with a fresh physics environment, a shadow controller and no obstacles. The test harness implemented the single-axis movement and correction logic. The library supplied the physical and target angles. SRCDS and the SourceMod plugin did not run in this experiment.

For each of the nine tickrate and multiplier pairs below, the harness tested two travel angles, two directions and 40 starting offsets (5 through 44 idle server ticks). It repeated the sweep with two physics steps. The main run used 60 Hz. The control used one physics step per server tick. This produced 2,880 deterministic trials, with 80 observations in each table cell for a given angle and physics step.

```text
duration = angle / (200 × multiplier)
while local time < duration
    request the remaining motion for at most one server tick
    advance the shadow controller and simulate one server tick
    if the active object's angular error exceeds 0.5°
        if the physical angle is within 0.01° of the controller target
            synchronize the target immediately
        otherwise
            fraction = min(1, error / requested angular step)
            if fraction >= 0.01
                undo that fraction of the rotation and local time
    count the server tick
travel_ms = 1000 × counted ticks / tickrate
```

### Results

Times are medians in simulated milliseconds. The range shows the shortest and longest 90° runs. Different starting offsets can change which server ticks advance physics. A median can fall between two whole-tick durations.

| Tickrate | Multiplier | 90° at 60 Hz | 90° range | 102° at 60 Hz | 90° control |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 30 | 1.0 | 466.7 | 466.7–466.7 | 533.3 | 466.7 |
| 60 | 1.0 | 450.0 | 450.0–450.0 | 516.7 | 450.0 |
| 100 | 1.0 | 750.0 | 740–750 | 850.0 | 460.0 |
| 100 | 1.3 | 580.0 | 570–590 | 660.0 | 350.0 |
| **100** | **1.67** | **450.0** | **440–450** | **510.0** | **270.0** |
| 120 | 1.0 | 895.8 | 891.7–900 | 1020.8 | 458.3 |
| 120 | 1.56 | 579.2 | 575–583.3 | 662.5 | 291.7 |
| 120 | 1.6 | 562.5 | 558.3–566.7 | 645.8 | 283.3 |
| **120** | **2.0** | **445.8** | **441.7–450** | **512.5** | **225.0** |

At 30 ticks, a nominal 450 ms swing takes 13.5 ticks and the first complete tick is tick 14, about 467 ms. At 120 ticks, the observed range spans 53 to 54 ticks. The 445.8 ms median lies halfway between these two durations. Both T100 and T120 target the map's nominal 450 ms.

The control shows why this setting depends on the physics environment. At 100 Hz with matched steps, `1.67` completed the 90° swing in 270 ms. If a future engine or extension synchronizes both clocks, repeat the measurement before retaining this compensation.

## Why historical values differ

The [first Rework configuration](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/50f748e32cd394a7e53625426b848161b2f7f5f6/cfg/cfgogl/zonemod/server_preference.cfg#L37-L39) suggested 2.0 at 100 ticks and 2.5 at 128. By [July 2019](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/6b34aa7c402016d58e20f13636994ee6f3aff200/cfg/server.cfg#L65-L66), the server example used 1.3. In 2020, SirPlease [reported some slowdown at 60 ticks](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/68#issuecomment-585844708) and [warned about running the fixes at 30 ticks](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/83#issuecomment-593334502). The isolated test did not reproduce a 60-tick slowdown for the 90° door. Even at a multiplier of 1.0, the plugin still clears `m_bForceClosed` when it updates all tracked doors. Refined removed the [upstream gravity adjustment](gravity.md).

AoC [changed T120 from 1.3 to 1.6 in November 2024](https://github.com/AoC-Gamers/AoC-L4D2-Competitive/commit/77c0aa9824344cd9d2e1e42433ce88d8c75cfbd7). Scaling the old T100 timing to T120 gives `1.3 × 120 / 100 = 1.56`. The corresponding 579.2 ms median is close to the old T100 result of 580 ms. The commit does not explain how the author chose 1.6. The table keeps both historical multipliers for comparison with the current presets.

## Validation on a development server

1. Record the game build, OS, map, competitive profile and actual tick interval. Check `sm plugins list` for Tickrate Fixes and query `sm_cvar tick_door_speed`. Check again on the first map, after a profile load, at halftime and after a map transition.
2. Start with the regular door at Hammer ID `329428` on `c1m1_hotel` and the checkpoint door at `2653671` on the same map. Confirm that both are present after map modifications. Verify the initial angle, lock state and original speed. For the full-swing test, let each door come to rest at an endpoint before every run.
3. For a 200°/s door, compare the previous and current multipliers under identical conditions. At T100, switching from 1.3 to 1.67 should change `m_flSpeed` from 260 to 334. At T120, switching from 1.6 to 2.0 should change it from 320 to 400. Measure from the first angular movement to the final angle using server ticks. Convert the difference to milliseconds with `1000 × elapsed_ticks / T`. Record opening and closing separately in both directions, including a 30-tick reference.
4. Test the time until a player can pass, repeated interactions and contact with a player in the doorway. Check for stalls, reversals, clipping or unexpected checkpoint behavior. Record these separately from unobstructed travel. Usage delays, map scripts, animation, player collisions and client interpolation fall outside the experiment.
5. If door behavior regresses, restore `tick_door_speed "1.3"` for T100 or `tick_door_speed "1.6"` for T120. Reload the map and verify the effective value. Retain the map, door ID, starting state and observed timings so others can reproduce the discrepancy.
