# Confogl's Competitive Mod

Manages match transitions, map settings and client checks. Requires [Left 4 DHooks](../left4dhooks/README.md), [Colors](../../libraries/colors/README.md) at compile time and [Plugin Manager](../plugin_manager/README.md) for transitions. SourceMod provides SDKTools and SDKHooks.

The package includes the public `confogl.inc`, private modules and both files under `configs/confogl/`. Entity removal stays disabled as shipped. See the [manual configurations](../../cfg/README.md) for the competitive profiles and minimal Refined match cycle.

Build from the repository root with `make deps-smx` and `make build-smx`. See [metadata](metadata.json) for the imported version.

## Credits and source code

Confogl Team and A1m&#96;. [Original framework](https://github.com/L4D-Community/L4D2-Competitive-Framework). This copy and its resources come from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/confoglcompmod.sp).

## Licenses and notices

Confogl headers specify GPLv3. Preserve all module and include notices. See the [GPLv3 text](LICENSE).
