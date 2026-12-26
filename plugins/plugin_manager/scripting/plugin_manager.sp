#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#define PLUGIN_MANAGER_PROVIDER
#include "include/plugin_manager.inc"

#define UNLOAD_BATCH 32

StringMap g_Protected;
ConVar g_ProtectShared;
ArrayList g_aUnloadQueue;

bool g_bRefresh;
StringMap g_DeferredConVars;
Handle g_RestoreTimer;
char g_RestoreOwner[PLATFORM_MAX_PATH];

public Plugin myinfo =
{
	name = "Plugin Manager",
	author = "Sir (heavily influenced by keyCat)",
	version = "1.2.2",
	description = "Unloads plugins from last to first loaded while keeping a protected list loaded at all times.",
	url = "https://github.com/SirPlease/L4D2-Competitive-Rework"
}

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int errMax)
{
	RegPluginLibrary(PLUGIN_MANAGER_LIBRARY);
	CreateNative("PM_DeferConVarRestore", Native_DeferConVarRestore);
	CreateNative("PM_TakeConVarRestore", Native_TakeConVarRestore);
	return APLRes_Success;
}

int Native_DeferConVarRestore(Handle plugin, int params)
{
	if (g_DeferredConVars != null) return false;
	StringMap originals = GetNativeCell(1);
	g_DeferredConVars = originals.Clone();
	if (g_DeferredConVars == null) return false;
	GetPluginFilename(plugin, g_RestoreOwner, sizeof(g_RestoreOwner));
	// A failed plugin load may leave no consumer to complete the transition.
	g_RestoreTimer = CreateTimer(5.0, RestoreExpired);
	if (g_RestoreTimer != null) return true;
	delete g_DeferredConVars;
	return false;
}

int Native_TakeConVarRestore(Handle plugin, int params)
{
	if (g_DeferredConVars == null) return 0;
	char filename[PLATFORM_MAX_PATH];
	GetPluginFilename(plugin, filename, sizeof(filename));
	if (!StrEqual(filename, g_RestoreOwner)) return 0;

	Handle result = CloneHandle(g_DeferredConVars, plugin);
	if (result == null) PM_RestoreConVars(g_DeferredConVars);
	delete g_RestoreTimer;
	delete g_DeferredConVars;
	return view_as<int>(result);
}

Action RestoreExpired(Handle timer)
{
	g_RestoreTimer = null;
	LogError("Restoring unclaimed ConVars after %s failed to resume.", g_RestoreOwner);
	PM_RestoreConVars(g_DeferredConVars);
	delete g_DeferredConVars;
	return Plugin_Stop;
}

public void OnPluginEnd()
{
	PM_RestoreConVars(g_DeferredConVars);
}

public void OnPluginStart()
{
	g_Protected = new StringMap();
	g_ProtectShared = CreateConVar("pm_protect_shared", "0", "Keep plugins listed by sm plugins load in cfg/sharedplugins.cfg across pm_unload_plugins.", FCVAR_NONE, true, 0.0, true, 1.0);
	g_aUnloadQueue = new ArrayList(ByteCountToCells(PLATFORM_MAX_PATH));

	// Gotta protect ourself of course.
	char sSelf[PLATFORM_MAX_PATH];
	GetPluginFilename(null, sSelf, sizeof(sSelf));
	Protect(g_Protected, sSelf);

	RegServerCmd("pm_unload_plugins", Cmd_UnloadPlugins, "pm_unload_plugins [refresh] - Unloads every unprotected plugin from last to first loaded, then reloads the auto-load plugins if \"refresh\" is given.");
	RegServerCmd("pm_protect", Cmd_Protect, "pm_protect <plugin> - Keeps a plugin loaded through pm_unload_plugins.");
	RegServerCmd("pm_protect_list", Cmd_ProtectList, "Lists the protected plugins.");

	// Check out the .cfg file for instructions
	ServerCommand("exec protectedplugins.cfg");
}

Action Cmd_UnloadPlugins(int args)
{
	char sArg[16];
	GetCmdArg(1, sArg, sizeof(sArg));

	// "continue" is our own call for the next batch.
	if (StrEqual(sArg, "continue", false))
		UnloadNextBatch();
	else
		StartUnload(StrEqual(sArg, "refresh", false));

	return Plugin_Handled;
}

Action Cmd_Protect(int args)
{
	if (args < 1)
	{
		PrintToServer("[Plugin Manager] Usage: pm_protect <plugin>");
		return Plugin_Handled;
	}

	char sArg[PLATFORM_MAX_PATH];
	GetCmdArg(1, sArg, sizeof(sArg));
	Protect(g_Protected, sArg);

	return Plugin_Handled;
}

Action Cmd_ProtectList(int args)
{
	StringMap entries = GetProtectedPlugins();
	StringMapSnapshot keys = entries.Snapshot();
	PrintToServer("[Plugin Manager] %d protected plugin(s):", keys.Length);
	char key[PLATFORM_MAX_PATH], path[PLATFORM_MAX_PATH];
	for (int i = 0; i < keys.Length; i++)
	{
		keys.GetKey(i, key, sizeof(key));
		entries.GetString(key, path, sizeof(path));
		PrintToServer("- %s", path);
	}
	delete keys;
	delete entries;
	return Plugin_Handled;
}

void StartUnload(bool bRefresh)
{
	g_aUnloadQueue.Clear();
	g_bRefresh = bRefresh;

	char sFilename[PLATFORM_MAX_PATH];
	StringMap entries = GetProtectedPlugins();
	Handle hIterator = GetPluginIterator();

	while (MorePlugins(hIterator))
	{
		Handle hPlugin = ReadPlugin(hIterator);
		GetPluginFilename(hPlugin, sFilename, sizeof(sFilename));

		// A protected plugin that errored is unloaded too, so it'll load fresh again.
		if (!IsProtected(entries, sFilename) || GetPluginStatus(hPlugin) > Plugin_Paused)
			g_aUnloadQueue.PushString(sFilename);
	}

	delete hIterator;
	delete entries;

	ServerCommand("sm plugins load_unlock");
	UnloadNextBatch();
}

void UnloadNextBatch()
{
	char sFilename[PLATFORM_MAX_PATH];

	for (int i = 0; i < UNLOAD_BATCH && g_aUnloadQueue.Length > 0; i++)
	{
		int iLast = g_aUnloadQueue.Length - 1;
		g_aUnloadQueue.GetString(iLast, sFilename, sizeof(sFilename));
		g_aUnloadQueue.Erase(iLast);

		ServerCommand("sm plugins unload %s", sFilename);
	}

	if (g_aUnloadQueue.Length > 0)
		ServerCommand("pm_unload_plugins continue");
	else if (g_bRefresh)
		ServerCommand("sm plugins refresh");
}

// Rebuild for each unload so disabling the switch or removing a line takes
// effect on the next transition without changing explicit pm_protect entries.
StringMap GetProtectedPlugins()
{
	StringMap entries = g_Protected.Clone();
	if (!g_ProtectShared.BoolValue) return entries;

	File cfg = OpenFile("cfg/sharedplugins.cfg", "r");
	if (cfg == null)
	{
		LogError("Could not read cfg/sharedplugins.cfg. Only explicit protections apply.");
		return entries;
	}

	// Only direct load commands in the global list are shared by all profiles.
	char line[1024], token[PLATFORM_MAX_PATH];
	while (cfg.ReadLine(line, sizeof(line)))
	{
		TrimString(line);
		int pos = BreakString(line, token, sizeof(token));
		if (pos < 0 || !StrEqual(token, "sm", false)) continue;
		int next = BreakString(line[pos], token, sizeof(token));
		if (next < 0 || !StrEqual(token, "plugins", false)) continue;
		pos += next;
		next = BreakString(line[pos], token, sizeof(token));
		if (next < 0 || !StrEqual(token, "load", false)) continue;
		pos += next;
		BreakString(line[pos], token, sizeof(token));
		if (StrContains(token, "//") == 0) continue;
		Protect(entries, token);
	}
	delete cfg;
	return entries;
}

void Protect(StringMap entries, const char[] plugin)
{
	char path[PLATFORM_MAX_PATH], key[PLATFORM_MAX_PATH];
	NormalizePath(plugin, path, sizeof(path));
	if (!path[0]) return;
	PathKey(path, key);
	entries.SetString(key, path, false);
}

bool IsProtected(StringMap entries, const char[] plugin)
{
	char path[PLATFORM_MAX_PATH], key[PLATFORM_MAX_PATH];
	NormalizePath(plugin, path, sizeof(path));
	PathKey(path, key);
	return entries.ContainsKey(key);
}

void PathKey(const char[] path, char key[PLATFORM_MAX_PATH])
{
	int i;
	for (; path[i]; i++) key[i] = CharToLower(path[i]);
	key[i] = 0;
}

/*
	Plugins are matched by their path inside 'plugins/'
	to prevent possible issues with server owners having the plugin in multiple folders.
*/
void NormalizePath(const char[] sPath, char[] sOut, int iLen)
{
	strcopy(sOut, iLen, sPath);
	TrimString(sOut);
	ReplaceString(sOut, iLen, "\\", "/");

	int iPathLen = strlen(sOut);
	if (iPathLen > 0 && (iPathLen < 4 || !StrEqual(sOut[iPathLen - 4], ".smx", false)))
		StrCat(sOut, iLen, ".smx");
}
