#if defined _l4d2_player_stats_modules_tank_included
	#endinput
#endif
#define _l4d2_player_stats_modules_tank_included

void Detect_OnClientDisconnect(int client)
{
	Damage_AdvanceTankVictimLife(client, GetClientUserId(client), "client_disconnect");
	int index = Detect_FindActiveTankSessionIndex(client);
	if (index != -1 && g_Round.tankSessions[index].currentControllerClient == client)
	{
		Detect_CloseTankControl(index);
	}
}

void Detect_FinalizeActiveTankSessions()
{
	for (int sessionIndex = 0; sessionIndex < g_Round.tankSessionCount; sessionIndex++)
	{
		if (!g_Round.tankSessions[sessionIndex].active)
		{
			continue;
		}

		Detect_EndTankSession(sessionIndex);
	}
}

int Detect_FindActiveTankSessionIndex(int client)
{
	if (!IsValidClient(client))
	{
		return -1;
	}

	int userid = GetClientUserId(client);
	for (int i = g_Round.tankSessionCount - 1; i >= 0; i--)
	{
		if (g_Round.tankSessions[i].active && (g_Round.tankSessions[i].currentControllerClient == client
			|| g_Round.tankSessions[i].replacementUserid == userid))
		{
			return i;
		}
	}
	return -1;
}

int Detect_AllocateTankSession()
{
	if (g_Round.tankSessionCount >= L4D2_PLAYER_STATS_MAX_TANK_SESSIONS)
	{
		return -1;
	}

	int index = g_Round.tankSessionCount++;
	g_Round.tankSessions[index].Reset();
	g_Round.tankSessions[index].active = true;
	g_Round.tankSessions[index].sessionId = index + 1;
	g_Round.tankSessions[index].startedAt = GetGameTime();
	return index;
}

int Detect_StartTankSession(int client)
{
	if (!IsValidTank(client))
	{
		return -1;
	}

	int index = Detect_FindActiveTankSessionIndex(client);
	if (index == -1)
	{
		// A disconnect can leave the session without a controller until tank_spawn.
		for (int i = g_Round.tankSessionCount - 1; i >= 0; i--)
		{
			int previous = g_Round.tankSessions[i].currentControllerClient;
			if (g_Round.tankSessions[i].active && g_Round.tankSessions[i].replacementUserid == 0
				&& (!IsValidTank(previous) || !IsPlayerAlive(previous)))
			{
				index = i;
				break;
			}
		}
	}
	if (index == -1)
	{
		index = Detect_AllocateTankSession();
	}
	if (index != -1)
	{
		Detect_SyncTankController(index, client);
	}
	return index;
}

// Left 4 DHooks reports the intended receiver before the engine changes classes.
// A direct pass can skip tank_spawn. Confirm it after the replacement returns.
void Detect_ExpectTankReplacement(int previous, int receiver)
{
	if (!Stats_IsRoundLive() || !Stats_IsTrackingEnabled() || !IsValidClient(receiver) || previous == receiver)
	{
		return;
	}
	int index = Detect_FindActiveTankSessionIndex(previous);
	if (index == -1 || g_Round.tankSessions[index].currentControllerClient != previous)
	{
		return;
	}
	int userid = GetClientUserId(receiver);
	if (g_Round.tankSessions[index].replacementUserid == userid)
	{
		return;
	}
	g_Round.tankSessions[index].replacementUserid = userid;
	RequestFrame(Detect_ConfirmTankReplacement, userid);
}

void Detect_ConfirmTankReplacement(int userid)
{
	if (!Stats_IsRoundLive() || !Stats_IsTrackingEnabled())
	{
		return;
	}
	int receiver = GetClientOfUserId(userid);
	for (int i = 0; i < g_Round.tankSessionCount; i++)
	{
		if (!g_Round.tankSessions[i].active || g_Round.tankSessions[i].replacementUserid != userid)
		{
			continue;
		}
		g_Round.tankSessions[i].replacementUserid = 0;
		if (IsValidTank(receiver) && IsPlayerAlive(receiver))
		{
			Detect_SyncTankController(i, receiver);
		}
	}
}

void Detect_EndTankSession(int index)
{
	if (index < 0 || index >= g_Round.tankSessionCount || !g_Round.tankSessions[index].active)
	{
		return;
	}
	Damage_InvalidateTankOperationsForSession(index, "session_closed");
	g_Round.tankSessions[index].endedAt = GetGameTime();
	Detect_CloseTankControl(index);
	g_Round.tankSessions[index].active = false;
	g_Round.tankSessions[index].skillsGeneration = Combat_HasTankDamageProvider() ? g_iPlayerSkillsGeneration + 1 : 0;
	g_Round.tankSessions[index].replacementUserid = 0;
}

void Detect_CloseTankControl(int index)
{
	int last = g_Round.tankSessions[index].controllerCount - 1;
	if (last >= 0 && g_Round.tankSessions[index].controllers[last].endedAt <= 0.0)
	{
		g_Round.tankSessions[index].controllers[last].endedAt = GetGameTime();
	}
	g_Round.tankSessions[index].currentControllerClient = 0;
}

void Detect_SyncTankController(int index, int client)
{
	int previous = g_Round.tankSessions[index].currentControllerClient;
	int count = g_Round.tankSessions[index].controllerCount;
	if (previous == client && count > 0)
	{
		return;
	}
	if (previous > 0)
	{
		Damage_InvalidateTankOperationsForClient(previous, "controller_changed");
		Detect_CloseTankControl(index);
	}

	// Preserve separate turns for A -> B -> A. Fold overflow into the last turn.
	int entry = L4D2Util_GetMin(count, L4D2_PLAYER_STATS_MAX_TANK_CONTROLLERS - 1);
	if (entry == count)
	{
		g_Round.tankSessions[index].controllerCount++;
	}
	g_Round.tankSessions[index].currentControllerClient = client;
	g_Round.tankSessions[index].replacementUserid = 0;
	g_Round.tankSessions[index].controllers[entry].active = true;
	g_Round.tankSessions[index].controllers[entry].userid = GetClientUserId(client);
	g_Round.tankSessions[index].controllers[entry].accountId = GetSteamAccountID(client);
	g_Round.tankSessions[index].controllers[entry].bot = IsFakeClient(client);
	g_Round.tankSessions[index].controllers[entry].startedAt = GetGameTime();
	g_Round.tankSessions[index].controllers[entry].endedAt = 0.0;
	GetClientName(client, g_Round.tankSessions[index].controllers[entry].name, MAX_NAME_LENGTH);
}

void Detect_RecordTankAttackCounts(int sessionIndex, int controllerIndex, const char[] weapon)
{
	if (sessionIndex < 0 || controllerIndex < 0)
	{
		return;
	}

	if (StrEqual(weapon, "tank_claw", false))
	{
		g_Round.tankSessions[sessionIndex].punches++;
		g_Round.tankSessions[sessionIndex].controllers[controllerIndex].punches++;
	}
	else if (StrEqual(weapon, "tank_rock", false))
	{
		g_Round.tankSessions[sessionIndex].rocks++;
		g_Round.tankSessions[sessionIndex].controllers[controllerIndex].rocks++;
	}
	else
	{
		g_Round.tankSessions[sessionIndex].hittables++;
		g_Round.tankSessions[sessionIndex].controllers[controllerIndex].hittables++;
	}
}

void Detect_RecordTankHurt(const StatsPlayerHurtObservation observation, StatsTraceContext traceContext)
{
	int attacker = observation.attackerClient;
	int victim = observation.victimClient;
	int sessionIndex = Detect_StartTankSession(attacker);
	if (sessionIndex == -1)
	{
		return;
	}

	int controllerIndex = g_Round.tankSessions[sessionIndex].controllerCount - 1;
	if (controllerIndex == -1)
	{
		return;
	}

	int operationIndex = -1;
	int damageId = 0;
	PlayerStatsTankDamageResolveResult resolve = Damage_ResolveTankTerminal(victim, observation.victimUserid, attacker, observation.attackerUserid, traceContext, operationIndex, damageId);
	Trace_TankDamageResolution(traceContext, "player_hurt", resolve, damageId);
	if (resolve == PlayerStatsTankDamageResolve_AlreadyApplied)
	{
		return;
	}
	if (resolve == PlayerStatsTankDamageResolve_Ambiguous || resolve == PlayerStatsTankDamageResolve_Stale)
	{
		Detect_RecordTankAttackCounts(sessionIndex, controllerIndex, observation.weapon);
		Stats_Debug(PlayerStatsDebug_Detect,
			"tank_damage_operation discarded reason=%s route=player_hurt victim=%d/%d attacker=%d/%d tick=%d",
			resolve == PlayerStatsTankDamageResolve_Ambiguous ? "ambiguous_terminal" : "stale_terminal",
			victim,
			observation.victimUserid,
			attacker,
			observation.attackerUserid,
			GetGameTickCount());
		return;
	}

	int damage = observation.damage;
	if (resolve == PlayerStatsTankDamageResolve_Ready)
	{
		PlayerStatsTankDamageOperation operation;
		operation = g_Round.tankDamageOperations[operationIndex];
		sessionIndex = operation.sessionIndex;
		controllerIndex = operation.controllerIndex;
		damage = operation.healthBefore;
	}

	Detect_RecordTankAttackCounts(sessionIndex, controllerIndex, observation.weapon);

	bool damageCounted = Stats_ShouldCountVictimForDamage(victim, g_cvTankValidDamage);
	if (!damageCounted)
	{
		Damage_RecordTankHurtReceipt(observation, sessionIndex, controllerIndex, false, 0, traceContext);
		return;
	}

	g_Round.tankSessions[sessionIndex].totalDamage += damage;
	g_Round.tankSessions[sessionIndex].controllers[controllerIndex].damage += damage;
	Damage_RecordTankHurtReceipt(observation, sessionIndex, controllerIndex, true, damage, traceContext);
}

void Detect_RecordTankIncap(int attacker, int victim, int attackerUserid, int victimUserid, const char[] weapon, StatsTraceContext traceContext)
{
	int sessionIndex = Detect_StartTankSession(attacker);
	if (sessionIndex == -1)
	{
		return;
	}

	int controllerIndex = g_Round.tankSessions[sessionIndex].controllerCount - 1;
	if (controllerIndex == -1)
	{
		return;
	}

	int operationIndex = -1;
	int damageId = 0;
	PlayerStatsTankDamageResolveResult resolve = Damage_ResolveTankTerminal(victim, victimUserid, attacker, attackerUserid, traceContext, operationIndex, damageId);
	Trace_TankDamageResolution(traceContext, "player_incapacitated_start", resolve, damageId);
	if (resolve == PlayerStatsTankDamageResolve_AlreadyApplied)
	{
		g_Round.tankSessions[sessionIndex].incaps++;
		g_Round.tankSessions[sessionIndex].controllers[controllerIndex].incaps++;
		return;
	}

	Detect_RecordTankAttackCounts(sessionIndex, controllerIndex, weapon);

	g_Round.tankSessions[sessionIndex].incaps++;
	g_Round.tankSessions[sessionIndex].controllers[controllerIndex].incaps++;

	if (resolve == PlayerStatsTankDamageResolve_Ready)
	{
		PlayerStatsTankDamageOperation operation;
		operation = g_Round.tankDamageOperations[operationIndex];
		sessionIndex = operation.sessionIndex;
		controllerIndex = operation.controllerIndex;
		if (Stats_ShouldCountVictimForDamage(victim, g_cvTankValidDamage))
		{
			g_Round.tankSessions[sessionIndex].totalDamage += operation.healthBefore;
			g_Round.tankSessions[sessionIndex].controllers[controllerIndex].damage += operation.healthBefore;
		}
	}
}

bool Detect_IsSurvivorTeamWiped()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsValidSurvivor(client))
		{
			continue;
		}

		if (IsPlayerAlive(client))
		{
			return false;
		}
	}

	return true;
}

void Detect_RecordTankSurvivorDeath(int attacker, int victim, int attackerUserid, int victimUserid, const char[] weapon, StatsTraceContext traceContext)
{
	int sessionIndex = Detect_StartTankSession(attacker);
	if (sessionIndex == -1)
	{
		return;
	}

	int controllerIndex = g_Round.tankSessions[sessionIndex].controllerCount - 1;
	if (controllerIndex == -1)
	{
		return;
	}

	int operationIndex = -1;
	int damageId = 0;
	PlayerStatsTankDamageResolveResult resolve = Damage_ResolveTankTerminal(victim, victimUserid, attacker, attackerUserid, traceContext, operationIndex, damageId);
	Trace_TankDamageResolution(traceContext, "player_death", resolve, damageId);
	if (resolve == PlayerStatsTankDamageResolve_Ready)
	{
		Detect_RecordTankAttackCounts(sessionIndex, controllerIndex, weapon);

		if (Stats_ShouldCountVictimForDamage(victim, g_cvTankValidDamage))
		{
			PlayerStatsTankDamageOperation operation;
			operation = g_Round.tankDamageOperations[operationIndex];
			sessionIndex = operation.sessionIndex;
			controllerIndex = operation.controllerIndex;
			g_Round.tankSessions[sessionIndex].totalDamage += operation.healthBefore;
			g_Round.tankSessions[sessionIndex].controllers[controllerIndex].damage += operation.healthBefore;
		}
	}
	else if (resolve == PlayerStatsTankDamageResolve_AlreadyApplied)
	{
		// A same-tick hurt or incapacitation already applied this Tank impact.
	}

	g_Round.tankSessions[sessionIndex].deaths++;
	g_Round.tankSessions[sessionIndex].controllers[controllerIndex].deaths++;

	if (Detect_IsSurvivorTeamWiped())
	{
		g_Round.tankSessions[sessionIndex].wipe = true;
		g_Round.tankSessions[sessionIndex].controllers[controllerIndex].wipe = true;
	}
}

void Detect_OnTankKilled(int victim)
{
	int index = Detect_FindActiveTankSessionIndex(victim);
	if (index != -1 && g_Round.tankSessions[index].currentControllerClient == victim)
	{
		Detect_EndTankSession(index);
	}
}

// Skills publishes its ID only at finalization. Match the controller history
// first, since the same player can control several Tanks in one half.
static int Detect_FindImportedTank(const StatsSkillsBossSessionObservation observation)
{
	int candidate = -1;
	int best = 0;
	int unmatched = 0;
	int last = -1;
	for (int i = 0; i < g_Round.tankSessionCount; i++)
	{
		if (g_Round.tankSessions[i].skillsSessionId != 0
			|| (!g_Round.tankSessions[i].active && g_Round.tankSessions[i].skillsGeneration != g_iPlayerSkillsGeneration + 1))
		{
			continue;
		}
		unmatched++;
		last = i;
		int matches = 0;
		for (int j = 0; j < observation.controllerCount; j++)
		{
			for (int k = 0; k < g_Round.tankSessions[i].controllerCount; k++)
			{
				if (Detect_SameTankController(observation.controllers[j], g_Round.tankSessions[i].controllers[k]))
				{
					matches++;
					break;
				}
			}
		}
		if (matches > best)
		{
			candidate = i;
			best = matches;
		}
	}
	// The only local turn may be an initial bot removed by Skills.
	return candidate == -1 && unmatched == 1 ? last : candidate;
}

static bool Detect_SameTankController(const PlayerStatsTankControllerData a, const PlayerStatsTankControllerData b)
{
	if (a.bot != b.bot)
	{
		return false;
	}
	if (a.bot && (a.userid == 0 || b.userid == 0))
	{
		return true;
	}
	if (!a.bot && a.accountId > 0 && b.accountId > 0)
	{
		return a.accountId == b.accountId;
	}
	return a.userid > 0 && a.userid == b.userid;
}

void Detect_ImportTankSession(const StatsSkillsBossSessionObservation observation)
{
	int index = Detect_FindImportedTank(observation);
	if (index == -1)
	{
		index = Detect_AllocateTankSession();
	}
	if (index == -1)
	{
		return;
	}

	Detect_EndTankSession(index);
	g_Round.tankSessions[index].skillsSessionId = observation.sessionId;
	g_Round.tankSessions[index].endReason = observation.endReason;
	if (observation.endReason == L4D2TankSessionEnd_SurvivorsWiped)
	{
		g_Round.tankSessions[index].wipe = true;
	}
	if (observation.controllerCount == 0)
	{
		return;
	}

	// Skills normalizes short bot handoffs. Keep local offensive counters on
	// the corresponding turn, including two human turns merged around a bot.
	PlayerStatsTankControllerData controls[L4D2_PLAYER_STATS_MAX_TANK_CONTROLLERS];
	int count = observation.controllerCount;
	g_Round.tankSessions[index].rocks = 0;
	for (int i = 0; i < count; i++)
	{
		controls[i] = observation.controllers[i];
		g_Round.tankSessions[index].rocks += controls[i].rocks;
	}

	int next = 0;
	for (int i = 0; i < g_Round.tankSessions[index].controllerCount; i++)
	{
		PlayerStatsTankControllerData local;
		local = g_Round.tankSessions[index].controllers[i];
		int target = -1;
		// Consecutive human turns can be merged around a trivial bot.
		// Keep a later A in A -> B -> A available for the last handoff.
		if (next > 0 && !local.bot && Detect_SameTankController(local, controls[next - 1]))
		{
			target = next - 1;
		}
		for (int j = next; target == -1 && j < observation.controllerCount; j++)
		{
			if (Detect_SameTankController(local, controls[j]))
			{
				target = j;
				next = j + 1;
				break;
			}
		}
		if (target == -1 && controls[observation.controllerCount - 1].overflow)
		{
			target = observation.controllerCount - 1;
		}
		if (target == -1)
		{
			// Retain activity even if the provider omitted a transient bot.
			if (count < sizeof(controls) && (local.damage || local.incaps || local.deaths || local.punches || local.hittables))
			{
				controls[count++] = local;
			}
			continue;
		}
		controls[target].damage += local.damage;
		controls[target].incaps += local.incaps;
		controls[target].deaths += local.deaths;
		controls[target].wipe = controls[target].wipe || local.wipe;
		controls[target].punches += local.punches;
		controls[target].hittables += local.hittables;
	}

	if (observation.endReason == L4D2TankSessionEnd_SurvivorsWiped)
	{
		controls[observation.controllerCount - 1].wipe = true;
	}
	g_Round.tankSessions[index].controllerCount = count;
	for (int i = 0; i < count; i++)
	{
		g_Round.tankSessions[index].controllers[i] = controls[i];
	}
}
