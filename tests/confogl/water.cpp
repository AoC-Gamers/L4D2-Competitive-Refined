// The fixture runs the actual movement callback with two riders and two survivors.
#include "../sourcepawn/runner.h"

struct Player {
    cell_t team, flags, victim, speed;
};
static Player players[5];
static cell_t enabled, factor, ready, writes;

int main(int argc, char** argv) {
    auto noop = [](IPluginContext*, const cell_t*) -> cell_t { return 0; };
    const Binding bindings[] = {
        {"__FLOAT_EQ__", [](IPluginContext*, const cell_t* p) -> cell_t { return sp_ctof(p[1]) == sp_ctof(p[2]); }},
        {"__FLOAT_NE__", [](IPluginContext*, const cell_t* p) -> cell_t { return sp_ctof(p[1]) != sp_ctof(p[2]); }},
        {"__FLOAT_MUL__", [](IPluginContext*, const cell_t* p) { return sp_ftoc(sp_ctof(p[1]) * sp_ctof(p[2])); }},
        {"SetPlayer", [](IPluginContext*, const cell_t* p) {
            players[p[1]] = {p[2], p[3], p[4], p[5]};
            return 0;
        }},
        {"Settings", [](IPluginContext*, const cell_t* p) {
            enabled = p[1]; factor = p[2]; ready = p[3];
            return 0;
        }},
        {"Writes", [](IPluginContext*, const cell_t*) { return writes; }},
        {"CreateConVar", [](IPluginContext*, const cell_t*) { return 1; }},
        {"ConVar.AddChangeHook", noop}, {"HookEvent", noop},
        {"ConVar.BoolValue.get", [](IPluginContext*, const cell_t*) { return enabled; }},
        {"ConVar.FloatValue.get", [](IPluginContext*, const cell_t*) { return factor; }},
        {"LGO_IsMatchReady", [](IPluginContext*, const cell_t*) { return ready; }},
        {"IsClientInGame", [](IPluginContext*, const cell_t* p) { return int(players[p[1]].team != 0); }},
        {"IsPlayerAlive", [](IPluginContext*, const cell_t* p) { return int(players[p[1]].team >= 2); }},
        {"GetClientTeam", [](IPluginContext*, const cell_t* p) { return players[p[1]].team; }},
        {"GetEntityFlags", [](IPluginContext*, const cell_t* p) { return players[p[1]].flags; }},
        {"GetEntPropEnt", [](IPluginContext*, const cell_t* p) { return players[p[1]].victim; }},
        {"GetEntPropFloat", [](IPluginContext*, const cell_t* p) { return players[p[1]].speed; }},
        {"SetEntPropFloat", [](IPluginContext*, const cell_t* p) {
            players[p[1]].speed = p[4];
            ++writes;
            return 0;
        }}
    };
    return runFixture(argc, argv, bindings, 4);
}
