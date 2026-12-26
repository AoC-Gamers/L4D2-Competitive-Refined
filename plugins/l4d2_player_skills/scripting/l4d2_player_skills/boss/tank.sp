#if defined _l4d2_player_skills_boss_tank_sp_included
	#endinput
#endif
#define _l4d2_player_skills_boss_tank_sp_included

#define TANK_HIT_DEPTH 8

enum struct TankDamageContext
{
	int depth;
	int index;
	int sessionId;
	int epoch;
	int userid;
	int killerUserid;
	bool discard;
	int health[TANK_HIT_DEPTH];
	int attackerUserid[TANK_HIT_DEPTH];
	int nestedLoss[TANK_HIT_DEPTH];
}

TankDamageContext g_TankDamage[MAXPLAYERS + 1];

void Boss_HookTankDamageClient(int client)
{
	if (client <= 0 || client > MaxClients || g_bBossTankDamageHooked[client])
	{
		return;
	}

	SDKHook(client, SDKHook_OnTakeDamagePost, Boss_OnTankTakeDamagePost);
	SDKHook(client, SDKHook_OnTakeDamage, Boss_OnClientTakeDamage);
	g_bBossTankDamageHooked[client] = true;
	Skills_Debug(PlayerSkillsDebug_Boss,
		"Hooked boss damage callbacks. client=%d userid=%d",
		client,
		IsClientInGame(client) ? GetClientUserId(client) : 0);
}

void Boss_UnhookTankDamageClient(int client)
{
	if (client <= 0 || client > MaxClients || !g_bBossTankDamageHooked[client])
	{
		return;
	}

	g_TankDamage[client].depth = 0;
	SDKUnhook(client, SDKHook_OnTakeDamagePost, Boss_OnTankTakeDamagePost);
	SDKUnhook(client, SDKHook_OnTakeDamage, Boss_OnClientTakeDamage);
	g_bBossTankDamageHooked[client] = false;
}

Action Boss_OnClientTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype)
{
	if (!Skills_IsRoundLive())
	{
		return Plugin_Continue;
	}

	if (IsValidTank(victim))
	{
		Boss_BeginTankHit(g_TankDamage[victim], victim, attacker);
		return Plugin_Continue;
	}

	if (!IsValidSurvivor(victim)
		|| !IsValidTank(attacker)
		|| RoundToFloor(damage) <= 0)
	{
		return Plugin_Continue;
	}

	if (IsIncapacitated(victim) || L4D_IsPlayerHangingFromLedge(victim))
	{
		return Plugin_Continue;
	}

	int playerHealth = GetSurvivorPermanentHealth(victim) + GetSurvivorTemporaryHealth(victim);
	if (RoundToFloor(damage) >= playerHealth)
	{
		g_iBossTankVictimLastHealth[victim] = playerHealth;
	}

	return Plugin_Continue;
}

static void Boss_QueuePendingTankBotControlConfirmation(int sessionIndex, int tank)
{
	if (sessionIndex < 0
		|| sessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| !IsValidTank(tank)
		|| !IsFakeClient(tank))
	{
		return;
	}

	DataPack pack = new DataPack();
	pack.WriteCell(sessionIndex);
	pack.WriteCell(g_BossSessions[sessionIndex].id);
	pack.WriteCell(GetClientUserId(tank));
	CreateTimer(L4D2_SKILLS_TANK_BOT_CONTROL_CONFIRM_TIME, Boss_TimerConfirmPendingTankBotControl, pack, TIMER_FLAG_NO_MAPCHANGE | TIMER_DATA_HNDL_CLOSE);
}

static void Boss_QueuePendingTankTransitionFlush(int sessionIndex)
{
	if (sessionIndex < 0 || sessionIndex >= L4D2_SKILLS_MAX_BOSSES || g_BossSessions[sessionIndex].id == 0)
	{
		return;
	}

	DataPack pack = new DataPack();
	pack.WriteCell(sessionIndex);
	pack.WriteCell(g_BossSessions[sessionIndex].id);
	CreateTimer(L4D2_SKILLS_TANK_TRANSITION_FLUSH_TIME, Boss_TimerFlushPendingTankTransition, pack, TIMER_FLAG_NO_MAPCHANGE | TIMER_DATA_HNDL_CLOSE);
}

void Boss_ForcePendingTankBotControlNow(int sessionIndex, int tank)
{
	if (sessionIndex < 0
		|| sessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| !IsValidTank(tank)
		|| !IsFakeClient(tank)
		|| g_BossSessions[sessionIndex].type != L4D2Boss_Tank)
	{
		return;
	}

	float startedAt = g_BossSessions[sessionIndex].tank.pendingBotStartedAt;
	if (startedAt <= 0.0)
	{
		startedAt = GetGameTime();
	}

	L4D2BossSession(sessionIndex).CancelPendingTankBotControl();
	L4D2BossSession(sessionIndex).UpdateOwnerSnapshot(tank);
	L4D2BossSession(sessionIndex).OpenTankControl(tank, startedAt);
}

bool Boss_TankSessionHasMeaningfulBotActivity(int sessionIndex)
{
	if (sessionIndex < 0
		|| sessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| g_BossSessions[sessionIndex].id == 0
		|| g_BossSessions[sessionIndex].type != L4D2Boss_Tank)
	{
		return false;
	}

	return g_BossSessions[sessionIndex].totalDamage > 0
		|| g_BossSessions[sessionIndex].tank.punchesHit > 0
		|| g_BossSessions[sessionIndex].tank.punchDamage > 0
		|| g_BossSessions[sessionIndex].tank.hittablesHit > 0
		|| g_BossSessions[sessionIndex].tank.hittableDamage > 0
		|| g_BossSessions[sessionIndex].tank.incaps > 0
		|| g_BossSessions[sessionIndex].tank.ledgeHangs > 0;
}

bool Boss_PromotePendingTankBotControlForActivity(int sessionIndex, int tank, const char[] reason)
{
	if (sessionIndex < 0
		|| sessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| !IsValidTank(tank)
		|| !IsFakeClient(tank)
		|| g_BossSessions[sessionIndex].id == 0
		|| g_BossSessions[sessionIndex].type != L4D2Boss_Tank
		|| !g_BossSessions[sessionIndex].tank.pendingBotControl
		|| g_BossSessions[sessionIndex].tank.pendingBotUserid != GetClientUserId(tank))
	{
		return false;
	}

	float startedAt = g_BossSessions[sessionIndex].tank.pendingBotStartedAt;
	if (startedAt <= 0.0)
	{
		startedAt = GetGameTime();
	}

	L4D2BossSession(sessionIndex).CancelPendingTankBotControl();
	L4D2BossSession(sessionIndex).UpdateOwnerSnapshot(tank);
	L4D2BossSession(sessionIndex).OpenTankControl(tank, startedAt);
	Skills_Debug(PlayerSkillsDebug_Boss,
		"Promoted pending Tank bot control from activity. session=%d userid=%d startedAt=%.3f reason=%s",
		g_BossSessions[sessionIndex].id,
		GetClientUserId(tank),
		startedAt,
		reason);
	return true;
}

static bool Boss_IsTrivialBotTankControl(L4D2TankControlEntry control)
{
	return control.active
		&& control.player.bot
		&& control.controlTime <= L4D2_SKILLS_TANK_TRIVIAL_BOT_CONTROL_TIME
		&& control.rocksThrown == 0
		&& control.rocksHit == 0;
}

static bool Boss_HasFutureHumanTankControl(int sessionIndex, int startIndex)
{
	for (int entry = startIndex; entry < g_BossSessions[sessionIndex].tank.controlCount && entry < L4D2_SKILLS_MAX_TANK_CONTROLS; entry++)
	{
		if (!g_BossSessions[sessionIndex].tank.controls[entry].active
			|| g_BossSessions[sessionIndex].tank.controls[entry].player.bot)
		{
			continue;
		}

		return true;
	}

	return false;
}

static bool Boss_HasFutureSameHumanTankControl(int sessionIndex, int startIndex, L4D2PlayerRef player)
{
	for (int entry = startIndex; entry < g_BossSessions[sessionIndex].tank.controlCount && entry < L4D2_SKILLS_MAX_TANK_CONTROLS; entry++)
	{
		if (!g_BossSessions[sessionIndex].tank.controls[entry].active
			|| g_BossSessions[sessionIndex].tank.controls[entry].player.bot)
		{
			continue;
		}

		if (g_BossSessions[sessionIndex].tank.controls[entry].player.IsSamePersistentRef(player))
		{
			return true;
		}
	}

	return false;
}

void Boss_NormalizeTankControls(int sessionIndex)
{
	if (sessionIndex < 0
		|| sessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| g_BossSessions[sessionIndex].type != L4D2Boss_Tank)
	{
		return;
	}

	L4D2TankControlEntry normalized[L4D2_SKILLS_MAX_TANK_CONTROLS];
	int normalizedCount = 0;

	for (int entry = 0; entry < g_BossSessions[sessionIndex].tank.controlCount && entry < L4D2_SKILLS_MAX_TANK_CONTROLS; entry++)
	{
		L4D2TankControlEntry current;
		current = g_BossSessions[sessionIndex].tank.controls[entry];
		if (!current.active)
		{
			continue;
		}

		if (Boss_IsTrivialBotTankControl(current))
		{
			if (normalizedCount == 0)
			{
				if (Boss_HasFutureHumanTankControl(sessionIndex, entry + 1))
				{
					continue;
				}
			}
			else if (!normalized[normalizedCount - 1].player.bot
				&& Boss_HasFutureSameHumanTankControl(sessionIndex, entry + 1, normalized[normalizedCount - 1].player))
			{
				continue;
			}
		}

		if (normalizedCount > 0
			&& !current.player.bot
			&& !normalized[normalizedCount - 1].player.bot
			&& normalized[normalizedCount - 1].player.IsSamePersistentRef(current.player))
		{
			normalized[normalizedCount - 1].controlTime += current.controlTime;
			normalized[normalizedCount - 1].rocksThrown += current.rocksThrown;
			normalized[normalizedCount - 1].rocksHit += current.rocksHit;
			normalized[normalizedCount - 1].remainingHealth = current.remainingHealth;
			normalized[normalizedCount - 1].endedAt = current.endedAt;
			normalized[normalizedCount - 1].synthetic = normalized[normalizedCount - 1].synthetic || current.synthetic;
			normalized[normalizedCount - 1].overflow = normalized[normalizedCount - 1].overflow || current.overflow;
			normalized[normalizedCount - 1].mergedControls += (current.mergedControls > 0 ? current.mergedControls : 1);
			normalized[normalizedCount - 1].player = current.player;
			continue;
		}

		normalized[normalizedCount] = current;
		if (normalized[normalizedCount].mergedControls <= 0)
		{
			normalized[normalizedCount].mergedControls = 1;
		}
		normalizedCount++;
	}

	for (int entry = 0; entry < L4D2_SKILLS_MAX_TANK_CONTROLS; entry++)
	{
		g_BossSessions[sessionIndex].tank.controls[entry].Reset();
		if (entry < normalizedCount)
		{
			g_BossSessions[sessionIndex].tank.controls[entry] = normalized[entry];
		}
	}

	g_BossSessions[sessionIndex].tank.controlCount = normalizedCount;
	g_BossSessions[sessionIndex].tank.activeControlIndex = -1;
}

void Boss_OnReplaceTank(int tank, int newtank)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int sessionIndex = Boss_FindTankSessionByClient(tank);
	if (sessionIndex == -1)
	{
		sessionIndex = Boss_FindTankSessionByUserid(GetClientUserId(tank));
	}

	if (!IsValidTank(newtank) || !IsPlayerAlive(newtank))
	{
		// ReplaceTank runs before the receiver spawns. Direct passes can skip tank_spawn.
		if (sessionIndex != -1 && g_BossSessions[sessionIndex].tank.lifecycleId == 0
			&& IsValidInfected(newtank))
		{
			g_BossSessions[sessionIndex].tank.replacementUserid = GetClientUserId(newtank);
			RequestFrame(Boss_ConfirmTankReplacement, g_BossSessions[sessionIndex].id);
		}
		return;
	}

	if (sessionIndex == -1)
	{
		sessionIndex = Boss_EnsureTankSession(newtank);
	}
	if (sessionIndex != -1)
	{
		Boss_TransferTankSession(sessionIndex, newtank);
	}
}

static bool Boss_CanTransferTankSession(int index)
{
	int previous = GetClientOfUserId(g_BossSessions[index].userid);
	return !g_BossSessions[index].tank.deathConfirmed
		&& (!IsValidTank(previous) || !IsPlayerAlive(previous));
}

void Boss_ConfirmTankReplacement(int sessionId)
{
	int index = API_GetBossSessionIndexById(sessionId);
	if (index == -1 || g_BossSessions[index].state != L4D2BossState_Active)
	{
		return;
	}

	int target = GetClientOfUserId(g_BossSessions[index].tank.replacementUserid);
	g_BossSessions[index].tank.replacementUserid = 0;
	if (Skills_IsEnabled() && IsValidTank(target) && IsPlayerAlive(target) && Boss_CanTransferTankSession(index))
	{
		Boss_TransferTankSession(index, target);
	}
}

static void Boss_TransferTankSession(int sessionIndex, int newtank)
{
	int tank = g_BossSessions[sessionIndex].entity;
	g_BossSessions[sessionIndex].tank.replacementUserid = 0;
	L4D2BossSession(sessionIndex).CancelPendingTankBotControl();
	L4D2BossSession(sessionIndex).RefreshOwner(newtank);
	if (IsFakeClient(newtank))
	{
		Boss_QueuePendingTankBotControlConfirmation(sessionIndex, newtank);
	}
	g_BossSessions[sessionIndex].lastHealth = Boss_GetTankCombatHealth(newtank);
	g_BossSessions[sessionIndex].tank.inStasis = false;
	Skills_Debug(PlayerSkillsDebug_Boss, "Tank control transferred. session=%d old=%d new=%d userid=%d", g_BossSessions[sessionIndex].id, tank, newtank, g_BossSessions[sessionIndex].userid);
}

void Boss_OnTryOfferingTankBot(int tank, bool enterStasis)
{
	if (!Skills_IsEnabled() || !IsValidTank(tank))
	{
		return;
	}

	int sessionIndex = Boss_EnsureTankSession(tank);
	if (sessionIndex == -1)
	{
		return;
	}

	L4D2BossSession(sessionIndex).UpdateOwnerSnapshot(tank);
	g_BossSessions[sessionIndex].tank.inStasis = enterStasis;
	g_BossSessions[sessionIndex].lastHealth = Boss_GetTankCombatHealth(tank);

	int pendingPlayer = L4D_GetPendingTankPlayer();

	Skills_Debug(PlayerSkillsDebug_Boss, "TryOfferingTankBot pre. session=%d tank=%d stasis=%d pending=%d", g_BossSessions[sessionIndex].id, tank, enterStasis, pendingPlayer);
}

void Boss_OnTryOfferingTankBotPost(int tank, bool enterStasis)
{
	if (!Skills_IsEnabled() || !IsValidTank(tank))
	{
		return;
	}

	int sessionIndex = Boss_EnsureTankSession(tank);
	if (sessionIndex == -1)
	{
		return;
	}

	L4D2BossSession(sessionIndex).UpdateOwnerSnapshot(tank);
	g_BossSessions[sessionIndex].tank.inStasis = enterStasis;
	g_BossSessions[sessionIndex].lastHealth = Boss_GetTankCombatHealth(tank);

	int pendingPlayer = L4D_GetPendingTankPlayer();

	Skills_Debug(PlayerSkillsDebug_Boss, "TryOfferingTankBot post. session=%d tank=%d stasis=%d pending=%d", g_BossSessions[sessionIndex].id, tank, enterStasis, pendingPlayer);
}

void Boss_OnTryOfferingTankBotPostHandled(int tank, bool enterStasis)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int sessionIndex = -1;
	if (IsValidTank(tank))
	{
		sessionIndex = Boss_EnsureTankSession(tank);
	}

	if (sessionIndex == -1)
	{
		return;
	}

	g_BossSessions[sessionIndex].tank.inStasis = enterStasis;
	Skills_Debug(PlayerSkillsDebug_Boss, "TryOfferingTankBot handled. session=%d tank=%d stasis=%d", g_BossSessions[sessionIndex].id, tank, enterStasis);
}

void Boss_OnEnterStasis(int tank)
{
	if (!Skills_IsEnabled() || !IsValidTank(tank))
	{
		return;
	}

	int sessionIndex = Boss_EnsureTankSession(tank);
	if (sessionIndex == -1)
	{
		return;
	}

	L4D2BossSession(sessionIndex).UpdateOwnerSnapshot(tank);
	g_BossSessions[sessionIndex].tank.inStasis = true;
	g_BossSessions[sessionIndex].lastHealth = Boss_GetTankCombatHealth(tank);
	Skills_Debug(PlayerSkillsDebug_Boss, "Tank entered stasis. session=%d tank=%d", g_BossSessions[sessionIndex].id, tank);
}

void Boss_OnLeaveStasis(int tank)
{
	if (!Skills_IsEnabled() || !IsValidTank(tank))
	{
		return;
	}

	int sessionIndex = Boss_EnsureTankSession(tank);
	if (sessionIndex == -1)
	{
		return;
	}

	L4D2BossSession(sessionIndex).UpdateOwnerSnapshot(tank);
	g_BossSessions[sessionIndex].tank.inStasis = false;
	g_BossSessions[sessionIndex].lastHealth = Boss_GetTankCombatHealth(tank);
	if (IsFakeClient(tank))
	{
		L4D2BossSession(sessionIndex).BeginPendingTankBotControl(tank);
		Boss_QueuePendingTankBotControlConfirmation(sessionIndex, tank);
	}
	else
	{
		L4D2BossSession(sessionIndex).RefreshOwner(tank);
	}

	Skills_Debug(PlayerSkillsDebug_Boss, "Tank left stasis. session=%d tank=%d fake=%d", g_BossSessions[sessionIndex].id, tank, IsFakeClient(tank));
}

Action Boss_TimerConfirmPendingTankBotControl(Handle timer, DataPack pack)
{
	pack.Reset();
	int sessionIndex = pack.ReadCell();
	int sessionId = pack.ReadCell();
	int userid = pack.ReadCell();

	if (sessionIndex < 0
		|| sessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| g_BossSessions[sessionIndex].id != sessionId
		|| g_BossSessions[sessionIndex].state != L4D2BossState_Active
		|| g_BossSessions[sessionIndex].type != L4D2Boss_Tank
		|| !g_BossSessions[sessionIndex].tank.pendingBotControl
		|| g_BossSessions[sessionIndex].tank.pendingBotUserid != userid)
	{
		return Plugin_Stop;
	}

	int tank = GetClientOfUserId(userid);
	if (!IsValidTank(tank) || !IsFakeClient(tank))
	{
		L4D2BossSession(sessionIndex).CancelPendingTankBotControl();
		return Plugin_Stop;
	}

	float startedAt = g_BossSessions[sessionIndex].tank.pendingBotStartedAt;
	L4D2BossSession(sessionIndex).CancelPendingTankBotControl();
	L4D2BossSession(sessionIndex).UpdateOwnerSnapshot(tank);
	L4D2BossSession(sessionIndex).OpenTankControl(tank, startedAt);
	Skills_Debug(PlayerSkillsDebug_Boss, "Confirmed persistent Tank bot control. session=%d userid=%d startedAt=%.3f", g_BossSessions[sessionIndex].id, userid, startedAt);
	return Plugin_Stop;
}

Action Boss_TimerFlushPendingTankTransition(Handle timer, DataPack pack)
{
	pack.Reset();
	int sessionIndex = pack.ReadCell();
	int sessionId = pack.ReadCell();

	if (!Boss_IsValidPendingTankTransitionSession(g_iBossPendingTankTransitionSession)
		|| g_iBossPendingTankTransitionSession != sessionIndex
		|| sessionIndex < 0
		|| sessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| g_BossSessions[sessionIndex].id != sessionId)
	{
		return Plugin_Stop;
	}

	Boss_ClearPendingTankTransition();
	Skills_Debug(PlayerSkillsDebug_Boss,
		"Flushed pending Tank transition by timeout. session=%d tank_id=%d",
		g_BossSessions[sessionIndex].id,
		g_BossSessions[sessionIndex].tank.lifecycleId);
	Boss_FinalizeSessionImmediate(sessionIndex);
	return Plugin_Stop;
}

void Boss_EventTankSpawn(Event event)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int client = GetClientOfUserId(event.GetInt("userid"));
	if (!IsValidTank(client))
	{
		return;
	}

	Boss_EnsureTankSession(client);
}

// The engine can keep a dying Tank alive with a separate animation health pool.
int Boss_GetTankCombatHealth(int tank)
{
	return IsPlayerAlive(tank) && !L4D_IsPlayerIncapacitated(tank)
		? L4D2Util_GetMax(0, GetClientHealth(tank)) : 0;
}

// SDKHooks can re-enter OnTakeDamage for the same victim before Post.
static void Boss_BeginTankHit(TankDamageContext context, int victim, int attacker)
{
	int depth = context.depth;
	if (depth >= TANK_HIT_DEPTH)
	{
		// Keep pairing callbacks, but never charge an unmeasured child to its parent.
		context.depth++;
		context.discard = true;
		return;
	}

	int health = L4D_IsPlayerGhost(victim) ? 0 : Boss_GetTankCombatHealth(victim);
	if (depth == 0)
	{
		if (health <= 0)
		{
			return;
		}

		int userid = GetClientUserId(victim);
		int index = Boss_FindTankSessionByUserid(userid);
		if (index == -1)
		{
			index = Boss_EnsureTankSession(victim);
		}
		if (index == -1 || g_BossSessions[index].tank.deathConfirmed)
		{
			return;
		}

		context.index = index;
		context.sessionId = g_BossSessions[index].id;
		context.epoch = g_Runtime.lifecycleEpoch;
		context.userid = userid;
		context.killerUserid = -1;
		context.discard = false;
	}

	context.health[depth] = health;
	context.attackerUserid[depth] = IsValidSurvivor(attacker) ? GetClientUserId(attacker) : 0;
	context.nestedLoss[depth] = 0;
	context.depth++;
}

void Boss_OnTankTakeDamagePost(int victim, int attacker, int inflictor, float damage, int damagetype)
{
	if (g_TankDamage[victim].depth > 0)
	{
		Boss_EndTankHit(g_TankDamage[victim], victim);
	}
}

static void Boss_EndTankHit(TankDamageContext context, int victim)
{
	int depth = --context.depth;
	int index = context.index;
	if (depth >= TANK_HIT_DEPTH || !Skills_IsRoundLive()
		|| !Boss_IsFinalizationContextCurrent(index, context.sessionId, context.epoch)
		|| g_BossSessions[index].state != L4D2BossState_Active
		|| g_BossSessions[index].userid != context.userid
		|| GetClientOfUserId(context.userid) != victim)
	{
		return;
	}

	if (!context.discard && context.health[depth] > 0)
	{
		int remaining = context.killerUserid >= 0 ? 0 : Boss_GetTankCombatHealth(victim);
		g_BossSessions[index].lastHealth = remaining;
		int loss = L4D2Util_GetMax(0, context.health[depth] - remaining);
		if (depth > 0)
		{
			// This includes descendants and environmental hits, even without a survivor.
			context.nestedLoss[depth - 1] += loss;
		}

		int credit = L4D2Util_GetMin(loss - context.nestedLoss[depth],
			g_BossSessions[index].maxHealth - g_BossSessions[index].totalDamage);
		int attacker = GetClientOfUserId(context.attackerUserid[depth]);
		if (credit > 0 && IsValidSurvivor(attacker))
		{
			L4D2BossSession(index).RefreshOwner(victim);
			Boss_PromotePendingTankBotControlForActivity(index, victim, "damage_taken");
			L4D2BossSession(index).AddDamage(attacker, credit);
			Skills_Debug(PlayerSkillsDebug_Boss,
				"Tank damage recorded. session=%d tank=%d attacker=%d added=%d prev_hp=%d remaining=%d total=%d",
				context.sessionId, victim, attacker, credit, context.health[depth], remaining, g_BossSessions[index].totalDamage);
		}
	}

	if (depth == 0 && context.killerUserid >= 0)
	{
		Boss_FinishTankDeath(index, GetClientOfUserId(context.killerUserid));
	}
}

void Boss_EventPlayerHurt(Event event)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int victim = GetClientOfUserId(event.GetInt("userid"));
	int attacker = GetClientOfUserId(event.GetInt("attacker"));
	int damage = event.GetInt("dmg_health");
	if (!IsValidSurvivor(victim) || !IsValidTank(attacker) || damage <= 0)
	{
		return;
	}

	if (IsIncapacitated(victim) || L4D_IsPlayerHangingFromLedge(victim))
	{
		return;
	}

	int sessionIndex = Boss_EnsureTankSession(attacker);
	if (sessionIndex == -1)
	{
		return;
	}

	Boss_PromotePendingTankBotControlForActivity(sessionIndex, attacker, "player_hurt");

	char weapon[64];
	event.GetString("weapon", weapon, sizeof(weapon));
	bool isClaw = StrEqual(weapon, "tank_claw");

	if (isClaw)
	{
		g_BossSessions[sessionIndex].tank.punchesHit++;
		g_BossSessions[sessionIndex].tank.punchDamage += damage;
	}
	else if (!StrEqual(weapon, "tank_rock"))
	{
		g_BossSessions[sessionIndex].tank.hittablesHit++;
		g_BossSessions[sessionIndex].tank.hittableDamage += damage;
	}

	g_iBossTankVictimLastSession[victim] = g_BossSessions[sessionIndex].id;
	g_iBossTankVictimLastDamage[victim] = damage;
	g_iBossTankVictimLastHitTick[victim] = GetGameTickCount();
	g_bBossTankVictimLastHitClaw[victim] = isClaw;
}

void Boss_EventPlayerDeath(Event event)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int userid = event.GetInt("userid");
	if (userid <= 0)
	{
		return;
	}

	// player_death can run inside OnTakeDamage. Resolve the last hit before
	// publishing the death, and discard an outgoing controller's aborted hit.
	int victim = GetClientOfUserId(userid);
	bool aborted = event.GetBool("abort");
	if (victim && g_TankDamage[victim].depth > 0 && g_TankDamage[victim].userid == userid)
	{
		if (aborted)
		{
			g_TankDamage[victim].discard = true;
		}
		else
		{
			g_TankDamage[victim].killerUserid = L4D2Util_GetMax(0, event.GetInt("attacker"));
		}
		return;
	}
	if (aborted)
	{
		return;
	}

	// Never create a session from a late death for a previous controller.
	int index = Boss_FindTankSessionByUserid(userid);
	if (index != -1 && (g_BossSessions[index].tank.deathConfirmed || IsValidTank(victim)))
	{
		Boss_FinishTankDeath(index, GetClientOfUserId(event.GetInt("attacker")));
	}
}

void Boss_OnTankControlDeath(int tankId)
{
	int index = Boss_FindTankSessionByLifecycleId(tankId);
	if (index == -1 || g_BossSessions[index].tank.deathConfirmed)
	{
		return;
	}

	// Both plugins hook player_death post. Give the game event first claim on
	// killer credit, even when Tank Control runs first or no client remains.
	g_BossSessions[index].tank.deathConfirmed = true;
	RequestFrame(Boss_ResolveTankControlDeath, g_BossSessions[index].id);
}

void Boss_ResolveTankControlDeath(int sessionId)
{
	int index = API_GetBossSessionIndexById(sessionId);
	if (index != -1 && g_BossSessions[index].tank.deathConfirmed)
	{
		Boss_FinishTankDeath(index, 0);
	}
}

void Boss_FinishTankDeath(int sessionIndex, int killer)
{
	if (g_BossSessions[sessionIndex].state != L4D2BossState_Active)
	{
		return;
	}

	int sessionId = g_BossSessions[sessionIndex].id;
	int epoch = g_Runtime.lifecycleEpoch;
	g_BossSessions[sessionIndex].tank.deathConfirmed = false;
	g_BossSessions[sessionIndex].lastHealth = 0;
	g_BossSessions[sessionIndex].state = L4D2BossState_Dead;
	g_BossSessions[sessionIndex].tank.endReason = L4D2TankSessionEnd_TankDead;
	Boss_CreateTankDeadEvent(sessionIndex, killer);
	if (Boss_IsFinalizationContextCurrent(sessionIndex, sessionId, epoch))
	{
		Boss_FinalizeSession(sessionIndex);
	}
}

void Boss_RecordTankLedgeHang(int attacker)
{
	if (!Skills_IsEnabled() || !IsValidTank(attacker))
	{
		return;
	}

	int sessionIndex = Boss_EnsureTankSession(attacker);
	if (sessionIndex == -1)
	{
		return;
	}

	Boss_PromotePendingTankBotControlForActivity(sessionIndex, attacker, "ledge_hang");
	g_BossSessions[sessionIndex].tank.ledgeHangs++;
}

int Boss_EnsureTankSession(int client, int tankId = 0)
{
	if (!IsValidClient(client))
	{
		return -1;
	}

	Boss_HookTankDamageClient(client);
	int userid = GetClientUserId(client);
	// Late damage hooks can still refer to the outgoing controller after a pass.
	if (!IsPlayerAlive(client))
	{
		return Boss_FindTankSessionByUserid(userid);
	}

	bool hasTankControlEq = Skills_HasTankControlEq();
	if (tankId <= 0 && hasTankControlEq)
	{
		tankId = TankControl_GetClientTankId(client);
	}

	Skills_Debug(PlayerSkillsDebug_Boss,
		"EnsureTankSession enter. client=%d userid=%d fake=%d tank_id=%d entity=%d tank_control=%d",
		client,
		userid,
		IsValidClient(client) && IsFakeClient(client),
		tankId,
		client,
		hasTankControlEq);

	int sessionIndex = Boss_FindTankSessionByLifecycleId(tankId);
	if (sessionIndex == -1)
	{
		sessionIndex = Boss_FindTankSessionByUserid(userid);
	}
	if (sessionIndex == -1)
	{
		sessionIndex = Boss_FindTankSessionByClient(client);
	}
	if (sessionIndex == -1 && IsValidTank(client))
	{
		// A spawn or damage callback may precede the next-frame confirmation.
		for (int index = 0; index < L4D2_SKILLS_MAX_BOSSES; index++)
		{
			if (g_BossSessions[index].state == L4D2BossState_Active
				&& g_BossSessions[index].type == L4D2Boss_Tank
				&& g_BossSessions[index].tank.replacementUserid == userid
				&& Boss_CanTransferTankSession(index))
			{
				Boss_TransferTankSession(index, client);
				sessionIndex = index;
				break;
			}
		}
	}

	if (sessionIndex != -1 && g_BossSessions[sessionIndex].tank.deathConfirmed)
	{
		if (tankId <= 0 || tankId == g_BossSessions[sessionIndex].tank.lifecycleId)
		{
			return sessionIndex;
		}

		// A substitute may reuse the controller before the deferred death runs.
		Boss_FinishTankDeath(sessionIndex, 0);
		sessionIndex = -1;
	}

	if (sessionIndex != -1)
	{
		if (tankId > 0)
		{
			Boss_UpdateTankSessionTankControlMetadata(sessionIndex, tankId);
		}

		L4D2BossSession(sessionIndex).RefreshOwner(client);
		Boss_MaybeMergePendingTankTransitionIntoSession(sessionIndex);
		return sessionIndex;
	}

	if (tankId > 0 && hasTankControlEq && !Skills_HasTankControlEqSubstituteApi())
	{
		sessionIndex = Boss_FindSingleActiveTankSession();
		if (sessionIndex != -1)
		{
			Skills_Debug(PlayerSkillsDebug_Boss,
				"Recovered Tank sole active session after tank id mismatch. session=%d client=%d userid=%d old_tank_id=%d new_tank_id=%d",
				g_BossSessions[sessionIndex].id,
				client,
				userid,
				g_BossSessions[sessionIndex].tank.lifecycleId,
				tankId);
			Boss_UpdateTankSessionTankControlMetadata(sessionIndex, tankId);
			L4D2BossSession(sessionIndex).RefreshOwner(client);
			Boss_MaybeMergePendingTankTransitionIntoSession(sessionIndex);
			return sessionIndex;
		}
	}

	if (!hasTankControlEq && IsFakeClient(client))
	{
		sessionIndex = Boss_FindTankSessionForBotReclaim(client);
		if (sessionIndex != -1)
		{
			L4D2BossSession(sessionIndex).RefreshOwner(client);
			Skills_Debug(PlayerSkillsDebug_Boss,
				"Recovered Tank bot reclaim session. session=%d client=%d userid=%d olduserid=%d",
				g_BossSessions[sessionIndex].id,
				client,
				userid,
				g_BossSessions[sessionIndex].userid);
			Boss_MaybeMergePendingTankTransitionIntoSession(sessionIndex);
			return sessionIndex;
		}
	}

	if (!hasTankControlEq)
	{
		sessionIndex = Boss_FindTankSessionForHumanTakeover(client);
		if (sessionIndex != -1)
		{
			L4D2BossSession(sessionIndex).RefreshOwner(client);
			Skills_Debug(PlayerSkillsDebug_Boss,
				"Recovered Tank handoff session. session=%d newclient=%d userid=%d olduserid=%d",
				g_BossSessions[sessionIndex].id,
				client,
				userid,
				g_BossSessions[sessionIndex].userid);
			Boss_MaybeMergePendingTankTransitionIntoSession(sessionIndex);
			return sessionIndex;
		}
	}

	Skills_Debug(PlayerSkillsDebug_Boss,
		"EnsureTankSession creating new session. client=%d userid=%d fake=%d tank_id=%d",
		client,
		userid,
		IsValidClient(client) && IsFakeClient(client),
		tankId);

	int slot = Boss_FindFreeSession();
	if (slot == -1)
	{
		Skills_Debug(PlayerSkillsDebug_Boss, "No free boss session slot for Tank userid=%d", userid);
		return -1;
	}

	int maxHealth = Skills_GetSpecialMaxHealth(L4D2ZombieClass_Tank);
	if (maxHealth <= 0)
	{
		return -1;
	}

	L4D2BossSession(slot).Start(L4D2Boss_Tank, client, userid, maxHealth);
	if (tankId > 0)
	{
		Boss_UpdateTankSessionTankControlMetadata(slot, tankId);
	}
	Boss_MaybeMergePendingTankTransitionIntoSession(slot);
	Skills_Debug(PlayerSkillsDebug_Boss, "Started Tank session. session=%d userid=%d client=%d maxhp=%d", g_BossSessions[slot].id, userid, client, maxHealth);
	return slot;
}

bool Boss_IsValidPendingTankTransitionSession(int sessionIndex)
{
	return sessionIndex >= 0
		&& sessionIndex < L4D2_SKILLS_MAX_BOSSES
		&& g_BossSessions[sessionIndex].id != 0
		&& !g_BossSessions[sessionIndex].finalized
		&& g_BossSessions[sessionIndex].type == L4D2Boss_Tank
		&& g_BossSessions[sessionIndex].tank.endReason == L4D2TankSessionEnd_TankDead;
}

static void Boss_UpdateTankSessionTankControlMetadata(int sessionIndex, int tankId)
{
	if (sessionIndex < 0
		|| sessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| g_BossSessions[sessionIndex].id == 0
		|| g_BossSessions[sessionIndex].type != L4D2Boss_Tank)
	{
		return;
	}

	g_BossSessions[sessionIndex].tank.lifecycleId = tankId;
	g_BossSessions[sessionIndex].tank.startReason = TankControlStart_Unknown;
	g_BossSessions[sessionIndex].tank.parentTankId = 0;
	g_BossSessions[sessionIndex].tank.isSubstitute = false;

	if (!Skills_HasTankControlEqSubstituteApi() || tankId <= 0)
	{
		return;
	}

	g_BossSessions[sessionIndex].tank.startReason = TankControl_GetTankStartReason(tankId);
	g_BossSessions[sessionIndex].tank.parentTankId = TankControl_GetParentTankId(tankId);
	g_BossSessions[sessionIndex].tank.isSubstitute = TankControl_IsSubstituteTank(tankId);
}

void Boss_ClearPendingTankTransition()
{
	g_iBossPendingTankTransitionSession = -1;
}

void Boss_QueuePendingTankTransition(int sessionIndex)
{
	if (Boss_IsValidPendingTankTransitionSession(g_iBossPendingTankTransitionSession)
		&& g_iBossPendingTankTransitionSession != sessionIndex)
	{
		int pendingSessionIndex = g_iBossPendingTankTransitionSession;
		Boss_ClearPendingTankTransition();
		Boss_FinalizeSessionImmediate(pendingSessionIndex, false);
	}

	g_iBossPendingTankTransitionSession = sessionIndex;

	Skills_Debug(PlayerSkillsDebug_Boss,
		"Queued pending Tank transition session. session=%d reason=%d tank_id=%d",
		g_BossSessions[sessionIndex].id,
		g_BossSessions[sessionIndex].tank.endReason,
		g_BossSessions[sessionIndex].tank.lifecycleId);
	Boss_QueuePendingTankTransitionFlush(sessionIndex);
}

void Boss_MaybeMergePendingTankTransitionIntoSession(int targetSessionIndex)
{
	if (!Boss_IsValidPendingTankTransitionSession(g_iBossPendingTankTransitionSession)
		|| targetSessionIndex < 0
		|| targetSessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| g_BossSessions[targetSessionIndex].id == 0
		|| g_BossSessions[targetSessionIndex].state != L4D2BossState_Active
		|| g_BossSessions[targetSessionIndex].type != L4D2Boss_Tank
		|| targetSessionIndex == g_iBossPendingTankTransitionSession)
	{
		return;
	}

	int pendingSessionIndex = g_iBossPendingTankTransitionSession;
	if (Skills_HasTankControlEqSubstituteApi())
	{
		bool isSubstitute = g_BossSessions[targetSessionIndex].tank.isSubstitute;
		int parentTankId = g_BossSessions[targetSessionIndex].tank.parentTankId;
		int pendingTankId = g_BossSessions[pendingSessionIndex].tank.lifecycleId;

		if (!isSubstitute || pendingTankId <= 0 || parentTankId != pendingTankId)
		{
			Boss_ClearPendingTankTransition();
			Skills_Debug(PlayerSkillsDebug_Boss,
				"Skipped pending Tank transition merge. pending_session=%d pending_tank_id=%d target_session=%d target_tank_id=%d substitute=%d parent_tank_id=%d",
				g_BossSessions[pendingSessionIndex].id,
				pendingTankId,
				g_BossSessions[targetSessionIndex].id,
				g_BossSessions[targetSessionIndex].tank.lifecycleId,
				isSubstitute,
				parentTankId);
			Boss_FinalizeSessionImmediate(pendingSessionIndex, false);
			return;
		}
	}

	Boss_ClearPendingTankTransition();
	Boss_MergeTankSessionIntoActiveSession(pendingSessionIndex, targetSessionIndex);
	g_BossSessions[pendingSessionIndex].finalized = true;
	g_BossSessions[pendingSessionIndex].printed = true;
	g_BossSessions[pendingSessionIndex].state = L4D2BossState_Printed;
}

void Boss_FlushPendingTankTransition()
{
	if (!Boss_IsValidPendingTankTransitionSession(g_iBossPendingTankTransitionSession))
	{
		Boss_ClearPendingTankTransition();
		return;
	}

	int pendingSessionIndex = g_iBossPendingTankTransitionSession;
	Boss_ClearPendingTankTransition();
	Boss_FinalizeSessionImmediate(pendingSessionIndex, false);
}

static void Boss_AppendMergedAiTankControl(int targetSessionIndex, int remainingHealth, float controlTime, int rocksThrown, int rocksHit, int mergedControls)
{
	if (targetSessionIndex < 0
		|| targetSessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| g_BossSessions[targetSessionIndex].id == 0
		|| g_BossSessions[targetSessionIndex].type != L4D2Boss_Tank
		|| controlTime <= 0.0)
	{
		return;
	}

	int insertIndex = g_BossSessions[targetSessionIndex].tank.activeControlIndex;
	if (insertIndex < 0 || insertIndex > g_BossSessions[targetSessionIndex].tank.controlCount)
	{
		insertIndex = g_BossSessions[targetSessionIndex].tank.controlCount;
	}

	if (insertIndex > 0
		&& g_BossSessions[targetSessionIndex].tank.controls[insertIndex - 1].active
		&& g_BossSessions[targetSessionIndex].tank.controls[insertIndex - 1].player.bot)
	{
		g_BossSessions[targetSessionIndex].tank.controls[insertIndex - 1].synthetic = true;
		g_BossSessions[targetSessionIndex].tank.controls[insertIndex - 1].controlTime += controlTime;
		g_BossSessions[targetSessionIndex].tank.controls[insertIndex - 1].rocksThrown += rocksThrown;
		g_BossSessions[targetSessionIndex].tank.controls[insertIndex - 1].rocksHit += rocksHit;
		g_BossSessions[targetSessionIndex].tank.controls[insertIndex - 1].remainingHealth = remainingHealth;
		g_BossSessions[targetSessionIndex].tank.controls[insertIndex - 1].mergedControls += (mergedControls > 0 ? mergedControls : 1);
		return;
	}

	if (g_BossSessions[targetSessionIndex].tank.controlCount >= L4D2_SKILLS_MAX_TANK_CONTROLS)
	{
		int overflowIndex = L4D2_SKILLS_MAX_TANK_CONTROLS - 1;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].active = true;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].synthetic = true;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].player.Reset();
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].player.bot = true;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].player.character = -1;
		strcopy(g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].player.name, MAX_NAME_LENGTH, "IA");
		strcopy(g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].player.auth, sizeof(g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].player.auth), "BOT");
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].controlTime += controlTime;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].rocksThrown += rocksThrown;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].rocksHit += rocksHit;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].remainingHealth = remainingHealth;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].overflow = true;
		g_BossSessions[targetSessionIndex].tank.controls[overflowIndex].mergedControls += (mergedControls > 0 ? mergedControls : 1);
		return;
	}

	for (int entry = g_BossSessions[targetSessionIndex].tank.controlCount; entry > insertIndex; entry--)
	{
		g_BossSessions[targetSessionIndex].tank.controls[entry] = g_BossSessions[targetSessionIndex].tank.controls[entry - 1];
	}

	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].Reset();
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].active = true;
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].synthetic = true;
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].player.bot = true;
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].player.character = -1;
	strcopy(g_BossSessions[targetSessionIndex].tank.controls[insertIndex].player.name, MAX_NAME_LENGTH, "IA");
	strcopy(g_BossSessions[targetSessionIndex].tank.controls[insertIndex].player.auth, sizeof(g_BossSessions[targetSessionIndex].tank.controls[insertIndex].player.auth), "BOT");
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].controlTime = controlTime;
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].remainingHealth = remainingHealth;
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].rocksThrown = rocksThrown;
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].rocksHit = rocksHit;
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].mergedControls = (mergedControls > 0 ? mergedControls : 1);
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].startedAt = 0.0;
	g_BossSessions[targetSessionIndex].tank.controls[insertIndex].endedAt = 0.0;

	g_BossSessions[targetSessionIndex].tank.controlCount++;
	if (g_BossSessions[targetSessionIndex].tank.activeControlIndex >= insertIndex)
	{
		g_BossSessions[targetSessionIndex].tank.activeControlIndex++;
	}
}

void Boss_MergeTankSessionIntoActiveSession(int sourceSessionIndex, int targetSessionIndex)
{
	if (sourceSessionIndex < 0 || sourceSessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| targetSessionIndex < 0 || targetSessionIndex >= L4D2_SKILLS_MAX_BOSSES
		|| sourceSessionIndex == targetSessionIndex
		|| g_BossSessions[sourceSessionIndex].id == 0
		|| g_BossSessions[targetSessionIndex].id == 0)
	{
		return;
	}

	Boss_ConsolidateDamageEntries(sourceSessionIndex);

	float sourceControlTime = 0.0;
	int sourceRocksThrown = 0;
	int sourceRocksHit = 0;
	int sourceMergedControls = 0;
	for (int entry = 0; entry < g_BossSessions[sourceSessionIndex].tank.controlCount && entry < L4D2_SKILLS_MAX_TANK_CONTROLS; entry++)
	{
		if (!g_BossSessions[sourceSessionIndex].tank.controls[entry].active)
		{
			continue;
		}

		sourceControlTime += g_BossSessions[sourceSessionIndex].tank.controls[entry].controlTime;
		sourceRocksThrown += g_BossSessions[sourceSessionIndex].tank.controls[entry].rocksThrown;
		sourceRocksHit += g_BossSessions[sourceSessionIndex].tank.controls[entry].rocksHit;
		sourceMergedControls += (g_BossSessions[sourceSessionIndex].tank.controls[entry].mergedControls > 0
			? g_BossSessions[sourceSessionIndex].tank.controls[entry].mergedControls
			: 1);
	}

	Boss_AppendMergedAiTankControl(
		targetSessionIndex,
		g_BossSessions[sourceSessionIndex].lastHealth,
		sourceControlTime,
		sourceRocksThrown,
		sourceRocksHit,
		sourceMergedControls);

	int sourceHealthPool = g_BossSessions[sourceSessionIndex].maxHealth;
	int inferredSourceMaxHealth = g_BossSessions[sourceSessionIndex].lastHealth + g_BossSessions[sourceSessionIndex].totalDamage;
	if (inferredSourceMaxHealth > sourceHealthPool)
	{
		sourceHealthPool = inferredSourceMaxHealth;
	}

	g_BossSessions[targetSessionIndex].maxHealth += sourceHealthPool;
	if (g_BossSessions[targetSessionIndex].startedAt <= 0.0
		|| (g_BossSessions[sourceSessionIndex].startedAt > 0.0
			&& g_BossSessions[sourceSessionIndex].startedAt < g_BossSessions[targetSessionIndex].startedAt))
	{
		g_BossSessions[targetSessionIndex].startedAt = g_BossSessions[sourceSessionIndex].startedAt;
	}

	g_BossSessions[targetSessionIndex].totalDamage += g_BossSessions[sourceSessionIndex].totalDamage;
	g_BossSessions[targetSessionIndex].tank.punchesHit += g_BossSessions[sourceSessionIndex].tank.punchesHit;
	g_BossSessions[targetSessionIndex].tank.punchDamage += g_BossSessions[sourceSessionIndex].tank.punchDamage;
	g_BossSessions[targetSessionIndex].tank.hittablesHit += g_BossSessions[sourceSessionIndex].tank.hittablesHit;
	g_BossSessions[targetSessionIndex].tank.hittableDamage += g_BossSessions[sourceSessionIndex].tank.hittableDamage;
	g_BossSessions[targetSessionIndex].tank.incaps += g_BossSessions[sourceSessionIndex].tank.incaps;
	g_BossSessions[targetSessionIndex].tank.ledgeHangs += g_BossSessions[sourceSessionIndex].tank.ledgeHangs;

	for (int entry = 0; entry < L4D2_SKILLS_MAX_DAMAGE_ENTRIES; entry++)
	{
		if (!g_BossDamage[sourceSessionIndex][entry].active || g_BossDamage[sourceSessionIndex][entry].damage <= 0)
		{
			continue;
		}

		int targetEntry = Boss_FindDamageEntryByPersistentRef(targetSessionIndex, g_BossDamage[sourceSessionIndex][entry].player);
		if (targetEntry == -1)
		{
			targetEntry = Boss_FindFreeDamageEntrySlot(targetSessionIndex);
			if (targetEntry == -1)
			{
				continue;
			}

			g_BossDamage[targetSessionIndex][targetEntry].active = true;
			g_BossDamage[targetSessionIndex][targetEntry].player = g_BossDamage[sourceSessionIndex][entry].player;
			g_BossDamage[targetSessionIndex][targetEntry].damage = 0;
			g_BossDamage[targetSessionIndex][targetEntry].shots = 0;
		}

		g_BossDamage[targetSessionIndex][targetEntry].damage += g_BossDamage[sourceSessionIndex][entry].damage;
		g_BossDamage[targetSessionIndex][targetEntry].shots += g_BossDamage[sourceSessionIndex][entry].shots;
	}

	Boss_ConsolidateDamageEntries(targetSessionIndex);

	Skills_Debug(PlayerSkillsDebug_Boss,
		"Merged Tank transition session. source_session=%d target_session=%d source_damage=%d target_damage=%d source_pool=%d target_pool=%d",
		g_BossSessions[sourceSessionIndex].id,
		g_BossSessions[targetSessionIndex].id,
		g_BossSessions[sourceSessionIndex].totalDamage,
		g_BossSessions[targetSessionIndex].totalDamage,
		sourceHealthPool,
		g_BossSessions[targetSessionIndex].maxHealth);
}

void Boss_CreateTankDeadEvent(int sessionIndex, int killer)
{
	if (!IsValidSurvivor(killer))
	{
		return;
	}

	int eventId = Skills_CreateEvent(L4D2Skill_TankDead);
	int eventIndex = Skills_GetEventIndex(eventId);
	if (eventIndex == -1)
	{
		return;
	}

		g_SkillEvents[eventIndex].actor.Capture(killer);
		g_SkillEvents[eventIndex].actor2 = g_BossSessions[sessionIndex].id;

	Action result = API_FireSkillDetected(eventId, L4D2Skill_TankDead);
	if (result < Plugin_Handled)
	{
		Announce_Skill(eventId);
	}
}

void Boss_OnTankRockReleased(int tank)
{
	if (!Skills_IsEnabled() || !IsValidTank(tank))
	{
		return;
	}

	int sessionIndex = Boss_EnsureTankSession(tank);
	if (sessionIndex == -1)
	{
		return;
	}

	Boss_PromotePendingTankBotControlForActivity(sessionIndex, tank, "rock_throw");
	L4D2BossSession(sessionIndex).RecordTankRockThrown();
}

void Boss_OnTankRockConnected(int tank)
{
	if (!Skills_IsEnabled() || !IsValidTank(tank))
	{
		return;
	}

	int sessionIndex = Boss_EnsureTankSession(tank);
	if (sessionIndex == -1)
	{
		return;
	}

	Boss_PromotePendingTankBotControlForActivity(sessionIndex, tank, "rock_hit");
	L4D2BossSession(sessionIndex).RecordTankRockHit();
}
