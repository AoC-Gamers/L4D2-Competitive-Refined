# Colors

Adds color to chat messages. Use `#include <colors>` in a SourcePawn plugin. The library produces no standalone SMX.

## Credits and source code

- **Author** · exvel.
- **Editors** · Popoklopsi, Powerlord and Bara.
- **Source code** · [colors.inc in SirPlease/L4D2-Competitive-Rework](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/include/colors.inc)
- **AoC-Gamers** · Applied the [two missing statement terminators](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/include/colors.inc) from Override revision `0c38a0de` for strict SourcePawn consumers. Kept the newer SirPlease formatting calls. As in [Player Skills](../../plugins/l4d2_player_skills/README.md), callers can define `MAX_MESSAGE_LENGTH` before including Colors. The default remains 250.

## Licenses and notices

This copy of `colors.inc` comes from the SirPlease repository. Its header credits the author and editors without specifying a separate license. The [included GPLv3 text](licenses/SirPlease-GPLv3.txt) belongs to the source repository. Confirm the original library license before redistribution.

[Metadata](metadata.json)
