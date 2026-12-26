# ZoneHunters changelog

## 2.9.2b

### Original mode — 2026-12-19

- Use ZoneHunters and its 1v1, 2v2 and 3v3 variants from [Competitive Rework at 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/cfg/cfgogl).

### Refined integration — 2026-12-25

- Move static Tank and Witch registrations from the shared settings to the per-map flags in `mapinfo.txt` for all 4 profiles. Tankifier reads the same map lists through L4D2Lib.
- Load `l4d_boss_percent.smx` alone for boss percentages and survivor progress. It now handles the private `!cur` and `!current` commands previously provided by `current.smx`.

### Refined integration — 2026-12-19

- Track the match CFG names, lobby reservation setting and restart setting so Confogl restores the server values on unload.
- Let Confogl restore the map settings directory on profile exit. Apply map overrides after profile setup.
- Enable private pin damage reports through Player Stats in `zh2v2` and `zh3v3`. Retire the separate Nosey Parker load.
- Replace `l4d2_hybrid_scoremod_zone.smx` with Scoremod+ (`l4d2_hybrid_scoremod.smx`) in Zone mode (`smplus_mode 2`) for bonus calculation.
- Load Player Skills before Player Stats in `shared_plugins.cfg` so both follow the match lifecycle.
- Enable the Player Stats 1v1 chat report and `!skeets` with `confogl_addcvar sm_stats_1v1 1` in `zh1v1.cfg`. Retire the separate SkeetStats load.
- Use Player Skills (`l4d2_player_skills.smx`) for skill detection and damage reports in place of `l4d2_skill_detect.smx`, `l4d2_stats.smx` and `l4d_tank_damage_announce.smx`.
- Replace `l4d2_playstats.smx` and `survivor_mvp.smx` with Player Stats (`l4d2_player_stats.smx`) for round statistics and MVP rankings.
- Load AutoPause after Pause in `zh1v1`. Keep the original references to ZoneMod map ConVars for smaller teams.
- Move client ConVar checks from Confogl to the standalone [L4D2 CVar Tracking](../../cfg/README.md#client-convar-tracking) plugin (`anticheat/l4d2_cvar_tracking.smx`). Remove `exec cvar_tracking.cfg` and `confogl_resetclientcvars` from the profile CFGs.
- Let Confogl manage `l4d_ready_enabled 1` and the profile name (`l4d_ready_cfg_name`) during the match and restore both previous values on exit.
- Use ReadyUp’s configured countdown delay, sound and chuckle settings. Keep the competitive survivor freeze override.
- Let Coinflip and Teamflip use the server settings for `coinflip_delay` and `teamflip_delay`. Both default to `-1` (no cooldown).
- Leave voice, logging and lobby access settings to the [server configuration](../../docs/server-configuration.md#startup).
