#if defined __cvar_settings_included
	#endinput
#endif
#define __cvar_settings_included

#define CVS_MODULE_NAME			"CvarSettings"

#define CVS_CVAR_MAXLEN			PM_CVAR_NAME_LENGTH

enum struct CVSEntry
{
	ConVar CVSE_cvar;
	char CVSE_newval[CVS_CVAR_MAXLEN];
}

enum struct CVSPending
{
	char CVSP_name[CVS_CVAR_MAXLEN];
	char CVSP_newval[CVS_CVAR_MAXLEN];
}

static bool bTrackingStarted;
static bool bCollecting;
static int settingsRevision;
static bool bApplyingSettings;
static StringMap RegisteredNames;
static StringMap OriginalValues;
static bool bChangingProfile;

static ArrayList
	CvarSettingsArray = null,
	PendingCvarsArray = null;

void CVS_OnModuleStart()
{
	CVSEntry cvsetting;
	CVSPending cvspending;

	RegisteredNames = new StringMap();
	CvarSettingsArray = new ArrayList(sizeof(cvsetting));
	PendingCvarsArray = new ArrayList(sizeof(cvspending));

	RegConsoleCmd("confogl_cvarsettings", CVS_CvarSettings_Cmd, "List all ConVars being enforced by Confogl");
	RegConsoleCmd("confogl_cvardiff", CVS_CvarDiff_Cmd, "List any ConVars that have been changed from their initialized values");

	RegServerCmd("confogl_addcvar", CVS_AddCvar_Cmd, "Add a ConVar to be set by Confogl");
	RegServerCmd("confogl_setcvars", CVS_SetCvars_Cmd, "Starts enforcing ConVars that have been added.");
	RegServerCmd("confogl_resetcvars", CVS_ResetCvars_Cmd, "Resets enforced ConVars.  Cannot be used during a match!");
}

void CVS_PrepareChange()
{
	bChangingProfile = true;
}

void CVS_CancelChange()
{
	if (!LibraryExists(PLUGIN_MANAGER_LIBRARY)) return;
	StringMap originals = PM_TakeConVarRestore();
	PM_RestoreConVars(originals);
	delete originals;
}

void CVS_BeginMatch()
{
	// Only the instance that queues the new profile can claim the previous settings.
	if (LibraryExists(PLUGIN_MANAGER_LIBRARY)) OriginalValues = PM_TakeConVarRestore();
	if (OriginalValues == null) OriginalValues = new StringMap();
	settingsRevision++;
	bCollecting = true;
}

void CVS_OnModuleEnd()
{
	ClearAllSettings();
}

void CVS_OnConfigsExecuted()
{
	// A map may load providers that were unavailable when the match started.
	if (bTrackingStarted) SetEnforcedCvars();
}

static Action CVS_SetCvars_Cmd(int args)
{
	if (!IsPluginEnabled()) {
		return Plugin_Handled;
	}

	if (bTrackingStarted) {
		PrintToServer("Tracking has already been started");
		return Plugin_Handled;
	}

	CVS_Commit();
	return Plugin_Handled;
}

static void CVS_FinishRegistration(int revision)
{
	if (revision == settingsRevision && IsPluginEnabled()) CVS_Commit();
}

void CVS_Commit()
{
	// A minimal profile may have no server rules at all.
	if (!bCollecting) return;
	bCollecting = false;
	SetEnforcedCvars(true);
	if (RegisteredNames.Size == 0) return;

	bTrackingStarted = true;
	PrintToServer("[Confogl] Started tracking %d server CVars (%d pending).",
		CvarSettingsArray.Length, PendingCvarsArray.Length);
}

static Action CVS_AddCvar_Cmd(int args)
{
	// Map CFGs replay the declarations. Keep the initial values and hooks intact.
	if (!bCollecting) return Plugin_Handled;

	if (args != 2) {
		PrintToServer("Usage: confogl_addcvar <cvar> <newValue>");

		if (IsDebugEnabled()) {
			char cmdbuf[MAX_NAME_LENGTH];
			GetCmdArgString(cmdbuf, sizeof(cmdbuf));
			Debug_LogError(CVS_MODULE_NAME, "Invalid Cvar Add: %s", cmdbuf);
		}

		return Plugin_Handled;
	}

	char cvar[CVS_CVAR_MAXLEN + 1], newval[CVS_CVAR_MAXLEN + 1];
	GetCmdArg(1, cvar, sizeof(cvar));
	GetCmdArg(2, newval, sizeof(newval));

	bool first = RegisteredNames.Size == 0;
	AddCvar(cvar, newval);
	// Nested execs may dispatch the profile marker before the first declaration.
	// Start from the actual batch and let its remaining commands finish this frame.
	if (first && RegisteredNames.Size > 0) RequestFrame(CVS_FinishRegistration, settingsRevision);

	return Plugin_Handled;
}

static Action CVS_ResetCvars_Cmd(int args)
{
	if (IsPluginEnabled()) {
		PrintToServer("Can't reset tracking in the middle of a match");
		return Plugin_Handled;
	}

	ClearAllSettings();
	PrintToServer("Server CVar Tracking Information Reset!");

	return Plugin_Handled;
}

static Action CVS_CvarSettings_Cmd(int client, int args)
{
	return ListServerCvars(client, args, false);
}

static Action CVS_CvarDiff_Cmd(int client, int args)
{
	return ListServerCvars(client, args, true);
}

static Action ListServerCvars(int client, int args, bool differences)
{
	if (!IsPluginEnabled()) return Plugin_Handled;
	if (!bTrackingStarted) {
		ReplyToCommand(client, "[Confogl] Server CVar tracking is inactive.");
		return Plugin_Handled;
	}

	int count = CvarSettingsArray.Length;
	int offset = args ? GetCmdArgInt(1) : 0;
	if (offset < 0 || offset > count) return Plugin_Handled;
	if (!differences) ReplyToCommand(client, "[Confogl] Enforced Server CVars (Total %d)", count);

	char value[CVS_CVAR_MAXLEN + 1], name[CVS_CVAR_MAXLEN];
	CVSEntry entry;
	int shown;
	while (offset < count && shown < 20) {
		CvarSettingsArray.GetArray(offset++, entry, sizeof(entry));
		entry.CVSE_cvar.GetString(value, sizeof(value));
		if (differences && StrEqual(entry.CVSE_newval, value)) continue;

		entry.CVSE_cvar.GetName(name, sizeof(name));
		ReplyToCommand(client, "[Confogl] Server CVar: %s, Desired Value: %s, Current Value: %s", name, entry.CVSE_newval, value);
		shown++;
	}
	if (offset < count) {
		ReplyToCommand(client, "[Confogl] To see more CVars, use %s %d",
			differences ? "confogl_cvardiff" : "confogl_cvarsettings", offset);
	}
	return Plugin_Handled;
}

static void ClearAllSettings()
{
	if (CvarSettingsArray == null) return;
	settingsRevision++;
	bCollecting = false;
	bTrackingStarted = false;
	int iSize = CvarSettingsArray.Length;

	CVSEntry cvsetting;

	for (int i = 0; i < iSize; i++) {
		CvarSettingsArray.GetArray(i, cvsetting, sizeof(cvsetting));

		(cvsetting.CVSE_cvar).RemoveChangeHook(CVS_ConVarChange);
	}

	if (OriginalValues != null && OriginalValues.Size > 0)
	{
		if (!bChangingProfile || !LibraryExists(PLUGIN_MANAGER_LIBRARY) || !PM_DeferConVarRestore(OriginalValues))
			PM_RestoreConVars(OriginalValues);
	}
	delete OriginalValues;
	bChangingProfile = false;
	CvarSettingsArray.Clear();
	PendingCvarsArray.Clear();
	RegisteredNames.Clear();
}

static void SetEnforcedCvars(bool first = false)
{
	ResolvePendingCvars();
	bApplyingSettings = true;
	CVSEntry entry;
	// Apply a real mode change before restoring dropped rules or applying new ones.
	int mode = CvarSettingsArray.FindValue(FindConVar("mp_gamemode"), CVSEntry::CVSE_cvar);
	if (mode != -1)
	{
		CvarSettingsArray.GetArray(mode, entry, sizeof(entry));
		PM_SetIfChanged(entry.CVSE_cvar, entry.CVSE_newval);
	}
	if (first) PM_RestoreConVars(OriginalValues, RegisteredNames);
	for (int i = 0; i < CvarSettingsArray.Length; i++) {
		if (i == mode) continue;
		CvarSettingsArray.GetArray(i, entry, sizeof(entry));
		PM_SetIfChanged(entry.CVSE_cvar, entry.CVSE_newval);
	}
	bApplyingSettings = false;
}

static void AddCvar(const char[] cvar, const char[] newval)
{
	if (!cvar[0] || strlen(cvar) >= CVS_CVAR_MAXLEN || strlen(newval) >= CVS_CVAR_MAXLEN) {
		Debug_LogError(CVS_MODULE_NAME, "Invalid ConVar name or value length for %s", cvar);
		return;
	}

	// Active and late-bound entries share one case-insensitive namespace.
	char key[CVS_CVAR_MAXLEN];
	strcopy(key, sizeof(key), cvar);
	for (int i = 0; key[i]; i++) key[i] = CharToLower(key[i]);
	if (!RegisteredNames.SetValue(key, true, false)) {
		Debug_LogError(CVS_MODULE_NAME, "Duplicate server ConVar %s", cvar);
		return;
	}

	ConVar newCvar = FindConVar(cvar);

	if (newCvar == null) {
		CVSPending pendingEntry;
		strcopy(pendingEntry.CVSP_name, CVS_CVAR_MAXLEN, key);
		strcopy(pendingEntry.CVSP_newval, CVS_CVAR_MAXLEN, newval);
		PendingCvarsArray.PushArray(pendingEntry, sizeof(pendingEntry));

		return;
	}

	PushTrackedCvar(newCvar, key, newval);
}

static void PushTrackedCvar(ConVar cvar, const char[] key, const char[] newval)
{
	// Preserve the first value even across multiple changes and late providers.
	if (!OriginalValues.ContainsKey(key))
	{
		char original[PM_CVAR_VALUE_LENGTH];
		cvar.GetString(original, sizeof(original));
		OriginalValues.SetString(key, original);
	}

	CVSEntry newEntry;
	newEntry.CVSE_cvar = cvar;
	strcopy(newEntry.CVSE_newval, CVS_CVAR_MAXLEN, newval);

	cvar.AddChangeHook(CVS_ConVarChange);

	CvarSettingsArray.PushArray(newEntry, sizeof(newEntry));
}

static void ResolvePendingCvars()
{
	int iSize = PendingCvarsArray.Length;
	if (iSize == 0) {
		return;
	}

	CVSPending pendingEntry;

	// Reverse iteration so Erase() doesn't shift entries we haven't visited.
	for (int i = iSize - 1; i >= 0; i--) {
		PendingCvarsArray.GetArray(i, pendingEntry, sizeof(pendingEntry));

		ConVar resolved = FindConVar(pendingEntry.CVSP_name);
		if (resolved == null) {
			continue;
		}

		PushTrackedCvar(resolved, pendingEntry.CVSP_name, pendingEntry.CVSP_newval);
		PendingCvarsArray.Erase(i);
	}
}

static void CVS_ConVarChange(ConVar hConVar, const char[] sOldValue, const char[] sNewValue)
{
	if (bTrackingStarted && !bApplyingSettings) {
		char sName[CVS_CVAR_MAXLEN];
		hConVar.GetName(sName, sizeof(sName));

		PrintToServer("[Confogl] Tracked Server CVar '%s' changed from '%s' to '%s' !!!", sName, sOldValue, sNewValue);
		CPrintToChatAll("{blue}[{default}Confogl{blue}]{default} Tracked Server CVar '{green}%s{default}' changed from '{blue}%s{default}' to '{blue}%s{default}' !!!", sName, sOldValue, sNewValue);
	}
}
