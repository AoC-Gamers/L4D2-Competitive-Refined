#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>

#define DEFAULT_SERVER_MESSAGE "a SoundM Protected Server"

bool
	g_bIsEventHook = false;

ConVar
	g_hCvarServerMessageToggle = null,
	g_hCvarServerWelcomeMessage = null;

public Plugin myinfo =
{
	name = "sv_consistency fixes",
	author = "step, Sir, A1m`",
	description = "Fixes multiple sv_consistency issues.",
	version = "1.4.8",
	url = "https://github.com/SirPlease/L4D2-Competitive-Rework/"
};

public void OnPluginStart()
{
	LoadTranslations("sv_consistency_fix.phrases");
	if (!FileExists("whitelist.cfg")) {
		SetFailState("Couldn't find whitelist.cfg");
	}
	
	g_hCvarServerMessageToggle = CreateConVar( \
		"svctyfix_message_enable", \
		"1.0", \
		"Enable print message in console when player join.", \
		_, true, 0.0, true, 1.0 \
	);
	
	g_hCvarServerWelcomeMessage = CreateConVar( \
		"svctyfix_welcome_message", \
		DEFAULT_SERVER_MESSAGE, \
		"Message to show to Players in console" \
	);
	
	ConVar hConsistencyCheckInterval = CreateConVar( \
		"cl_consistencycheck_interval", \
		"180.0", \
		"Perform a consistency check after this amount of time (seconds) has passed since the last.", \
		FCVAR_REPLICATED \
	);
	
	hConsistencyCheckInterval.SetInt(999999);
	
	ToggleMessage();
	g_hCvarServerMessageToggle.AddChangeHook(Cvar_Changed);
	
	RegAdminCmd("sm_consistencycheck", Cmd_ConsistencyCheck, ADMFLAG_RCON, "Performs a consistency check on all players.");
	
	LoadTranslations("common.phrases"); // Load translations (for targeting player)
}

void ToggleMessage()
{
	if (g_hCvarServerMessageToggle.BoolValue) {
		if (!g_bIsEventHook) {
			HookEvent("player_connect_full", Event_PlayerConnectFull, EventHookMode_Post);
			g_bIsEventHook = true;
		}

		return;
	}

	if (g_bIsEventHook) {
		UnhookEvent("player_connect_full", Event_PlayerConnectFull, EventHookMode_Post);
		g_bIsEventHook = false;
	}
}

void Cvar_Changed(ConVar hConVar, const char[] sOldValue, const char[] sNewValue)
{
	ToggleMessage();
}

public void OnClientConnected(int iClient)
{
	ClientCommand(iClient, "cl_consistencycheck");
}

void Event_PlayerConnectFull(Event hEvent, const char[] sEventName, bool bDontBroadcast)
{
	int iUserId = hEvent.GetInt("userid");
	CreateTimer(0.2, PrintWhitelist, iUserId, TIMER_FLAG_NO_MAPCHANGE);
}

Action PrintWhitelist(Handle hTimer, any iUserId)
{
	int iClient = GetClientOfUserId(iUserId);
	if (iClient > 0) {
		char sMessage[128];
		GetConVarString(g_hCvarServerWelcomeMessage, sMessage, sizeof(sMessage));
		if (StrEqual(sMessage, DEFAULT_SERVER_MESSAGE)) {
			FormatEx(sMessage, sizeof(sMessage), "%T", "SoundMServer", iClient);
		}

		PrintToConsole(iClient, " ");
		PrintToConsole(iClient, " ");
		PrintToConsole(iClient, "// -------------------------------- \\");
		PrintToConsole(iClient, "%T", "WelcomeServer", iClient, sMessage);
		PrintToConsole(iClient, "|");
		PrintToConsole(iClient, "%T", "SoundsChecked", iClient);
		PrintToConsole(iClient, "%T", "FairPlay", iClient);
		PrintToConsole(iClient, "%T", "EnjoyStay", iClient);
		PrintToConsole(iClient, "|");
		PrintToConsole(iClient, "%T", "WelcomeServer", iClient, sMessage);
		PrintToConsole(iClient, "// -------------------------------- \\");
		PrintToConsole(iClient, " ");
		PrintToConsole(iClient, " ");
	}

	return Plugin_Stop;
}

Action Cmd_ConsistencyCheck(int iClient, int iArgs)
{
	if (iArgs < 1) {
		for (int i = 1; i <= MaxClients; i++) {
			if (!IsClientInGame(i) || IsFakeClient(i)) {
				continue;
			}
	
			ClientCommand(i, "cl_consistencycheck");
		}
		
		ReplyToCommand(iClient, "%T", "CheckEveryone", iClient);
		return Plugin_Handled;
	}

	char sArg1[MAX_NAME_LENGTH];
	GetCmdArg(1, sArg1, sizeof(sArg1));

	// Try and find a matching player
	int iTarget = FindTarget(iClient, sArg1, true);
	if (iTarget == -1) {
		return Plugin_Handled;
	}
	
	ClientCommand(iTarget, "cl_consistencycheck");

	ReplyToCommand(iClient, "%T", "CheckPlayer", iClient, iTarget, iTarget);
	
	return Plugin_Handled;
}
