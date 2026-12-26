#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#undef REQUIRE_PLUGIN
#include <confogl>
#include <plugin_manager>
#define REQUIRE_PLUGIN

public Plugin myinfo =
{
	name = "L4D(2) map-based convar loader.",
	author = "Tabun",
	version = "0.1.2",
	description = "Loads convars on map-load, based on currently active map and confogl config."
};

ConVar g_ConfigDir;
StringMap g_MapOriginals;
bool g_HasConfogl;
bool g_Configured;

public void OnPluginStart()
{
	g_ConfigDir = CreateConVar("l4d_mapcvars_configdir", "", "Which cfgogl config are we using?", FCVAR_NONE);
	g_ConfigDir.AddChangeHook(OnDirectoryChanged);
}

public void OnAllPluginsLoaded()
{
	g_HasConfogl = LibraryExists(CONFOGL_LIBRARY);
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, CONFOGL_LIBRARY)) g_HasConfogl = true;
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, CONFOGL_LIBRARY)) g_HasConfogl = false;
}

public void OnConfigsExecuted()
{
	if (LGO_CanInitializeMap(g_HasConfogl)) ConfigureMap();
}

public void LGO_OnMatchModeReady(const char[] config)
{
	ConfigureMap();
}

public void LGO_OnMatchModeUnloaded()
{
	ResetMapPrefs();
}

public void OnMapEnd()
{
	ResetMapPrefs();
}

public void OnPluginEnd()
{
	ResetMapPrefs();
}

void ResetMapPrefs()
{
	// Release the map layer before Confogl releases the profile layer.
	// Restoring the old directory during unloading must not load it again.
	g_Configured = false;
	PM_RestoreConVars(g_MapOriginals);
	delete g_MapOriginals;
}

void OnDirectoryChanged(ConVar cvar, const char[] oldValue, const char[] newValue)
{
	if (!g_Configured) return;

	ResetMapPrefs();
	ConfigureMap();
}

void ConfigureMap()
{
	if (g_Configured) return;
	g_Configured = true;

	char directory[128], path[PLATFORM_MAX_PATH];
	g_ConfigDir.GetString(directory, sizeof(directory));
	if (directory[0])
		BuildPath(Path_SM, path, sizeof(path), "../../cfg/cfgogl/%s/mapcvars.txt", directory);
	else
		BuildPath(Path_SM, path, sizeof(path), "../../cfg/mapcvars.txt");

	if (!FileExists(path)) return;
	KeyValues settings = new KeyValues("MapCvars");
	char map[PLATFORM_MAX_PATH];
	GetCurrentMap(map, sizeof(map));
	if (settings.ImportFromFile(path) && settings.JumpToKey(map) && settings.GotoFirstSubKey(false))
	{
		do
		{
			char name[PM_CVAR_NAME_LENGTH], value[PM_CVAR_VALUE_LENGTH];
			settings.GetSectionName(name, sizeof(name));
			ConVar cvar = FindConVar(name);
			if (cvar == null || cvar == g_ConfigDir) continue;

			settings.GetString(NULL_STRING, value, sizeof(value));
			PM_OverrideConVar(g_MapOriginals, cvar, value);
		}
		while (settings.GotoNextKey(false));
	}
	delete settings;
}
