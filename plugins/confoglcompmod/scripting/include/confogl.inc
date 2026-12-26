/* *
 * =============================================================================
 * Confogl.inc
 * Confogl (C)2011 Confogl Team
 * =============================================================================
 *
 * This file is part of the Confogl competitive L4D2 plugin suite.
 *
 * This program is free software; you can redistribute it and/or modify it under
 * the terms of the GNU General Public License, version 3.0, as published by the
 * Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
 * FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
 * details.
 *
 * You should have received a copy of the GNU General Public License along with
 * this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * As a special exception, Confogl Team gives you permission to link the
 * code of this program (as well as its derivative works) to "Half-Life 2," the
 * "Source Engine," the "SourcePawn JIT," and any Game MODs that run on software
 * by the Valve Corporation.  You must obey the GNU General Public License in
 * all respects for all other code used.  Additionally, Confogl Team grants
 * this exception to all derivative works. Confogl defines further
 * exceptions, found in LICENSE.txt (as of this writing, version JULY-31-2007),
 * or <http://www.sourcemod.net/license.php>.
 *
 */

#if !defined CONFOGL_LIBRARY
	#define CONFOGL_LIBRARY "confogl"
#endif

#if defined _confogl_included || defined CONFOGL_LIBRARY_ONLY
	#endinput
#endif
#define _confogl_included

/**
 * States reported by LGO_GetMatchState() during a match mode transition.
 */
enum LGO_MatchState
{
	LGO_Match_Unloaded = 0, /**< No match mode is active. */
	LGO_Match_Loading,      /**< Plugin Manager is replacing the plugin set. */
	LGO_Match_Restarting,   /**< The initial map change is pending. */
	LGO_Match_Configuring,  /**< Confogl is waiting for the map and profile configurations. */
	LGO_Match_Ready,        /**< The current map is configured for the match. */
	LGO_Match_Unloading     /**< Confogl is leaving the current match mode. */
};

/**
 * Reasons passed to LGO_OnMatchModeUnloadedEx().
 */
enum LGO_UnloadReason
{
	LGO_Unload_Empty = 0,   /**< The server remained empty until the automatic unload. */
	LGO_Unload_Reset,       /**< An explicit match reset was requested. */
	LGO_Unload_Change,      /**< A different match mode was requested. */
	LGO_Unload_Native       /**< A plugin called LGO_UnloadMatchMode(). */
};

#if defined CONFOGL_PROVIDER
	#endinput
#endif

/**
 * Called before an empty server automatically unloads its match mode.
 *
 * Confogl skips this forward for explicit unloads and when the deferral
 * period set by confogl_match_max_deferral has expired.
 *
 * @return              Plugin_Continue to allow the unload, or Plugin_Handled
 *                      or Plugin_Stop to request another check within five
 *                      seconds, subject to the remaining deferral time.
 */
forward Action LGO_OnMatchModeAutoUnload_Pre();

/**
 * Called after LGO_OnMatchModeUnloaded() and before Confogl queues the
 * profile's shutdown configuration.
 *
 * @param reason        Reason for unloading the match mode.
 */
forward void LGO_OnMatchModeUnloadedEx(LGO_UnloadReason reason);

/**
 * Called once per map after the profile configuration and OnConfigsExecuted()
 * have completed, including any initial map change.
 *
 * Use this forward for map-specific initialization. Plugins loaded after
 * this forward can check LGO_IsMatchReady() in OnConfigsExecuted().
 *
 * @param config        Profile directory name relative to cfg/cfgogl/.
 */
forward void LGO_OnMatchModeReady(const char[] config);

/**
 * Retrieves the current state of the match mode.
 *
 * @return              Current LGO_MatchState value.
 */
native LGO_MatchState LGO_GetMatchState();

/**
 * Checks whether Confogl has finished configuring the current map.
 *
 * This check is independent of player readiness and server process restarts.
 *
 * @return              True if the state is LGO_Match_Ready, false otherwise.
 */
native bool LGO_IsMatchReady();

/**
 * Checks whether a plugin that also runs without Confogl can initialize
 * the current map from OnConfigsExecuted().
 *
 * During plugin replacement, the confogl library may temporarily disappear.
 * The confogl_match_reloaded flag distinguishes this transition from a
 * standalone map. If initialization is deferred, wait for LGO_OnMatchModeReady().
 *
 * @param hasConfogl    True if the confogl library is currently available.
 * @return              True for a standalone map, an unloaded match mode or
 *                      a configured map, false during a pending transition.
 */
stock bool LGO_CanInitializeMap(bool hasConfogl)
{
	if (hasConfogl)
		return LGO_IsMatchReady() || LGO_GetMatchState() == LGO_Match_Unloaded;

	ConVar loading = FindConVar("confogl_match_reloaded");
	return loading == null || !loading.BoolValue;
}

/**
 * Reads confogl_match_autoconfig, independently of the active profile.
 *
 * @param config        Profile buffer (128 bytes). Empty if unset.
 * @param maxlength     Buffer size in bytes.
 * @return              True if the complete setting was copied.
 */
native bool LGO_GetAutoLoadConfig(char[] config, int maxlength);

/**
 * Selects a profile for automatic loading without enabling or starting it.
 *
 * @param config        Installed directory under cfg/cfgogl/ or "" to clear.
 * @return              False if unavailable or invalid. Keeps the old selection on failure.
 */
native bool LGO_SetAutoLoadConfig(const char[] config);

/**
 * Reads confogl_match_automap, even when restarts are disabled.
 *
 * @param map           Map buffer (PLATFORM_MAX_PATH bytes). Empty means current map.
 * @param maxlength     Buffer size in bytes.
 * @return              True if the complete setting was copied.
 */
native bool LGO_GetAutoLoadMap(char[] map, int maxlength);

/**
 * Selects the initial map for automatic loads with confogl_match_restart enabled.
 *
 * @param map           Installed map name or "" to restart the current map.
 * @return              False if unavailable or invalid. Keeps the old selection on failure.
 */
native bool LGO_SetAutoLoadMap(const char[] map);

/**
 * Requests an installed profile while the match mode is unloaded.
 *
 * Loading is asynchronous. Wait for LGO_OnMatchModeReady() before using
 * resources specific to the destination map.
 *
 * @param config        Profile directory name under cfg/cfgogl/ (up to 127 bytes).
 * @param map           Initial map when confogl_match_restart is enabled.
 *                      An empty string selects the current map.
 * @return              True if the request was accepted, false otherwise.
 */
native bool LGO_LoadMatchMode(const char[] config, const char[] map = "");

/**
 * Requests an immediate unload, even when players are connected.
 *
 * This bypasses LGO_OnMatchModeAutoUnload_Pre().
 *
 * @return              True if unloading started, false if the mode is not
 *                      loaded or Plugin Manager is unavailable.
 */
native bool LGO_UnloadMatchMode();

/**
 * Retrieves the time until the next empty-server check.
 *
 * The timer uses game time and may stop during server hibernation.
 *
 * @return              Seconds remaining, rounded up, or -1 if no check
 *                      is scheduled.
 */
native int LGO_GetAutoUnloadRemaining();

/**
 * Called on the next frame after match mode activation, once SourceMod
 * has bound the natives. An initial map change may still be pending.
 *
 * Use LGO_OnMatchModeReady() to initialize the destination map.
 */
forward void LGO_OnMatchModeLoaded();

/**
 * Called when Confogl begins unloading the active match mode.
 *
 * LGO_OnMatchModeUnloadedEx() follows with the reason for the unload.
 */
forward void LGO_OnMatchModeUnloaded();

/**
 * Checks whether a match mode is active.
 *
 * @return              True while restarting, configuring or ready,
 *                      false otherwise.
 */
native bool LGO_IsMatchModeLoaded();

/**
 * Retrieves the selected profile's directory name.
 *
 * @param sConfigName   Buffer to store the name relative to cfg/cfgogl/,
 *                      or an empty string if no profile is selected.
 * @param iSize         Maximum length of the buffer.
 */
native void LGO_GetConfigName(char[] sConfigName, iSize);

/**
 * Builds a path to a configuration file in the selected profile.
 *
 * If the file is absent from cfg/cfgogl/<profile>/, the path falls back
 * to configs/confogl/ under the SourceMod directory. The fallback file
 * may not exist.
 *
 * @param buffer        Buffer to store the resulting path.
 * @param maxlength     Maximum length of the buffer.
 * @param sFileName     File name relative to the configuration directory.
 */
native void LGO_BuildConfigPath(char[] buffer, int maxlength, const char[] sFileName);

/**
 * Queues a server configuration file for execution.
 *
 * Confogl checks cfg/cfgogl/<profile>/ first, then cfg/. If neither
 * directory contains the file, no command is queued.
 *
 * @param sFileName     Relative file name, including the .cfg extension.
 */
native void LGO_ExecuteConfigCfg(const char[] sFileName);

/* DO NOT EDIT BELOW THIS LINE */

public SharedPlugin __pl_confogl =
{
	name = CONFOGL_LIBRARY,
	file = "confoglcompmod.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_confogl_SetNTVOptional()
{
	MarkNativeAsOptional("LGO_GetMatchState");
	MarkNativeAsOptional("LGO_IsMatchReady");
	MarkNativeAsOptional("LGO_GetAutoLoadConfig");
	MarkNativeAsOptional("LGO_SetAutoLoadConfig");
	MarkNativeAsOptional("LGO_GetAutoLoadMap");
	MarkNativeAsOptional("LGO_SetAutoLoadMap");
	MarkNativeAsOptional("LGO_LoadMatchMode");
	MarkNativeAsOptional("LGO_UnloadMatchMode");
	MarkNativeAsOptional("LGO_GetAutoUnloadRemaining");
	MarkNativeAsOptional("LGO_BuildConfigPath");
	MarkNativeAsOptional("LGO_ExecuteConfigCfg");
	MarkNativeAsOptional("LGO_IsMatchModeLoaded");
	MarkNativeAsOptional("LGO_GetConfigName");
}
#endif
