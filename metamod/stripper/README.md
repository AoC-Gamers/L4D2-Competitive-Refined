# Stripper:Source

Stripper applies entity filters as maps load. It runs under Metamod:Source. The default tree includes the Dead Before Dawn DC map 3 fix. Competitive profiles can select another filter set by setting `stripper_cfg_path` before the next map load.

## Build and installation

Run `make deps-metamod` and `make build-metamod` from the repository root. The [build override](scripts/build.py) compiles three x86 binaries, including the [local PCRE2 library](../../libraries/pcre2/README.md) in the parser. The [package override](scripts/package.py) places them together under `addons/stripper/bin/`.

| Role | Linux | Windows |
| --- | --- | --- |
| Metamod loader | `stripper_mm_i486.so` | `stripper_mm.dll` |
| Parser | `stripper.core.so` | `stripper.core.dll` |
| Game module | `stripper.16.l4d2.so` | `stripper.16.l4d2.dll` |

Keep the VDF at `addons/metamod/stripper.vdf`. Its extensionless path is shared across platforms. Update the three binaries together. Run `make package` and `make validate-artifact` after changing sources or map resources.

## Map resources

- `defaults/` installs under `addons/stripper/`. The Counter-Strike sample map is omitted.
- `filters/<set>/` installs under `cfg/stripper/<set>/`. Each set has a `global_filters.cfg` and may include a `maps/` directory. These files use Stripper syntax. Do not execute them as console commands. The empty `eq/maps/c7m3_port.cfg` is intentional in the package and matches the reference.
- [`vscripts/`](vscripts/) installs under `scripts/vscripts/` and preserves subdirectories such as `nav_fixes/`.
- The eleven filter sets are `acemodrv`, `apex`, `deadman`, `eq`, `neomod`, `nextmod`, `pmelite`, `scavogl`, `supervanilla`, `witchparty` and `zonemod`. Installing them does not enable a competitive profile.

On an isolated development server, check `meta list`, `stripper_version` and `stripper_cfg_path`. Verify the default filters first. Set `stripper_cfg_path cfg/stripper/zonemod` before loading a test map, inspect the map and server logs, then restore `stripper_cfg_path addons/stripper` and reload the map. Check custom campaign dependencies separately.

## Map VScripts

The package includes 53 of the 58 [Rework VScripts](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/scripts/vscripts). Stripper filters reference 51 of them. The other two use the game's `<map>_finale.nut` naming convention. Keep these exact filenames even when a search for `BeginScript` finds no caller.

**The two finale replacements apply server-wide on their respective maps.** Changing `stripper_cfg_path` or ending a match leaves the files in place. Both scripts branch on the base game mode, so test cooperative play as well as Versus.

| Map and script | Expected behavior in Versus | Scripts supplied by L4D2 |
| --- | --- | --- |
| Dead Center · [`c1m4_atrium_finale.nut`](vscripts/c1m4_atrium_finale.nut) | Panic stages set `MegaMobSize` to 20. The script sets `SharedOptions.ProhibitBosses` to `false`. | `c1m4_delay` |
| The Last Stand · [`c14m2_lighthouse_finale.nut`](vscripts/c14m2_lighthouse_finale.nut) | The script defines 11 stages, uses `c14m2_gauntlet_vs` for stages 5–8 and advances after the sixth can. | `c14m2_gauntlet_vs` and `c14m2_gauntlet` for other modes |

### Scripts excluded from the import

| Rework file | Reason |
| --- | --- |
| `c2_coaster_onslaught_rework.nut` and `c2m4_barns_onslaught2_rework.nut` | [Map update v25](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/111368f950b89e4abaebc78e0c4b8427030096a7) removed both ZoneMod calls. The original maps use the game scripts without the `_rework` suffix. |
| `l4d_dbd2dc_new_dawn_finale_promod.nut` | No active reference in the imported filters, plugins or scripts. Its `_promod` suffix falls outside the finale naming convention. |
| `l4d_dbd2dc_new_dawn_tank_early_helper_promod.nut` | The [New Dawn filter](filters/eq/maps/l4d_dbd2dc_new_dawn.cfg) uses separate `_1_promod` and `_2_promod` helpers for its two timers. Both ship here. |
| `l4d_ihm02_manor_promod.nut` | No active reference to this boss restriction. The [Manor filter](filters/zonemod/maps/l4d_ihm02_manor.cfg) calls the separate `l4d_ihm02_manor_tank_helper_promod` script. |

These exclusions describe the pinned Rework revision. External campaign files can supply their own calls. When updating a campaign, check its map entities and scripts alongside the filters before adding a missing dependency.

### Verify the finales

1. Run `make package` and `make validate-artifact`. Check both filenames under `competitive/scripts/vscripts/` in the ZIP and their SHA-256 entries in `manifest.json`.
2. On an isolated development server, play both halves in Versus. In `c1m4_atrium`, look for `FINALE SCRIPT REWORK` and `Rework: 20` in the server console during a panic stage. Fill the car and verify that the escape completes.
3. In `c14m2_lighthouse`, look for `Initiating c14m2_lighthouse_finale rework script`. Verify that the generator requires six cans, the console reports `Rework advance to scavenge end` after the last can and the rescue boat arrives.
4. Repeat both finales in cooperative mode without a match profile. Check for script errors and verify that the objectives and escape work. On Normal difficulty the lighthouse should require eight cans. Record the mode, profile, map and console output for each run.

## Credits and source code

- **Author** · David “BAILOPAN” Anderson, based on botman's Stripper2 concept. See the [original documentation](https://www.bailopan.net/stripper/).
- **Source code** · [AlliedModders Stripper:Source 1.2.2 at 00a4e023](https://github.com/alliedmodders/stripper-source/tree/00a4e0232189e764954b31adfbbfab9649b8ca3a). SirPlease ships different Linux and Windows builds of 1.2.2. This revision retains the `stripper.16.l4d2` module layout and provides a PCRE2 parser. The local port uses the local PCRE2 header and stops the filter reader on a failed read.
- **Runtime resources** · [SirPlease and L4D2 Competitive Rework contributors](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991) provided the VDF, defaults, map filters and VScripts. Individual credits remain in the files.
- **AoC filters** · Imported from the following AoC releases. Preserve the original map credits and notices.

- [ScavOgl Rework 2.4.2](https://github.com/AoC-Gamers/Scavogl-Rework/tree/2fcb94c426295cd7ff2979d46f928efc2f1955e2) · [ScavOgl Rework notices](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/NOTICES.md)
- [SuperVanilla 1.1.2](https://github.com/AoC-Gamers/SuperVanilla/tree/56825df9a816dcdeff14f9678d5e6c6bb3d0bdc5) · [SuperVanilla notices](https://github.com/AoC-Gamers/SuperVanilla/blob/56825df9a816dcdeff14f9678d5e6c6bb3d0bdc5/NOTICES.md)
- [WitchParty Rework 1.0.2](https://github.com/AoC-Gamers/WitchParty-Rework/tree/0d82ec479b4047afa33ff22e420648e0ce91a8e8) · [WitchParty Rework notices](https://github.com/AoC-Gamers/WitchParty-Rework/blob/0d82ec479b4047afa33ff22e420648e0ce91a8e8/NOTICES.md)

- **Finale scripts** · SirPlease imported both finales into Rework. Derpduck updated [The Last Stand](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/a9a56ff4faf6eb430cdb97237fe93a9b87de6f06). Refined preserves both files unchanged from the [Rework script directory](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/scripts/vscripts).

## Licenses and notices

Keep Stripper's [modified GPL text](LICENSE), the [PCRE2 terms](../../libraries/pcre2/LICENSE), the Metamod:Source notices and all file-level attributions. The [SirPlease repository license](licenses/SirPlease-GPLv3.txt) accompanies the imported resources. Check individual map and script terms before redistribution.

[Metadata](metadata.json)
