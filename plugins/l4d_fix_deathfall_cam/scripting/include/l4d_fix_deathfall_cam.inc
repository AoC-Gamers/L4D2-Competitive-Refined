#if !defined L4D_FIX_DEATHFALL_CAM_LIBRARY
	#define L4D_FIX_DEATHFALL_CAM_LIBRARY "l4d_fix_deathfall_cam"
#endif

#if defined _l4d_fix_deathfall_cam_included || defined L4D_FIX_DEATHFALL_CAM_LIBRARY_ONLY
	#endinput
#endif
#define _l4d_fix_deathfall_cam_included

/**
 * Restores the client's view, HUD and field of view after camera control.
 *
 * @param client        In-game client index.
 * @return              Always 1.
 */
native int L4D_ReleaseFromViewControl(int client);

public SharedPlugin __pl_l4d_fix_deathfall_cam =
{
	name = L4D_FIX_DEATHFALL_CAM_LIBRARY,
	file = "l4d_fix_deathfall_cam.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_l4d_fix_deathfall_cam_SetNTVOptional()
{
	MarkNativeAsOptional("L4D_ReleaseFromViewControl");
}
#endif
