# Tickrate Fixes

Adjusts the speed of rotating doors and checkpoint doors using `tick_door_speed`. The [rate presets](../../docs/door-speed.md) supply the multiplier. This build leaves `sv_gravity` under server control. See [gravity and fall damage](../../docs/gravity.md) for the change from the upstream behavior and how to verify an upgrade.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/TickrateFixes.smx` under `competitive/`.

Required providers declared by the SMX include `sdkhooks.ext`, `sdktools.ext`.

See the [changelog](CHANGELOG.md) for version history.

## Credits and source code

Sir, Griffin, A1m\`. Imported version `1.4.1` from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/TickrateFixes.sp).

L4D2 Competitive Refined maintains version `1.4.2` locally.

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
