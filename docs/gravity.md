# Gravity, jumping and fall damage at different tickrates

[Documentation](../README.md#documentation) · [Server configuration](server-configuration.md) · [Tickrate and NextBot scheduling](tickrate.md) · [Rotating doors](door-speed.md)

**Refined leaves `sv_gravity` under server control at 30, 60, 100 and 120 ticks.** The stock value is `800` Source units per second squared. [Tickrate Fixes](../plugins/TickrateFixes/README.md) used to set it to `750` on startup. The Refined build removes that assignment, keeps the door adjustments and leaves the game's fall damage calculation intact.

The distinction matters when comparing a drop across servers. The game applies gravity over elapsed time, but it samples the player's downward speed on discrete ticks. A small change in the last recorded speed can produce a large difference in damage. Lowering gravity moves the damage closer to the 30-tick reference for some drops and farther away for others. It also changes how high and how long players jump.

## Upgrading an existing server

The change ships as `fixes/TickrateFixes.smx` version `1.4.2`. The [upstream plugin](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/TickrateFixes.sp#L68-L90) checked gravity in `OnPluginStart` regardless of tickrate. Its unload callback restored door speed only. An existing process can therefore retain `750` after a hot reload.

1. Install the updated plugin and restart the server during maintenance. Check the plugin version with `sm plugins info` and the plugin number shown by `sm plugins list`.
2. Query `sv_gravity` in the server console after the first map loads. Expect `800` with stock settings, or the value chosen in your local configuration.
3. Check it again after loading a match, changing maps and resetting the match. [General fixes](../cfg/generalfixes.cfg#L9) loads Tickrate Fixes during competitive setup. The value should survive a plugin reload.
4. If the value changes unexpectedly, inspect the active server CFG, launch options, Confogl settings and other plugins. Keep an intentional custom value in the configuration that owns it. None of the four [rate presets](../templates/cfg/server_rate/) writes this ConVar.

## Where 750 came from

The [ZoneMod binary in Server4Dead's 2017 release](https://github.com/SirPlease/Server4Dead-Project/blob/1a919974a25d25434f1f16ca9560598809317b9e/Competitive%20Configs/addons/sourcemod/plugins/optional/zonemod/TickrateFixes.smx) contains the string `sv_gravity`, the constant 750 and an embedded August 2016 date. The [source published in February 2020](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/d1ab1b9ca20256679f65ffd2a41f1e9e77fb78c9/addons/sourcemod/scripting/TickrateFixes.sp#L109-L111) explicitly sets the value. The available history does not explain how the authors chose 750.

[SirPlease described unexpected fall damage at 60 ticks](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/68#issuecomment-585844708) and was unsure whether gravity needed adjustment. In 2021, honey-power [published jump and fall measurements](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/376) comparing the 30-tick game with higher rates. The discussion considered 765 and [a rough estimate of 773](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/376#issuecomment-1553216229). The investigator [later recommended keeping gravity constant](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/376#issuecomment-1553391027) and treating fall damage separately. None of those values was established as a universal correction.

## How gravity scales with tickrate

For an airborne player moving normally, [StartGravity](https://binaries.l4d2node.org/b/server_srv.so/f/0x00458450) applies half the vertical change before movement. [FinishGravity](https://binaries.l4d2node.org/b/server_srv.so/f/0x00457d40) applies the remaining half. With positive Z pointing up, a stationary environment, normal time scale and a player gravity multiplier of one, a full free-fall step reduces to the following calculation.

```text
dt = 1 / tickrate
vertical_speed -= gravity × dt / 2
height         += vertical_speed × dt
vertical_speed -= gravity × dt / 2
```

| Tickrate | Tick duration | Downward speed gained per tick at 800 | At 750 |
| ---: | ---: | ---: | ---: |
| 30 | 33.333 ms | 26.667 units/s | 25.000 units/s |
| 60 | 16.667 ms | 13.333 units/s | 12.500 units/s |
| 100 | 10.000 ms | 8.000 units/s | 7.500 units/s |
| 120 | 8.333 ms | 6.667 units/s | 6.250 units/s |

After one uninterrupted second at gravity 800, all four rates add 800 units/s of downward speed. The velocity samples are closer together at higher tickrates. Setting gravity to 750 reduces acceleration by 6.25% at every rate, including the 30-tick reference.

The 60 Hz compensation used for [rotating doors](door-speed.md) addresses the interaction between game ticks and a physics shadow controller. The player movement calculation above already uses elapsed time. Applying the door multiplier to gravity would change the acceleration itself. Gravity also affects other systems. The Linux [physics initialization code](https://binaries.l4d2node.org/b/server_srv.so/f/0x00778630) reads `sv_gravity` when setting up the physics environment.

## Why jump height changes

[CTerrorGameMovement::DoJump](https://binaries.l4d2node.org/b/server_srv.so/f/0x004fbcb0) uses a reference height of 57 units and a reference acceleration of 800. One path starts with about 301.993 units/s. Another accounts for the change in the player's origin when adjusting the collision hull. With normal surface scaling, no fatigue and no special movement, the simplified equations are

```text
offset = vertical change in origin during takeoff
launch_speed = sqrt(2 × 800 × (57 − offset))
height_at_time(t) = offset + launch_speed × t − gravity × t² / 2
continuous_peak = offset + launch_speed² / (2 × gravity)
```

At gravity 800 the peak is 57 units for either path under these assumptions. At 750 the same impulse produces a peak of 60.8 units with zero offset or 59.6 units with an illustrative 18-unit offset. The observed peak also depends on which ticks straddle the apex. These examples do not predict every stance, surface, special infected movement or jump sequence.

### Published gameplay measurements

The following values are rounded from [honey-power's tests in Rework issue 376](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/376). They predate the Refined build.

| Tickrate | Gravity | Recorded peak (units) | Time to land |
| ---: | ---: | ---: | ---: |
| 30 | 800 | 56.82 | 600 ms |
| 100 | 800 | 56.98 | 610 ms |
| 100 | 750 | 59.58 | 650 ms |
| 100 | 765 | 58.78 | 640 ms |

At 100 ticks, moving from 800 to 750 added about 2.6 units of height and 40 ms in the air in this test. That difference can affect ledge clearance and horizontal reach. Whether a particular route changes requires testing on the map.

## How the game decides fall damage

[PlayerMove](https://binaries.l4d2node.org/b/server_srv.so/f/0x0045de90) records downward velocity while airborne. During ordinary walking movement it can retain the largest downward sample. [FullWalkMove](https://binaries.l4d2node.org/b/server_srv.so/f/0x00458560) advances movement and [CategorizePosition](https://binaries.l4d2node.org/b/server_srv.so/f/0x0045b230) checks for ground. [CheckFalling](https://binaries.l4d2node.org/b/server_srv.so/f/0x00454b80) then uses the stored speed. Contact with the floor can occur between sampling points. The speed carried into the damage calculation can differ from the instantaneous speed at contact.

For an ordinary survivor landing on stationary ground, [FlPlayerFallDamage](https://binaries.l4d2node.org/b/server_srv.so/f/0x0050c380) uses the excess above the safe speed. With the reference defaults `fall_speed_safe = 560` and `fall_speed_fatal = 720`, the calculation simplifies to

```text
v = recorded downward speed in units/s
raw_damage = 100 × (max(0, v − 560) / (720 − 560))²
```

| Recorded speed (units/s) | 560 | 580 | 600 | 620 | 640 | 660 | 680 | 700 | 720 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Raw damage | 0 | 1.56 | 6.25 | 14.06 | 25 | 39.06 | 56.25 | 76.56 | 100 |

The curve is quadratic. An extra 20 units/s from 560 to 580 adds 1.56 damage. The same increment from 700 to 720 adds 23.44. The formula can return values above 100. Actual health loss depends on game rules, rounding, player state and any modifiers. Infected use a separate branch.

### Why changing gravity cannot reproduce every drop

These are the original investigator's [reported damage values](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/376), rounded to two decimals. The labels follow the report, which did not publish precise starting heights.

| Drop | 30 ticks, 800 | 100 ticks, 800 | 100 ticks, 750 | 100 ticks, 765 |
| --- | ---: | ---: | ---: | ---: |
| Very small | 0.69 | 5.06 | 0.74 | 1.21 |
| Small | 6.25 | 5.06 | 1.76 | 2.49 |
| Medium | 34.03 | 45.56 | 30.77 | 34.57 |
| High | 88.13 | 88.13 | 63.70 | 67.19 |

At 750, the very small drop came within 0.05 damage of the reference. The high drop lost more than 24 damage relative to the same reference. A global gravity change also alters every jump between those drops. Refined therefore leaves any future fall damage correction separate from Tickrate Fixes.

## Reproducing the four-rate comparison

The following arithmetic model explores 171 synthetic drop heights from 180 through 350 units, two gravity settings and four tickrates. The 1,368 cases describe a survivor walking off a stationary ledge at zero vertical speed. They are independent of the gameplay measurements above.

The model assumes a level floor, normal time scale and a two-unit ground probe, consistent with the [historical movement source](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/shared/gamemovement.cpp#L4408). After the player walks off the edge, the first half-step of gravity sets up the next airborne move. Each subsequent move adds a full step between successive velocity samples. After `n` airborne moves, downward travel is `g × n × (n + 1) / (2 × T²)`. The last pre-movement sample is `(n − 0.5) × g / T`.

This Python example prints the assumed height, tickrate, gravity, sampled speed and raw damage. The integer comparison avoids floating-point drift at the modeled ground boundary.

```python
def walk_off(height, rate, gravity):
    moves = 0
    while gravity * moves * (moves + 1) < 2 * (height - 2) * rate**2:
        moves += 1
    speed = (moves - 0.5) * gravity / rate
    damage = 100 * (max(0, speed - 560) / 160) ** 2
    return speed, damage

for height in range(180, 351):
    for rate in (30, 60, 100, 120):
        for gravity in (800, 750):
            print(height, rate, gravity, *walk_off(height, rate, gravity))
```

### Selected model results

| Drop (units) | Gravity | T30 damage | T60 damage | T100 damage | T120 damage |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 226 | 800 | 0.69 | 4.34 | 5.06 | 5.25 |
| 226 | 750 | 0.02 | 0.30 | 0.74 | 1.28 |
| 284 | 800 | 34.03 | 39.06 | 45.56 | 47.27 |
| 284 | 750 | 23.46 | 27.40 | 30.77 | 29.48 |
| 320 | 800 | 84.03 | 76.56 | 85.56 | 87.89 |
| 320 | 750 | 63.50 | 57.43 | 62.26 | 66.65 |

For the 226-unit drop at 800, T30 reaches the ground probe on move 22 with a stored speed of 573.33 units/s. T100 reaches it on move 75 with a stored speed of 596 units/s. The acceleration is identical. The final samples land at different points along the trajectory. At 320 units, T60 produces *less* damage than T30 with the same gravity. Damage need not increase monotonically with tickrate.

Several model values coincide with the published examples. The exact heights in those tests remain unknown, so the matches cannot establish the original geometry. The uniform grid also says nothing about how often players encounter each drop.

## Limits and in-game checks

The [L4D2Node](https://binaries.l4d2node.org/) links point to Linux decompilations whose addresses may change after game updates. The inspected export did not identify an exact server build. The 3kh0 mirror is incomplete and unofficial. The numerical model omits hull traces, floating-point tolerances, moving platforms, water, ledge grabs, special movement, map-specific damage suppression and plugin intervention.

To test on a development server, keep the game build, profile, survivor, starting coordinates, health and landing surface fixed. Record the effective tick interval and query `sv_gravity`, `fall_speed_safe` and `fall_speed_fatal` before each series.

1. At 30 ticks and gravity 800, record a standing jump on flat ground and a repeatable walk-off from each ledge. Keep jumps and walk-offs in separate series. Measure the peak relative to the starting origin and the time to land.
2. Repeat at 60, 100 and 120 ticks with the same gravity. Record the last airborne `m_flFallVelocity`, the game's reported fall damage and the actual health change separately. Repeat each drop enough times to expose differences in takeoff timing.
3. For a legacy comparison, change only gravity to 750 in the test environment. Restore the previous value after the series. Verify that loading or unloading Tickrate Fixes leaves both the stock value and a custom value untouched.
4. Recheck after a map change, both Versus halves and a match reset. Confirm that [door speeds](door-speed.md) still follow the selected rate preset. Record any map-specific exception before attributing a difference to tickrate.
