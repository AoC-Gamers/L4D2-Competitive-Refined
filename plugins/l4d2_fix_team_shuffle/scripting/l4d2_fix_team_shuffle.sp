#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>
#include <left4dhooks>

#undef REQUIRE_PLUGIN
#include <readyup>
#define REQUIRE_PLUGIN

#define AUTO_ASSIGN_WARNING_SUPPRESS_ATTEMPTS 2

enum TransitionPhase
{
	Transition_Idle,
	Transition_Saved,
	Transition_Pending,
	Transition_Waiting,
	Transition_Organizing,
	Transition_Finishing
}

TransitionPhase g_Phase;
char g_PreviousMap[PLATFORM_MAX_PATH];
Handle g_hFixTimer;
Handle g_hDeadline;
bool g_bApplying;

ConVar		  g_cvEnabled;
ConVar		  g_cvAnnouncer;
ConVar		  g_cvOrganizationTime;
ConVar		  g_cvSurvivorLimit;
ConVar		  g_cvInfectedLimit;
ConVar		  g_cvDebug;
StringMap	  g_smSavedPlayerNames;
GlobalForward g_fwdOrganizationStart;
GlobalForward g_fwdOrganizationEnd;
GlobalForward g_fwdBlockedJoin;
GlobalForward g_fwdSafeToMovePlayers;
ArrayList	  g_aAbandonedAccountIds;
ArrayList	  g_aAbandonedTeams;
ArrayList	  g_aAbandonedNames;
int			  g_iSuppressBlockedJoinWarningsLeft[MAXPLAYERS + 1];

methodmap	  TeamSnapshot < ArrayList
{
	// Creates a new team snapshot list.
	//
	// @return			A new TeamSnapshot instance.
	public 	TeamSnapshot()
	{
		return view_as<TeamSnapshot>(new ArrayList());
	}

	// Captures all human players currently in the specified team.
	//
	// @param team			Team to snapshot.
	// @noreturn
	public 	void Capture(L4DTeam team)
	{
		this.Clear();
		DebugPrintAll("Snapshot.Capture -> team=%d", view_as<int>(team));

		for (int client = 1; client <= MaxClients; client++)
		{
			if (!IsClientInGame(client) || IsFakeClient(client) || L4D_GetClientTeam(client) != team)
				continue;

			SaveClientName(client);
			int accountId = GetSteamAccountID(client);
			if (accountId > 0)
			{
				this.Push(accountId);
				DebugPrintAll("Snapshot.Capture -> team=%d added=%N account=%d", view_as<int>(team), client, accountId);
			}
		}
	}

	// Returns whether the snapshot contains the specified client.
	//
	// @param client			Client index to search for.
	// @return			True if the client is stored in the snapshot, false otherwise.
	public 	bool ContainsClient(int client)
	{
		if (!IsRealClientInGame(client))
			return false;

		int accountId = GetSteamAccountID(client);
		return accountId > 0 && this.FindValue(accountId) != -1;
	}

	// Moves team members not stored in the snapshot to spectators.
	//
	// @param team			Team to validate against the snapshot.
	// @return Whether a player left this team before restoring spectators.
	public bool MoveNonMembersToSpectator(L4DTeam team)
	{
		bool moved;
		for (int client = 1; client <= MaxClients; client++)
		{
			if (!IsClientInGame(client) || IsFakeClient(client) || L4D_GetClientTeam(client) != team)
				continue;

			if (!this.ContainsClient(client))
			{
				DebugPrintAll("Snapshot.MoveNonMembers -> moving=%N from=%d to=%d", client, view_as<int>(team), view_as<int>(L4DTeam_Spectator));
				MovePlayerToTeam(client, L4DTeam_Spectator);
				if (!IsClientInGame(client) || L4D_GetClientTeam(client) != team)
					moved = true;
			}
		}
		return moved;
	}

	// Moves spectator clients stored in the snapshot back to the specified team.
	//
	// @param team			Destination team for matching spectators.
	// @noreturn
	public 	void MoveSpectatorsToTeam(L4DTeam team)
	{
		for (int client = 1; client <= MaxClients; client++)
		{
			if (!IsClientInGame(client) || IsFakeClient(client) || L4D_GetClientTeam(client) != L4DTeam_Spectator)
				continue;

			if (this.ContainsClient(client))
			{
				DebugPrintAll("Snapshot.MoveSpectators -> moving=%N from=%d to=%d", client, view_as<int>(L4DTeam_Spectator), view_as<int>(team));
				MovePlayerToTeam(client, team);
			}
		}
	}

	// Returns whether all stored clients are currently in the specified team.
	//
	// @param team			Team to verify.
	// @return			True if every stored client is in the expected team, false otherwise.
	public 	bool IsEveryoneInTeam(L4DTeam team)
	{
		for (int i = 0; i < this.Length; i++)
		{
			int client = FindClientByAccountID(this.Get(i));

			if (client <= 0 || !IsClientInGame(client) || IsFakeClient(client) || L4D_GetClientTeam(client) != team)
			{
				DebugPrintAll("Snapshot.IsEveryoneInTeam -> missing account=%d expected=%d client=%d", this.Get(i), view_as<int>(team), client);
				return false;
			}
		}

		return true;
	}

	public bool BuildMissingPlayersList(L4DTeam team, char[] buffer, int maxlen)
	{
		buffer[0] = '\0';
		bool added = false;

		for (int i = 0; i < this.Length; i++)
		{
			int	 accountId			   = this.Get(i);
			int	 client				   = FindClientByAccountID(accountId);
			bool isPlayerAlreadyInTeam = client > 0 && IsClientInGame(client) && !IsFakeClient(client) && L4D_GetClientTeam(client) == team;
			if (isPlayerAlreadyInTeam)
				continue;

			char playerName[MAX_NAME_LENGTH];
			if (!GetSavedPlayerName(accountId, playerName, sizeof(playerName)))
				Format(playerName, sizeof(playerName), "ID %d", accountId);

			if (buffer[0] != '\0')
				StrCat(buffer, maxlen, ", ");

			StrCat(buffer, maxlen, playerName);
			added = true;
		}

		return added;
	}

	public void CacheAbandonedPlayers(L4DTeam team)
	{
		char playerName[MAX_NAME_LENGTH];

		for (int i = 0; i < this.Length; i++)
		{
			int accountId = this.Get(i);
			int client	  = FindClientByAccountID(accountId);
			if (client > 0 && IsClientInGame(client) && !IsFakeClient(client))
				continue;

			if (!GetSavedPlayerName(accountId, playerName, sizeof(playerName)))
				Format(playerName, sizeof(playerName), "ID %d", accountId);

			g_aAbandonedAccountIds.Push(accountId);
			g_aAbandonedTeams.Push(view_as<int>(team));
			g_aAbandonedNames.PushString(playerName);
			DebugPrintAll("CacheAbandoned -> account=%d expected=%d name=%s", accountId, view_as<int>(team), playerName);
		}
	}

	public void NormalizeToActualTeam(L4DTeam team)
	{
		int teamLimit = TeamSize(team);
		if (teamLimit < 1)
			return;

		TeamSnapshot normalized = new TeamSnapshot();

		for (int client = 1; client <= MaxClients && normalized.Length < teamLimit; client++)
		{
			if (!IsClientInGame(client) || IsFakeClient(client) || L4D_GetClientTeam(client) != team)
				continue;

			int accountId = GetSteamAccountID(client);
			if (accountId <= 0)
				continue;

			normalized.Push(accountId);
		}

		DebugPrintAll("NormalizeSnapshot -> team=%d old=%d new=%d", view_as<int>(team), this.Length, normalized.Length);
		this.Clear();

		for (int i = 0; i < normalized.Length; i++)
			this.Push(normalized.Get(i));

		delete normalized;
	}
}

TeamSnapshot winners;
TeamSnapshot losers;

public Plugin myinfo =
{
	name		= "L4D2 - Fix team shuffle",
	author		= "Altair Sossai, lechuga",
	description = "Fix teams shuffling during map switching",
	version		= "1.1.10",
	url			= "https://github.com/AoC-Gamers/L4D2-Competitive-Refined"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	RegPluginLibrary("l4d2_fix_team_shuffle");

	CreateNative("L4D2FixTeamShuffle_IsOrganizationActive", Native_IsOrganizationActive);
	CreateNative("L4D2FixTeamShuffle_HasSavedTeam", Native_HasSavedTeam);
	CreateNative("L4D2FixTeamShuffle_GetSavedTeam", Native_GetSavedTeam);
	CreateNative("L4D2FixTeamShuffle_IsClientBlocked", Native_IsClientBlocked);
	CreateNative("L4D2FixTeamShuffle_GetAbandonedPlayerCount", Native_GetAbandonedPlayerCount);
	CreateNative("L4D2FixTeamShuffle_FillAbandonedPlayers", Native_FillAbandonedPlayers);

	g_fwdOrganizationStart	= new GlobalForward("L4D2FixTeamShuffle_OnOrganizationStart", ET_Ignore);
	g_fwdOrganizationEnd	= new GlobalForward("L4D2FixTeamShuffle_OnOrganizationEnd", ET_Ignore);
	g_fwdBlockedJoin		= new GlobalForward("L4D2FixTeamShuffle_OnBlockedJoin", ET_Ignore, Param_Cell, Param_Cell, Param_Cell);
	g_fwdSafeToMovePlayers = new GlobalForward("L4D2FixTeamShuffle_OnSafeToMovePlayers", ET_Ignore, Param_Cell);

	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("l4d2_fix_team_shuffle.phrases");
	g_cvEnabled			 = CreateConVar("l4d2_fix_team_shuffle_enabled", "1", "Enable fix team shuffle logic.", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvAnnouncer		 = CreateConVar("l4d2_fix_team_shuffle_announcer", "1", "Enable fix team shuffle announcements.", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvOrganizationTime = CreateConVar("l4d2_fix_team_shuffle_organization_time", "30.0", "Maximum seconds to organize teams during a map transition.", FCVAR_NONE, true, 0.0);
	g_cvDebug			 = CreateConVar("l4d2_fix_team_shuffle_debug", "0", "Enable debug log messages for fix team shuffle.", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvSurvivorLimit	 = FindConVar("survivor_limit");
	g_cvInfectedLimit	 = FindConVar("z_max_player_zombies");
	g_cvEnabled.AddChangeHook(OnEnabledChanged);
	AutoExecConfig(true, "l4d2_fix_team_shuffle");

	HookEvent("round_start", RoundStart_Event, EventHookMode_PostNoCopy);
	HookEvent("player_team", PlayerTeam_Event);

	g_smSavedPlayerNames   = new StringMap();
	winners				   = new TeamSnapshot();
	losers				   = new TeamSnapshot();
	g_aAbandonedAccountIds = new ArrayList();
	g_aAbandonedTeams	   = new ArrayList();
	g_aAbandonedNames	   = new ArrayList(ByteCountToCells(MAX_NAME_LENGTH));
}

public void OnPluginEnd()
{
	DebugPrintAll("OnPluginEnd -> cleanup");
	UnhookEvent("round_start", RoundStart_Event, EventHookMode_PostNoCopy);
	UnhookEvent("player_team", PlayerTeam_Event);
	g_cvEnabled.RemoveChangeHook(OnEnabledChanged);
	CancelTransition();

	delete g_fwdOrganizationStart;
	delete g_fwdOrganizationEnd;
	delete g_fwdBlockedJoin;
	delete g_fwdSafeToMovePlayers;
	delete g_smSavedPlayerNames;
	delete winners;
	delete losers;
	delete g_aAbandonedAccountIds;
	delete g_aAbandonedTeams;
	delete g_aAbandonedNames;

	g_smSavedPlayerNames   = null;
	winners				   = view_as<TeamSnapshot>(null);
	losers				   = view_as<TeamSnapshot>(null);
	g_aAbandonedAccountIds = null;
	g_aAbandonedTeams	   = null;
	g_aAbandonedNames	   = null;
	g_fwdOrganizationStart = null;
	g_fwdOrganizationEnd = null;
	g_fwdBlockedJoin = null;
	g_fwdSafeToMovePlayers = null;
}

public void OnRoundIsLive()
{
	CancelTransition();
}

public void L4D_OnFirstSurvivorLeftSafeArea_Post(int client)
{
	CancelTransition();
}

public void L4D2_OnEndVersusModeRound_Post()
{
	CancelTransition();
	if (!g_cvEnabled.BoolValue || !L4D_IsVersusMode() || !InSecondHalfOfRound())
		return;

	SaveTeams();
	if (!TeamsDataIsEmpty())
	{
		GetCurrentMap(g_PreviousMap, sizeof(g_PreviousMap));
		g_Phase = Transition_Saved;
		DebugPrintAll("Saved teams at the end of %s", g_PreviousMap);
	}
}

public void OnMapEnd()
{
	// Only the snapshot from a completed second half may cross one map boundary.
	if (g_Phase == Transition_Saved)
		g_Phase = Transition_Pending;
	else
		CancelTransition();
}

void OnEnabledChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	DebugPrintAll("Enabled changed -> %d", convar.BoolValue);

	if (convar.BoolValue)
		return;

	CancelTransition();
}

void RoundStart_Event(Event event, const char[] name, bool dontBroadcast)
{
	if (g_Phase != Transition_Pending || !g_cvEnabled.BoolValue)
	{
		CancelTransition();
		return;
	}

	char map[PLATFORM_MAX_PATH];
	GetCurrentMap(map, sizeof(map));
	if (StrEqual(map, g_PreviousMap, false))
	{
		CancelTransition();
		return;
	}

	// round_start can precede Left4DHooks map initialization.
	float limit = g_cvOrganizationTime.FloatValue;
	if (limit <= 0.0)
	{
		CancelTransition();
		return;
	}

	DebugPrintAll("Transition %s -> %s, maximum %.1f seconds", g_PreviousMap, map, limit);
	g_Phase = Transition_Waiting;
	ScheduleFix(limit <= 2.0 ? 0.1 : 2.0);
	g_hDeadline = CreateTimer(limit, Deadline_Timer, _, TIMER_FLAG_NO_MAPCHANGE);
}

void PlayerTeam_Event(Event event, const char[] name, bool dontBroadcast)
{
	if (g_bApplying || !MustFixTheTeams() || event.GetBool("isbot"))
		return;

	int client = GetClientOfUserId(event.GetInt("userid"));
	if (!IsRealClientInGame(client))
		return;

	if (event.GetBool("disconnect"))
	{
		g_iSuppressBlockedJoinWarningsLeft[client] = 0;
		return;
	}

	L4DTeam team = view_as<L4DTeam>(event.GetInt("team"));
	L4DTeam oldTeam = view_as<L4DTeam>(event.GetInt("oldteam"));
	if (team == L4DTeam_Unassigned)
		return;

	// Never issue another team change inside the engine's player_team dispatch.
	ScheduleFix();

	if (team == L4DTeam_Spectator)
	{
		if (oldTeam == L4DTeam_Unassigned)
			g_iSuppressBlockedJoinWarningsLeft[client] = AUTO_ASSIGN_WARNING_SUPPRESS_ATTEMPTS;
		return;
	}

	if (oldTeam != L4DTeam_Unassigned && !ClientBelongsToTeamList(client, team))
		NotifyBlockedTeamJoin(client, team, oldTeam);
}

void ScheduleFix(float delay = 0.1)
{
	if (g_hFixTimer == null)
		g_hFixTimer = CreateTimer(delay, FixTeam_Timer, _, TIMER_FLAG_NO_MAPCHANGE);
}

Action FixTeam_Timer(Handle timer)
{
	g_hFixTimer = null;
	if (g_Phase == Transition_Waiting && !L4D_HasMapStarted())
	{
		ScheduleFix(0.5);
		return Plugin_Stop;
	}

	if ((g_Phase != Transition_Waiting && g_Phase != Transition_Organizing) || !CanOrganize())
	{
		CancelTransition();
		return Plugin_Stop;
	}

	if (g_Phase == Transition_Waiting)
	{
		if (NumberOfPlayersInTheTeam(L4DTeam_Survivor) + NumberOfPlayersInTheTeam(L4DTeam_Infected) == 0)
		{
			ScheduleFix(1.0);
			return Plugin_Stop;
		}

		g_Phase = Transition_Organizing;
		Call_StartForward(g_fwdOrganizationStart);
		Call_Finish();
	}

	g_bApplying = true;
	FixTeams();
	g_bApplying = false;
	return Plugin_Stop;
}

Action Deadline_Timer(Handle timer)
{
	g_hDeadline = null;
	DebugPrintAll("Transition deadline reached");
	FinishTransition();
	return Plugin_Stop;
}

void FinishTransition()
{
	if (!MustFixTheTeams())
	{
		CancelTransition();
		return;
	}

	if (g_cvAnnouncer.BoolValue)
	{
		PrintMissingPlayersToAll();
		CPrintToChatAll("%t %t", "Tag", "TeamsOrganizationFinished");
	}

	StopOrganization(Transition_Finishing);
	if (g_Phase != Transition_Finishing)
		return;

	if (!CanOrganize())
	{
		CancelTransition();
		return;
	}

	// Autofill needs the previous roster to identify absences and reserved players.
	NotifySafeToMovePlayers();
	if (g_Phase == Transition_Finishing)
	{
		NormalizeSavedTeamsToActualRosters();
		g_Phase = Transition_Idle;
	}
}

void SaveTeams()
{
	L4DTeam winnerTeam;
	L4DTeam loserTeam;
	GetSavedTeamTargets(winnerTeam, loserTeam);
	DebugPrintAll("SaveTeams -> winner=%d loser=%d secondHalf=%d", view_as<int>(winnerTeam), view_as<int>(loserTeam), InSecondHalfOfRound());

	winners.Capture(winnerTeam);
	losers.Capture(loserTeam);
	SanitizeSavedTeams();
	DebugPrintAll("SaveTeams -> winners=%d losers=%d", winners.Length, losers.Length);
}

void FixTeams()
{
	if (!MustFixTheTeams())
		return;

	DebugPrintAll("FixTeams -> starting winners=%d losers=%d", winners.Length, losers.Length);

	L4DTeam winnerTeam;
	L4DTeam losersTeam;
	GetSavedTeamTargets(winnerTeam, losersTeam);
	DebugPrintAll("FixTeams -> current winner=%d loser=%d", view_as<int>(winnerTeam), view_as<int>(losersTeam));

	SanitizeSavedTeams();

	bool movedWinners = winners.MoveNonMembersToSpectator(winnerTeam);
	bool movedLosers = losers.MoveNonMembersToSpectator(losersTeam);
	if (movedWinners || movedLosers)
	{
		// Let the engine finish creating replacement bots before any takeover.
		if (MustFixTheTeams())
			ScheduleFix();
		return;
	}

	winners.MoveSpectatorsToTeam(winnerTeam);
	losers.MoveSpectatorsToTeam(losersTeam);

	bool winnersInCorrectTeam = winners.IsEveryoneInTeam(winnerTeam);
	bool losersInCorrectTeam  = losers.IsEveryoneInTeam(losersTeam);
	DebugPrintAll("FixTeams -> winnersOk=%d losersOk=%d winnerCount=%d loserCount=%d", winnersInCorrectTeam, losersInCorrectTeam, NumberOfPlayersInTheTeam(winnerTeam), NumberOfPlayersInTheTeam(losersTeam));

	if (!winnersInCorrectTeam || !losersInCorrectTeam)
	{
		DebugPrintAll("FixTeams -> still pending");
		return;
	}

	bool winnersWithinLimit = EnforceTeamLimit(winnerTeam);
	bool losersWithinLimit  = EnforceTeamLimit(losersTeam);
	if (!winnersWithinLimit || !losersWithinLimit)
	{
		DebugPrintAll("FixTeams -> overflow corrected winnerWithinLimit=%d loserWithinLimit=%d", winnersWithinLimit, losersWithinLimit);
		return;
	}

	FinishTransition();
}

void NotifyBlockedTeamJoin(int client, L4DTeam team, L4DTeam oldTeam)
{
	DebugPrintAll("BlockedJoin -> client=%N requested=%d oldteam=%d saved=%d", client, view_as<int>(team), view_as<int>(oldTeam), winners.ContainsClient(client) || losers.ContainsClient(client));
	Call_StartForward(g_fwdBlockedJoin);
	Call_PushCell(client);
	Call_PushCell(view_as<int>(team));
	Call_PushCell(view_as<int>(oldTeam));
	Call_Finish();

	bool isSuppressedByAutoAssign = IsBlockedJoinWarningSuppressed(client);
	bool shouldAnnounce = g_cvAnnouncer.BoolValue && !isSuppressedByAutoAssign;
	if (isSuppressedByAutoAssign)
		DebugPrintAll("BlockedJoin -> warning suppressed for %N due auto-assign chain", client);

	if (!shouldAnnounce || !MustFixTheTeams() || !IsRealClientInGame(client))
		return;

	CPrintToChat(client, "%t %t", "Tag", "WrongTeamDuringOrganization");
	PrintMissingPlayers(client, team, false);
}

bool ClientBelongsToTeamList(int client, L4DTeam team)
{
	TeamSnapshot snapshot = GetSnapshotForTeam(team);
	return snapshot != view_as<TeamSnapshot>(null) && snapshot.ContainsClient(client);
}

L4DTeam GetWinnerTeam()
{
	return SurvivorsAreWinning() ? L4DTeam_Survivor : L4DTeam_Infected;
}

int FindClientByAccountID(int accountId)
{
	if (accountId <= 0)
		return 0;

	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientInGame(client) || IsFakeClient(client))
			continue;

		if (GetSteamAccountID(client) == accountId)
		{
			DebugPrintAll("FindClientByAccountID -> account=%d client=%N", accountId, client);
			return client;
		}
	}

	DebugPrintAll("FindClientByAccountID -> account=%d missing", accountId);
	return 0;
}

void SaveClientName(int client)
{
	int accountId = GetSteamAccountID(client);
	if (accountId <= 0)
		return;

	char key[16];
	char name[MAX_NAME_LENGTH];
	IntToString(accountId, key, sizeof(key));
	GetClientName(client, name, sizeof(name));
	g_smSavedPlayerNames.SetString(key, name);
	DebugPrintAll("SaveClientName -> client=%N account=%d", client, accountId);
}

bool GetSavedPlayerName(int accountId, char[] buffer, int maxlen)
{
	char key[16];
	IntToString(accountId, key, sizeof(key));
	return g_smSavedPlayerNames.GetString(key, buffer, maxlen);
}

void PrintMissingPlayersToAll()
{
	L4DTeam winnerTeam;
	L4DTeam loserTeam;
	GetSavedTeamTargets(winnerTeam, loserTeam);
	PrintMissingPlayers(0, winnerTeam, true);
	PrintMissingPlayers(0, loserTeam, true);
}

bool BuildMissingPlayersList(TeamSnapshot snapshot, L4DTeam team, char[] buffer, int maxlen)
{
	return snapshot != view_as<TeamSnapshot>(null) && snapshot.BuildMissingPlayersList(team, buffer, maxlen);
}

void PrintMissingPlayers(int client, L4DTeam team, bool toAll)
{
	TeamSnapshot snapshot = GetSnapshotForTeam(team);
	if (snapshot == view_as<TeamSnapshot>(null))
		return;

	char missingNames[192];
	if (!BuildMissingPlayersList(snapshot, team, missingNames, sizeof(missingNames)))
		return;

	char phrase[48];
	if (toAll)
		strcopy(phrase, sizeof(phrase), team == L4DTeam_Survivor ? "MissingSurvivorsAfterOrganization" : "MissingInfectedAfterOrganization");
	else
		strcopy(phrase, sizeof(phrase), team == L4DTeam_Survivor ? "WaitingForSurvivorsList" : "WaitingForInfectedList");

	if (toAll)
		CPrintToChatAll("%t %t", "Tag", phrase, missingNames);
	else if (client > 0)
		CPrintToChat(client, "%t %t", "Tag", phrase, missingNames);
}

void NotifySafeToMovePlayers()
{
	int count = BuildAbandonedPlayersCache();
	DebugPrintAll("NotifySafeToMovePlayers -> count=%d", count);
	Call_StartForward(g_fwdSafeToMovePlayers);
	Call_PushCell(count);
	Call_Finish();
}

int BuildAbandonedPlayersCache()
{
	ClearAbandonedPlayersCache();
	CacheAbandonedPlayersFromSavedTeams();
	DebugPrintAll("BuildAbandonedPlayersCache -> count=%d", g_aAbandonedAccountIds.Length);
	return g_aAbandonedAccountIds.Length;
}

void CacheAbandonedPlayersFromSavedTeams()
{
	L4DTeam winnerTeam;
	L4DTeam loserTeam;
	GetSavedTeamTargets(winnerTeam, loserTeam);
	CacheAbandonedPlayersFromSnapshot(winners, winnerTeam);
	CacheAbandonedPlayersFromSnapshot(losers, loserTeam);
}

void CacheAbandonedPlayersFromSnapshot(TeamSnapshot snapshot, L4DTeam team)
{
	if (snapshot != view_as<TeamSnapshot>(null))
		snapshot.CacheAbandonedPlayers(team);
}

void ClearAbandonedPlayersCache()
{
	DebugPrintAll("ClearAbandonedPlayersCache -> ids=%d teams=%d names=%d", g_aAbandonedAccountIds.Length, g_aAbandonedTeams.Length, g_aAbandonedNames.Length);
	g_aAbandonedAccountIds.Clear();
	g_aAbandonedTeams.Clear();
	g_aAbandonedNames.Clear();
}

L4DTeam GetLoserTeam()
{
	return SurvivorsAreWinning() ? L4DTeam_Infected : L4DTeam_Survivor;
}

void GetSavedTeamTargets(L4DTeam &winnerTeam, L4DTeam &loserTeam)
{
	winnerTeam = GetWinnerTeam();
	loserTeam  = GetLoserTeam();
}

TeamSnapshot GetSnapshotForTeam(L4DTeam team)
{
	if (team == GetWinnerTeam())
		return winners;

	if (team == GetLoserTeam())
		return losers;

	return view_as<TeamSnapshot>(null);
}

bool SurvivorsAreWinning()
{
	int flipped		  = GameRules_GetProp("m_bAreTeamsFlipped");

	int survivorIndex = flipped ? 1 : 0;
	int infectedIndex = flipped ? 0 : 1;

	int survivorScore = L4D2Direct_GetVSCampaignScore(survivorIndex);
	int infectedScore = L4D2Direct_GetVSCampaignScore(infectedIndex);

	return survivorScore >= infectedScore;
}

bool CanOrganize()
{
	return g_cvEnabled.BoolValue && L4D_HasMapStarted() && L4D_IsVersusMode()
		&& !InSecondHalfOfRound() && !IsNewGame() && !L4D_HasAnySurvivorLeftSafeArea();
}

bool MustFixTheTeams()
{
	return g_Phase == Transition_Organizing && CanOrganize() && !TeamsDataIsEmpty();
}

void StopOrganization(TransitionPhase next)
{
	delete g_hFixTimer;
	delete g_hDeadline;
	bool wasActive = g_Phase == Transition_Organizing;
	if (g_Phase != Transition_Idle)
		DebugPrintAll("StopOrganization -> phase=%d next=%d", g_Phase, next);
	g_Phase = next;
	if (wasActive)
	{
		Call_StartForward(g_fwdOrganizationEnd);
		Call_Finish();
	}
}

void CancelTransition()
{
	StopOrganization(Transition_Idle);
	ClearTeamsData();
}

void ClearTeamsData()
{
	DebugPrintAll("ClearTeamsData -> winners=%d losers=%d", winners.Length, losers.Length);
	winners.Clear();
	losers.Clear();
	g_smSavedPlayerNames.Clear();
	ClearAbandonedPlayersCache();
	ResetBlockedJoinWarningSuppression();
}

void ResetBlockedJoinWarningSuppression()
{
	for (int client = 1; client <= MaxClients; client++)
		g_iSuppressBlockedJoinWarningsLeft[client] = 0;
}

bool IsBlockedJoinWarningSuppressed(int client)
{
	if (client <= 0 || client > MaxClients)
		return false;

	if (g_iSuppressBlockedJoinWarningsLeft[client] <= 0)
		return false;

	g_iSuppressBlockedJoinWarningsLeft[client]--;
	return true;
}

bool TeamsDataIsEmpty()
{
	return winners.Length == 0 && losers.Length == 0;
}

bool IsNewGame()
{
	int teamAScore = L4D2Direct_GetVSCampaignScore(0);
	int teamBScore = L4D2Direct_GetVSCampaignScore(1);

	return teamAScore == 0 && teamBScore == 0;
}

bool InSecondHalfOfRound()
{
	return view_as<bool>(GameRules_GetProp("m_bInSecondHalfOfRound"));
}

void DebugVerifyTeamNextFrame(int client, L4DTeam expectedTeam, const char[] source)
{
	if (!g_cvDebug.BoolValue || client <= 0 || client > MaxClients)
		return;

	DataPack pack = new DataPack();
	pack.WriteCell(GetClientUserId(client));
	pack.WriteCell(view_as<int>(expectedTeam));
	pack.WriteString(source);
	RequestFrame(DebugVerifyTeamNextFrame_Frame, pack);
}

void DebugVerifyTeamNextFrame_Frame(DataPack pack)
{
	pack.Reset();

	int		userId		 = pack.ReadCell();
	L4DTeam expectedTeam = view_as<L4DTeam>(pack.ReadCell());
	char	source[32];
	pack.ReadString(source, sizeof(source));
	delete pack;

	int client = GetClientOfUserId(userId);
	if (client <= 0 || !IsClientInGame(client))
	{
		DebugPrintAll("VerifyTeamNextFrame -> source=%s userid=%d missing", source, userId);
		return;
	}

	DebugPrintAll("VerifyTeamNextFrame -> source=%s client=%N expected=%d actual=%d", source, client, view_as<int>(expectedTeam), view_as<int>(L4D_GetClientTeam(client)));
}

void MovePlayerToTeam(int client, L4DTeam team)
{
	if (!MustFixTheTeams() || !IsRealClientInGame(client) || IsClientInKickQueue(client))
	{
		DebugPrintAll("MovePlayerToTeam -> skipped invalid client=%d target=%d", client, view_as<int>(team));
		return;
	}

	// No need to check multiple times if we're trying to move a player to a possibly full team.
	if (team != L4DTeam_Spectator && NumberOfPlayersInTheTeam(team) >= TeamSize(team))
	{
		DebugPrintAll("MovePlayerToTeam -> skipped full client=%N current=%d target=%d", client, view_as<int>(L4D_GetClientTeam(client)), view_as<int>(team));
		return;
	}

	DebugPrintAll("MovePlayerToTeam -> client=%N current=%d target=%d", client, view_as<int>(L4D_GetClientTeam(client)), view_as<int>(team));

	if (team == L4DTeam_Survivor)
	{
		bool hasSurvivorBots;
		int bot = FindFreeSurvivorBot(hasSurvivorBots);
		if (bot == 0)
		{
			if (hasSurvivorBots)
			{
				DebugPrintAll("MovePlayerToTeam -> all survivor bots reserved, leaving %N in current team", client);
				return;
			}

			FakeClientCommand(client, "jointeam 2");
			DebugPrintAll("MovePlayerToTeam -> jointeam 2 no bot for %N", client);
			return;
		}

		int userId = GetClientUserId(client);
		int botUserId = GetClientUserId(bot);
		L4DTeam previousTeam = L4D_GetClientTeam(client);
		ChangeClientTeam(client, view_as<int>(L4DTeam_Unassigned));

		client = GetClientOfUserId(userId);
		if (!MustFixTheTeams() || !IsRealClientInGame(client) || L4D_GetClientTeam(client) != L4DTeam_Unassigned)
			return;

		// Team-change callbacks can remove the bot or reserve it for another player.
		bot = GetClientOfUserId(botUserId);
		if (IsSurvivorBot(bot) && !IsClientInKickQueue(bot) && L4D_GetIdlePlayerOfBot(bot) <= 0
			&& L4D_SetHumanSpec(bot, client) && MustFixTheTeams() && L4D_TakeOverBot(client))
		{
			DebugPrintAll("MovePlayerToTeam -> userid=%d took over survivor bot userid=%d", userId, botUserId);
			return;
		}

		DebugPrintAll("MovePlayerToTeam -> takeover failed or bot no longer available, userid=%d bot userid=%d", userId, botUserId);
		client = GetClientOfUserId(userId);
		if (MustFixTheTeams() && IsRealClientInGame(client) && L4D_GetClientTeam(client) == L4DTeam_Unassigned)
			ChangeClientTeam(client, view_as<int>(previousTeam));
		return;
	}

	switch (team)
	{
		case L4DTeam_Spectator:
		{
			L4D_ChangeClientTeam(client, L4DTeam_Spectator);
			DebugPrintAll("MovePlayerToTeam -> moved %N to spectator", client);
			return;
		}

		case L4DTeam_Infected:
		{
			L4D_ChangeClientTeam(client, L4DTeam_Infected);
			DebugPrintAll("MovePlayerToTeam -> moved %N to infected", client);
			return;
		}
	}
}

bool IsSurvivorBot(int client)
{
	return client > 0 && IsClientInGame(client) && IsFakeClient(client) && L4D_GetClientTeam(client) == L4DTeam_Survivor;
}

int FindFreeSurvivorBot(bool &hasSurvivorBots)
{
	hasSurvivorBots = false;
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsSurvivorBot(client))
			continue;

		hasSurvivorBots = true;
		if (!IsClientInKickQueue(client) && L4D_GetIdlePlayerOfBot(client) <= 0)
			return client;
	}

	return 0;
}

int NumberOfPlayersInTheTeam(L4DTeam team)
{
	int count = 0;

	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientInGame(client) || IsFakeClient(client) || L4D_GetClientTeam(client) != team)
			continue;

		count++;
	}

	DebugPrintAll("NumberOfPlayersInTheTeam -> team=%d count=%d", view_as<int>(team), count);
	return count;
}

int TeamSize(L4DTeam team)
{
	switch (team)
	{
		case L4DTeam_Survivor:
			return g_cvSurvivorLimit != null ? g_cvSurvivorLimit.IntValue : 4;
		case L4DTeam_Infected:
			return g_cvInfectedLimit != null ? g_cvInfectedLimit.IntValue : 4;
	}

	return MaxClients;
}

void SanitizeSavedTeams()
{
	L4DTeam winnerTeam;
	L4DTeam loserTeam;
	GetSavedTeamTargets(winnerTeam, loserTeam);
	SanitizeSnapshotForTeam(winners, winnerTeam);
	SanitizeSnapshotForTeam(losers, loserTeam);
}

void SanitizeSnapshotForTeam(TeamSnapshot snapshot, L4DTeam team)
{
	if (snapshot == view_as<TeamSnapshot>(null))
		return;

	int teamLimit = TeamSize(team);
	if (teamLimit < 1)
		return;

	while (snapshot.Length > teamLimit)
	{
		int indexToRemove = SelectSnapshotRemovalIndex(snapshot, team);
		int accountId = snapshot.Get(indexToRemove);
		char playerName[MAX_NAME_LENGTH];
		if (!GetSavedPlayerName(accountId, playerName, sizeof(playerName)))
			Format(playerName, sizeof(playerName), "ID %d", accountId);

		DebugPrintAll("SanitizeSnapshot -> team=%d limit=%d removing=%s account=%d index=%d", view_as<int>(team), teamLimit, playerName, accountId, indexToRemove);
		snapshot.Erase(indexToRemove);
	}
}

int SelectSnapshotRemovalIndex(TeamSnapshot snapshot, L4DTeam team)
{
	int fallbackIndex = snapshot.Length - 1;

	for (int i = snapshot.Length - 1; i >= 0; i--)
	{
		int client = FindClientByAccountID(snapshot.Get(i));
		if (client <= 0 || !IsClientInGame(client) || IsFakeClient(client))
			return i;
	}

	for (int i = snapshot.Length - 1; i >= 0; i--)
	{
		int client = FindClientByAccountID(snapshot.Get(i));
		if (client <= 0 || L4D_GetClientTeam(client) != team)
			return i;
	}

	return fallbackIndex;
}

void NormalizeSavedTeamsToActualRosters()
{
	L4DTeam winnerTeam;
	L4DTeam loserTeam;
	GetSavedTeamTargets(winnerTeam, loserTeam);
	NormalizeSnapshotToActualTeam(winners, winnerTeam);
	NormalizeSnapshotToActualTeam(losers, loserTeam);
}

void NormalizeSnapshotToActualTeam(TeamSnapshot snapshot, L4DTeam team)
{
	if (snapshot != view_as<TeamSnapshot>(null))
		snapshot.NormalizeToActualTeam(team);
}

bool EnforceTeamLimit(L4DTeam team)
{
	int teamLimit = TeamSize(team);
	int teamCount = NumberOfPlayersInTheTeam(team);
	if (team == L4DTeam_Spectator || teamLimit < 1 || teamCount <= teamLimit)
		return true;

	DebugPrintAll("EnforceTeamLimit -> team=%d count=%d limit=%d", view_as<int>(team), teamCount, teamLimit);

	TeamSnapshot snapshot = GetSnapshotForTeam(team);

	for (int client = MaxClients; client >= 1 && teamCount > teamLimit; client--)
	{
		if (!IsClientInGame(client) || IsFakeClient(client) || L4D_GetClientTeam(client) != team)
			continue;

		bool isExpectedMember = snapshot != view_as<TeamSnapshot>(null) && snapshot.ContainsClient(client);
		if (isExpectedMember)
			continue;

		ForcePlayerToSpectator(client, "EnforceTeamLimitUnexpected");
		teamCount = NumberOfPlayersInTheTeam(team);
	}

	for (int client = MaxClients; client >= 1 && teamCount > teamLimit; client--)
	{
		if (!IsClientInGame(client) || IsFakeClient(client) || L4D_GetClientTeam(client) != team)
			continue;

		ForcePlayerToSpectator(client, "EnforceTeamLimitOverflow");
		teamCount = NumberOfPlayersInTheTeam(team);
	}

	teamCount = NumberOfPlayersInTheTeam(team);
	return teamCount <= teamLimit;
}

void ForcePlayerToSpectator(int client, const char[] source)
{
	DebugPrintAll("%s -> moving %N from=%d to=%d", source, client, view_as<int>(L4D_GetClientTeam(client)), view_as<int>(L4DTeam_Spectator));
	MovePlayerToTeam(client, L4DTeam_Spectator);
	DebugVerifyTeamNextFrame(client, L4DTeam_Spectator, source);
}

void DebugPrintAll(const char[] format, any...)
{
	if (!g_cvDebug.BoolValue)
		return;

	char message[192];
	VFormat(message, sizeof(message), format, 2);
	LogMessage("[ShuffleDebug] %s", message);
}

int Native_IsOrganizationActive(Handle plugin, int numParams)
{
	return MustFixTheTeams();
}

int Native_HasSavedTeam(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if (!IsRealClientInGame(client))
		return false;

	return winners.ContainsClient(client) || losers.ContainsClient(client);
}

int Native_GetSavedTeam(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if (!IsRealClientInGame(client))
		return view_as<int>(L4DTeam_Unassigned);

	if (winners.ContainsClient(client))
		return view_as<int>(GetWinnerTeam());

	if (!losers.ContainsClient(client))
		return view_as<int>(L4DTeam_Unassigned);

	return view_as<int>(GetLoserTeam());
}

int Native_IsClientBlocked(Handle plugin, int numParams)
{
	int		client = GetNativeCell(1);
	L4DTeam team   = view_as<L4DTeam>(GetNativeCell(2));

	if (!IsRealClientInGame(client))
		return false;

	if (!MustFixTheTeams())
		return false;

	if (team == L4DTeam_Unassigned || team == L4DTeam_Spectator)
		return false;

	return !ClientBelongsToTeamList(client, team);
}

int Native_GetAbandonedPlayerCount(Handle plugin, int numParams)
{
	return g_aAbandonedAccountIds.Length;
}

int Native_FillAbandonedPlayers(Handle plugin, int numParams)
{
	KeyValues kv = view_as<KeyValues>(GetNativeCell(1));
	if (kv == null)
		return ThrowNativeError(SP_ERROR_NATIVE, "KeyValues handle cannot be null");

	int abandonedCount = g_aAbandonedAccountIds.Length;
	kv.Rewind();
	kv.DeleteKey("abandoned_players");
	kv.JumpToKey("abandoned_players", true);
	kv.SetNum("count", abandonedCount);

	char indexKey[12];
	char playerName[MAX_NAME_LENGTH];

	for (int i = 0; i < abandonedCount; i++)
	{
		IntToString(i, indexKey, sizeof(indexKey));
		kv.JumpToKey(indexKey, true);
		kv.SetNum("account_id", g_aAbandonedAccountIds.Get(i));
		kv.SetNum("expected_team", g_aAbandonedTeams.Get(i));
		g_aAbandonedNames.GetString(i, playerName, sizeof(playerName));
		kv.SetString("name", playerName);
		kv.GoBack();
	}

	kv.GoBack();
	kv.Rewind();
	return abandonedCount;
}

bool IsRealClientInGame(int client)
{
	return client > 0 && client <= MaxClients && IsClientInGame(client) && !IsFakeClient(client);
}
