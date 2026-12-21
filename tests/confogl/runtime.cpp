// Exercise the compiled match module with simulated SourceMod handles.
#include "../sourcepawn/runner.h"

#include <cmath>
#include <string>

static cell_t add(IPluginContext*, const cell_t* p) { return sp_ftoc(sp_ctof(p[1]) + sp_ctof(p[2])); }
static cell_t subtract(IPluginContext*, const cell_t* p) { return sp_ftoc(sp_ctof(p[1]) - sp_ctof(p[2])); }
static cell_t gt(IPluginContext*, const cell_t* p) { return sp_ctof(p[1]) > sp_ctof(p[2]); }
static cell_t lt(IPluginContext*, const cell_t* p) { return sp_ctof(p[1]) < sp_ctof(p[2]); }
static cell_t roundUp(IPluginContext*, const cell_t* p) { return std::ceil(sp_ctof(p[1])); }
static cell_t noSeparator(IPluginContext*, const cell_t*) { return -1; }
static cell_t noop(IPluginContext*, const cell_t*) { return 0; }
static cell_t yes(IPluginContext*, const cell_t*) { return 1; }
// The fixture uses handle 11 for a zero-valued ConVar.
static cell_t limit(IPluginContext*, const cell_t* p) { return sp_ftoc(p[1] == 11 ? 0.0f : 7.0f); }
static cell_t botReleases, finishing;
static cell_t enabled(IPluginContext*, const cell_t* p) { return p[1] == 14 ? finishing : p[1] != 11; }
static cell_t timerInterval, timerFlags;
static cell_t timer(IPluginContext*, const cell_t*) {
    static int serial = 100;
    return ++serial;
}
static char* text(IPluginContext* ctx, cell_t address) {
    char* value = nullptr;
    ctx->LocalToString(address, &value);
    return value;
}
// Track sb_all_bot_game and its saved value across simulated profile reloads.
static std::string botGame = "0", originalBotGame;
static cell_t getString(IPluginContext* ctx, const cell_t* p) {
    if (p[1] == 13 || p[1] == 15)
        ctx->StringToLocal(p[2], p[3], (p[1] == 13 ? botGame : originalBotGame).c_str());
    return 0;
}
static cell_t setString(IPluginContext* ctx, const cell_t* p) {
    if (p[1] == 15) originalBotGame = text(ctx, p[2]);
    if (p[1] == 13) {
        botGame = text(ctx, p[2]);
        if (botGame == "0") ++botReleases;
    }
    return 0;
}
static cell_t copy(IPluginContext* ctx, const cell_t* args) {
    auto value = text(ctx, args[3]);
    ctx->StringToLocal(args[1], args[2], value);
    return std::strlen(value);
}
static cell_t compare(IPluginContext* ctx, const cell_t* args) {
    return std::strcmp(text(ctx, args[1]), text(ctx, args[2]));
}
static cell_t length(IPluginContext* ctx, const cell_t* args) {
    return std::strlen(text(ctx, args[1]));
}

// ClientSettings uses a fixed rule table in the fixture. Expose the index
// read by GetArray so the query can verify its callback ID independently.
static cell_t ruleCount = 59, lastRule;
int main(int argc, char** argv) {
    const Binding bindings[] = {
        {"float", [](IPluginContext*, const cell_t* p) { return sp_ftoc(float(p[1])); }},
        {"__FLOAT_DIV__", [](IPluginContext*, const cell_t* p) { return sp_ftoc(sp_ctof(p[1]) / sp_ctof(p[2])); }},
        {"__FLOAT_ADD__", add}, {"__FLOAT_SUB__", subtract}, {"__FLOAT_GT__", gt},
        {"__FLOAT_LT__", lt}, {"RoundToCeil", roundUp},
        {"SetRuleCount", [](IPluginContext*, const cell_t* p) { return ruleCount = p[1]; }},
        {"ReadRule", [](IPluginContext*, const cell_t*) { return lastRule; }},
        {"ArrayList.Length.get", [](IPluginContext*, const cell_t*) { return ruleCount; }},
        {"ArrayList.GetArray", [](IPluginContext*, const cell_t* p) { return lastRule = p[2]; }},
        {"ArrayList.Clear", noop}, {"StringMap.Clear", noop},
        {"IsClientConnected", yes}, {"IsClientInGame", yes}, {"IsClientInKickQueue", noop},
        {"CreateTimer", [](IPluginContext* ctx, const cell_t* p) {
            timerInterval = p[1];
            timerFlags = p[4];
            return timer(ctx, p);
        }},
        {"IsBatchTimer", [](IPluginContext*, const cell_t*) -> cell_t {
            return sp_ctof(timerInterval) == 0.1f && timerFlags == 1;
        }},
        {"CloseHandle", yes}, {"Handle.~Handle", yes},
        {"ConVar.FloatValue.get", limit}, {"ConVar.GetString", getString},
        {"ConVar.BoolValue.get", enabled},
        {"ConVar.SetInt", [](IPluginContext*, const cell_t* p) -> cell_t {
            if (p[1] == 14) finishing = p[2];
            return 0;
        }},
        {"BotReleases", [](IPluginContext*, const cell_t*) { return botReleases; }},
        {"ConVar.SetString", setString},
        {"SplitString", noSeparator},
        {"strcopy", copy}, {"strcmp", compare}, {"strlen", length},
        {"GetCurrentMap", noop},
        {"DataPack.DataPack", timer}, {"DataPack.WriteString", noop},
        {"LogMessage", noop}, {"PrintToServer", noop}, {"LogError", noop}
    };
    return runFixture(argc, argv, bindings, 18);
}
