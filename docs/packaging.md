# Packaging

[Documentation](../README.md#documentation) · [Build requirements](development.md) · [Server paths](structure.md)

## Build and check the ZIP

Run these commands from the repository root on the target host.

```sh
make deps
make package
make validate-artifact
```

The first command prepares the tools and SDKs. Once they are available, `make package` runs the full build offline, writes a temporary ZIP, verifies it and replaces the previous package only after success. It prints the archive SHA-256. No installation or publication takes place.

| Server OS | Development artifact |
| --- | --- |
| Linux (Ubuntu 24.04 LTS or later) | `dist/l4d2cr-linux-dev.zip` |
| Windows | `dist/l4d2cr-win-dev.zip` |

Run `make validate-artifact` separately to compare the existing ZIP with the current binaries, resources, metadata and documentation. It needs the verified release archives, local build outputs, SDK headers and platform inspection tools. It does not rebuild or download dependencies. If inputs have changed, rerun `make package`.

On Linux, `make test-linux-compat` checks native library loading from that same ZIP on [Ubuntu 24.04 and 26.04](ci.md#linux-compatibility) using Docker. CI requires both checks before uploading `l4d2cr-linux-dev.zip`.

Both packages include [Call Vote Core](../plugins/callvote_core/README.md) and [Manager](../plugins/callvote_manager/README.md) in `plugins/fixes/`. Install both from a single distribution to avoid overwriting the matched binaries and gamedata. Windows signatures have only been checked offline.

The Linux `competitive/` tree includes [Hibernation Manager](../extensions/l4d2_hibernation/README.md) with its autoload marker and L4D2 engine gamedata. Its public include is available in the source repository. Windows omits the Linux-only component.

The Linux `competitive/` tree includes [Query Rate Fix](../metamod/query_rate_fix/README.md). Its loader requires one unique match of the verified instruction sequence in the loaded engine before applying the runtime guard; it does not require a fixed Build ID or offset. The Windows package omits this component because its engine path has not been verified. A successful ZIP validation does not establish that the target SRCDS engine accepts the guard; check `meta list` and the Metamod log after installation.

See [continuous integration](ci.md) for how GitHub Actions builds and stores verified ZIPs.

## Contents

Each host produces a single ZIP with two independent installation trees. See [installation](installation.md) for update instructions.

- `base/` holds the L4D2 x86 runtime from the official [SourceMod](https://github.com/alliedmodders/sourcemod/releases) and [Metamod:Source](https://github.com/alliedmodders/metamod-source/releases) distributions for the host OS. The build reuses the SourceMod compiler archive. Pinned releases are independent of native SDK commits.
- `competitive/` contains the project SMX files, native binaries, VDFs, gamedata, data, configs and [manual CFGs](../cfg/README.md). The [39 profiles](../cfg/README.md#competitive-profiles) include `mapinfo.txt`, `mapcvars.txt` and `holdoutmapinfo.txt` where supplied. The [CFG packager](../scripts/package/cfg.py) maps `cfgogl/<family>/<id>/` to `competitive/cfg/cfgogl/<id>/` and skips family metadata and changelogs. For example, [ZoneMod 1v1](../cfgogl/zonemod/zm1v1/) installs in `cfg/cfgogl/zm1v1/` on the server.
- [`templates/cfg/`](../templates/cfg/) holds optional examples outside both installation trees. The packager copies only the six files listed in `SERVER_TEMPLATES` in [cfg.py](../scripts/package/cfg.py) and includes them in the manifest. Keep the active server files out of the repository.
- `README.md` contains the [installation guide](installation.md), repository links and matching source downloads. It is independent of the project overview.
- `CREDITS.md` lists authors, versions, original sources, licensing notes and links to the applicable texts for each component.
- `licenses/` groups licenses, exceptions and source notices, including notices from SourcePawn headers. The packager copies each `cfgogl/<family>/NOTICES.md` to `licenses/cfg/<family>.md` and links it from `CREDITS.md`. Byte-identical texts are stored once. The original SourceMod license files stay in `base/addons/sourcemod/` and are referenced from the credits.
- `manifest.json` records the target platform and architecture, framework versions, download URLs and archive checksums, project component versions and SHA-256 of every other file.

The packager reads verified archives offline, checks L4D2 runtime files and rejects conflicting installation paths across both trees, including case-only differences. Both trees are relative to the server’s `left4dead2/`. Supply an existing dedicated server.

Run `make validate-cfg` without SDKs to check references against planned destinations. Packaging repeats the checks against actual package inputs and includes each CFG in the SHA-256 manifest.

## Framework filtering

The [runtime filter](../scripts/package/clean_base.py) runs while reading the verified archives for both creation and validation. It leaves the archives and local toolchain untouched. The package keeps the x86 loaders, shared SourceMod extensions, L4D2 modules, shared and L4D2 gamedata, configuration, translations and licenses. It verifies the ELF or PE architecture of each selected native file.

Other engine builds, x64 loaders and descriptors, SourceMod’s development tree, and the incompatible stock Nextmap plugin and its translations are excluded. Both installation trees exclude source files and compiler includes. Use `make deps-smx` and `make build-smx` from the checkout to rebuild them.

When updating either release, review the selected binaries and SourceMod’s `master.games.txt` entries for common, engine and game requirements. The original master files remain unchanged. Missing required files fail packaging.

## Stripper resources

The [Stripper override](../metamod/stripper/scripts/package.py) checks the loader, parser and game module exports. Its `cfg/stripper/` files contain entity filters. The console CFG validator skips those files and checks literal `stripper_cfg_path` settings against the available global filters. A per-map filter may be empty, which allows an update to clear an old map override. The ZIP manifest covers these files and the runtime `.nut` scripts.

The override also checks that both [map finale scripts](../metamod/stripper/README.md#map-vscripts) reach `competitive/scripts/vscripts/`. CI repeats this check during artifact validation on each platform. A successful check verifies the files and their contents. Test finale progression separately on a development server.

## Source availability

The [documentation generator](../scripts/package/publication.py) records the GitHub repository, commit and source archive in `manifest.json`. In Actions the checkout must be clean and match the workflow SHA. Outside Actions the generator links clean revisions reachable from a GitHub origin tracking branch. A local build without a verified revision has no project download link. Provide the matching source separately before sharing that build.

Framework source links use the exact release tags, distinct from the binary downloads. Check submodule instructions for those projects. Before publication, ensure that recipients can access the matching sources and build dependencies for the lifetime of the distribution. Retain a stable reference for each release.

## Redistribution review

The initial import includes 209 components whose maintainers still need to verify specific terms. The [component notices](rules.md#credits-and-licenses) describe the open questions. Keep the original notices with the files and record any clarification in the relevant component README.

- **203 SourcePawn plugins.** The main source has no separate license header. Each affected README identifies the GPLv3 text supplied with Rework. To list these plugins, run `git grep -l 'Confirm redistribution terms with the authors' -- 'plugins/*/README.md'` at the repository root.
- **Three libraries.** Check the original terms for [Colors](../libraries/colors/README.md), [L4D2 Utilities](../libraries/l4d2util/README.md) and the [Health and Temporary Bonus API](../libraries/l4d2_health_temp_bonus/README.md).
- **Three native components.** Check the GPL version for [CollisionHook](../extensions/collisionhook/README.md), the Valve header in [Tickrate Enabler](../vsp/tickrate_enabler/README.md) and the individual map and script terms in [Stripper](../metamod/stripper/README.md).

The later Player Skills and Player Stats import shares [Console Table](../libraries/console_table/README.md). Confirm the license of this header before redistribution.

## Maintaining the package

Keep [historical plugins](plugins.md#historical-plugins-11) in the repository with their changelogs, credits and metadata. Omit their entries from the package map so the build skips them and the ZIP excludes their resources, even if an old SMX remains in the build directory.

Declare product files in the [package map](../scripts/package/package-map.json). Declare runtime resources and license files only. The build still resolves dependencies and compiles the entry point of each mapped plugin. Source directories and include files do not belong in the package map. Keep the SMX destination in the plugin metadata. The [packager](../scripts/package/artifact.py) checks declared dependencies, VDF binary references, native architecture and exports, SMX header and size, and destination collisions. The standard flow reads the root VDF of each Metamod plugin and VSP. It rejects unexpected ZIP entries and compares each entry with the expected bytes.

Linux linking currently produces text relocation warnings from the L4D2 SDK. Validate loading and behavior on a development server before deployment.

A [package override](overrides.md) supplies the complete runtime tree for one component, including its primary binary, resources and any required VDF. Both packaging and validation execute it. The shared packager still handles extension autoload markers, license notices, the manifest and ZIP creation. Check custom destinations in the generated ZIP because the offline CFG preflight cannot predict script-generated resources.
