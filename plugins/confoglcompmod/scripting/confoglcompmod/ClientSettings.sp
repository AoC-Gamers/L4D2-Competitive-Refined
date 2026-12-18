#if defined __client_settings_include
	#endinput
#endif
#define __client_settings_include

#define CLS_MODULE_NAME				"ClientSettings"

#define CLS_CVAR_MAXLEN				64
#define CLIENT_CHECK_INTERVAL		5.0
#define CLIENT_CHECK_BATCHES		50

enum /*CLSAction*/
{
	CLSA_Kick = 0,
	CLSA_Log
};

enum struct CLSEntry
{
	bool CLSE_hasMin;
	float CLSE_min;
	bool CLSE_hasMax;
	float CLSE_max;
	int CLSE_action;
	char CLSE_cvar[CLS_CVAR_MAXLEN];
}

static ArrayList
	ClientSettingsArray = null;

static Handle
	ClientSettingsCheckTimer = null;

static StringMap ClientSettingNames;
// The rules stay active while the server is empty, but the timer sleeps.
static int ActiveRules, CheckBatch;
static int CheckedClients[MAXPLAYERS], CheckedCount;
// Reserve a fresh range for each connection, including reconnects in the same slot.
static int FirstRuleId[MAXPLAYERS + 1], NextRuleId = 1;
static int SettingsRevision;
static bool StartPending;

void CLS_OnModuleStart()
{
	CLSEntry clsetting;

	ClientSettingsArray = new ArrayList(sizeof(clsetting));
	ClientSettingNames = new StringMap();

	RegConsoleCmd("confogl_clientsettings", _ClientSettings_Cmd, "List Client settings enforced by confogl");

	/* Using Server Cmd instead of admin because these shouldn't really be changed on the fly */
	RegServerCmd("confogl_trackclientcvar", _TrackClientCvar_Cmd, "Add a Client CVar to be tracked and enforced by confogl");
	RegServerCmd("confogl_resetclientcvars", _ResetTracking_Cmd, "Remove all tracked client cvars. Cannot be called during matchmode");
	RegServerCmd("confogl_startclientchecking", _StartClientChecking_Cmd, "Start checking and enforcing client cvars tracked by this plugin");
}

void CLS_BeginMatch()
{
	// Profile settings run on every map. The rule set spans the whole match.
	CLS_EndMatch();
	ServerCommand("exec cvar_tracking.cfg");
}

void CLS_EndMatch()
{
	SettingsRevision++;
	StartPending = false;
	delete ClientSettingsCheckTimer;
	ActiveRules = 0;
	while (CheckedCount > 0)
		FirstRuleId[CheckedClients[--CheckedCount]] = 0;
	if (ClientSettingsArray == null) return;

	ClientSettingsArray.Clear();
	ClientSettingNames.Clear();
}

void CLS_OnClientPutInServer(int client)
{
	if (!ActiveRules || FirstRuleId[client] || IsFakeClient(client)) return;

	CheckedClients[CheckedCount++] = client;
	FirstRuleId[client] = NextRuleId;
	NextRuleId += ActiveRules;

	if (ClientSettingsCheckTimer == null) {
		CheckBatch = 0;
		ClientSettingsCheckTimer = CreateTimer(CLIENT_CHECK_INTERVAL / CLIENT_CHECK_BATCHES,
			_CheckClientSettings_Timer, _, TIMER_REPEAT);
	}
}

void CLS_OnClientDisconnect(int client)
{
	if (!FirstRuleId[client]) return;

	FirstRuleId[client] = 0;
	for (int i = 0; i < CheckedCount; i++) {
		if (CheckedClients[i] != client) continue;

		CheckedClients[i] = CheckedClients[--CheckedCount];
		break;
	}
	if (!CheckedCount) delete ClientSettingsCheckTimer;
}

static Action _CheckClientSettings_Timer(Handle hTimer)
{
	if (hTimer != ClientSettingsCheckTimer) return Plugin_Stop;
	if (!IsPluginEnabled()) {
		ClientSettingsCheckTimer = null;
		CLS_EndMatch();
		return Plugin_Stop;
	}

	CLSEntry setting;
	for (int i = 0; i < CheckedCount; i++) {
		int client = CheckedClients[i];
		if (!IsClientInGame(client) || IsClientInKickQueue(client)) continue;

		// Adjacent slots take their extra queries in different batches. Keep the
		// phase tied to the slot so roster changes never shift another player's rules.
		int offset = ((client - 1) * ActiveRules) % CLIENT_CHECK_BATCHES;
		int start = CheckBatch * ActiveRules + offset;
		int end = (start + ActiveRules) / CLIENT_CHECK_BATCHES;
		for (int rule = start / CLIENT_CHECK_BATCHES; rule < end; rule++) {
			ClientSettingsArray.GetArray(rule, setting, sizeof(setting));
			QueryClientConVar(client, setting.CLSE_cvar, _EnforceCliSettings_QueryReply, FirstRuleId[client] + rule);
		}
	}
	CheckBatch = (CheckBatch + 1) % CLIENT_CHECK_BATCHES;
	return Plugin_Continue;
}

static void _EnforceCliSettings_QueryReply(QueryCookie cookie, int client, ConVarQueryResult result, \
												const char[] cvarName, const char[] cvarValue, any value)
{
	if (client < 1 || client > MaxClients || !FirstRuleId[client]) return;
	int clsetting_index = value - FirstRuleId[client];
	if (ClientSettingsCheckTimer == null || !IsPluginEnabled()
		|| clsetting_index < 0 || clsetting_index >= ActiveRules) {
		return;
	}

	if (!IsClientConnected(client) || !IsClientInGame(client) || IsClientInKickQueue(client)) {
		// Client disconnected or got kicked already
		return;
	}

	if (result) {
		LogMessage("[%s] Couldn't retrieve cvar %s from %L, kicked from server", CLS_MODULE_NAME, cvarName, client);
		KickClient(client, "CVar '%s' protected or missing! Hax?", cvarName);
		return;
	}

	float fCvarVal = StringToFloat(cvarValue);

	CLSEntry clsetting;
	ClientSettingsArray.GetArray(clsetting_index, clsetting, sizeof(clsetting));

	if ((clsetting.CLSE_hasMin && fCvarVal < clsetting.CLSE_min)
		|| (clsetting.CLSE_hasMax && fCvarVal > clsetting.CLSE_max)
	) {
		switch (clsetting.CLSE_action) {
			case CLSA_Kick: {
				LogMessage("[%s] Kicking %L for bad %s value (%f). Min: %d %f Max: %d %f", \
									CLS_MODULE_NAME, client, cvarName, fCvarVal, clsetting.CLSE_hasMin, \
										clsetting.CLSE_min, clsetting.CLSE_hasMax, clsetting.CLSE_max);

				CPrintToChatAll("{blue}[{default}Confogl{blue}] {olive}%L{default} was kicked for having an illegal value for '{green}%s{default}' {blue}({default}%f{blue})", \
									client, cvarName, fCvarVal);

				char kickMessage[256] = "Illegal Client Value for ";
				Format(kickMessage, sizeof(kickMessage), "%s%s (%.2f)", kickMessage, cvarName, fCvarVal);

				if (clsetting.CLSE_hasMin) {
					Format(kickMessage, sizeof(kickMessage), "%s, Min %.2f", kickMessage, clsetting.CLSE_min);
				}

				if (clsetting.CLSE_hasMax) {
					Format(kickMessage, sizeof(kickMessage), "%s, Max %.2f", kickMessage, clsetting.CLSE_max);
				}

				KickClient(client, "%s", kickMessage);
			}
			case CLSA_Log: {
				LogMessage("[%s] Client %L has a bad %s value (%f). Min: %d %f Max: %d %f", \
									CLS_MODULE_NAME, client, cvarName, fCvarVal, clsetting.CLSE_hasMin, \
										clsetting.CLSE_min, clsetting.CLSE_hasMax, clsetting.CLSE_max);
			}
		}
	}
}

static Action _ClientSettings_Cmd(int client, int args)
{
	int iSize = ClientSettingsArray.Length;
	ReplyToCommand(client, "[Confogl] Tracked Client CVars (Total %d) - %s", iSize,
		ActiveRules ? "active" : "inactive");

	CLSEntry clsetting;

	char message[256], shortbuf[64];
	for (int i = 0; i < iSize; i++) {
		ClientSettingsArray.GetArray(i, clsetting, sizeof(clsetting));
		FormatEx(message, sizeof(message), "[Confogl] Client CVar: %s ", clsetting.CLSE_cvar);

		if (clsetting.CLSE_hasMin) {
			FormatEx(shortbuf, sizeof(shortbuf), "Min: %f ", clsetting.CLSE_min);
			StrCat(message, sizeof(message), shortbuf);
		}

		if (clsetting.CLSE_hasMax) {
			FormatEx(shortbuf, sizeof(shortbuf), "Max: %f ", clsetting.CLSE_max);
			StrCat(message, sizeof(message), shortbuf);
		}

		switch (clsetting.CLSE_action) {
			case CLSA_Kick: {
				StrCat(message, sizeof(message), "Action: Kick");
			}
			case CLSA_Log: {
				StrCat(message, sizeof(message), "Action: Log");
			}
		}

		ReplyToCommand(client, "%s", message);
	}

	return Plugin_Handled;
}

static Action _TrackClientCvar_Cmd(int args)
{
	if (args < 3 || args == 4 || args > 6) {
		PrintToServer("Usage: confogl_trackclientcvar <cvar> <hasMin> <min> [<hasMax> <max> [<action>]]");

		if (IsDebugEnabled()) {
			char cmdbuf[128];
			GetCmdArgString(cmdbuf, sizeof(cmdbuf));
			Debug_LogError(CLS_MODULE_NAME, "Invalid track client cvar: %s", cmdbuf);
		}

		return Plugin_Handled;
	}

	char sBuffer[CLS_CVAR_MAXLEN], cvar[CLS_CVAR_MAXLEN + 1];
	bool hasMax;
	float max;
	int action = CLSA_Kick;

	GetCmdArg(1, cvar, sizeof(cvar));

	if (!strlen(cvar)) {
		PrintToServer("Unreadable cvar");

		if (IsDebugEnabled()) {
			char cmdbuf[128];
			GetCmdArgString(cmdbuf, sizeof(cmdbuf));
			Debug_LogError(CLS_MODULE_NAME, "Invalid track client cvar: %s", cmdbuf);
		}

		return Plugin_Handled;
	}

	GetCmdArg(2, sBuffer, sizeof(sBuffer));
	bool hasMin = view_as<bool>(StringToInt(sBuffer));

	GetCmdArg(3, sBuffer, sizeof(sBuffer));
	float min = StringToFloat(sBuffer);

	if (args >= 5) {
		GetCmdArg(4, sBuffer, sizeof(sBuffer));
		hasMax = view_as<bool>(StringToInt(sBuffer));

		GetCmdArg(5, sBuffer, sizeof(sBuffer));
		max = StringToFloat(sBuffer);
	}

	if (args >= 6) {
		GetCmdArg(6, sBuffer, sizeof(sBuffer));
		action = StringToInt(sBuffer);
	}

	_AddClientCvar(cvar, hasMin, min, hasMax, max, action);

	return Plugin_Handled;
}

static Action _ResetTracking_Cmd(int args)
{
	if (StartPending || ActiveRules) {
		PrintToServer("Can't reset tracking in the middle of a match");
		return Plugin_Handled;
	}

	CLS_EndMatch();
	PrintToServer("Client CVar Tracking Information Reset!");

	return Plugin_Handled;
}

static Action _StartClientChecking_Cmd(int args)
{
	if (!IsPluginEnabled() || StartPending || ActiveRules) {
		PrintToServer("[Confogl] Client checks require an active match without active or pending checks.");
		return Plugin_Handled;
	}

	// Nested exec batches may deliver the start command before their last rules.
	StartPending = true;
	RequestFrame(StartClientChecks, SettingsRevision);
	return Plugin_Handled;
}

static void StartClientChecks(int revision)
{
	if (revision != SettingsRevision || !StartPending) return;
	StartPending = false;
	if (!IsPluginEnabled()) return;
	if (ClientSettingsArray.Length == 0) {
		LogError("[%s] No client rules loaded from cvar_tracking.cfg.", CLS_MODULE_NAME);
		return;
	}

	ActiveRules = ClientSettingsArray.Length;
	for (int client = 1; client <= MaxClients; client++) {
		if (IsClientInGame(client)) CLS_OnClientPutInServer(client);
	}
	PrintToServer("[Confogl] Started checking %d client CVars.", ActiveRules);
}

static void _AddClientCvar(const char[] cvar, bool hasMin, float min, bool hasMax, float max, int action)
{
	if (ActiveRules) {
		PrintToServer("Can't track new cvars in the middle of a match");

		if (IsDebugEnabled()) {
			LogMessage("[%s] Attempt to track new cvar %s during a match!", CLS_MODULE_NAME, cvar);
		}

		return;
	}

	if (!(hasMin || hasMax)) {
		Debug_LogError(CLS_MODULE_NAME, "Client CVar %s specified without max or min", cvar);
		return;
	}

	if (hasMin && hasMax && max < min) {
		Debug_LogError(CLS_MODULE_NAME, "Client CVar %s specified max < min (%f < %f)", cvar, max, min);
		return;
	}

	if (strlen(cvar) >= CLS_CVAR_MAXLEN) {
		Debug_LogError(CLS_MODULE_NAME, "CVar Specified (%s) is longer than max cvar length (%d)", cvar, CLS_CVAR_MAXLEN);
		return;
	}

	if (action != CLSA_Kick && action != CLSA_Log) {
		Debug_LogError(CLS_MODULE_NAME, "Unknown action %d for %s", action, cvar);
		return;
	}

	char key[CLS_CVAR_MAXLEN];
	strcopy(key, sizeof(key), cvar);
	for (int i = 0; key[i]; i++) {
		key[i] = CharToLower(key[i]);
	}
	if (!ClientSettingNames.SetValue(key, true, false)) {
		Debug_LogError(CLS_MODULE_NAME, "Attempt to track CVar %s, which is already being tracked.", cvar);
		return;
	}

	CLSEntry newEntry;
	newEntry.CLSE_hasMin = hasMin;
	newEntry.CLSE_min = min;
	newEntry.CLSE_hasMax = hasMax;
	newEntry.CLSE_max = max;
	newEntry.CLSE_action = action;
	strcopy(newEntry.CLSE_cvar, CLS_CVAR_MAXLEN, cvar);

	if (IsDebugEnabled()) {
		LogMessage("[%s] Tracking Cvar %s Min %d %f Max %d %f Action %d", CLS_MODULE_NAME, cvar, hasMin, min, hasMax, max, action);
	}

	ClientSettingsArray.PushArray(newEntry, sizeof(newEntry));
}