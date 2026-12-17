// Run the production SourcePawn code with a single human and a deterministic clock.
#include <sp_vm_api.h>
#include <cstdio>
#include <cstring>
#include <dlfcn.h>
#include <memory>

using namespace SourcePawn;

static cell_t noop(IPluginContext*, const cell_t*) { return 0; }
static cell_t yes(IPluginContext*, const cell_t*) { return 1; }
static cell_t survivor(IPluginContext*, const cell_t*) { return 2; }
static cell_t timer(IPluginContext*, const cell_t*) {
    static int id = 100;
    return ++id;
}
static char* str(IPluginContext* ctx, cell_t offset) {
    char* s = nullptr;
    ctx->LocalToString(offset, &s);
    return s;
}
static cell_t copy(IPluginContext* ctx, const cell_t* p) {
    const char* src = str(ctx, p[3]);
    ctx->StringToLocal(p[1], p[2], src);
    return std::strlen(src);
}
static cell_t trim(IPluginContext* ctx, const cell_t* p) {
    char* dest = str(ctx, p[1]);
    char* start = dest + std::strspn(dest, " \t\r\n");
    size_t length = std::strlen(start);
    while (length && std::strchr(" \t\r\n", start[length - 1])) --length;
    std::memmove(dest, start, length);
    dest[length] = 0;
    return length;
}
static cell_t compare(IPluginContext* ctx, const cell_t* p) {
    return std::strcmp(str(ctx, p[1]), str(ctx, p[2]));
}

// Simulate the panel's clock formats. Keep phrase keys visible to the tests.
static cell_t phrase(IPluginContext* ctx, const cell_t* p) {
    const char* format = str(ctx, p[3]);
    char buffer[256] = {};
    if (std::strcmp(format, "%T") == 0) {
        const char* key = str(ctx, p[4]);
        if (std::strncmp(key, "PanelWaiting", 12) == 0 && p[0] >= 6)
            std::snprintf(buffer, sizeof(buffer), "%s: %s", key, str(ctx, p[6]));
        else
            std::snprintf(buffer, sizeof(buffer), "%s", key);
    } else if (!std::strcmp(format, "%02d:%02d") || !std::strcmp(format, "%s · %02d:%02d")) {
        cell_t *minutes, *seconds;
        if (ctx->LocalToPhysAddr(p[p[0]-1], &minutes) != SP_ERROR_NONE ||
            ctx->LocalToPhysAddr(p[p[0]], &seconds) != SP_ERROR_NONE) return 0;
        if (p[0] == 6)
            std::snprintf(buffer, sizeof(buffer), "%s · %02d:%02d", str(ctx, p[4]), *minutes, *seconds);
        else
            std::snprintf(buffer, sizeof(buffer), "%02d:%02d", *minutes, *seconds);
    }
    ctx->StringToLocal(p[1], p[2], buffer);
    return std::strlen(buffer);
}

int main(int argc, char** argv) {
    if (argc != 3) return 2;
    void* lib = dlopen(argv[1], RTLD_NOW);
    if (!lib) { std::fprintf(stderr, "%s\n", dlerror()); return 1; }
    auto factory = reinterpret_cast<GetSourcePawnFactoryFn>(dlsym(lib, "GetSourcePawnFactory"));
    if (!factory || !factory(SOURCEPAWN_API_VERSION)) return 1;
    std::unique_ptr<ISourcePawnEnvironment> env(factory(SOURCEPAWN_API_VERSION)->NewEnvironment());
    if (!env || !env->APIv2()->Initialize()) return 1;
    char error[256];
    std::unique_ptr<IPluginRuntime> vm(env->APIv2()->LoadBinaryFromFile(argv[2], error, sizeof(error)));
    if (!vm) { std::fprintf(stderr, "%s\n", error); return 1; }

    struct Binding { const char* name; SPVM_NATIVE_FUNC fn; };
    const Binding bindings[] = {
        {"IsClientInGame", yes}, {"IsFakeClient", noop}, {"GetClientTeam", survivor},
        {"FindConVar", noop}, {"GetEngineTime", noop}, {"ConVar.BoolValue.get", yes}, {"ConVar.BoolValue.set", noop}, {"ConVar.IntValue.get", noop},
        {"FakeClientCommand", noop}, {"SetEntPropFloat", noop}, {"HookEvent", noop},
        {"UnhookEvent", noop}, {"AddCommandListener", noop}, {"RemoveCommandListener", noop},
        {"PrintHintTextToAll", noop}, {"CreateTimer", timer}, {"CloseHandle", yes},
        {"FormatEx", phrase}, {"strcopy", copy}, {"strcmp", compare}, {"TrimString", trim}
    };
    uint32_t index;
    for (auto& b : bindings)
        if (vm->FindNativeByName(b.name, &index) == SP_ERROR_NONE)
            vm->UpdateNativeBinding(index, b.fn, 0, nullptr);
    cell_t local, *clients;
    if (vm->FindPubvarByName("MaxClients", &index) != SP_ERROR_NONE ||
        vm->GetPubvarAddrs(index, &local, &clients) != SP_ERROR_NONE) return 1;
    *clients = 1;
    cell_t result = -1;
    auto run = vm->GetFunctionByName("RunTests");
    if (!run || !run->Invoke(&result) || result) {
        std::fprintf(stderr, "%s failed at check %d\n", argv[2], result);
        return 1;
    }
    return 0;
}
