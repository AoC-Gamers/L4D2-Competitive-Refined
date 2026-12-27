# SourcePawn plugin catalog

[Documentation](../README.md#documentation) · [Configuration](../cfg/README.md) · [Build instructions](development.md)

Paths below are relative to `competitive/addons/sourcemod/plugins/`. Each link opens the component README. SourceMod scans the root, `fixes/` and `anticheat/` at startup. A match can unload these plugins and load a different set. The `optional/` directory requires explicit loading. Keep its plugins there until a profile selects them.

The [Match Vote menu](../plugins/match_vote/configs/matchmodes.txt) lists the [39 competitive profiles](../cfg/README.md#competitive-profiles). The 14 AoC profiles retain native scoring. The 25 SirPlease profiles use [Scoremod+](aoc-migration.md#scoring). See [historical plugins](#historical-plugins-11) for retired providers and their replacements.

The API column lists public headers from each component. A header dependency can be mandatory at compile time while its plugin is optional at runtime. See [metadata](metadata.md) and the individual plugin notes. Shared gamedata ships once with the owner linked from each consumer.

## Imported versions

The initial import used the source at [SirPlease revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting). At that revision, 19 of the 230 published SMX files report a different version from the matching source build. For example, Plugin Manager reports `2.0.0` in the upstream binary and `1.0` when compiled from source. Refined builds all packaged plugins locally. The [AoC integration](aoc-migration.md) lists the adaptations and upgrade steps. The [Tickrate Fixes variant](gravity.md) preserves the server’s gravity setting. The two entries with `git-` versions have no declared plugin version.

## Plugin root (5)

| Server path | Version | Public API |
| --- | --- | --- |
| [`confoglcompmod.smx`](../plugins/confoglcompmod/README.md) | `3.1.10` | `confogl.inc` |
| [`l4d_pause_message.smx`](../plugins/l4d_pause_message/README.md) | `1.0` | — |
| [`left4dhooks.smx`](../plugins/left4dhooks/README.md) | `1.174.3` | `left4dhooks.inc`, `left4dhooks_anim.inc`, `left4dhooks_lux_library.inc`, `left4dhooks_silver.inc`, `left4dhooks_stocks.inc` |
| [`match_vote.smx`](../plugins/match_vote/README.md) | `1.6.7` | `match_vote.inc` |
| [`plugin_manager.smx`](../plugins/plugin_manager/README.md) | `1.2.2` | `plugin_manager.inc` |

## Fixes (69)

| Server path | Version | Public API |
| --- | --- | --- |
| [`fixes/annoyance_exploit_fixes.smx`](../plugins/annoyance_exploit_fixes/README.md) | `0.2.10` | — |
| [`fixes/bequiet.smx`](../plugins/bequiet/README.md) | `1.33.12` | — |
| [`fixes/callvote_core.smx`](../plugins/callvote_core/README.md) | `2.0.8` | `callvote_core.inc`, `callvote_stock.inc` |
| [`fixes/callvote_manager.smx`](../plugins/callvote_manager/README.md) | `2.2.29` | — |
| [`fixes/command_buffer.smx`](../plugins/command_buffer/README.md) | `2.9.1` | — |
| [`fixes/firebulletsfix.smx`](../plugins/firebulletsfix/README.md) | `1.0.3` | — |
| [`fixes/fix_fastmelee.smx`](../plugins/fix_fastmelee/README.md) | `2.3` | — |
| [`fixes/frozen_tank_fix.smx`](../plugins/frozen_tank_fix/README.md) | `2.2` | — |
| [`fixes/l4d2_ai_damagefix.smx`](../plugins/l4d2_ai_damagefix/README.md) | `1.1.0` | — |
| [`fixes/l4d2_boomer_ladder_fix.smx`](../plugins/l4d2_boomer_ladder_fix/README.md) | `git-fea1a63a` | — |
| [`fixes/l4d2_boomer_shenanigans.smx`](../plugins/l4d2_boomer_shenanigans/README.md) | `1.0` | — |
| [`fixes/l4d2_car_alarm_hittable_fix.smx`](../plugins/l4d2_car_alarm_hittable_fix/README.md) | `1.2` | — |
| [`fixes/l4d2_charge_target_fix.smx`](../plugins/l4d2_charge_target_fix/README.md) | `1.11` | — |
| [`fixes/l4d2_clipsize_reload_fix.smx`](../plugins/l4d2_clipsize_reload_fix/README.md) | `1.0` | — |
| [`fixes/l4d2_ellis_hunter_bandaid_fix.smx`](../plugins/l4d2_ellis_hunter_bandaid_fix/README.md) | `1.3` | — |
| [`fixes/l4d2_explosiondmg_prev.smx`](../plugins/l4d2_explosiondmg_prev/README.md) | `1.1` | — |
| [`fixes/l4d2_fix_changelevel.smx`](../plugins/l4d2_fix_changelevel/README.md) | `1.3.3` | `l4d2_fix_changelevel.inc` |
| [`fixes/l4d2_fix_firsthit.smx`](../plugins/l4d2_fix_firsthit/README.md) | `2.5.1` | — |
| [`fixes/l4d2_fix_ladder_collision.smx`](../plugins/l4d2_fix_ladder_collision/README.md) | `1.1` | — |
| [`fixes/l4d2_fix_rocket_pull.smx`](../plugins/l4d2_fix_rocket_pull/README.md) | `0.2` | — |
| [`fixes/l4d2_fix_tank_rock_handoff.smx`](../plugins/l4d2_fix_tank_rock_handoff/README.md) | `1.0` | — |
| [`fixes/l4d2_fix_team_shuffle.smx`](../plugins/l4d2_fix_team_shuffle/README.md) | `1.1.10` | `l4d2_fix_team_shuffle.inc` |
| [`fixes/l4d2_fullupdate_fix.smx`](../plugins/l4d2_fullupdate_fix/README.md) | `1.0` | — |
| [`fixes/l4d2_hltv_crash_fix.smx`](../plugins/l4d2_hltv_crash_fix/README.md) | `2.2` | — |
| [`fixes/l4d2_incap_fire_fix.smx`](../plugins/l4d2_incap_fire_fix/README.md) | `1.0.1` | — |
| [`fixes/l4d2_jockey_hitbox_fix.smx`](../plugins/l4d2_jockey_hitbox_fix/README.md) | `2.1` | — |
| [`fixes/l4d2_jockey_jumpcap_patch.smx`](../plugins/l4d2_jockey_jumpcap_patch/README.md) | `1.6` | — |
| [`fixes/l4d2_jockeyed_ladder_fix.smx`](../plugins/l4d2_jockeyed_ladder_fix/README.md) | `1.3` | — |
| [`fixes/l4d2_ladderblock.smx`](../plugins/l4d2_ladderblock/README.md) | `1.2` | — |
| [`fixes/l4d2_lagcomp_manager.smx`](../plugins/l4d2_lagcomp_manager/README.md) | `1.3.6` | `l4d2_lagcomp_manager.inc` |
| [`fixes/l4d2_melee_damage_control.smx`](../plugins/l4d2_melee_damage_control/README.md) | `2.1` | — |
| [`fixes/l4d2_no_post_jockey_deadstops.smx`](../plugins/l4d2_no_post_jockey_deadstops/README.md) | `1.0` | — |
| [`fixes/l4d2_null_cusercmd_fix.smx`](../plugins/l4d2_null_cusercmd_fix/README.md) | `0.2` | — |
| [`fixes/l4d2_pistol_delay.smx`](../plugins/l4d2_pistol_delay/README.md) | `1.3` | — |
| [`fixes/l4d2_rock_trace_unblock.smx`](../plugins/l4d2_rock_trace_unblock/README.md) | `1.10` | — |
| [`fixes/l4d2_script_cmd_swap.smx`](../plugins/l4d2_script_cmd_swap/README.md) | `1.0` | — |
| [`fixes/l4d2_scripted_tank_stage_fix.smx`](../plugins/l4d2_scripted_tank_stage_fix/README.md) | `2.1` | — |
| [`fixes/l4d2_sg552_zoom_fix.smx`](../plugins/l4d2_sg552_zoom_fix/README.md) | `1.0` | — |
| [`fixes/l4d2_shadow_removal.smx`](../plugins/l4d2_shadow_removal/README.md) | `1.1` | — |
| [`fixes/l4d2_shove_fix.smx`](../plugins/l4d2_shove_fix/README.md) | `git-73e7b0d3` | — |
| [`fixes/l4d2_spit_cooldown_frozen_fix.smx`](../plugins/l4d2_spit_cooldown_frozen_fix/README.md) | `1.2` | — |
| [`fixes/l4d2_spit_spread_patch.smx`](../plugins/l4d2_spit_spread_patch/README.md) | `1.22` | — |
| [`fixes/l4d2_tank_flying_incap.smx`](../plugins/l4d2_tank_flying_incap/README.md) | `2.0` | — |
| [`fixes/l4d2_tank_spawn_antirock_protect.smx`](../plugins/l4d2_tank_spawn_antirock_protect/README.md) | `1.0.3` | — |
| [`fixes/l4d2_voice_mechanics_fix.smx`](../plugins/l4d2_voice_mechanics_fix/README.md) | `1.0` | — |
| [`fixes/l4d2_vomit_collision_fix.smx`](../plugins/l4d2_vomit_collision_fix/README.md) | `1.1` | — |
| [`fixes/l4d_backjump_fix.smx`](../plugins/l4d_backjump_fix/README.md) | `1.2b` | — |
| [`fixes/l4d_consistent_escaperoute.smx`](../plugins/l4d_consistent_escaperoute/README.md) | `2.1.1` | — |
| [`fixes/l4d_console_spam.smx`](../plugins/l4d_console_spam/README.md) | `1.3c` | — |
| [`fixes/l4d_fix_common_shove.smx`](../plugins/l4d_fix_common_shove/README.md) | `1.4.1` | — |
| [`fixes/l4d_fix_deathfall_cam.smx`](../plugins/l4d_fix_deathfall_cam/README.md) | `1.6.1` | `l4d_fix_deathfall_cam.inc` |
| [`fixes/l4d_fix_finale_breakable.smx`](../plugins/l4d_fix_finale_breakable/README.md) | `1.1` | — |
| [`fixes/l4d_fix_prop_los.smx`](../plugins/l4d_fix_prop_los/README.md) | `1.0` | — |
| [`fixes/l4d_fix_punch_block.smx`](../plugins/l4d_fix_punch_block/README.md) | `1.2.4` | — |
| [`fixes/l4d_fix_rocket_jump.smx`](../plugins/l4d_fix_rocket_jump/README.md) | `1.0` | — |
| [`fixes/l4d_fix_rotated_physblocker.smx`](../plugins/l4d_fix_rotated_physblocker/README.md) | `1.0` | — |
| [`fixes/l4d_fix_saferoom_ghostspawn.smx`](../plugins/l4d_fix_saferoom_ghostspawn/README.md) | `2.0.1` | — |
| [`fixes/l4d_fix_shove_duration.smx`](../plugins/l4d_fix_shove_duration/README.md) | `1.0` | — |
| [`fixes/l4d_fix_stagger_dir.smx`](../plugins/l4d_fix_stagger_dir/README.md) | `1.2` | — |
| [`fixes/l4d_prop_touching_rules.smx`](../plugins/l4d_prop_touching_rules/README.md) | `1.0` | — |
| [`fixes/l4d_skip_intro.smx`](../plugins/l4d_skip_intro/README.md) | `1.13` | — |
| [`fixes/l4d_static_punch_getup.smx`](../plugins/l4d_static_punch_getup/README.md) | `1.0` | — |
| [`fixes/l4d_tongue_bend_fix.smx`](../plugins/l4d_tongue_bend_fix/README.md) | `3.3.1` | — |
| [`fixes/l4d_tongue_block_fix.smx`](../plugins/l4d_tongue_block_fix/README.md) | `1.2.2` | — |
| [`fixes/l4d_tongue_float_fix.smx`](../plugins/l4d_tongue_float_fix/README.md) | `2.0` | — |
| [`fixes/l4d_votepoll_fix.smx`](../plugins/l4d_votepoll_fix/README.md) | `1.3.1` | — |
| [`fixes/sv_consistency_fix.smx`](../plugins/sv_consistency_fix/README.md) | `1.4.9` | — |
| [`fixes/TickrateFixes.smx`](../plugins/TickrateFixes/README.md) | `1.4.2` | — |
| [`fixes/weapon_spawn_duplicate_fix.smx`](../plugins/weapon_spawn_duplicate_fix/README.md) | `1.1.1` | — |

## Anticheat (2)

| Server path | Version | Public API |
| --- | --- | --- |
| [`anticheat/l4d2_cvar_tracking.smx`](../plugins/l4d2_cvar_tracking/README.md) | `1.1.6` | — |
| [`anticheat/l4d2_noghostcheat.smx`](../plugins/l4d2_noghostcheat/README.md) | `1.1` | — |

## Optional plugins (165)

| Server path | Version | Public API |
| --- | --- | --- |
| [`optional/1v1.smx`](../plugins/1v1/README.md) | `0.2.9` | — |
| [`optional/8ball.smx`](../plugins/8ball/README.md) | `1.3.5` | — |
| [`optional/aitankgank.smx`](../plugins/aitankgank/README.md) | `0.3` | — |
| [`optional/autopause.smx`](../plugins/autopause/README.md) | `2.6.7` | `autopause.inc` |
| [`optional/blockheatseekingchargers.smx`](../plugins/blockheatseekingchargers/README.md) | `1.3.2` | — |
| [`optional/blocktrolls.smx`](../plugins/blocktrolls/README.md) | `2.0.1.10` | — |
| [`optional/boomer_horde_equalizer.smx`](../plugins/boomer_horde_equalizer/README.md) | `1.5` | — |
| [`optional/boomer_horde_equalizer_refactored.smx`](../plugins/boomer_horde_equalizer_refactored/README.md) | `1.6` | — |
| [`optional/bossspawningfix.smx`](../plugins/bossspawningfix/README.md) | `1.3` | — |
| [`optional/caster_assister.smx`](../plugins/caster_assister/README.md) | `2.3.6` | — |
| [`optional/caster_system.smx`](../plugins/caster_system/README.md) | `2.0.8` | `caster_system.inc` |
| [`optional/cfg_motd.smx`](../plugins/cfg_motd/README.md) | `0.2.1` | — |
| [`optional/changelog.smx`](../plugins/changelog/README.md) | `3.0.9` | — |
| [`optional/charger_incap_damage.smx`](../plugins/charger_incap_damage/README.md) | `2.1.0` | — |
| [`optional/checkpoint-rage-control.smx`](../plugins/checkpoint-rage-control/README.md) | `0.3.6` | — |
| [`optional/christmas_surprise.smx`](../plugins/christmas_surprise/README.md) | `1.1.1` | — |
| [`optional/coinflip.smx`](../plugins/coinflip/README.md) | `1.1.4` | — |
| [`optional/despawn_health.smx`](../plugins/despawn_health/README.md) | `1.3.2` | — |
| [`optional/eq_finale_tanks.smx`](../plugins/eq_finale_tanks/README.md) | `2.5.2` | — |
| [`optional/finale_tank_blocker.smx`](../plugins/finale_tank_blocker/README.md) | `2.1` | — |
| [`optional/finalefix.smx`](../plugins/finalefix/README.md) | `1.0.2` | — |
| [`optional/fix_engine.smx`](../plugins/fix_engine/README.md) | `1.3.6` | — |
| [`optional/fix_pill_pass.smx`](../plugins/fix_pill_pass/README.md) | `1.1` | — |
| [`optional/ghost_hurt.smx`](../plugins/ghost_hurt/README.md) | `1.1.2` | — |
| [`optional/holdout_bonus.smx`](../plugins/holdout_bonus/README.md) | `0.1.9` | `holdout_bonus.inc` |
| [`optional/l4d2_allow_cs_weapons.smx`](../plugins/l4d2_allow_cs_weapons/README.md) | `1.1` | — |
| [`optional/l4d2_antibaiter.smx`](../plugins/l4d2_antibaiter/README.md) | `1.4.5` | — |
| [`optional/l4d2_blind_infected.smx`](../plugins/l4d2_blind_infected/README.md) | `1.2.3` | — |
| [`optional/l4d2_block_autoaim.smx`](../plugins/l4d2_block_autoaim/README.md) | `1.0` | — |
| [`optional/l4d2_block_bot_pills.smx`](../plugins/l4d2_block_bot_pills/README.md) | `1.0.2` | — |
| [`optional/l4d2_bw_rock_hit.smx`](../plugins/l4d2_bw_rock_hit/README.md) | `1.3` | — |
| [`optional/l4d2_byedoor.smx`](../plugins/l4d2_byedoor/README.md) | `1.2` | — |
| [`optional/l4d2_character_fix.smx`](../plugins/l4d2_character_fix/README.md) | `0.2.2` | — |
| [`optional/l4d2_collision_adjustments.smx`](../plugins/l4d2_collision_adjustments/README.md) | `1.4` | — |
| [`optional/l4d2_director_commonlimit_block.smx`](../plugins/l4d2_director_commonlimit_block/README.md) | `0.4` | — |
| [`optional/l4d2_dominatorscontrol.smx`](../plugins/l4d2_dominatorscontrol/README.md) | `1.2` | — |
| [`optional/l4d2_drop_secondary.smx`](../plugins/l4d2_drop_secondary/README.md) | `1.1.5` | — |
| [`optional/l4d2_fireworks_noise_block.smx`](../plugins/l4d2_fireworks_noise_block/README.md) | `0.4` | — |
| [`optional/l4d2_fix_spawn_order.smx`](../plugins/l4d2_fix_spawn_order/README.md) | `4.4.3` | — |
| [`optional/l4d2_getup_fixes.smx`](../plugins/l4d2_getup_fixes/README.md) | `4.19.1` | — |
| [`optional/l4d2_getup_slide_fix.smx`](../plugins/l4d2_getup_slide_fix/README.md) | `1.4.3` | — |
| [`optional/l4d2_ghost_warp.smx`](../plugins/l4d2_ghost_warp/README.md) | `2.4.7` | — |
| [`optional/l4d2_godframes_control_merge.smx`](../plugins/l4d2_godframes_control_merge/README.md) | `0.6.11` | `godframecontrol.inc` |
| [`optional/l4d2_hittable_control.smx`](../plugins/l4d2_hittable_control/README.md) | `0.9.4` | `l4d2_hittable_control.inc` |
| [`optional/l4d2_horde.smx`](../plugins/l4d2_horde/README.md) | `1.3.1` | — |
| [`optional/l4d2_horde_equaliser.smx`](../plugins/l4d2_horde_equaliser/README.md) | `3.0.16` | — |
| [`optional/l4d2_hunter_no_deadstops.smx`](../plugins/l4d2_hunter_no_deadstops/README.md) | `1.0.3` | — |
| [`optional/l4d2_hybrid_scoremod.smx`](../plugins/l4d2_hybrid_scoremod/README.md) | `3.0.8` | `l4d2_hybrid_scoremod.inc` |
| [`optional/l4d2_jockey_skeet.smx`](../plugins/l4d2_jockey_skeet/README.md) | `1.4.6` | — |
| [`optional/l4d2_ladder_rambos.smx`](../plugins/l4d2_ladder_rambos/README.md) | `4.2.1` | — |
| [`optional/l4d2_ledgeblock.smx`](../plugins/l4d2_ledgeblock/README.md) | `1.0` | — |
| [`optional/l4d2_m2_control_eq.smx`](../plugins/l4d2_m2_control_eq/README.md) | `1.17` | — |
| [`optional/l4d2_magnum_incap.smx`](../plugins/l4d2_magnum_incap/README.md) | `0.5.0` | — |
| [`optional/l4d2_map_transitions.smx`](../plugins/l4d2_map_transitions/README.md) | `3.3.4` | — |
| [`optional/l4d2_melee_shenanigans.smx`](../plugins/l4d2_melee_shenanigans/README.md) | `1.3` | — |
| [`optional/l4d2_melee_spawn_control.smx`](../plugins/l4d2_melee_spawn_control/README.md) | `1.4` | — |
| [`optional/l4d2_no_hunter_deadstops.smx`](../plugins/l4d2_no_hunter_deadstops/README.md) | `3.4` | — |
| [`optional/l4d2_no_m2_pulled_and_hunters.smx`](../plugins/l4d2_no_m2_pulled_and_hunters/README.md) | `3.4` | — |
| [`optional/l4d2_nobackjumps.smx`](../plugins/l4d2_nobackjumps/README.md) | `1.4` | — |
| [`optional/l4d2_nobhaps.smx`](../plugins/l4d2_nobhaps/README.md) | `0.5.7` | — |
| [`optional/l4d2_nosecondchances.smx`](../plugins/l4d2_nosecondchances/README.md) | `1.5` | — |
| [`optional/l4d2_nospitterduringtank.smx`](../plugins/l4d2_nospitterduringtank/README.md) | `2.0` | — |
| [`optional/l4d2_notankautoaim.smx`](../plugins/l4d2_notankautoaim/README.md) | `0.5` | — |
| [`optional/l4d2_penalty_bonus.smx`](../plugins/l4d2_penalty_bonus/README.md) | `2.1.7` | `l4d2_penalty_bonus.inc` |
| [`optional/l4d2_pickup.smx`](../plugins/l4d2_pickup/README.md) | `1.2.8` | — |
| [`optional/l4d2_player_skills.smx`](../plugins/l4d2_player_skills/README.md) | `1.2.11` | `l4d2_player_skills.inc` |
| [`optional/l4d2_player_stats.smx`](../plugins/l4d2_player_stats/README.md) | `1.2.10` | `l4d2_player_stats.inc` |
| [`optional/l4d2_profitless_ai_tank.smx`](../plugins/l4d2_profitless_ai_tank/README.md) | `0.4` | — |
| [`optional/l4d2_reload_fix.smx`](../plugins/l4d2_reload_fix/README.md) | `1.8.1` | `l4d2_reload_fix.inc` |
| [`optional/l4d2_riotcops.smx`](../plugins/l4d2_riotcops/README.md) | `1.6.1` | — |
| [`optional/l4d2_saferoom_detect.smx`](../plugins/l4d2_saferoom_detect/README.md) | `0.1.2` | `l4d2_saferoom_detect.inc` |
| [`optional/l4d2_saferoom_item_remove.smx`](../plugins/l4d2_saferoom_item_remove/README.md) | `1.1.1` | — |
| [`optional/l4d2_scav_gascan_selfburn.smx`](../plugins/l4d2_scav_gascan_selfburn/README.md) | `3.0.7` | — |
| [`optional/l4d2_setscores.smx`](../plugins/l4d2_setscores/README.md) | `1.5.9` | — |
| [`optional/l4d2_si_ffblock.smx`](../plugins/l4d2_si_ffblock/README.md) | `2.1` | — |
| [`optional/l4d2_si_staggers.smx`](../plugins/l4d2_si_staggers/README.md) | `1.3` | — |
| [`optional/l4d2_slowdown_control.smx`](../plugins/l4d2_slowdown_control/README.md) | `2.7.6` | — |
| [`optional/l4d2_smoker_drag_damage_interval.smx`](../plugins/l4d2_smoker_drag_damage_interval/README.md) | `2.4` | — |
| [`optional/l4d2_sniper_bodyshot.smx`](../plugins/l4d2_sniper_bodyshot/README.md) | `2.2` | — |
| [`optional/l4d2_sniper_precache.smx`](../plugins/l4d2_sniper_precache/README.md) | `2.2.1` | — |
| [`optional/l4d2_sound_manipulation.smx`](../plugins/l4d2_sound_manipulation/README.md) | `1.0` | — |
| [`optional/l4d2_sounds_blocker.smx`](../plugins/l4d2_sounds_blocker/README.md) | `1.3.2` | — |
| [`optional/l4d2_spitblock.smx`](../plugins/l4d2_spitblock/README.md) | `2.3` | — |
| [`optional/l4d2_static_shotgun_spread.smx`](../plugins/l4d2_static_shotgun_spread/README.md) | `1.6.6` | — |
| [`optional/l4d2_tank_announce.smx`](../plugins/l4d2_tank_announce/README.md) | `1.4.6` | — |
| [`optional/l4d2_tank_attack_control.smx`](../plugins/l4d2_tank_attack_control/README.md) | `0.8.5` | — |
| [`optional/l4d2_tank_charger_m2_fix.smx`](../plugins/l4d2_tank_charger_m2_fix/README.md) | `1.0` | — |
| [`optional/l4d2_tank_damage_cvars.smx`](../plugins/l4d2_tank_damage_cvars/README.md) | `2.1` | — |
| [`optional/l4d2_tank_horde_monitor.smx`](../plugins/l4d2_tank_horde_monitor/README.md) | `1.3.6` | — |
| [`optional/l4d2_tank_melee_fury.smx`](../plugins/l4d2_tank_melee_fury/README.md) | `1.0` | — |
| [`optional/l4d2_tank_props_glow.smx`](../plugins/l4d2_tank_props_glow/README.md) | `3.0` | — |
| [`optional/l4d2_tankrage.smx`](../plugins/l4d2_tankrage/README.md) | `1.0.8` | — |
| [`optional/l4d2_thirdperson.smx`](../plugins/l4d2_thirdperson/README.md) | `1.8.2` | — |
| [`optional/l4d2_tongue_timer.smx`](../plugins/l4d2_tongue_timer/README.md) | `1.2` | — |
| [`optional/l4d2_ultra_witch.smx`](../plugins/l4d2_ultra_witch/README.md) | `1.2.2` | — |
| [`optional/l4d2_uncommon_blocker.smx`](../plugins/l4d2_uncommon_blocker/README.md) | `2.3.6` | — |
| [`optional/l4d2_uniform_spit.smx`](../plugins/l4d2_uniform_spit/README.md) | `1.5.1` | — |
| [`optional/l4d2_unsilent_jockey.smx`](../plugins/l4d2_unsilent_jockey/README.md) | `0.8` | — |
| [`optional/l4d2_water_slowdown.smx`](../plugins/l4d2_water_slowdown/README.md) | `1.0.0` | — |
| [`optional/l4d2_weapon_attributes.smx`](../plugins/l4d2_weapon_attributes/README.md) | `3.1.7` | — |
| [`optional/l4d2_weapon_spawn_variety.smx`](../plugins/l4d2_weapon_spawn_variety/README.md) | `1.2` | — |
| [`optional/l4d2_weaponrules.smx`](../plugins/l4d2_weaponrules/README.md) | `1.0.2` | — |
| [`optional/l4d2_zcs.smx`](../plugins/l4d2_zcs/README.md) | `0.9.13` | — |
| [`optional/l4d2lib.smx`](../plugins/l4d2lib/README.md) | `3.4.11` | `l4d2lib.inc` |
| [`optional/l4d_bash_kills.smx`](../plugins/l4d_bash_kills/README.md) | `1.4` | — |
| [`optional/l4d_blackandwhite.smx`](../plugins/l4d_blackandwhite/README.md) | `1.31.4` | — |
| [`optional/l4d_boss_percent.smx`](../plugins/l4d_boss_percent/README.md) | `3.4.5` | `l4d2_boss_percents.inc` |
| [`optional/l4d_boss_vote.smx`](../plugins/l4d_boss_vote/README.md) | `3.2.16` | `l4d_boss_vote.inc` |
| [`optional/l4d_ci_ffblock.smx`](../plugins/l4d_ci_ffblock/README.md) | `1.1` | — |
| [`optional/l4d_common_ragdolls_be_gone.smx`](../plugins/l4d_common_ragdolls_be_gone/README.md) | `1.1` | — |
| [`optional/l4d_equalise_alarm_cars.smx`](../plugins/l4d_equalise_alarm_cars/README.md) | `3.8.1` | — |
| [`optional/l4d_InfiniteReserveAmmo.smx`](../plugins/l4d_InfiniteReserveAmmo/README.md) | `1.0.5` | — |
| [`optional/l4d_jockey_ledgehang.smx`](../plugins/l4d_jockey_ledgehang/README.md) | `1.3` | — |
| [`optional/l4d_mapbased_cvars.smx`](../plugins/l4d_mapbased_cvars/README.md) | `0.1.2` | — |
| [`optional/l4d_no_cans.smx`](../plugins/l4d_no_cans/README.md) | `1.0` | — |
| [`optional/l4d_pounceprotect.smx`](../plugins/l4d_pounceprotect/README.md) | `2.0` | — |
| [`optional/l4d_reload_fix.smx`](../plugins/l4d_reload_fix/README.md) | `1.4` | — |
| [`optional/l4d_return_thrown_items.smx`](../plugins/l4d_return_thrown_items/README.md) | `1.0` | — |
| [`optional/l4d_rock_lagcomp.smx`](../plugins/l4d_rock_lagcomp/README.md) | `1.13.2` | — |
| [`optional/l4d_tank_control_eq.smx`](../plugins/l4d_tank_control_eq/README.md) | `0.1.9` | `l4d_tank_control_eq.inc` |
| [`optional/l4d_tank_painfade.smx`](../plugins/l4d_tank_painfade/README.md) | `1.1` | — |
| [`optional/l4d_tank_rush.smx`](../plugins/l4d_tank_rush/README.md) | `1.1.9` | — |
| [`optional/l4d_tankpunchstuckfix.smx`](../plugins/l4d_tankpunchstuckfix/README.md) | `2.0` | — |
| [`optional/l4d_texture_manager_block.smx`](../plugins/l4d_texture_manager_block/README.md) | `1.1.6` | — |
| [`optional/l4d_thirdpersonshoulderblock.smx`](../plugins/l4d_thirdpersonshoulderblock/README.md) | `1.5.4` | — |
| [`optional/l4d_weapon_limits.smx`](../plugins/l4d_weapon_limits/README.md) | `2.2.8` | — |
| [`optional/l4dhots.smx`](../plugins/l4dhots/README.md) | `2.4.2` | — |
| [`optional/lerpmonitor.smx`](../plugins/lerpmonitor/README.md) | `2.4.8` | `lerpmonitor.inc` |
| [`optional/MeleeInTheSafeRoom.smx`](../plugins/MeleeInTheSafeRoom/README.md) | `3.1.6` | — |
| [`optional/nm3_ladder_damage.smx`](../plugins/nm3_ladder_damage/README.md) | `1.3` | — |
| [`optional/nodeathcamskip.smx`](../plugins/nodeathcamskip/README.md) | `2.2.5` | — |
| [`optional/nosaferoomkits.smx`](../plugins/nosaferoomkits/README.md) | `0.1.1` | — |
| [`optional/noteam_nudging.smx`](../plugins/noteam_nudging/README.md) | `1.0` | — |
| [`optional/panel_text.smx`](../plugins/panel_text/README.md) | `1.2` | — |
| [`optional/pause.smx`](../plugins/pause/README.md) | `6.12.13` | `pause.inc` |
| [`optional/pill_passer.smx`](../plugins/pill_passer/README.md) | `1.6.4` | — |
| [`optional/playermanagement.smx`](../plugins/playermanagement/README.md) | `7.1.10` | — |
| [`optional/practiceogl.smx`](../plugins/practiceogl/README.md) | `2.0.6` | — |
| [`optional/ratemonitor.smx`](../plugins/ratemonitor/README.md) | `2.6.9` | — |
| [`optional/readyup.smx`](../plugins/readyup/README.md) | `10.4.10` | `readyup.inc`, `readyup_server_name.inc` |
| [`optional/rock_stumble_block.smx`](../plugins/rock_stumble_block/README.md) | `2.0` | — |
| [`optional/scavenge_gamemode.smx`](../plugins/scavenge_gamemode/README.md) | `1.2.10` | — |
| [`optional/scavenge_no_starting_items.smx`](../plugins/scavenge_no_starting_items/README.md) | `1.0.1` | — |
| [`optional/scavenge_quick_end.smx`](../plugins/scavenge_quick_end/README.md) | `3.1.7` | — |
| [`optional/scavenge_readyup_meds.smx`](../plugins/scavenge_readyup_meds/README.md) | `1.0.1` | — |
| [`optional/scavenge_rounds.smx`](../plugins/scavenge_rounds/README.md) | `1.0.8` | — |
| [`optional/si_class_announce.smx`](../plugins/si_class_announce/README.md) | `1.0.12` | — |
| [`optional/si_fire_immunity.smx`](../plugins/si_fire_immunity/README.md) | `3.3` | — |
| [`optional/simple_witch_bonus.smx`](../plugins/simple_witch_bonus/README.md) | `0.9.7` | — |
| [`optional/slots_vote.smx`](../plugins/slots_vote/README.md) | `1.0.5` | — |
| [`optional/smart_ai_rock.smx`](../plugins/smart_ai_rock/README.md) | `1.1` | — |
| [`optional/spechud.smx`](../plugins/spechud/README.md) | `3.10.8` | — |
| [`optional/specrates.smx`](../plugins/specrates/README.md) | `1.3.2` | `specrates.inc` |
| [`optional/staggersolver.smx`](../plugins/staggersolver/README.md) | `2.4` | — |
| [`optional/starting_items.smx`](../plugins/starting_items/README.md) | `2.2.2` | — |
| [`optional/teamflip.smx`](../plugins/teamflip/README.md) | `1.0.1.0.1.6` | — |
| [`optional/temphealthfix.smx`](../plugins/temphealthfix/README.md) | `2.1` | — |
| [`optional/visualise_impacts.smx`](../plugins/visualise_impacts/README.md) | `1.7.3` | — |
| [`optional/weapon_loadout_vote.smx`](../plugins/weapon_loadout_vote/README.md) | `2.3.8` | — |
| [`optional/witch_allow_in_safezone.smx`](../plugins/witch_allow_in_safezone/README.md) | `1.1` | — |
| [`optional/witch_and_tankifier.smx`](../plugins/witch_and_tankifier/README.md) | `2.5.5` | `witch_and_tankifier.inc` |
| [`optional/Witch_Double_Startle_Fix.smx`](../plugins/Witch_Double_Startle_Fix/README.md) | `1.0` | — |
| [`optional/witch_glow.smx`](../plugins/witch_glow/README.md) | `1.1` | — |
| [`optional/witch_prevent_target_loss.smx`](../plugins/witch_prevent_target_loss/README.md) | `1.1.1` | — |
| [`optional/witchparty_rework.smx`](../plugins/witchparty_rework/README.md) | `2.4.7` | — |

## Historical plugins (11)

These plugins are obsolete in Refined. Their sources, changelogs and credits remain in the repository. The build skips their entry points and the server ZIP excludes their binaries and resources. Remove stale loads from custom profiles when upgrading.

| Archived source | Replacement | Migration |
| --- | --- | --- |
| [`current`](../plugins/current/README.md) | [Boss Percents](../plugins/l4d_boss_percent/README.md) | Version 3.4.0 handles both `!cur` and `!current`. Remove the separate Current load and install all Boss Percents translations. |
| [`l4d2_skill_detect`](../plugins/l4d2_skill_detect/README.md) | [Player Skills](../plugins/l4d2_player_skills/README.md) | Migrate skill event consumers to the Player Skills API. |
| [`l4d2_stats`](../plugins/l4d2_stats/README.md) | [Player Skills](../plugins/l4d2_player_skills/README.md) | Use the skill announcements in Player Skills for in-game chat. |
| [`l4d_tank_damage_announce`](../plugins/l4d_tank_damage_announce/README.md) | [Player Skills](../plugins/l4d2_player_skills/README.md) | Remove the standalone Tank damage report to avoid duplicate announcements. |
| [`l4d_witch_damage_announce`](../plugins/l4d_witch_damage_announce/README.md) | [Player Skills](../plugins/l4d2_player_skills/README.md) | Remove the standalone Witch damage report to avoid duplicate announcements. |
| [`1v1_skeetstats`](../plugins/1v1_skeetstats/README.md) | [Player Stats](../plugins/l4d2_player_stats/README.md) | Keep [1v1](../plugins/1v1/README.md) loaded for gameplay and set `sm_stats_1v1 1` for `!skeets` and the end-of-half report. |
| [`l4d2_nosey_parker`](../plugins/l4d2_nosey_parker/README.md) | [Player Stats](../plugins/l4d2_player_stats/README.md) | Set `sm_stats_damage_report 1` for the pin damage report used in the original 2v2 and 3v3 profiles. |
| [`l4d2_playstats`](../plugins/l4d2_playstats/README.md) | [Player Stats](../plugins/l4d2_player_stats/README.md) | Remove the separate PlayStats load when migrating statistics and MVP reports. |
| [`survivor_mvp`](../plugins/survivor_mvp/README.md) | [Player Stats](../plugins/l4d2_player_stats/README.md) | Remove the separate Survivor MVP load to avoid duplicate reports. |
| [`l4d2_hybrid_scoremod_zone`](../plugins/l4d2_hybrid_scoremod_zone/README.md) | [Scoremod+](../plugins/l4d2_hybrid_scoremod/README.md) | Replace the standalone load with `optional/l4d2_hybrid_scoremod.smx` and set `confogl_addcvar smplus_mode 2` for Zone scoring. |
| [`l4d2_scoremod`](../plugins/l4d2_scoremod/README.md) | [Scoremod+](../plugins/l4d2_hybrid_scoremod/README.md) | Replace the standalone load with `optional/l4d2_hybrid_scoremod.smx` and set `confogl_addcvar smplus_mode 0` for legacy health scoring. |
