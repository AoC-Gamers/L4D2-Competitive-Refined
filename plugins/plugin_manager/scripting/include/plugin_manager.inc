#if defined _plugin_manager_included
	#endinput
#endif
#define _plugin_manager_included

#define PLUGIN_MANAGER_LIBRARY "plugin_manager"

#define PM_CVAR_NAME_LENGTH 64
#define PM_CVAR_VALUE_LENGTH 1024

#if !defined PLUGIN_MANAGER_PROVIDER
/**
 * Saves original ConVar values across plugin replacement. Only one replacement can be pending.
 *
 * @param originals       Caller-owned map of lowercase names to original string values.
 */
native bool PM_DeferConVarRestore(StringMap originals);

/**
 * Claims the saved values once from the same plugin filename. The caller owns the result.
 */
native StringMap PM_TakeConVarRestore();

public SharedPlugin __pl_plugin_manager =
{
	name = PLUGIN_MANAGER_LIBRARY,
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

/**
 * Writes a ConVar only when its string value differs.
 *
 * @param cvar            ConVar to update.
 * @param target          Desired string value.
 */
stock void PM_SetIfChanged(ConVar cvar, const char[] target)
{
	char current[PM_CVAR_VALUE_LENGTH];
	cvar.GetString(current, sizeof(current));
	if (!StrEqual(current, target)) cvar.SetString(target);
}

/**
 * Saves the value before the first override and applies the requested value.
 *
 * @param originals       Caller-owned snapshot, allocated on the first change if null.
 * @param cvar            ConVar to override, or null to skip.
 * @param target          Temporary string value.
 */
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

/**
 * Restores a saved value if the ConVar exists and removes the entry.
 *
 * @param originals       Map of saved ConVar values.
 * @param name            Name of the saved ConVar.
 */
stock void PM_RestoreOne(StringMap originals, const char[] name)
{
	char value[PM_CVAR_VALUE_LENGTH];
	if (!originals.GetString(name, value, sizeof(value))) return;
	ConVar cvar = FindConVar(name);
	if (cvar != null) PM_SetIfChanged(cvar, value);
	originals.Remove(name);
}

/**
 * Restores saved ConVars, starting with mp_gamemode because it can reset other values.
 *
 * @param originals       Map of saved values. Restored entries are removed.
 * @param keep            Names to leave overridden, or null to restore all entries.
 */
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
