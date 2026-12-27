# Repository structure

[Documentation](../README.md#documentation) · [Metadata](metadata.md)

The source tree groups files by component. The [packaging step](packaging.md) assembles them into the paths expected by SourceMod, Metamod and the game engine. The [root Makefile](../Makefile) writes the SourcePawn plugins and native binaries to [build output directories](development.md#build-targets).

## From source to server

The ladder plugin uses the `CH_PassFilter` forward declared by CollisionHook.

```text
plugins/l4d2_fix_ladder_collision/
├── scripting/l4d2_fix_ladder_collision.sp
├── metadata.json
├── README.md
└── LICENSE

extensions/collisionhook/
├── src/
├── include/collisionhook.inc
├── gamedata/collisionhook.txt
├── metadata.json
├── README.md
└── licenses/
```

The compiler reads the extension’s include file to check the interface. At runtime the server also needs the native extension and its gamedata.

| Resource | Path in `competitive/` relative to the server’s `left4dead2/` |
| --- | --- |
| Compiled example plugin | `addons/sourcemod/plugins/fixes/l4d2_fix_ladder_collision.smx` |
| CollisionHook binary | `addons/sourcemod/extensions/` |
| CollisionHook gamedata | `addons/sourcemod/gamedata/collisionhook.txt` |
| L4DToolZ descriptor | `addons/metamod/l4dtoolz.vdf` |
| Tickrate Enabler descriptor | `addons/tickrate_enabler.vdf` |

## Directory conventions

- **Plugins** use `plugins/<id>/scripting/<id>.sp` as their entry point. Put private modules in `scripting/<id>/` and public APIs in `scripting/include/`.
- **Extensions and libraries** expose public files in `include/`. A library such as [Colors](../libraries/colors/README.md) becomes part of its consumer at compile time. Native libraries such as [CDetour](../libraries/sm_detours/README.md) keep their shared implementation and headers in `src/`.
- **Native components** keep the original source tree and build files under `src/`. For Metamod plugins and VSPs, install the binary under `addons/<component>/bin/`. The VDF at the component root points to that path without the platform suffix. VSP descriptors install in `addons/` and Metamod descriptors in `addons/metamod/`. VDFs inside `src/` belong to the upstream build.
- **Component scripts** live under `<type>/<id>/scripts/`. Only [explicit overrides](overrides.md) run. Keep upstream build files in the source tree.
- **SourceMod resources** retain their relative paths under `configs/`, `gamedata/`, `translations/` or `data/`. Store server CFG files intended for `cfg/sourcemod/` separately in `cfg/`.

Keep only English messages in `translations/<name>.phrases.txt`. For each other language, use the same filename under `translations/<language-code>/`, for example `translations/es/` for Spanish. Keep phrase keys and `#format` declarations consistent with the English file. Provide every English key in all 32 other languages listed in SourceMod’s `configs/languages.cfg`. Keep regional catalogs separate for Spanish (es, las), Portuguese (pt, pt_p) and Chinese (chi, zho). The [package tests](../tests/test_package.py) check all 33 codes, phrase keys, format arguments and commands. List every file in the [package map](../scripts/package/package-map.json).

Load the base filename with `LoadTranslations` in the owning plugin. Translate player messages for each recipient and keep identifiers, log messages and diagnostics in English. Use the server language for shared BuiltinVotes text. When an argument is a phrase key, use `t` in its `#format` entry and provide the nested phrase in the same file.

Keep [shared settings](../cfg/README.md) in `cfg/`. Group [competitive profiles](../cfgogl/) by family under `cfgogl/<family>/<id>/`. Each family has one [metadata file and changelog](metadata.md#competitive-profile-families) for upstream updates. Packaging installs the profile in `cfg/cfgogl/<id>/` on the server. Component-local `cfg/` resources still target `cfg/sourcemod/`.

Store the [optional startup, per-map and tickrate examples](../templates/cfg/) in `templates/cfg/` so updates leave operator files alone.

## SourcePawn header ownership

Keep the modules of a standalone library in one `libraries/<id>/include/` directory. A plugin using `<l4d2util_constants>` declares the same `l4d2util` dependency as a plugin using the [full header](../libraries/l4d2util/include/l4d2util.inc). Give the library one README, one metadata file and a package map entry for its notices.

Keep APIs with their providers when the providers are present. For example, the [Confogl API](../plugins/confoglcompmod/scripting/include/confogl.inc) belongs to Confogl. If the reference distributes only an interface for an external plugin, document its runtime requirements with the header. [Health and Temporary Bonus](../libraries/l4d2_health_temp_bonus/README.md) is one such interface. When importing the provider, move the header to that plugin and keep its component ID.

## Map resources

[Stripper:Source](../metamod/stripper/README.md) owns its map resources. Keep the default filters in `metamod/stripper/defaults/`, competitive sets in `metamod/stripper/filters/<set>/` and their engine scripts in `metamod/stripper/vscripts/`. The package keeps the server paths `addons/stripper/`, `cfg/stripper/<set>/` and `scripts/vscripts/`. Preserve subdirectories such as `nav_fixes/`. A profile selects a set with `stripper_cfg_path`.
