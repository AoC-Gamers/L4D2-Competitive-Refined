# L4D2 Competitive Refined

L4D2 Competitive Refined aims to build a competitive Left 4 Dead 2 server distribution from source. Each component lives alongside its resources, documentation and license information, so contributors can trace a feature from its implementation to its place on the server.

Linux servers require **Ubuntu 24.04 LTS or later** on x86-64 with 32-bit x86 runtime libraries. See the [installation guide](docs/installation.md#server-requirements) before installing or updating.

CI builds one Linux ZIP on Ubuntu 24.04 LTS and [tests its native libraries](docs/ci.md#linux-compatibility) on Ubuntu 24.04 and 26.04 before upload.

## Downloads

Use the [latest release](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/releases/latest) for the default `main` branch or the [development prerelease](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/releases/tag/channel/develop) to test changes from `develop`. Download the ZIP for your server OS and check it against `SHA256SUMS` before following the [installation guide](docs/installation.md). Each [channel](docs/ci.md#release-channels) tracks its most recent successful publication.

## Credits

This project builds on **[L4D2 Competitive Rework](https://github.com/SirPlease/L4D2-Competitive-Rework)** by **[SirPlease](https://github.com/SirPlease)** and its contributors. Thank you for developing and maintaining the competitive configurations and server tools that made this project possible.

The initial import uses [Rework revision `85139a24`](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991) as its reference. Each component README credits the original authors and links to the source revision used here. See the [redistribution review](docs/packaging.md#redistribution-review) for outstanding license questions.

The [AoC migration](docs/aoc-migration.md) incorporates the maintained plugin changes from [Lechuga and AoC-Gamers](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/tree/0c38a0de748389822988fa20d13ff1f65e3e7fdc). Refined builds them directly from this repository.

## Project status

The Linux and Windows builds each produce 242 [SourcePawn plugins](docs/plugins.md), six SourceMod extensions, L4DToolZ, Stripper:Source and Tickrate Enabler. Linux also builds a seventh extension, [L4D2 Hibernation Manager](extensions/l4d2_hibernation/README.md) with engine compatibility checks, and includes the [Query Rate Fix](metamod/query_rate_fix/README.md) for engines with the verified instruction sequence. The [39 competitive profiles](cfg/README.md#competitive-profiles) are available through Match Vote. [GitHub Actions](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/actions/workflows/build.yml) builds and validates one ZIP per server OS. The shared [Player Skills and Player Stats](cfg/README.md#player-skills-and-stats) integration needs verification on Competitive DEV. It includes the L4D2 x86 runtime files from official SourceMod and Metamod:Source releases in `base/` and the project files in `competitive/`. Install the dedicated game server separately.

[L4D2 CVar Tracking](plugins/l4d2_cvar_tracking/README.md) checks client ConVars whenever loaded, including on Vanilla. Review the rules before starting a server.

## Build the components

Install the [prerequisites](docs/development.md) on Linux or Windows x86-64. Run the same commands from the repository root on either system.

```sh
make deps
make build
```

Both commands detect the host automatically. To override the [default versions](.env.example), see [local configuration](docs/development.md#local-configuration). See the [build targets and outputs](docs/development.md#build-targets) for individual components.

## Create a local package

After `make deps`, run `make package` to rebuild the components and write a verified ZIP to `dist/`. Run `make validate-artifact` to check an existing package against the current build. For a fresh installation, merge the contents of `base/` and then `competitive/` into the server’s `left4dead2/`. For a competitive update, merge only `competitive/`. Back up and review local settings first. The [server templates](docs/server-configuration.md) in `templates/cfg/` are optional and stay outside both installation trees. The runtime ZIP includes a dedicated installation README, source links, credits and license notices. See [package contents and limitations](docs/packaging.md) before testing.

## Components

| Directory | Contents | Example |
| --- | --- | --- |
| [plugins/](plugins/) | SourceMod plugins written in SourcePawn | [Fix Infected Ladder Collision](plugins/l4d2_fix_ladder_collision/README.md) |
| [extensions/](extensions/) | Native SourceMod extensions | [CollisionHook](extensions/collisionhook/README.md) |
| [metamod/](metamod/) | Metamod:Source plugins | [L4DToolZ](metamod/l4dtoolz/README.md), [Stripper:Source](metamod/stripper/README.md) and the Linux [Query Rate Fix](metamod/query_rate_fix/README.md) |
| [vsp/](vsp/) | Valve Server Plugins | [Tickrate Enabler](vsp/tickrate_enabler/README.md) |
| [libraries/](libraries/) | Shared SourcePawn and native libraries | [SteamIDTools](libraries/steamidtools/README.md) | `<steamidtools>` and its adapters | Steam identity conversion and client lookups |
| [Colors](libraries/colors/README.md) and [CDetour](libraries/sm_detours/README.md) |

### SourceMod extensions

| Component | Loading | Public SourcePawn include |
| --- | --- | --- |
| [Actions](extensions/actions/README.md) | Automatic | `actions` |
| [Builtin Votes](extensions/builtinvotes/README.md) | On demand | `builtinvotes` |
| [CollisionHook](extensions/collisionhook/README.md) | On demand | `collisionhook` |
| [Charger Impact Fix](extensions/impactfix/README.md) | Automatic | — |
| [Hibernation Manager](extensions/l4d2_hibernation/README.md) | Automatic (Linux x86) | `l4d2_hibernation` |
| [Resolve Collision Fix](extensions/l4d2_resolve_collision_fix/README.md) | Automatic | — |
| [Source Scramble](extensions/sourcescramble/README.md) | On demand | `sourcescramble` |

### SourcePawn libraries

| Component | Include | Use |
| --- | --- | --- |
| [SteamIDTools](libraries/steamidtools/README.md) | `<steamidtools>` and its adapters | Steam identity conversion and client lookups |
| [Colors](libraries/colors/README.md) | `<colors>` | Chat formatting |
| [Localizer](libraries/localizer/README.md) | `<localizer>` | Valve translation lookup |
| [Language Manager](libraries/language_manager/README.md) | `<language_manager>` | Client language detection and translated team names |
| [Campaign Manager](libraries/campaign_manager/README.md) | `<campaign_manager>` | Campaign and chapter names from map codes |
| [Console Table](libraries/console_table/README.md) | `<console_table>` | Console reports for Player Skills and Player Stats |
| [L4D2 Utilities](libraries/l4d2util/README.md) | `<l4d2util>` or a module | Shared constants and helper functions |
| [Health and Temporary Bonus API](libraries/l4d2_health_temp_bonus/README.md) | `<l4d2_health_temp_bonus>` | Interface for an optional scoring plugin that is absent from this distribution |

These components provide headers for compilation. The runtime ZIP carries their credits and licenses. No separate SMX is generated for them.

## Documentation

| Guide | Use it to… |
| --- | --- |
| [Plugin catalog](docs/plugins.md) | Locate each plugin, its installation path, public API and individual documentation. |
| [Migrating from AoC Override](docs/aoc-migration.md) | Update profiles, plugin APIs and server settings together. |
| [Development](docs/development.md) | Build the example, change a component and verify the result. |
| [SirPlease updates](docs/upstream.md) | Follow upstream notifications, review changes and advance the reviewed commit. |
| [Continuous integration](docs/ci.md) | Configure GitHub Actions variables and download verified Linux and Windows ZIPs. |
| [Manual configurations](cfg/README.md) | Choose a competitive profile and [preserve the original gameplay](docs/rules.md#game-mode-fidelity) when updating shared CFGs and plugins. |
| [Profile startup CPU](docs/profile-startup.md) | Compare initialization costs for the 25 benchmarked profiles and review the measurement method. |
| [Map VScripts](metamod/stripper/README.md#map-vscripts) | Check which finales apply across profiles, review exclusions and test map behavior. |
| [Installation](docs/installation.md) | Install both trees or update only the competitive files. |
| [Recommended server configuration](docs/server-configuration.md) | Adapt the [optional templates](templates/cfg/) for 30, 60, 100 or 120 ticks and verify the settings. |
| [Tickrate and NextBot scheduling](docs/tickrate.md) | Calculate tick intervals, choose a NextBot budget and test network and gameplay effects. |
| [Rotating door speed](docs/door-speed.md) | Relate the T100 and T120 multipliers to the physics step, compare simulated travel times and verify doors in game. |
| [Gravity and fall damage](docs/gravity.md) | Compare jump height and landing damage across tickrates and verify gravity after upgrading Tickrate Fixes. |
| [Packaging](docs/packaging.md) | Build and verify a host-specific server ZIP. |
| [Repository structure](docs/structure.md) | Locate source files and understand where their outputs belong on a server. |
| [Repository rules](docs/rules.md) | Import or update code, credit authors and preserve license notices. |
| [Metadata](docs/metadata.md) | Choose tags, declare dependencies and specify a plugin subdirectory. |
| [Component overrides](docs/overrides.md) | Implement and test a custom build or runtime layout for one component. |

For a first walkthrough, follow the ladder plugin’s [dependency declaration](plugins/l4d2_fix_ladder_collision/metadata.json) to the [CollisionHook interface](extensions/collisionhook/include/collisionhook.inc), then [build the plugin](docs/development.md).
