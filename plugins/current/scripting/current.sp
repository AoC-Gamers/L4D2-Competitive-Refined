#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <left4dhooks>
#include <colors>
#include "../../l4d_boss_percent/scripting/l4d_boss_percent/l4d2_survivor_progress.sp"

ConVar g_cvBossBuffer;

public Plugin myinfo =
{
	name = "L4D2 Survivor Progress",
	author = "CanadaRox, Visor",
	description = "Print survivor progress in flow percents ",
	version = "2.0.8",
	url = "https://github.com/SirPlease/L4D2-Competitive-Rework"
};

public void OnPluginStart()
{
	LoadTranslation("current.phrases");
	g_cvBossBuffer = FindConVar("versus_boss_buffer");
	if (g_cvBossBuffer == null)
		SetFailState("Missing required ConVar versus_boss_buffer");

	RegConsoleCmd("sm_cur", CurrentCmd);
	RegConsoleCmd("sm_current", CurrentCmd);
}

Action CurrentCmd(int client, int args)
{
	if (!client || !IsClientInGame(client))
		return Plugin_Handled;

	int percent = GetSurvivorProgressPercent(g_cvBossBuffer);
	if (percent < 0)
		CPrintToChat(client, "%t %t", "Tag", "CurrentUnavailable");
	else
		CPrintToChat(client, "%t %t", "Tag", "Current", percent);

	return Plugin_Handled;
}

/**
 * Check if the translation file exists
 *
 * @param translation	Translation name.
 * @noreturn
 */
stock void LoadTranslation(const char[] translation)
{
	char
		sPath[PLATFORM_MAX_PATH],
		sName[64];

	FormatEx(sName, sizeof(sName), "translations/%s.txt", translation);
	BuildPath(Path_SM, sPath, sizeof(sPath), sName);
	if (!FileExists(sPath))
		SetFailState("Missing translation file %s.txt", translation);

	LoadTranslations(translation);
}
