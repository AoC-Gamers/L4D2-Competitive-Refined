# Infinite Reserve Ammo

Replenishes reserve ammunition during practice. The [PracticeOgl Rework profiles](../../cfgogl/practiceogl/) load `optional/l4d_InfiniteReserveAmmo.smx`. Build with `make deps-smx` and `make build-smx`.

The plugin waits for the profile to finish applying its rules. It saves the original ammunition and mounted gun values before changing them. Disabling `l4d2_ira_enable`, leaving the profile or unloading the plugin restores the saved values. Disabled weapon categories keep their existing server limits.

## Credits and source code

adzty, with credits to (-DR-)Grammernatzi, birno and DJ_WEST. Imported from [Practiceogl-Rework at 2085a282](https://github.com/AoC-Gamers/Practiceogl-Rework/blob/2085a2827bd6e45dd757decc2b0390278aae0741/addons/sourcemod/scripting/l4d_InfiniteReserveAmmo.sp).

## Licenses and notices

GPLv3 text supplied by PracticeOgl. The original author’s terms remain unconfirmed. Verify permission before redistribution. See [LICENSE](LICENSE) and the [PracticeOgl Rework notices](https://github.com/AoC-Gamers/Practiceogl-Rework/blob/2085a2827bd6e45dd757decc2b0390278aae0741/NOTICES.md) for attribution and resource provenance.
