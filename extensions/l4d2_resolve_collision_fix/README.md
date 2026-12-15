# Resolve Collision Fix

Adjusts locomotion for common infected and witches at low NextBot update frequencies. This fix is independent of CollisionHook.

SourceMod loads the extension at startup with `l4d2_resolve_collision_fix.autoload` and `gamedata/l4d2_resolve_collision.txt`. Check corners, crouching and ledge climbing with common infected and witches on a development server.

## Build

Run `make deps-extensions` followed by `make build-extensions` from the repository root. Keep the 1.8 implementation and gamedata together. SirPlease reverted a later update after reports of common infected issues. The build links [SourceMod CDetour](../../libraries/sm_detours/README.md) from the local source tree.

## Credits and source code

- **Author** · BHaType (Vinillia).
- **Source code** · [Vinillia/resolve-collision-fix at b8dfb351](https://github.com/Vinillia/resolve-collision-fix/tree/b8dfb351893689e56a2ce06440e03934947a6da2)
- **Integration** · The selected revision matches the version and build date retained after the [SirPlease revert](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/500f40e942a7c32afac32a67cf86ef5af3d712a9). Gamedata comes from the [competitive distribution](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/gamedata/l4d2_resolve_collision.txt).

## Licenses and notices

The upstream [GPLv3 text](LICENSE) accompanies the extension. The SDK files retain notices from Turtle Rock Studios and Valve. The damage-info helper also credits Nicholas Hastings and Erik Minekus. See the [SourceMod terms and exceptions](licenses/sourcemod/LICENSE.txt) for the SDK files. The build retains the original source headers.

[Metadata](metadata.json)
