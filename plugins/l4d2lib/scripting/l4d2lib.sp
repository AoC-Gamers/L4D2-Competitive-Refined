#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

#define CONFOGL_LIBRARY_ONLY
#include "../../confoglcompmod/scripting/include/confogl.inc"
#undef CONFOGL_LIBRARY_ONLY

#define L4D2LIB_PROVIDER
#include <l4d2lib>

enum struct PluginRuntimeState
{
	bool mapStarted;
}

PluginRuntimeState g_Runtime;

#include "l4d2lib/mapinfo.sp"

public Plugin myinfo =
{
	name = "L4D2Lib",
	author = "Confogl Team",
	description = "Map data and saferoom queries for L4D2 plugins",
	version = "3.4.11",
	url = "https://github.com/SirPlease/L4D2-Competitive-Rework"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int errMax)
{
	MapInfo_AskPluginLoad2();
	RegPluginLibrary(L4D2LIB_LIBRARY);
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("l4d2lib.phrases");
	MapInfo_Init();
	HookEvent("player_disconnect", PlayerDisconnect_Event, EventHookMode_Post);
}

public void OnPluginEnd()
{
	MapInfo_OnPluginEnd();
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, CONFOGL_LIBRARY)) MapInfo_SelectProfile();
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, CONFOGL_LIBRARY)) MapInfo_SelectProfile(false);
}

public void OnMapStart()
{
	g_Runtime.mapStarted = true;
	MapInfo_OnMapStart_Update();
}

public void OnMapEnd()
{
	g_Runtime.mapStarted = false;
	MapInfo_OnMapEnd_Update();
}

void PlayerDisconnect_Event(Event event, const char[] name, bool dontBroadcast)
{
	MapInfo_PlayerDisconnect_Event(event);
}
