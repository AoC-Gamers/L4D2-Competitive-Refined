# Development workflow

[Documentation](../README.md#documentation) · [Repository structure](structure.md) · [Repository rules](rules.md)

## First build

Use an x86-64 host with GNU Make, Python 3.9 or later and curl on the executable search path. Run the commands from the repository root. Native builds also require Git and an x86 toolchain.

- Linux builds target **Ubuntu 24.04 LTS** as the minimum [server environment](installation.md#server-requirements). Use Ubuntu 24.04 LTS with `gcc-multilib`, `g++-multilib` and `binutils` to build for that baseline. Building on a newer distribution can introduce dependencies on newer library versions.
- Windows requires Visual Studio C++ Build Tools with the Windows SDK. Use an x86 Native Tools prompt with `cl`, `link` and `dumpbin` on PATH and native Windows Python. The [first successful Windows build](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/actions/runs/49466688075) used MSVC x86 on `windows-2022`.

### Full build

```sh
make deps
make build
```

GNU Make must be available as `make`. If Python is available only through the Windows launcher, append `PYTHON="py -3"` to each command. Use forward slashes in paths passed to Make.

### Local configuration

The build reads [the checked-in defaults](../.env.example) when `.env` is absent. For a local override, copy `.env.example` to `.env` in the repository root and keep only the settings you want to override. Use plain unquoted `KEY=value` lines. Blank lines and whole-line comments are allowed. The loader treats values as data and never evaluates shell commands.

Make command-line assignments take precedence over environment variables, followed by `.env` and finally `.env.example`. Keep local settings out of Git. The build requires no credentials.

| Setting | Purpose |
| --- | --- |
| `SM_VERSION` | Four-part SourceMod release for the runtime, SourcePawn compiler and standard includes. |
| `SM_SHA256_LINUX`, `SM_SHA256_WINDOWS` | SHA-256 of each official release archive. Update both with the version. |
| `MMS_VERSION`, `MMS_SHA256_LINUX`, `MMS_SHA256_WINDOWS` | Four-part Metamod:Source release and both official archive checksums for `base/`. |
| `SOURCEMOD_COMMIT`, `HL2SDK_COMMIT`, `METAMOD_SOURCE_COMMIT`, `AMTL_COMMIT`, `SOURCEPAWN_COMMIT` | Full Git revisions for native builds. These are independent of the compiler release. |
| `SM_SCRIPTING`, `SPCOMP` | Optional local scripting directory and compiler path for `build-smx`. |

After changing the release, run `make deps-smx` and `make build-smx`. The release tag determines both the archive filename and the cache directory. For native SDK changes, move the affected checkout out of `deps/native/` before running its setup target. The build rejects unexpected revisions to protect local changes.

### Toolchain selection

`make deps` and `make build` share the same host detection. Make selects Windows when `OS=Windows_NT` and Linux when `uname -s` reports `Linux`. Other hosts receive an error.

`make deps` prepares both official framework archives, the SourcePawn compiler and native SDKs. The [release helper](../scripts/deps/releases.py) keeps the archives under `deps/{sourcemod,metamod}-<version>-<platform>/`. Run the full setup before packaging, including when using a custom compiler. The [native SDK script](../scripts/deps/native.py) fetches pinned AlliedModders revisions of HL2SDK for L4D2, Metamod:Source, SourceMod, AMTL and SourcePawn into `deps/native/`. It leaves existing checkouts untouched if their revision or tracked contents differ. Move modified SDKs aside before fetching again. The native build checks the local revisions offline.

The SourcePawn compiler is a separate host tool.

| Host | Cache directory | Compiler |
| --- | --- | --- |
| Linux | `deps/sourcemod-1.12.0.7255-linux/` | `spcomp64` |
| Windows | `deps/sourcemod-1.12.0.7255-win/` | `spcomp64.exe` |

The [setup script](../scripts/deps/sourcemod.py) checks each official SourceMod archive against its [pinned SHA-256](../.env.example) before extracting the compiler and standard includes. It reuses verified downloads offline and replaces invalid archives.

## Hibernation Manager on Linux

`make deps-extensions` resolves the `public/safetyhook` Git revision in the verified SourceMod SDK. It checks out that exact revision, including Zydis, into `deps/native/safetyhook`. The offline build verifies the checkout before compiling [Hibernation Manager](../extensions/l4d2_hibernation/README.md).

## Build targets

`make build` runs the four targets below offline. You can also select individual targets. Outputs are relative to `.build/`. On Windows the native extension is `.dll` instead of `.so`.

| Setup | Build | Linux output |
| --- | --- | --- |
| `make deps-smx` | `make build-smx` | One SMX for each [mapped plugin](plugins.md) in `.build/` |
| `make deps-extensions` | `make build-extensions` | `extensions/{collisionhook,sourcescramble}.ext.so`, `extensions/{builtinvotes,impactfix,l4d2_resolve_collision_fix}.ext.2.l4d2.so`, `custom/extensions/actions/actions.ext.2.l4d2.so` |
| `make deps-metamod` | `make build-metamod` | `metamod/l4dtoolz_mm.so` and `custom/metamod/stripper/{stripper_mm,stripper.core,stripper.16.l4d2}.so` |
| `make deps-vsp` | `make build-vsp` | `vsp/tickrate_enabler.so` |

Run setup before the corresponding build. The SMX target needs only the compiler and includes. Metamod needs HL2SDK and Metamod:Source. The VSP also uses SourceMod and AMTL, and the extension requires all four SDKs plus SourcePawn headers. Shared SDKs are prepared once per Make invocation, including parallel runs.

The package map selects all buildable components. [Custom builds](overrides.md) write verified results to `.build/custom/<type>/<id>/`. The same Make targets handle both strategies.

Extensions with their own `smsdk_ext.cpp` keep it. Other extensions use the pinned SourceMod SDK's `public/smsdk_ext.cpp` and their own `smsdk_config.h`. The standard extension builder compiles each required local library's `src/` tree and adds that directory to the include search path. Only include units intended for L4D2. [Actions](../extensions/actions/scripts/build.py) uses the same compiler helper with its own include directories, definitions and link options.

[Stripper:Source](../metamod/stripper/README.md) compiles PCRE2 from the local library with the host C compiler. Its package override installs the Linux loader as `stripper_mm_i486.so`. The two other binaries retain their build names.

The [native builder](../scripts/build/native.py) compiles the local C and C++ sources directly. It checks x86 architecture and the exported entry points before replacing an output. Linux links the SDK's static `tier1_i486.a`, which currently produces linker warnings about text relocations (`DT_TEXTREL`). Check loader compatibility in a development server before deployment.

After `make deps-smx`, use `make build-smx` to compile all packaged SourcePawn plugins. To use an existing SourceMod 1.12 installation, skip the compiler download and run `make build-smx SM_SCRIPTING=/path/to/addons/sourcemod/scripting`.

The [Makefile](../Makefile) compiles [l4d2_fix_ladder_collision.sp](../plugins/l4d2_fix_ladder_collision/scripting/l4d2_fix_ladder_collision.sp) against the [local CollisionHook include](../extensions/collisionhook/include/collisionhook.inc). To select another compiler executable, append `SPCOMP=/path/to/compiler` to the Make command.

| Symptom | What to check |
| --- | --- |
| Make cannot start the compiler | Run `make deps` on the build host or check `SM_SCRIPTING` and `SPCOMP`. |
| The compiler cannot find `collisionhook` | Check for `extensions/collisionhook/include/collisionhook.inc` and run Make from the repository root. |
| The extension fails to load | The build does not install files. Check the native binary, gamedata and SourceMod error logs separately. |

## Add or update a component

1. Read its README and locate API consumers. For example, search `plugins/` for `#include <collisionhook>`.
2. Choose a [directory by type](structure.md). Copy the selected revision with its resources, headers and licenses. When updating a component, first identify local changes to preserve.
3. Complete the [metadata](metadata.md). For each modified plugin or extension, [bump its version and update its changelog](rules.md#plugin-and-extension-versions). Document behavior, requirements, [credits and licenses](rules.md#credits-and-licenses). Explain how consumers use any public API.
4. Register the component and resources in the [package map](../scripts/package/package-map.json). `build-smx` compiles each mapped plugin with its declared dependencies. Rebuild affected consumers after changing an include.
5. Review new and changed files with `git status --short`. Keep generated binaries and local tools out of commits.

## Verification

Keep repository tests in `tests/`. They cover build tools, dependencies, CFG composition, packaging and publication. Keep individual plugin and extension tests, runtime simulators and server probes outside this repository.

Run `python3 -m unittest discover -s tests` for the repository suite and `python3 -m unittest discover -s tests/local` for local cache checks. The package tests check platform selection and installed files before CI builds the server ZIP.

| Check | Evidence |
| --- | --- |
| Compilation | The compiler accepts the source and finds the declared API. |
| Development server | SourceMod loads the plugin, extension and required resources. |
| Gameplay | The observed behavior matches the intended change. |

For the ladder example, verify in a development match that survivors can pass through the area of an infected-only ladder without getting stuck and that infected players can still climb it. Record the map, component versions and observations.

## Local SourceMod cache on Linux

`make deps-smx` verifies the pinned SHA-256 before using a shared download
under `${XDG_CACHE_HOME:-$HOME/.cache}/sourcemod`. Offline packaging
still uses its own verified archive in `deps/`. Set `SMX_CACHE_DIR` to an
absolute path outside the checkout or use `make deps-smx SMX_CACHE_DIR=off`
to bypass the cache. CI, Windows, Metamod and native SDKs are unchanged.
