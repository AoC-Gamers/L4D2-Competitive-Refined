# L4D2 Utilities

Declare `l4d2util` in a plugin's `dependencies` and use `#include <l4d2util>` after `#include <sourcemod>`. The main header includes seven modules covering constants, common helpers, infected, rounds, survivors, tanks and weapons. Consumers can also include individual headers such as `<l4d2util_constants>` using the same dependency.

The stocks compile into each consumer. The archived `l4d2util.smx` is unnecessary. The separate `l4d2lib` plugin provides its own runtime API. Keep all eight headers together when updating this library. Check consumers that also use Left 4 DHooks because both projects have defined survivor character types in the past.

## Credits and source code

- **Authors and contributors** · The [original L4D2 Utilities plugin](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/archive/l4d2util.sp) credits the Confogl Team. A1mDev, SirPlease, Eric, Forgetest and other contributors maintained the headers in Competitive Rework. The stocks header credits A1mDev.
- **Source code** · [SirPlease/L4D2-Competitive-Rework, public includes](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/include). The import preserves the active `l4d2util*.inc` files verbatim. The version records the [last change to this header family](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/e34821a6df712d04e8f99bde6926b03767b62784).

## Licenses and notices

The active headers contain no separate license declaration. The [included GPLv3 text](licenses/SirPlease-GPLv3.txt) comes from the source repository. Preserve the in-file credits and confirm the terms for the imported code before redistribution.

[Metadata](metadata.json)
