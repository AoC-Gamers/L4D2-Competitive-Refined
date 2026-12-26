/*
	SourcePawn is Copyright (C) 2006-2008 AlliedModders LLC.  All rights reserved.
	SourceMod is Copyright (C) 2006-2008 AlliedModders LLC.  All rights reserved.
	Pawn and SMALL are Copyright (C) 1997-2008 ITB CompuPhase.
	Source is Copyright (C) Valve Corporation.
	All trademarks are property of their respective owners.

	This program is free software: you can redistribute it and/or modify it
	under the terms of the GNU General Public License as published by the
	Free Software Foundation, either version 3 of the License, or (at your
	option) any later version.

	This program is distributed in the hope that it will be useful, but
	WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	General Public License for more details.

	You should have received a copy of the GNU General Public License along
	with this program. If not, see <http://www.gnu.org/licenses/>.
*/
#if !defined PAUSE_LIBRARY
	#define PAUSE_LIBRARY "pause"
#endif

#if defined _pause_included_ || defined PAUSE_LIBRARY_ONLY
	#endinput
#endif
#define _pause_included_

/**
 * Called when a pause starts
 * If delayed pauses are on this will be called when the delay ends and the
 * pause actually begins
 */
forward void OnPause();

/**
 * Called when the pause ends and the round goes live
 */
forward void OnUnpause();

/**
 * Returns if the game is currently paused from this pause plugin.
 * This can't tell you if it is paused from another plugin on manual pause
 *
 * @return	Current pause state
 */
native bool IsInPause();

enum PauseType
{
    PauseType_None,
    PauseType_Player,
    PauseType_Admin,
    PauseType_Plugin
};

enum PauseEndReason
{
    PauseEnd_Released,
    PauseEnd_AdminOverride,
    PauseEnd_RoundReset,
    PauseEnd_OwnerUnloaded,
    PauseEnd_ProviderUnloaded
};

/**
 * Acquire an immediate exclusive pause. Zero indicates refusal. The reason
 * is displayed on the panel. During its release countdown only the same
 * caller may reacquire the same ID to cancel the countdown.
 *
 * @param reason          Reason to display on the pause panel.
 */
native int Pause_Acquire(const char[] reason);

/**
 * Sets the extra panel lines for an owned pause.
 *
 * @param pauseId         Pause ID returned by Pause_Acquire.
 * @param text            Panel text, up to 191 bytes.
 * @param hasCountdown    True to hide elapsed time while the text shows a countdown.
 */
native bool Pause_SetPanelText(int pauseId, const char[] text, bool hasCountdown = false);

/**
 * Start a server pause with a custom label and normal team-ready controls.
 * This does not acquire ownership or override an existing/pending pause.
 *
 * @param reason          Custom label for the server pause.
 */
native bool Pause_ForceWithReason(const char[] reason);

/**
 * Begin the normal countdown. The ID remains owned until ownership is lost.
 *
 * @param pauseId         Pause ID returned by Pause_Acquire.
 */
native bool Pause_Release(int pauseId);

/**
 * Checks the calling plugin as well as the ID.
 *
 * @param pauseId         Pause ID returned by Pause_Acquire.
 */
native bool Pause_IsOwner(int pauseId);

/**
 * Returns the current pause type, or PauseType_None when unpaused.
 */
native PauseType Pause_GetType();

/**
 * ID invalidated. This may occur without an unpause, e.g. admin takeover.
 *
 * @param pauseId         ID of the invalidated pause.
 * @param reason          Reason ownership ended.
 */
forward void Pause_OnOwnershipLost(int pauseId, PauseEndReason reason);

#if !defined PAUSE_PROVIDER
public SharedPlugin __pl_pause =
{
	name = PAUSE_LIBRARY,
	file = "pause.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_pause_SetNTVOptional()
{
	MarkNativeAsOptional("IsInPause");
    MarkNativeAsOptional("Pause_Acquire");
    MarkNativeAsOptional("Pause_SetPanelText");
    MarkNativeAsOptional("Pause_ForceWithReason");
    MarkNativeAsOptional("Pause_Release");
    MarkNativeAsOptional("Pause_IsOwner");
    MarkNativeAsOptional("Pause_GetType");
}
#endif
#endif
