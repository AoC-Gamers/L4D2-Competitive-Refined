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
#if defined _pause_included_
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

/** Acquire an immediate exclusive pause. Zero indicates refusal. The reason
 * is displayed on the panel. During its release countdown only the same
 * caller may reacquire the same ID to cancel the countdown. */
native int Pause_Acquire(const char[] reason);

/** Set the extra panel lines for the current owned pause, up to 191 bytes.
 * Set hasCountdown when the text already shows a remaining time. This hides
 * elapsed time until the text is replaced, released or ownership is lost. */
native bool Pause_SetPanelText(int pauseId, const char[] text, bool hasCountdown = false);

/** Start a server pause with a custom label and normal team-ready controls.
 * This does not acquire ownership or override an existing/pending pause. */
native bool Pause_ForceWithReason(const char[] reason);

/** Begin the normal countdown. The ID remains owned until ownership is lost. */
native bool Pause_Release(int pauseId);

/** Checks the calling plugin as well as the ID. */
native bool Pause_IsOwner(int pauseId);
native PauseType Pause_GetType();

/** ID invalidated. This may occur without an unpause, e.g. admin takeover. */
forward void Pause_OnOwnershipLost(int pauseId, PauseEndReason reason);

#if !defined PAUSE_PROVIDER
public SharedPlugin __pl_pause =
{
	name = "pause",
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
