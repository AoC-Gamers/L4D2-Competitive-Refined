#if defined _l4d2_player_stats_modules_duel_included
	#endinput
#endif
#define _l4d2_player_stats_modules_duel_included

// Adapted from Tabun's 1v1 SkeetStats. See NOTICES.md.
bool Duel_IsContext()
{
	return g_Round.meta.versusTeamSize == 1;
}

bool Duel_IsEnabled()
{
	return Duel_IsContext() && g_cvDuelEnabled.BoolValue;
}

void Duel_OnEnabledChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	if (!convar.BoolValue)
	{
		// Clear only the optional report and its open shot.
		g_Round.ResetDuel();
	}
}

// Called only after Player Skills event validation and death deduplication.
void Duel_RecordSkill(const StatsSkillsEventObservation observation)
{
	if (observation.stream == PlayerStatsSkillsStream_SkillEvent
		&& view_as<L4D2ApiSkillType>(observation.type) == L4D2ApiSkill_HunterDeadstop)
	{
		g_Round.duel.deadstops++;
		return;
	}

	switch (observation.hunterPounceKill)
	{
		case L4D2ApiHunterPounceKill_Normal: g_Round.duel.skeets++;
		case L4D2ApiHunterPounceKill_Hurt: g_Round.duel.hurtSkeets++;
	}
}

// The normal accuracy panel counts impacts. The duel report counts each
// trigger pull or melee swing at most once, including penetrating shots.
void Duel_RecordShot(const StatsShotRecord shot, PlayerStatsWeaponDetailType detail)
{
	if (!Stats_IsAccuracyEnabled() || !Stats_IsTrackingEnabled()
		|| (g_Runtime.hasReadyUp && GetEntityMoveType(shot.client) == MOVETYPE_NONE && IsInReady()))
	{
		return;
	}

	bool melee = shot.weaponId == WEPID_MELEE;
	if (!melee && Stats_GetWeaponFamilyFromDetail(detail) == PlayerStatsWeaponFamily_None)
	{
		return;
	}

	g_Round.duel.shooterUserid = shot.userid;
	g_Round.duel.shotTime = GetGameTime();
	g_Round.duel.hit = false;
	g_Round.duel.melee = melee;
	g_Round.duel.blastDamage = 0;
	g_Round.duel.pelletDamage = 0;
	if (melee)
	{
		g_Round.duel.swings++;
		return;
	}

	g_Round.duel.shots++;
	// SkeetStats estimates pellets from damage. Common infected have
	// separate damage scaling and witches emit one event per pellet.
	switch (detail)
	{
		case PlayerStatsWeaponDetail_PumpShotgun: Duel_SetBlast(shot.count, 25, 2.03);
		case PlayerStatsWeaponDetail_ChromeShotgun: Duel_SetBlast(shot.count, 31, 1.64);
		case PlayerStatsWeaponDetail_Autoshotgun: Duel_SetBlast(shot.count, 23, 2.29);
		case PlayerStatsWeaponDetail_SpasShotgun: Duel_SetBlast(shot.count, 28, 1.84);
	}
}

void Duel_SetBlast(int count, int damage, float scale)
{
	g_Round.duel.pelletCount = count;
	g_Round.duel.pellets += count;
	g_Round.duel.pelletDamage = damage;
	g_Round.duel.commonScale = scale;
}

void Duel_RecordHit(int userid, int damageType, int damage, int entity = 0)
{
	if (userid <= 0 || userid != g_Round.duel.shooterUserid || damage <= 0
		|| GetGameTime() - g_Round.duel.shotTime >= 0.25 || !Stats_IsAccuracyEnabled())
	{
		return;
	}

	if (g_Round.duel.melee)
	{
		if (!g_Round.duel.hit && (damageType & (DMG_CLUB | DMG_SLASH)))
		{
			g_Round.duel.hit = true;
			g_Round.duel.meleeHits++;
		}
		return;
	}

	int pelletDamage = g_Round.duel.pelletDamage;
	if (!(damageType & (pelletDamage > 0 ? DMG_BUCKSHOT : DMG_BULLET)))
	{
		return;
	}

	if (!g_Round.duel.hit)
	{
		g_Round.duel.hit = true;
		g_Round.duel.hits++;
	}

	if (pelletDamage == 0 || g_Round.duel.pelletCount <= 0)
	{
		return;
	}

	if (entity > MaxClients)
	{
		if (IsWitchEntity(entity))
		{
			damage = g_Round.duel.blastDamage + pelletDamage > 200 && damage > 100 ? 2 * pelletDamage : pelletDamage;
		}
		else
		{
			damage = RoundToNearest(float(damage) * g_Round.duel.commonScale);
		}
	}

	// Apply only the new pellets so a mid-blast !skeets is read-only.
	int previous = g_Round.duel.blastDamage / pelletDamage;
	g_Round.duel.blastDamage += damage;
	int current = g_Round.duel.blastDamage / pelletDamage;
	if (current >= g_Round.duel.pelletCount)
	{
		current = g_Round.duel.pelletCount;
		g_Round.duel.pelletCount = 0;
	}
	g_Round.duel.pelletHits += current - previous;
}
