#if defined _l4d2lib_mapinfo_included
	#endinput
#endif
#define _l4d2lib_mapinfo_included

#define MAPINFO_PATH "configs/l4d2lib/mapinfo.txt"

static KeyValues g_hMIData;
static char g_sDataPath[PLATFORM_MAX_PATH];

static bool
	g_bMapDataAvailable = false;

static float
	g_fStartPoint[3] = {0.0, ...},
	g_fEndPoint[3] = {0.0, ...},
	g_fStartDist = 0.0,
	g_fStartExtraDist = 0.0,
	g_fEndDist = 0.0,
	g_fLocTemp[MAXPLAYERS + 1][3];

static int
	g_iIsInEditMode[MAXPLAYERS + 1] = {0, ...};

void MapInfo_AskPluginLoad2()
{
	CreateNative("L4D2_IsMapDataAvailable", _native_IsMapDataAvailable);
	CreateNative("L4D2_IsEntityInSaferoom", _native_IsEntityInSaferoom);
	CreateNative("L4D2_GetMapStartOrigin", _native_GetMapStartOrigin);
	CreateNative("L4D2_GetMapEndOrigin", _native_GetMapEndOrigin);
	CreateNative("L4D2_GetMapStartDistance", _native_GetMapStartDist);
	CreateNative("L4D2_GetMapStartExtraDistance", _native_GetMapStartExtraDist);
	CreateNative("L4D2_GetMapEndDistance", _native_GetMapEndDist);
	CreateNative("L4D2_GetMapValueInt", _native_GetMapValueInt);
	CreateNative("L4D2_GetMapValueFloat", _native_GetMapValueFloat);
	CreateNative("L4D2_GetMapValueVector", _native_GetMapValueVector);
	CreateNative("L4D2_GetMapValueString", _native_GetMapValueString);
	CreateNative("L4D2_CopyMapSubsection", _native_CopyMapSubsection);
	CreateNative("L4D2_IsMapDataAvailableByName", _native_IsMapDataAvailable);
	CreateNative("L4D2_GetMapValueIntByName", _native_GetMapValueInt);
	CreateNative("L4D2_GetMapValueFloatByName", _native_GetMapValueFloat);
	CreateNative("L4D2_GetMapValueVectorByName", _native_GetMapValueVector);
	CreateNative("L4D2_GetMapValueStringByName", _native_GetMapValueString);
	CreateNative("L4D2_CopyMapSubsectionByName", _native_CopyMapSubsection);
}

void MapInfo_Init()
{
	MapInfo_SelectProfile();
	RegAdminCmd("confogl_midata_save", MI_KV_CmdSave, ADMFLAG_CONFIG);
	RegAdminCmd("confogl_save_location", MI_KV_CmdSaveLoc, ADMFLAG_CONFIG);
}

void MapInfo_OnMapStart_Update()
{
	MI_KV_UpdateMapInfo();
}

void MapInfo_OnMapEnd_Update()
{
	if (g_hMIData != null) g_hMIData.Rewind();
	MI_ClearMap();

	for (int i = 0; i <= MAXPLAYERS; i++) {
		g_iIsInEditMode[i] = 0;
	}
}

void MapInfo_OnPluginEnd()
{
	delete g_hMIData;
}

static void MI_ClearMap()
{
	g_bMapDataAvailable = false;
	g_fStartPoint = NULL_VECTOR;
	g_fEndPoint = NULL_VECTOR;
	g_fStartDist = -1.0;
	g_fStartExtraDist = -1.0;
	g_fEndDist = -1.0;
}

// Plugin Manager loads generalfixes before the match plugin. Confogl keeps the
// selected directory in this handoff ConVar even while its library is absent.
static bool MI_ProfilePath(const char[] name, char[] path, int size)
{
	if (!name[0] || name[0] == '.' || strlen(name) >= 128) return false;
	for (int i = 0; name[i]; i++)
	{
		if (!IsCharAlpha(name[i]) && !IsCharNumeric(name[i]) && name[i] != '-' && name[i] != '_' && name[i] != '.')
			return false;
	}
	FormatEx(path, size, "cfg/cfgogl/%s/mapinfo.txt", name);
	return FileExists(path);
}

void MapInfo_SelectProfile(bool useProfile = true)
{
	char profile[129], path[PLATFORM_MAX_PATH];
	ConVar handoff = FindConVar("confogl_customcfg");
	if (useProfile && handoff != null) handoff.GetString(profile, sizeof(profile));
	if (!MI_ProfilePath(profile, path, sizeof(path)))
		BuildPath(Path_SM, path, sizeof(path), MAPINFO_PATH);

	if (g_hMIData != null && StrEqual(path, g_sDataPath)) return;
	delete g_hMIData;
	MI_ClearMap();
	for (int i = 1; i <= MaxClients; i++) g_iIsInEditMode[i] = 0;

	KeyValues data = new KeyValues("MapInfo");
	if (!data.ImportFromFile(path))
	{
		delete data;
		LogError("[MI] Cannot read %s. Map overrides are disabled.", path);
	}
	else
	{
		g_hMIData = data;
		strcopy(g_sDataPath, sizeof(g_sDataPath), path);
	}
	if (g_Runtime.mapStarted) MI_KV_UpdateMapInfo();
}

void MapInfo_PlayerDisconnect_Event(Event hEvent)
{
	int iClient = GetClientOfUserId(hEvent.GetInt("userid"));
	if (iClient >= 0 && iClient <= MaxClients) {
		g_iIsInEditMode[iClient] = 0;
	}
}

static bool MI_SelectForEdit(int client)
{
	if (g_hMIData == null || !g_Runtime.mapStarted)
	{
		ReplyToCommand(client, "[MI] MapInfo is unavailable.");
		return false;
	}
	char map[PLATFORM_MAX_PATH];
	GetCurrentMap(map, sizeof(map));
	g_hMIData.Rewind();
	return g_hMIData.JumpToKey(map, true);
}

static void MI_Save(int client)
{
	g_hMIData.Rewind();
	bool saved = g_hMIData.ExportToFile(g_sDataPath);
	MI_KV_UpdateMapInfo();
	if (saved) ReplyToCommand(client, "[MI] Updated %s.", g_sDataPath);
	else ReplyToCommand(client, "[MI] Could not write %s.", g_sDataPath);
}

Action MI_KV_CmdSave(int iClient, int iArgs)
{
	if (!MI_SelectForEdit(iClient)) return Plugin_Handled;
	g_hMIData.SetVector("start_point", g_fStartPoint);
	g_hMIData.SetFloat("start_dist", g_fStartDist);
	g_hMIData.SetFloat("start_extra_dist", g_fStartExtraDist);
	MI_Save(iClient);
	return Plugin_Handled;
}

Action MI_KV_CmdSaveLoc(int iClient, int iArgs)
{
	if (!iClient) {
		ReplyToCommand(iClient, "This command saves your current position, so it can only be used in-game.");
		return Plugin_Handled;
	}

	if (!IsClientInGame(iClient)) {
		return Plugin_Handled;
	}

	if (g_hMIData == null || !g_Runtime.mapStarted) return Plugin_Handled;

	if (!g_iIsInEditMode[iClient]) {
		if (!iArgs) {
			ReplyToCommand(iClient, "Move to the location of the medkits, then enter the point type (start_point or end_point)");
			return Plugin_Handled;
		}

		char sBuffer[16];
		GetCmdArg(1, sBuffer, sizeof(sBuffer));

		if (strcmp(sBuffer, "start_point", true) == 0) {
			g_iIsInEditMode[iClient] = 1;
			ReplyToCommand(iClient, "Move a few feet from the medkits and enter this command again to set the start_dist for this point");
		} else if (strcmp(sBuffer, "end_point", true) == 0) {
			g_iIsInEditMode[iClient] = 2;
			ReplyToCommand(iClient, "Move to the farthest point in the saferoom and enter this command again to set the end_dist for this point");
		} else {
			ReplyToCommand(iClient, "Please enter the location type: start_point, end_point");
			return Plugin_Handled;
		}

		if (!MI_SelectForEdit(iClient)) return Plugin_Handled;
		GetClientAbsOrigin(iClient, g_fLocTemp[iClient]);
		KvSetVector(g_hMIData, sBuffer, g_fLocTemp[iClient]);

	} else if (g_iIsInEditMode[iClient] == 1) {
		g_iIsInEditMode[iClient] = 3;

		float fDistLoc[3];
		GetClientAbsOrigin(iClient, fDistLoc);

		float fDistance = GetVectorDistance(fDistLoc, g_fLocTemp[iClient]);
		if (!MI_SelectForEdit(iClient)) return Plugin_Handled;
		KvSetFloat(g_hMIData, "start_dist", fDistance);

		ReplyToCommand(iClient, "Move to the farthest point in the saferoom and enter this command again to set start_extra_dist for this point");

	} else if (g_iIsInEditMode[iClient] == 2) {
		g_iIsInEditMode[iClient] = 0;

		float fDistLoc[3];
		GetClientAbsOrigin(iClient, fDistLoc);

		float fDistance = GetVectorDistance(fDistLoc, g_fLocTemp[iClient]);
		if (!MI_SelectForEdit(iClient)) return Plugin_Handled;
		KvSetFloat(g_hMIData, "end_dist", fDistance);

	} else if (g_iIsInEditMode[iClient] == 3) {
		g_iIsInEditMode[iClient] = 0;

		float fDistLoc[3];
		GetClientAbsOrigin(iClient, fDistLoc);

		float fDistance = GetVectorDistance(fDistLoc, g_fLocTemp[iClient]);
		if (!MI_SelectForEdit(iClient)) return Plugin_Handled;
		KvSetFloat(g_hMIData, "start_extra_dist", fDistance);

	}

	MI_Save(iClient);
	return Plugin_Handled;
}

static void MI_KV_UpdateMapInfo()
{
	char sCurMap[128];
	GetCurrentMap(sCurMap, sizeof(sCurMap));

	MI_ClearMap();
	if (g_hMIData != null) {
		g_hMIData.Rewind();
		g_bMapDataAvailable = g_hMIData.JumpToKey(sCurMap);
	}
	if (!g_bMapDataAvailable)
		LogMessage("[MI] MapInfo for %s is missing.", sCurMap);

	// A map can define boss flags without providing saferoom coordinates.
	if (g_bMapDataAvailable && g_hMIData.GetDataType("start_point") != KvData_None) {
		g_hMIData.GetVector("start_point", g_fStartPoint);
		g_fStartDist = g_hMIData.GetFloat("start_dist");
		g_fStartExtraDist = g_hMIData.GetFloat("start_extra_dist");
	} else {
		g_fStartDist = FindStartPointHeuristic(g_fStartPoint);
		if (g_fStartDist > 0.0)
			g_fStartExtraDist = 500.0;
	}

	if (g_bMapDataAvailable && g_hMIData.GetDataType("end_point") != KvData_None) {
		g_hMIData.GetVector("end_point", g_fEndPoint);
		g_fEndDist = g_hMIData.GetFloat("end_dist");
	}
}

static float FindStartPointHeuristic(float fResult[3])
{
	float fKitOrigin[4][3], fAverageOrigin[3];
	int iKitsCount = 0, iEntityTotalCount = GetEntityCount();
	char sEntityName[128];

	for (int iEntity = (MaxClients + 1); iEntity <= iEntityTotalCount && iKitsCount < 4; iEntity++) {
		if (!IsValidEdict(iEntity)){
			continue;
		}

		GetEdictClassname(iEntity, sEntityName, sizeof(sEntityName));

		if (strcmp(sEntityName, "weapon_first_aid_kit_spawn") == 0) {
			GetEntPropVector(iEntity, Prop_Send, "m_vecOrigin", fKitOrigin[iKitsCount]);
			fAverageOrigin[0] += fKitOrigin[iKitsCount][0];
			fAverageOrigin[1] += fKitOrigin[iKitsCount][1];
			fAverageOrigin[2] += fKitOrigin[iKitsCount][2];

			iKitsCount++;
		}
	}

	if (iKitsCount < 4) {
		return -1.0;
	}

	ScaleVector(fAverageOrigin, 0.25);

	float fGreatestDist, fTempDist;

	for (int i = 0; i < 4; i++) {
		fTempDist = GetVectorDistance(fAverageOrigin, fKitOrigin[i]);

		if (fTempDist > fGreatestDist) {
			fGreatestDist = fTempDist;
		}
	}

	fResult = fAverageOrigin;
	return fGreatestDist + 1.0;
}

/**
 * Determines if an entity is in a start or end saferoom (based on mapinfo.txt or automatically generated info)
 *
 * @param ent			The entity to be checked
 * @return				eSaferoom_Neither if entity is not in any saferoom
 *						eSaferoom_Start if it is in the starting saferoom
 *						eSaferoom_End if it is in the ending saferoom
 *						eSaferoom_Start | eSaferoom_End if it is in both saferooms (probably won't happen)
 */
static int IsEntityInSaferoom(int iEntity)
{
	int iResult = eSaferoom_Neither;

	float fOrigins[3];
	GetEntPropVector(iEntity, Prop_Send, "m_vecOrigin", fOrigins);

	if ((GetVectorDistance(fOrigins, g_fStartPoint) <= (g_fStartExtraDist > g_fStartDist ? g_fStartExtraDist : g_fStartDist))) {
		iResult |= eSaferoom_Start;
	}

	if (GetVectorDistance(fOrigins, g_fEndPoint) <= g_fEndDist) {
		iResult |= eSaferoom_End;
	}

	return iResult;
}

// The ByName signatures prepend one map argument. Older binaries keep
// their original argument layout and read directly from the active cursor.
static KeyValues MI_BeginRead(int offset)
{
	if (!offset)
		return g_bMapDataAvailable ? g_hMIData : null;
	if (g_hMIData == null)
		return null;

	int length;
	GetNativeStringLength(1, length);
	if (length <= 0 || length >= PLATFORM_MAX_PATH)
		return null;

	char map[PLATFORM_MAX_PATH];
	GetNativeString(1, map, sizeof(map));
	// KeyValues treats slashes as traversal into a nested section.
	if (FindCharInString(map, '/') != -1)
		return null;

	// Push the root without losing the active map, even between maps.
	g_hMIData.Rewind(false);
	if (g_hMIData.GetDataType(map) == KvData_None && g_hMIData.JumpToKey(map))
		return g_hMIData;

	g_hMIData.GoBack();
	return null;
}

static void MI_EndRead(KeyValues data, int offset)
{
	if (offset && data != null)
	{
		data.GoBack(); // Named map to root.
		data.GoBack(); // Root to the original cursor.
	}
}

int _native_IsMapDataAvailable(Handle hPlugin, int iNumParams)
{
	KeyValues data = MI_BeginRead(iNumParams);
	MI_EndRead(data, iNumParams);
	return data != null;
}

int _native_IsEntityInSaferoom(Handle hPlugin, int iNumParams)
{
	return IsEntityInSaferoom(GetNativeCell(1));
}

int _native_GetMapStartOrigin(Handle hPlugin, int iNumParams)
{
	SetNativeArray(1, g_fStartPoint, sizeof(g_fStartPoint));
	return 1;
}

int _native_GetMapEndOrigin(Handle hPlugin, int iNumParams)
{
	SetNativeArray(1, g_fEndPoint, sizeof(g_fEndPoint));
	return 1;
}

int _native_GetMapStartDist(Handle hPlugin, int iNumParams)
{
	return view_as<int>(g_fStartDist);
}

int _native_GetMapStartExtraDist(Handle hPlugin, int iNumParams)
{
	return view_as<int>(g_fStartExtraDist);
}

int _native_GetMapEndDist(Handle hPlugin, int iNumParams)
{
	return view_as<int>(g_fEndDist);
}

int _native_GetMapValueInt(Handle hPlugin, int iNumParams)
{
	int offset = iNumParams - 2;
	int length;
	GetNativeStringLength(1 + offset, length);
	char[] key = new char[length + 1];
	GetNativeString(1 + offset, key, length + 1);

	int value = GetNativeCell(2 + offset);
	KeyValues data = MI_BeginRead(offset);
	if (data != null)
		value = data.GetNum(key, value);
	MI_EndRead(data, offset);
	return value;
}

int _native_GetMapValueFloat(Handle hPlugin, int iNumParams)
{
	int offset = iNumParams - 2;
	int length;
	GetNativeStringLength(1 + offset, length);
	char[] key = new char[length + 1];
	GetNativeString(1 + offset, key, length + 1);

	float value = GetNativeCell(2 + offset);
	KeyValues data = MI_BeginRead(offset);
	if (data != null)
		value = data.GetFloat(key, value);
	MI_EndRead(data, offset);
	return view_as<int>(value);
}

int _native_GetMapValueVector(Handle hPlugin, int iNumParams)
{
	int offset = iNumParams - 3;
	int length;
	GetNativeStringLength(1 + offset, length);
	char[] key = new char[length + 1];
	GetNativeString(1 + offset, key, length + 1);

	float fallback[3], value[3];
	GetNativeArray(3 + offset, fallback, 3);
	KeyValues data = MI_BeginRead(offset);
	if (data != null)
		data.GetVector(key, value, fallback);
	else
		value = fallback;
	MI_EndRead(data, offset);
	SetNativeArray(2 + offset, value, 3);
	return 1;
}

int _native_GetMapValueString(Handle hPlugin, int iNumParams)
{
	int offset = iNumParams - 4;
	int size = GetNativeCell(3 + offset);
	if (size <= 0)
		return 0;

	int length;
	GetNativeStringLength(1 + offset, length);
	char[] key = new char[length + 1];
	GetNativeString(1 + offset, key, length + 1);

	GetNativeStringLength(4 + offset, length);
	char[] fallback = new char[length + 1];
	GetNativeString(4 + offset, fallback, length + 1);
	char[] value = new char[size];
	KeyValues data = MI_BeginRead(offset);
	if (data != null)
		data.GetString(key, value, size, fallback);
	else
		strcopy(value, size, fallback);
	MI_EndRead(data, offset);
	SetNativeString(2 + offset, value, size);
	return 1;
}

int _native_CopyMapSubsection(Handle hPlugin, int iNumParams)
{
	int offset = iNumParams - 2;
	int length;
	GetNativeStringLength(2 + offset, length);
	char[] key = new char[length + 1];
	GetNativeString(2 + offset, key, length + 1);

	KeyValues dest = GetNativeCell(1 + offset);
	if (dest == null)
		return false;

	// Reject invalid handles before moving the provider's shared cursor.
	dest.NodesInStack();
	KeyValues data = MI_BeginRead(offset);
	// An empty section copies the entire map, as in the original native.
	bool found = data != null && (!length || (data.GetDataType(key) == KvData_None && data.JumpToKey(key)));
	if (found)
	{
		KvCopySubkeys(data, dest);
		if (length)
			data.GoBack();
	}
	MI_EndRead(data, offset);
	return !offset || found;
}
