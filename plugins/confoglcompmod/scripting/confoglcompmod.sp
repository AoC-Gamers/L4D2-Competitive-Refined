#pragma semicolon 1
#pragma newdecls required

#define DEBUG_ALL				   0

#define PLUGIN_VERSION			   "3.0.0"

// Using these macros, you can disable unnecessary modules,
// and they will not be included in the plugin at compile time,
// to disable, specify 0 for the required module.
#define MODULE_WEAPONINFORMATION   1	// WeaponInformation
#define MODULE_REQMATCH			   1	// ReqMatch
#define MODULE_CVARSETTINGS		   1	// CvarSettings
#define MODULE_GHOSTTANK		   1	// GhostTank
#define MODULE_UNRESERVELOBBY	   1	// UnreserveLobby
#define MODULE_BOTKICK			   1	// BotKick
#define MODULE_FINALESPAWN		   1	// FinaleSpawn
#define MODULE_BOSSSPAWNING		   1	// BossSpawning
#define MODULE_CLIENTSETTINGS	   1	// ClientSettings
#define MODULE_ITEMTRACKING		   1	// ItemTracking

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>
#include <left4dhooks>
#include <colors>
#define CONFOGL_PROVIDER
#include "include/confogl.inc"
#undef CONFOGL_PROVIDER
// Confogl also boots outside match mode, before the profile loads L4D2Lib.
#undef REQUIRE_PLUGIN
#include <l4d2lib>
#define REQUIRE_PLUGIN
#undef REQUIRE_EXTENSIONS
#tryinclude <l4d2_hibernation>
#define REQUIRE_EXTENSIONS

bool g_bMapProvider;

#include "confoglcompmod/includes/constants.sp"
#include "confoglcompmod/includes/functions.sp"
#include "confoglcompmod/includes/debug.sp"
#include "confoglcompmod/includes/survivorindex.sp"
#include "confoglcompmod/includes/configs.sp"
#include "confoglcompmod/includes/customtags.sp"

#if MODULE_WEAPONINFORMATION
	#include "confoglcompmod/WeaponInformation.sp"
#endif

#if MODULE_REQMATCH
	#include "confoglcompmod/ReqMatch.sp"
#endif

#if MODULE_CVARSETTINGS
	#include "confoglcompmod/CvarSettings.sp"
#endif

#if MODULE_GHOSTTANK
	#include "confoglcompmod/GhostTank.sp"
#endif

#if MODULE_UNRESERVELOBBY
	#include "confoglcompmod/UnreserveLobby.sp"
#endif

#if MODULE_BOTKICK
	#include "confoglcompmod/BotKick.sp"
#endif

#if MODULE_FINALESPAWN
	#include "confoglcompmod/FinaleSpawn.sp"
#endif

#if MODULE_BOSSSPAWNING
	#include "confoglcompmod/BossSpawning.sp"
#endif

#if MODULE_CLIENTSETTINGS
	#include "confoglcompmod/ClientSettings.sp"
#endif

#if MODULE_ITEMTRACKING
	#include "confoglcompmod/ItemTracking.sp"
#endif


public Plugin myinfo =
{
	name		= "Confogl's Competitive Mod",
	author		= "Confogl Team, A1m`, AoC-Gamers",
	description = "A competitive mod for L4D2",
	version		= PLUGIN_VERSION,
	url			= "https://github.com/L4D-Community/L4D2-Competitive-Framework"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	// Plugin functions
	Configs_APL();	  // configs

	// Modules
#if MODULE_REQMATCH
	RM_APL();	 // ReqMatch
#endif

	// Other
	RegPluginLibrary("confogl");
	return APLRes_Success;
}

public void OnAllPluginsLoaded()
{
	g_bMapProvider = LibraryExists("l4d2lib");
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "l4d2lib")) g_bMapProvider = true;
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "l4d2lib")) g_bMapProvider = false;
}

public void OnPluginStart()
{
	g_bMapProvider = LibraryExists("l4d2lib");
	// Plugin functions
	Fns_OnModuleStart();		// functions
	Debug_OnModuleStart();		// debug
	Configs_OnModuleStart();	// configs
	SI_OnModuleStart();			// survivorindex
	CT_OnModuleStart();			// customtags

	// Modules

#if MODULE_WEAPONINFORMATION
	WI_OnModuleStart();	   // WeaponInformation
#endif

#if MODULE_CLIENTSETTINGS
	CLS_OnModuleStart();	// ClientSettings
#endif

#if MODULE_CVARSETTINGS
	CVS_OnModuleStart();	// CvarSettings
#endif

#if MODULE_REQMATCH
	RM_OnModuleStart();	   // ReqMatch
#endif

#if MODULE_UNRESERVELOBBY
	UL_OnModuleStart();	   // UnreserveLobby
#endif


#if MODULE_GHOSTTANK
	GT_OnModuleStart();	   // GhostTank
#endif

#if MODULE_BOTKICK
	BK_OnModuleStart();	   // BotKick
#endif

#if MODULE_FINALESPAWN
	FS_OnModuleStart();	   // FinaleSpawn
#endif

#if MODULE_BOSSSPAWNING
	BS_OnModuleStart();	   // BossSpawning
#endif

#if MODULE_ITEMTRACKING
	IT_OnModuleStart();	   // ItemTracking
#endif

	// Other
	AddCustomServerTag("confogl");
}

public void OnPluginEnd()
{
	// Modules
#if MODULE_CLIENTSETTINGS
	CLS_EndMatch();
#endif

#if MODULE_CVARSETTINGS
	CVS_OnModuleEnd();	  // CvarSettings
#endif


	// Other
	RemoveCustomServerTag("confogl");
}

#if MODULE_REQMATCH || MODULE_BOSSSPAWNING || MODULE_ITEMTRACKING

public void OnMapStart()
{
	// Modules

	#if MODULE_REQMATCH
	RM_OnMapStart();	// ReqMatch
	#endif

	#if MODULE_BOSSSPAWNING
	BS_OnMapStart();	// BossSpawning
	#endif

	#if MODULE_ITEMTRACKING
	IT_OnMapStart();	// ItemTracking
	#endif
}
#endif

#if MODULE_REQMATCH || MODULE_WEAPONINFORMATION

public void OnMapEnd()
{
	#if MODULE_REQMATCH
	RM_OnMapEnd();
	#endif
	// Modules

	#if MODULE_WEAPONINFORMATION
	WI_OnMapEnd();	  // WeaponInformation
	#endif
}
#endif

#if MODULE_CVARSETTINGS || MODULE_REQMATCH

public void OnConfigsExecuted()
{
	#if MODULE_CVARSETTINGS
	CVS_OnConfigsExecuted();
	#endif
	#if MODULE_REQMATCH
	RM_OnConfigsExecuted();
	#endif
}
#endif

#if MODULE_REQMATCH

public void OnClientConnected(int client)
{
	if (!IsFakeClient(client)) RM_CancelAutoUnload();
}
#endif

#if MODULE_REQMATCH || MODULE_CLIENTSETTINGS
public void OnClientDisconnect(int client)
{
	#if MODULE_CLIENTSETTINGS
	CLS_OnClientDisconnect(client);
	#endif
	#if MODULE_REQMATCH
	RM_OnClientDisconnect(client);	  // ReqMatch
	#endif
}
#endif

#if MODULE_BOTKICK

public bool OnClientConnect(int client, char[] rejectmsg, int maxlen)
{
	// Modules
	if (!BK_OnClientConnect(client))
	{	 // BotKick
		return false;
	}

	return true;
}
#endif

#if MODULE_REQMATCH || MODULE_UNRESERVELOBBY || MODULE_FINALESPAWN || MODULE_CLIENTSETTINGS

public void OnClientPutInServer(int client)
{
	#if MODULE_CLIENTSETTINGS
	CLS_OnClientPutInServer(client);
	#endif

	// Modules
	#if MODULE_REQMATCH
	RM_OnClientPutInServer();	 // ReqMatch
	#endif

	#if MODULE_UNRESERVELOBBY
	UL_OnClientPutInServer();	 // UnreserveLobby
	#endif

	#if MODULE_FINALESPAWN
	FS_OnClientPutInServer(client);	   // FinaleSpawn
	#endif
}
#endif


// Left4Dhooks or Left4Downtown functions

#if MODULE_GHOSTTANK

public Action L4D_OnCThrowActivate(int ability)
{
	// Modules
	if (GT_OnCThrowActivate() == Plugin_Handled)
	{	 // GhostTank
		return Plugin_Handled;
	}

	return Plugin_Continue;
}
#endif

#if MODULE_GHOSTTANK

public Action L4D_OnSpawnTank(const float vector[3], const float qangle[3])
{
	// Modules
	if (GT_OnTankSpawn_Forward() == Plugin_Handled)
	{	 // GhostTank
		return Plugin_Handled;
	}

	return Plugin_Continue;
}
#endif

#if MODULE_BOSSSPAWNING

public void L4D_OnSpawnTank_Post(int client, const float vecPos[3], const float vecAng[3])
{
	// Modules
	BS_OnTankSpawnPost_Forward(client);	   // BossSpawning
}
#endif

#if MODULE_GHOSTTANK

public Action L4D_OnSpawnMob(int &amount)
{
	// Modules
	if (GT_OnSpawnMob_Forward(amount) == Plugin_Handled)
	{	 // GhostTank
		return Plugin_Handled;
	}

	return Plugin_Continue;
}
#endif

#if MODULE_GHOSTTANK

public Action L4D_OnTryOfferingTankBot(int tank_index, bool &enterStasis)
{
	// Modules
	if (GT_OnTryOfferingTankBot(enterStasis) == Plugin_Handled)
	{	 // GhostTank
		return Plugin_Handled;
	}

	return Plugin_Continue;
}
#endif

public Action L4D_OnFirstSurvivorLeftSafeArea(int client)
{
	if (IsPluginEnabled())
	{
		CreateTimer(0.1, OFSLA_ForceMobSpawnTimer);
	}

	return Plugin_Continue;
}

static Action OFSLA_ForceMobSpawnTimer(Handle hTimer)
{
	// Workaround to make tank horde blocking always work
	// Makes the first horde always start 100s after survivors leave saferoom
	static ConVar hCvarMobSpawnTimeMin = null;
	static ConVar hCvarMobSpawnTimeMax = null;

	if (hCvarMobSpawnTimeMin == null)
	{
		hCvarMobSpawnTimeMin = FindConVar("z_mob_spawn_min_interval_normal");
		hCvarMobSpawnTimeMax = FindConVar("z_mob_spawn_max_interval_normal");
	}

	float fRand = GetRandomFloat(hCvarMobSpawnTimeMin.FloatValue, hCvarMobSpawnTimeMax.FloatValue);
	L4D2_CTimerStart(L4D2CT_MobSpawnTimer, fRand);

	return Plugin_Stop;
}
