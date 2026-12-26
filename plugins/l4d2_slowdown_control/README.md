# L4D2 Slowdown Control

Manages the water/gunfire slowdown for both teams.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_slowdown_control.smx` under `competitive/`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

## Water during Tank fights

When `l4d2_slowdown_water_survivors_during_tank` is positive, the first Tank
spawn announces the approximate water locations for the entire current map.
For example, `[15%-28%, 63%-81%]` shows two groups of wet navigation areas.
The percentages use map flow without the Versus boss buffer. They include
sections the survivors have already passed. The last Tank's death triggers a
restoration notice only if players received the reduction notice.

The plugin collects the NAV areas once and checks up to 96 per frame after
map configuration. It samples four units above the center of each area with
valid flow and checks four additional points on large areas.

A second pass checks only dry percentages immediately next to water found
in the first pass. It samples a 5 × 5 grid and four points near the corners
of each candidate area, stopping at the first hit per percentage. A gap
stays dry unless a sample detects water. Dry maps skip this pass.

The plugin groups adjacent wet percentages and reuses them across rounds.
If a Tank spawns during either pass, the notice waits for completion and
a living Tank.

When valid areas yield no water, the plugin skips water speed adjustments
and both notices. Gunfire and crouch handling remain active. If NAV or flow
data is unavailable, the plugin keeps the original movement rules and omits
the notices. Sampling can miss narrow pools or water added later by a map
script. A reload or resume starts a fresh scan.

## Credits and source code

Visor, Sir, darkid, Forgetest, A1m\`, Derpduck. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_slowdown_control.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
