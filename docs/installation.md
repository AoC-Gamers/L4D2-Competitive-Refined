# Installing L4D2 Competitive Refined

## Server requirements

Use the ZIP for your server OS and an existing x86 Left 4 Dead 2 dedicated server.

**Linux requires Ubuntu 24.04 LTS or later** on x86-64. The server and native plugins run as 32-bit x86 processes. Make sure the server environment provides the 32-bit versions of glibc, libstdc++ and libgcc. For a containerized server, check the libraries inside the container.

Ubuntu 22.04 LTS is unsupported. Its default glibc 2.35 lacks the `GLIBC_2.38` symbols required by several native components in the Linux build.

## Native plugin paths

Install the VDF and binary from the same ZIP together. Tickrate Enabler, L4DToolZ and Query Rate Fix now ship under `addons/<component>/bin/`. Keep the VSP descriptor in `addons/` and Metamod descriptors in `addons/metamod/`. Disable any installer steps that move these binaries or rewrite their descriptors. After an upgrade, check `plugin_print` and `meta list` before retiring old copies outside `bin/`.

## Install or update

Copy the entire `competitive/addons/sourcemod/translations/` tree, including language folders. The base files contain English messages only. If you maintain custom translations, move each language to its own folder under the same filename before merging updates.

CVar Tracking runs automatically on every server, including Vanilla. Review `addons/sourcemod/data/cvar_tracking.txt` before starting the server. Missing or protected client ConVars cause a kick. Use `sm_cvar_tracking_enable 0` to disable checks. Install Confogl, its [autoload messages](../plugins/confoglcompmod/translations/) and updated mode CFGs together. Back up any custom `cfg/cvar_tracking.cfg`, migrate its bounds to KeyValues and remove old client tracking commands from private profiles.

Review the historical plugin list in the source repository (`docs/plugins.md`) before updating custom profiles. Copying a ZIP over an existing installation leaves old binaries in place. Remove obsolete loads and copies, especially standalone Current and the legacy and Zone scoring plugins.

Extract the ZIP to a temporary folder first. Stop the server and back up its configuration before applying changes.

Copy **the contents** of the selected folders into the server’s `left4dead2/` directory. Merge folders so that `addons/` and `cfg/` sit directly under `left4dead2/`. Keep the ZIP wrapper folders, documentation, licenses and manifest outside the game.

| Task | Copy in this order |
| --- | --- |
| Fresh installation | `base/` first, then `competitive/` |
| Competitive update or compatible frameworks already installed | Only `competitive/` |
| Framework update | Review and merge only `base/` |

## Preserve local settings

- `base/` contains the L4D2 x86 runtime from the official AlliedModders releases. SourceMod development tools and other engine builds are excluded. Review SourceMod admins, databases, core settings and enabled stock plugins before replacing files. An update can restore stock plugins you disabled.
- `competitive/` includes manual CFGs. Merge custom shared and protected plugin lists. The supplied `cfg/sourcemod/left4dhooks.cfg` disables client addons.
- Update external modes together with Refined. Disable separate installers for Player Skills and Player Stats. Move any previous copies out of `plugins/custom/` before starting the server. Load Skills before Stats in each mode’s `shared_plugins.cfg`. Remove their old entries from `cfg/sharedplugins.cfg` and `cfg/protectedplugins.cfg`. Install Plugin Manager 1.2.0 and set `pm_protect_shared 1` in `cfg/protectedplugins.cfg` before removing duplicate protections. Remove old statistics loads and settings from your local profiles using the migration table in the source repository’s `docs/aoc-migration.md`.
- Back up any local copies of `scripts/vscripts/c1m4_atrium_finale.nut` and `scripts/vscripts/c14m2_lighthouse_finale.nut` before merging `competitive/`. These files replace the Dead Center and The Last Stand finales even outside match mode. To restore the previous behavior, stop the server and restore the two backups. If a file was absent before installation, move the new copy outside the game directory. Restart and reload the affected map.
- If you used the retired `refined` test profile, update any autoload settings that select it and move `cfg/cfgogl/refined/` outside the game directory.
- Check `manifest.json` for framework releases, sources, archive checksums, component versions and installed file hashes. Copying over a previous full installation leaves old files in place. Compare the old and new manifests before removing any files.

## Upgrading Tickrate Fixes

The Refined build leaves `sv_gravity` unchanged. An older plugin may have set it to `750` for the current process. After upgrading, restart the server during maintenance and query `sv_gravity` after the first map and after loading a match. Expect `800` on a stock setup or your own configured value. See `docs/gravity.md` in the matching source tree.

## Server configuration

The ZIP includes optional examples under `templates/cfg/`. Skip this directory when updating a configured server. To use the examples on a new server, follow these steps.

1. Review `autoexec.cfg` for startup and `server.cfg` for each map. Copy or merge them into `left4dead2/cfg/`. If the launcher sets `servercfgfile`, merge the per-map example into that file.
2. Copy `templates/cfg/server_rate/` to `left4dead2/cfg/server_rate/`. Keep the filename case on Linux.
3. Set the launch option and select the matching file in the per-map CFG. The example uses `-tickrate 100` and `exec "server_rate/T100.cfg"`. For 30, 60 or 120 ticks, change both the launch option and the filename. Keep only one active rate preset. When merging older templates, remove the three `nb_update_*` assignments from the per-map CFG. Each preset now sets them.
4. Restart the server. Check `plugin_print`, `sm plugins list` and `sm exts list`. Verify the rates, NextBot settings and `tick_door_speed` on the first map and after a map change. Look for Tickrate Enabler, SourceMod BaseCommands, Tickrate Fixes and Resolve Collision Fix.

To adopt the new door timing on an existing server, update the single `tick_door_speed` assignment in the active preset under `cfg/server_rate/`. Use `1.67` in `T100.cfg` or `2.0` in `T120.cfg`. Updating `competitive/` alone leaves the old preset in place. See `docs/door-speed.md` in the matching source tree for the timing experiment.

Keep `cfg/confogl_rates.cfg` in place for compatibility. Restore local match-only settings in `cfg/confogl_personalize.cfg` after an update. Both Confogl files ship with comments only. See `docs/server-configuration.md` and `docs/tickrate.md` in the matching source tree for the preset values and verification steps.

## Plugin loading

Install `callvote_core.smx` and `callvote_manager.smx` in `plugins/fixes/`. Remove previous copies in `plugins/optional/` and `plugins/callvote/` before starting the server. SourceMod loads both automatically. If you maintain a custom `protectedplugins.cfg`, include `pm_protect fixes/callvote_core.smx` and `pm_protect fixes/callvote_manager.smx` to keep both loaded across match changes. Leave both out of `generalfixes.cfg` and `sharedplugins.cfg`. If either plugin fails at startup, fix the error and load Core before Manager.

Manager does not create a CFG. To keep custom settings, move `callvote_manager.cfg` from the `callvote/` subfolder to `cfg/sourcemod/` before startup. If the destination already exists, merge your overrides.

SourceMod scans the plugin root, `fixes/` and `anticheat/` on startup. It skips `optional/`. Leave plugins in their original directories. Loading every SMX together can register conflicting natives, particularly the two hybrid scoring variants. The minimal match profile reloads only a small subset after Plugin Manager unloads unprotected plugins.

Check that the server has its own `left4dead2/whitelist.cfg` before startup. The `fixes/sv_consistency_fix.smx` plugin fails to start without this file. The ZIP does not supply or overwrite it.

## Competitive profiles

Back up `cfg/cfgogl/`, `cfg/generalfixes.cfg`, `cfg/confogl_rates.cfg`, `cfg/confogl_personalize.cfg` and `addons/sourcemod/configs/matchmodes.txt` before updating. Merge your overrides afterwards. Match Vote defaults to `mv_maxplayers -1`, which uses the server slot setting. Review saved values in `cfg/sourcemod/match_vote.cfg` before enabling player votes.

If you previously installed AoC Override over SirPlease, stop applying that overlay when installing Refined. Update the SMX files, translations and profile CFGs together. Keep only `fixes/l4d_votepoll_fix.smx` if an old installer left a duplicate in the plugin root. Review `cfg/sourcemod/caster_system.cfg` for the new in-memory caster policy. The bundled profiles select `optional/l4d2_hybrid_scoremod.smx` with `smplus_mode` set to `0` (legacy), `1` (hybrid) or `2` (Zone). Retire any local script that rewrites these settings. See `docs/aoc-migration.md` in the matching source tree for custom profiles and API changes.

The Match Vote menu lists 39 profiles. Use `!match` to start a vote, `!chmatch` to change profiles or `!rmatch` to end match mode. Administrators can run `sm_forcematch zonemod` at the server console. Match changes unload plugins and can restart the map or clear lobby reservations. Test on an isolated Versus server first.

When installing only `competitive/`, keep the stock SourceMod plugins `admin-flatfile`, `adminhelp`, `adminmenu`, `basebans`, `basecomm`, `basecommands`, `funcommands` and `playercommands` installed in `addons/sourcemod/plugins/`. The competitive profiles explicitly reload these eight SMX files.

## Verify on a development server

Keep the empty `.autoload` files for Actions, Charger Impact Fix and Resolve Collision Fix beside their binaries in `addons/sourcemod/extensions/`. Install their matching gamedata at the same time. These extensions load at startup, even before a competitive profile starts. Actions needs the stock BinTools extension. Builtin Votes, CollisionHook and Source Scramble load when requested by a consumer.

On Linux x86, install Hibernation Manager 0.4.1. Missing or invalid build numbers and builds other than 10097 trigger a diagnostic warning only. Check sleep and wake transitions after upgrading the engine. Keep `extensions/l4d2_hibernation.ext.2.l4d2.so`, `extensions/l4d2_hibernation.autoload` and `gamedata/l4d2_hibernation.games.txt` together under `addons/sourcemod/`. Use a single installation if a separate installer already provides the extension. Confirm it is running in `sm exts list`. Confogl uses its pre-entry veto through the final plugin refresh. Windows and servers without the extension retain the ordered release of `sb_all_bot_game`.

Keep the three Stripper binaries together in `addons/stripper/bin/`. Back up local map edits under `addons/stripper/`, `cfg/stripper/` and `scripts/vscripts/` before updating. The default `stripper_cfg_path` is `addons/stripper`. The included competitive filter sets remain inactive until selected. Verify Stripper with `meta list` and `stripper_version`.

After restarting, check `meta version`, `meta list`, `sm version`, `sm exts list` and `sm plugins list`. Review SourceMod error logs. On an isolated Versus server, run `sm_forcematch zonemod`. This can unload plugins and restart the map. Check ReadyUp and the selected Stripper path, then run `sm_resetmatch` to leave match mode. Confirm that the default plugins return and review the error logs again.

## Credits and licenses

This distribution builds on [SirPlease’s L4D2 Competitive Rework](https://github.com/SirPlease/L4D2-Competitive-Rework). See `CREDITS.md` for authors, original source links and component licenses. Keep the `licenses/` directory with this package.
