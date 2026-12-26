# ProMod changelog

## 1.1

### Original mode — 2026-12-19

- Use ProMod Elite 1.1 (`pmelite`) and Deadman 5.0.3 (`deadman`) from [Competitive Rework at 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/cfg/cfgogl).

### Refined integration — 2026-12-25

- Move static Tank and Witch registrations from the match CFGs to the per-map flags in `mapinfo.txt` for `deadman` and `pmelite`. Tankifier reads the same map lists through L4D2Lib.
- Load `l4d_boss_percent.smx` alone for boss percentages and survivor progress. It now handles the private `!cur` and `!current` commands previously provided by `current.smx`.

### Refined integration — 2026-12-19

- Track the match CFG names, lobby reservation setting and restart setting so Confogl restores the server values on unload.
- Let Confogl restore the map settings directory on profile exit. Apply map overrides after profile setup.
- Split each profile into its own `shared_cvars.cfg`, `shared_plugins.cfg` and `shared_settings.cfg`. Keep the original command order, plugin order and map data for each mode.
- Replace `l4d2_scoremod.smx` with Scoremod+ (`l4d2_hybrid_scoremod.smx`) in legacy mode (`smplus_mode 0`) for bonus calculation.
- Load Player Skills before Player Stats in `shared_plugins.cfg` so both follow the match lifecycle.
- Enable the Player Stats 1v1 chat report and `!skeets` with `confogl_addcvar sm_stats_1v1 1` in `deadman.cfg`. Retire the separate SkeetStats load.
- Use Player Skills (`l4d2_player_skills.smx`) for skill detection and damage reports in place of `l4d2_skill_detect.smx`, `l4d2_stats.smx`, `l4d_tank_damage_announce.smx` and `l4d_witch_damage_announce.smx`.
- Replace `l4d2_playstats.smx` and `survivor_mvp.smx` with Player Stats (`l4d2_player_stats.smx`) for round statistics and MVP rankings.
- Load L4D2 Water Slowdown in both profiles to preserve the water penalty after the Confogl 3 migration.
- Move client ConVar checks from Confogl to the standalone [L4D2 CVar Tracking](../../cfg/README.md#client-convar-tracking) plugin (`anticheat/l4d2_cvar_tracking.smx`). Remove `exec cvar_tracking.cfg` and `confogl_resetclientcvars` from the profile CFGs.
- Let Confogl manage `l4d_ready_enabled 1` and the profile name (`l4d_ready_cfg_name`) during the match and restore both previous values on exit.
- Use ReadyUp’s configured countdown delay, sound and chuckle settings. Keep the competitive survivor freeze override.
- Let Coinflip and Teamflip use the server settings for `coinflip_delay` and `teamflip_delay`. Both default to `-1` (no cooldown).
- Leave voice, logging and lobby access settings to the [server configuration](../../docs/server-configuration.md#startup).
- Let the server set `sv_vote_creation_timer` and `sv_vote_kick_ban_duration` for ProMod Elite and Deadman.
