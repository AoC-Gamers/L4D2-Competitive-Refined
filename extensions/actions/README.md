# Actions

Exposes NextBot actions to SourcePawn. Declare `actions` in consumer metadata and use `#include <actions>`. The header loads the processor and constructor interfaces. The runtime library name is `actionslib`.

SourceMod loads the extension at startup with `actions.autoload` and `gamedata/actions.games.txt`. Keep the stock BinTools extension installed. Check `sm exts list` and exercise a consumer callback on a development server.

## Build

Run `make deps-extensions` followed by `make build-extensions` from the repository root. The [build override](scripts/build.py) adds the shared and L4D2 NextBot include paths, enables action constructors and sets the compiler conventions expected by the upstream code. The import omits TF2 and L4D1 implementations. Packaging stays standard. The build links [SourceMod CDetour](../../libraries/sm_detours/README.md) from the local source tree.

## Credits and source code

- **Author** · BHaType (Vinillia) and contributors.
- **Source code** · [Vinillia/actions.ext at 87e58e09](https://github.com/Vinillia/actions.ext/tree/87e58e09678e5355e7ab32c50b28d85a10c9fc9a)
- **Integration** · The selected revision matches the version and build date in the [SirPlease update](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/f8d34de15e98d15da1753bb16c3553adf33e685e). Public includes and gamedata come from the [competitive distribution](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod).

## Licenses and notices

The upstream [GPLv3 text](LICENSE) accompanies the extension. The SDK files retain the original Turtle Rock Studios and Valve notices, including Michael Booth’s NextBot credits. See the [SourceMod terms and exceptions](licenses/sourcemod/LICENSE.txt) for the SDK files. The build retains the original source headers.

[Metadata](metadata.json)
