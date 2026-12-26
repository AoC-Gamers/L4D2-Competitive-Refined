#if defined _readyup_panel_included
 #endinput
#endif
#define _readyup_panel_included

static Footer
	cmdFooter;

static int
	curCmd;

static const char
	hintPhrase[2][] = {"HintUnready", "HintReady"},
	readySymbol[2][] = {"☐", "☑"},
	teamReadySymbol[2][] = {" [X]", " [√]"};

void InitPanel()
{
	if (cmdFooter == null)
	{
		cmdFooter = new Footer();
		cmdFooter.Add("->1. !ready|!r / !unready|!nr");
		cmdFooter.Add("->2. !slots #");
		cmdFooter.Add("ReadyBossHint");
		cmdFooter.Add("->4. !match / !rmatch");
		cmdFooter.Add("->5. !show / !hide");
		cmdFooter.Add("ReadyScoresHint");
		cmdFooter.Add("->7. !lerps");
		cmdFooter.Add("->8. !secondary");
		cmdFooter.Add("->9. !forcestart / !fs");
	}

	curCmd = 0;
	CreateTimer(1.0, MenuRefresh_Timer, _, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
	CreateTimer(4.0, MenuCmd_Timer, _, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
}

int DummyHandler(Handle menu, MenuAction action, int param1, int param2) { return 1; }

Action MenuRefresh_Timer(Handle timer)
{
	if (inReadyUp)
	{
		UpdatePanel();
		return Plugin_Continue;
	}
	return Plugin_Stop;
}

Action MenuCmd_Timer(Handle timer)
{
	if (inReadyUp)
	{
		if (cmdFooter.Length)
		{
			curCmd = (curCmd + 1) % cmdFooter.Length;
		}
		return Plugin_Continue;
	}
	return Plugin_Stop;
}

static int GetPanelMaxPlayers()
{
	ConVar matchLimit = FindConVar("mv_maxplayers");
	int maxPlayers = matchLimit != null ? matchLimit.IntValue : -1;
	if (maxPlayers > 0)
		return maxPlayers;

	ConVar serverLimit = FindConVar("sv_maxplayers");
	maxPlayers = serverLimit != null ? serverLimit.IntValue : -1;
	return maxPlayers > 0 ? maxPlayers : GetMaxHumanPlayers();
}

void UpdatePanel()
{
	char survivorBuffer[400] = "";
	char infectedBuffer[400] = "";
	char casterBuffer[300] = "";
	char specBuffer[200] = "";
	int playerCount = 0;
	int casterCount = 0;
	int specCount = 0;

	char ServerBuffer[384];
	char ServerName[192];
	char cfgName[32];

	char command[MAX_FOOTER_LEN];
	strcopy(command, sizeof(command), FooterGet(cmdFooter, curCmd));
	bool translateCommand = TranslationPhraseExists(command);

	int iPassTime = RoundToFloor(GetGameTime() - fStartTimestamp);

	bool isTeamReadyMode = readyUpMode == ReadyMode_TeamReady;
	int survivorReady = IsTeamReady(L4D2Team_Survivor);
	int infectedReady = IsTeamReady(L4D2Team_Infected);

	ReadyUp_GetPanelServerName(l4d_ready_server_cvar, ServerName, sizeof(ServerName));

	l4d_ready_cfg_name.GetString(cfgName, sizeof(cfgName));
	int maxPlayers = GetPanelMaxPlayers();
	int seriousPlayers = GetSeriousClientCount();
	char nameBuf[64];

	for (int client = 1; client <= MaxClients; client++)
	{
		if (IsClientInGame(client) && !IsFakeClient(client))
		{
			++playerCount;
			GetClientFixedName(client, nameBuf, sizeof(nameBuf));

			if (IsPlayer(client))
			{
				bool type = (GetClientTeam(client) == L4D2Team_Survivor);
				int isReady = view_as<int>(IsPlayerReady(client));

				switch (readyUpMode)
				{
					case ReadyMode_PlayerReady:
					{
						if (!inLiveCountdown && !l4d_ready_autoready.BoolValue) PrintHintText(client, "%t", hintPhrase[isReady]);
						Format(nameBuf, sizeof(nameBuf), "%s %s%s\n", readySymbol[isReady], nameBuf, IsPlayerAfk(client) ? " [AFK]" : "");
					}
					case ReadyMode_AutoStart:
					{
						Format(nameBuf, sizeof(nameBuf), "%s\n", nameBuf);
					}
					case ReadyMode_TeamReady:
					{
						if (!inLiveCountdown && !l4d_ready_autoready.BoolValue) PrintHintText(client, "%t", hintPhrase[type ? survivorReady : infectedReady]);
						Format(nameBuf, sizeof(nameBuf), "%s%s\n", nameBuf, IsPlayerAfk(client) ? " [AFK]" : "");
					}
				}
				type ? StrCat(survivorBuffer, sizeof(survivorBuffer), nameBuf) : StrCat(infectedBuffer, sizeof(infectedBuffer), nameBuf);
			}
			else
			{
				++specCount;
				int accountId = g_Runtime.hasCasterSystem ? GetSteamAccountID(client) : 0;
				if (g_Runtime.hasCasterSystem && accountId > 0 && bCaster(accountId, CasterSystemAction_Get))
				{
					++casterCount;
					Format(nameBuf, sizeof(nameBuf), "%s\n", nameBuf);
					StrCat(casterBuffer, sizeof(casterBuffer), nameBuf);
				}
				else
				{
					if (playerCount <= l4d_ready_max_players.IntValue)
					{
						Format(nameBuf, sizeof(nameBuf), "%s\n", nameBuf);
						StrCat(specBuffer, sizeof(specBuffer), nameBuf);
					}
				}
			}
		}
	}

	ReplaceString(survivorBuffer, sizeof(survivorBuffer), "#", "_");
	ReplaceString(infectedBuffer, sizeof(infectedBuffer), "#", "_");
	ReplaceString(casterBuffer, sizeof(casterBuffer), "#", "_");
	ReplaceString(specBuffer, sizeof(specBuffer), "#", "_");

	int languages = GetLanguageCount();
	Panel[] panels = new Panel[languages];
	bool builtinVote = BuiltinVote_IsVoteInProgress();
	bool gameVote = Game_IsVoteInProgress();
	int voteTeam = gameVote ? Game_GetVoteTeam() : 0;
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientInGame(client) || IsFakeClient(client) || IsPlayerHiddenPanel(client))
			continue;
		if (builtinVote && IsClientInBuiltinVotePool(client))
			continue;
		if (gameVote && (voteTeam == -1 || voteTeam == GetClientTeam(client)))
			continue;

		switch (GetClientMenu(client))
		{
			case MenuSource_External, MenuSource_Normal: continue;
		}

		int language = GetClientLanguage(client);
		if (panels[language] == null)
		{
			Panel menuPanel = new Panel();
			panels[language] = menuPanel;

			if (maxPlayers > 0)
				FormatEx(ServerBuffer, sizeof(ServerBuffer), "%T", "ReadySlots", client, ServerName, seriousPlayers, maxPlayers, cfgName);
			else
				FormatEx(ServerBuffer, sizeof(ServerBuffer), "%T", "ReadyPlayers", client, ServerName, seriousPlayers, cfgName);
			menuPanel.DrawText(ServerBuffer);

			FormatTime(ServerBuffer, sizeof(ServerBuffer), "%m/%d/%Y - %I:%M%p");
			Format(ServerBuffer, sizeof(ServerBuffer), "▸ %s (%02d:%02d)", ServerBuffer, iPassTime / 60, iPassTime % 60);
			menuPanel.DrawText(ServerBuffer);

			menuPanel.DrawText(" ");
			FormatEx(ServerBuffer, sizeof(ServerBuffer), "%T", "ReadyCommands", client);
			menuPanel.DrawText(ServerBuffer);
			if (translateCommand)
			{
				FormatEx(ServerBuffer, sizeof(ServerBuffer), "%T", command, client);
				menuPanel.DrawText(ServerBuffer);
			}
			else
			{
				menuPanel.DrawText(command);
			}
			menuPanel.DrawText(" ");

			int textCount = 0;

			if (survivorBuffer[0])
			{
				FormatEx(nameBuf, sizeof(nameBuf), "%T", "ReadySurvivors", client, ++textCount, isTeamReadyMode ? teamReadySymbol[survivorReady] : "");
				menuPanel.DrawText(nameBuf);
				menuPanel.DrawText(survivorBuffer);
			}

			if (infectedBuffer[0])
			{
				FormatEx(nameBuf, sizeof(nameBuf), "%T", "ReadyInfected", client, ++textCount, isTeamReadyMode ? teamReadySymbol[infectedReady] : "");
				menuPanel.DrawText(nameBuf);
				menuPanel.DrawText(infectedBuffer);
			}

			if (specCount && textCount) menuPanel.DrawText(" ");

			if (casterBuffer[0])
			{
				FormatEx(nameBuf, sizeof(nameBuf), "%T", casterCount > 1 ? "ReadyCasters" : "ReadyCaster", client, ++textCount);
				menuPanel.DrawText(nameBuf);
				menuPanel.DrawText(casterBuffer);
			}

			if (specBuffer[0])
			{
				FormatEx(nameBuf, sizeof(nameBuf), "%T", specCount - casterCount > 1 ? "ReadySpectators" : "ReadySpectator", client, ++textCount);
				menuPanel.DrawText(nameBuf);

				if (playerCount > l4d_ready_max_players.IntValue && specCount - casterCount > 1)
				{
					FormatEx(nameBuf, sizeof(nameBuf), "%T", "ManySpectators", client, specCount - casterCount);
					menuPanel.DrawText(nameBuf);
				}
				else
					menuPanel.DrawText(specBuffer);
			}

			if (nativeFooter.Length)
			{
				menuPanel.DrawText(" ");
				for (int i = 0; i < nativeFooter.Length; i++)
				{
					menuPanel.DrawText(FooterGet(nativeFooter, i));
				}
			}
		}
		panels[language].Send(client, DummyHandler, 1);
	}

	for (int i = 0; i < languages; i++)
		delete panels[i];
}
