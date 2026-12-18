// Simulate the plugin handoff, count the real consumers' precache requests.
#include "../sourcepawn/runner.h"

static cell_t handoff, state, calls;
static cell_t set(IPluginContext*, const cell_t* p) {
    handoff = p[1];
    state = p[2];
    return 0;
}
static cell_t lookup(IPluginContext* ctx, const cell_t* p) {
    char* name = nullptr;
    ctx->LocalToString(p[1], &name);
    return handoff < 0 || std::strcmp(name, "confogl_match_reloaded") ? 0 : 1;
}
static cell_t compare(IPluginContext* ctx, const cell_t* p) {
    char *a = nullptr, *b = nullptr;
    ctx->LocalToString(p[1], &a);
    ctx->LocalToString(p[2], &b);
    return std::strcmp(a, b);
}

int main(int argc, char** argv) {
    auto noop = [](IPluginContext*, const cell_t*) -> cell_t { return 0; };
    auto precache = [](IPluginContext*, const cell_t*) -> cell_t { ++calls; return 1; };
    const Binding bindings[] = {
        {"SetTransition", set}, {"FindConVar", lookup}, {"strcmp", compare},
        {"PrecacheCalls", [](IPluginContext*, const cell_t*) { return calls; }},
        {"LGO_GetMatchState", [](IPluginContext*, const cell_t*) { return state; }},
        {"LGO_IsMatchReady", [](IPluginContext*, const cell_t*) -> cell_t { return state == 4; }},
        {"ConVar.BoolValue.get", [](IPluginContext*, const cell_t*) { return handoff; }},
        {"PrecacheSound", precache}, {"PrecacheModel", precache}, {"PrecacheGeneric", precache},
        {"FileExists", noop}, {"ConVar.GetString", noop}, {"FormatEx", noop}, {"strcopy", noop},
        {"CreateEntityByName", [](IPluginContext*, const cell_t*) -> cell_t { return -1; }}
    };
    return runFixture(argc, argv, bindings, 2);
}
