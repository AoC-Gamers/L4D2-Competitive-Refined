# Source Scramble

Provides SourcePawn memory blocks and game configuration utilities. Declare `sourcescramble` in consumer metadata and use `#include <sourcescramble>`.

SourceMod loads this extension on demand. Keep consumer-specific gamedata with each plugin. SirPlease does not ship the optional upstream manager plugin or its configuration, so this component excludes them.

## Build

Run `make deps-extensions` followed by `make build-extensions` from the repository root. This extension has a generic binary name without the engine suffix.

## Credits and source code

- **Author** · nosoop.
- **Source code** · [nosoop/SMExt-SourceScramble at 815d2ff2](https://github.com/nosoop/SMExt-SourceScramble/tree/815d2ff2acb9d8cdcde373bb3b7c4e374215dd87)
- **Integration** · The selected revision was the upstream branch tip at the [SirPlease update](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/7b2ea406a03dccfc77cc5303ae0fff4350b59225). The public include comes from the [competitive distribution](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/include).

## Licenses and notices

The upstream [GPLv3 text](LICENSE) accompanies the extension. The original SourceMod headers retain their individual notices and exceptions. See the [SourceMod terms and exceptions](licenses/sourcemod/LICENSE.txt) for the SDK files. The build retains the original source headers.

[Metadata](metadata.json)
