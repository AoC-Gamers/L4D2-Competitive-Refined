#if defined _plugin_manager_included
	#endinput
#endif
#define _plugin_manager_included

#define PM_CVAR_NAME_LENGTH 64
#define PM_CVAR_VALUE_LENGTH 1024

#if !defined PLUGIN_MANAGER_PROVIDER
// Save lowercase ConVar names and their original strings across plugin replacement.
// The caller retains ownership. Only one replacement can be pending at a time.
native bool PM_DeferConVarRestore(StringMap originals);

// Claim the saved values once, from the same plugin filename. The caller owns the result.
native StringMap PM_TakeConVarRestore();

public SharedPlugin __pl_plugin_manager =
{
	name = "plugin_manager",
	file = "plugin_manager.smx",
#if defined REQUIRE_PLUGIN
	required = 1
#else
	required = 0
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_plugin_manager_SetNTVOptional()
{
	MarkNativeAsOptional("PM_DeferConVarRestore");
	MarkNativeAsOptional("PM_TakeConVarRestore");
}
#endif
#endif

stock void PM_SetIfChanged(ConVar cvar, const char[] target)
{
	char current[PM_CVAR_VALUE_LENGTH];
	cvar.GetString(current, sizeof(current));
	if (!StrEqual(current, target)) cvar.SetString(target);
}

// A plugin owns this snapshot until it releases its temporary changes.
// Repeated changes must keep the value from before the first write.
stock void PM_OverrideConVar(StringMap &originals, ConVar cvar, const char[] target)
{
	if (cvar == null) return;

	char current[PM_CVAR_VALUE_LENGTH];
	cvar.GetString(current, sizeof(current));
	if (StrEqual(current, target)) return;

	char name[PM_CVAR_NAME_LENGTH];
	cvar.GetName(name, sizeof(name));
	if (originals == null) originals = new StringMap();
	originals.SetString(name, current, false);
	cvar.SetString(target);
}

stock void PM_RestoreOne(StringMap originals, const char[] name)
{
	char value[PM_CVAR_VALUE_LENGTH];
	if (!originals.GetString(name, value, sizeof(value))) return;
	ConVar cvar = FindConVar(name);
	if (cvar != null) PM_SetIfChanged(cvar, value);
	originals.Remove(name);
}

// Changing the engine mode can reapply its own defaults. Restore it first.
stock void PM_RestoreConVars(StringMap originals, StringMap keep = null)
{
	if (originals == null || !originals.Size) return;
	if (keep == null || !keep.ContainsKey("mp_gamemode"))
		PM_RestoreOne(originals, "mp_gamemode");

	StringMapSnapshot keys = originals.Snapshot();
	char name[PM_CVAR_NAME_LENGTH];
	for (int i = 0; i < keys.Length; i++)
	{
		keys.GetKey(i, name, sizeof(name));
		if (keep == null || !keep.ContainsKey(name)) PM_RestoreOne(originals, name);
	}
	delete keys;
}
