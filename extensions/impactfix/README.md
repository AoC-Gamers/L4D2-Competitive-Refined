# Charger Impact Fix

Adjusts Charger impact detection against movable physics props.

SourceMod loads the extension at startup with `impactfix.autoload` and `gamedata/impactfix.txt`. Check the startup log and compare charges against movable and stationary objects on a development server.

## Build

Run `make deps-extensions` followed by `make build-extensions` from the repository root. The selected sources predate the upstream switch to SafetyHook. The build links [SourceMod CDetour](../../libraries/sm_detours/README.md) from the local source tree.

## Credits and source code

- **Author** · Evgeniy “shqke” Kazakov.
- **Source code** · [shqke/impactfix at 4a88bb08](https://github.com/shqke/impactfix/tree/4a88bb08f5d67c9aef91b35dea5e7d9a240f026b)
- **Integration** · The selected revision matches the version and non-static prop fix in the [SirPlease update](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/bbfabbca1f0d9cb49ed498a41e7027077241fc6f). Gamedata comes from the [competitive distribution](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/gamedata/impactfix.txt).

## Licenses and notices

The upstream [GPLv3 text](LICENSE) accompanies the extension. The extension declares its author and license in `src/smsdk_config.h`. See the [SourceMod terms and exceptions](licenses/sourcemod/LICENSE.txt) for the SDK files. The build retains the original source headers.

[Metadata](metadata.json)
