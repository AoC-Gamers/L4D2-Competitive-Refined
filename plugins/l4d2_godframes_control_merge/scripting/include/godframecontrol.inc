#if defined _godframecontrol_included_
	#endinput
#endif
#define _godframecontrol_included_

#define GODFRAMECONTROL_LIBRARY "l4d2_godframes_control_merge"

/**
 * Grants temporary damage immunity to a player.
 *
 * @param client          Client index of the recipient.
 * @param time            Duration in seconds.
 * @param zclass          Zombie class of the attacker.
 */
native void GiveClientGodFrames(int client, float time, int zclass);

public SharedPlugin __pl_godframecontrol =
{
	name = GODFRAMECONTROL_LIBRARY,
	file = "l4d2_godframes_control_merge.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_godframecontrol_SetNTVOptional()
{
	MarkNativeAsOptional("GiveClientGodFrames");
}
#endif
