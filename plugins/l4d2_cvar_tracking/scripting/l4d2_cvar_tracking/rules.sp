bool ValidName(const char[] name)
{
    if (!name[0] || strlen(name) >= 64)
        return false;
    for (int i = 0; name[i]; i++)
    {
        if (!IsCharAlpha(name[i]) && !IsCharNumeric(name[i]) && name[i] != '_' && name[i] != '.')
            return false;
    }
    return true;
}

int FindRule(const char[] name)
{
    ClientRule rule;
    int count = g_Rules.Length;
    for (int i = 0; i < count; i++)
    {
        g_Rules.GetArray(i, rule, sizeof(rule));
        if (StrEqual(rule.name, name, false))
            return i;
    }
    return -1;
}

bool ParseBound(const char[] value, float &bound)
{
    int length = strlen(value);
    // Reject truncated tokens, trailing garbage, infinities and NaNs.
    return length > 0 && length < 63 && StringToFloatEx(value, bound) == length
        && (view_as<int>(bound) & 0x7F800000) != 0x7F800000;
}

bool ParseRule(ClientRule rule, const char[] low, const char[] high, const char[] action)
{
    rule.logOnly = StrEqual(action, "log", false);
    if (!rule.logOnly && !StrEqual(action, "kick", false))
        return false;

    rule.hasMin = !StrEqual(low, "-");
    rule.hasMax = !StrEqual(high, "-");
    if ((rule.hasMin && !ParseBound(low, rule.minimum)) || (rule.hasMax && !ParseBound(high, rule.maximum)))
        return false;

    return (rule.hasMin || rule.hasMax) && !(rule.hasMin && rule.hasMax && rule.maximum < rule.minimum);
}

bool ReadRules(KeyValues config)
{
    char name[65];
    if (!config.GetSectionName(name, sizeof(name)) || !StrEqual(name, "CvarTracking"))
        return false;
    if (!config.GotoFirstSubKey(false))
        return true;

    do
    {
        if (!config.GetSectionName(name, sizeof(name)) || !ValidName(name) || FindRule(name) != -1)
        {
            LogError("Invalid or duplicate client ConVar: %s", name);
            return false;
        }
        ClientRule rule;
        char low[64], high[64], action[16];
        config.GetString("min", low, sizeof(low), "-");
        config.GetString("max", high, sizeof(high), "-");
        config.GetString("action", action, sizeof(action), "kick");
        if (!ParseRule(rule, low, high, action))
        {
            LogError("Invalid bounds or action for %s", name);
            return false;
        }
        strcopy(rule.name, sizeof(rule.name), name);
        g_Rules.PushArray(rule, sizeof(rule));
    }
    while (config.GotoNextKey(false));
    return true;
}
