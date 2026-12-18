# L4D2 Ready-Up with convenience fixes

Tracks player readiness and starts the round once the teams are ready.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/readyup.smx` under `competitive/`.

Player commands include `sm_hide`, `sm_nr`, `sm_r`, `sm_ready`, `sm_return`, `sm_show`, `sm_toggleready`, `sm_unready`.

Admin commands include `sm_forcestart`, `sm_fs`.

Public API files include [readyup.inc](scripting/include/readyup.inc) and [readyup_server_name.inc](scripting/include/readyup_server_name.inc).

Required providers declared by the SMX include `builtinvotes.ext`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers include `caster_system.smx` and [Confogl](../confoglcompmod/README.md#initialize-once-per-configured-map). Build with the current `confogl.inc`. When Confogl is installed, use version 3.0.0 or later.

ReadyUp registers commands, events and ConVars immediately. It precaches sounds once the selected map is configured, using the active sound settings. Standalone and late loads use `OnConfigsExecuted`. Sound playback waits for that precache to complete.

The package includes [translations](translations/).

In co-op, `l4d_ready_enabled 1` requires all human survivors and at least one player. Mode `2` bases the automatic threshold on `survivor_limit`. Mode `3` accepts one ready survivor.

[Changelog](CHANGELOG.md)

## Panel server name

Set `l4d_ready_server_cvar` to the name of a public ConVar. For AoC Server Namer, put this line in [confogl_personalize.cfg](../../cfg/confogl_personalize.cfg).

```cfg
l4d_ready_server_cvar "sm_sn_main"
```

ReadyUp and Pause read the selected value once on each panel refresh. A change to the selector or the server name appears on the next refresh, including when the provider loads late. This changes only the panel text.

The default selector is `sn_main_name`. When it has no usable value, or when Pause runs without the selector, the panels try `sm_sn_main`. Missing, empty, protected and non-string sources fall back to `hostname`. Set the selector to `hostname` to use the complete server title explicitly.

## Credits and source code

CanadaRox, Target. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/readyup.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/readyup.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
