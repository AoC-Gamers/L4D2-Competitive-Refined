# [ANY] Command and ConVar - Buffer Overflow Fixer

Helps prevent dropped commands when loading large configurations. Requires SourceMod with SDKTools and DHooks and the matching `gamedata/command_buffer.games.txt`. The manual fixes list loads `fixes/command_buffer.smx`. Plugin Manager keeps it loaded across mode transitions.

Build from the repository root with `make deps-smx` and `make build-smx`. See [metadata](metadata.json) for the imported version.

## Credits and source code

SilverShot and Peace-Maker. [Author thread](https://forums.alliedmods.net/showthread.php?t=309656). This copy and its resources come from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/command_buffer.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE).
