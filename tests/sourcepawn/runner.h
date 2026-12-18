// Shared entry point for the SourcePawn fixtures. Each suite supplies its engine bindings.
#pragma once
#include <sp_vm_api.h>
#include <cstdio>
#include <cstring>
#include <dlfcn.h>
#include <memory>

using namespace SourcePawn;

struct Binding { const char* name; SPVM_NATIVE_FUNC fn; };

struct FixtureDebug : IDebugListener {
    bool failed = false;
    void OnDebugSpew(const char*, ...) override {}
    void ReportError(const IErrorReport& report, IFrameIterator& frames) override {
        failed = true;
        std::fprintf(stderr, "VM error: %s\n", report.Message());
        for (; !frames.Done(); frames.Next())
            if (frames.FunctionName())
                std::fprintf(stderr, "VM frame %s at %u\n", frames.FunctionName(), frames.LineNumber());
    }
};

template <size_t N>
int runFixture(int argc, char** argv, const Binding (&bindings)[N], int maxClients) {
    if (argc != 3) return 2;
    void* lib = dlopen(argv[1], RTLD_NOW);
    if (!lib) { std::fprintf(stderr, "%s\n", dlerror()); return 1; }
    auto factory = reinterpret_cast<GetSourcePawnFactoryFn>(dlsym(lib, "GetSourcePawnFactory"));
    if (!factory || !factory(SOURCEPAWN_API_VERSION)) return 1;
    FixtureDebug debug;
    std::unique_ptr<ISourcePawnEnvironment> env(factory(SOURCEPAWN_API_VERSION)->NewEnvironment());
    if (!env || !env->APIv2()->Initialize()) return 1;
    env->APIv2()->SetDebugListener(&debug);
    char error[256];
    std::unique_ptr<IPluginRuntime> vm(env->APIv2()->LoadBinaryFromFile(argv[2], error, sizeof(error)));
    if (!vm) { std::fprintf(stderr, "%s\n", error); return 1; }

    uint32_t index;
    for (auto& b : bindings)
        if (vm->FindNativeByName(b.name, &index) == SP_ERROR_NONE)
            vm->UpdateNativeBinding(index, b.fn, 0, nullptr);
    cell_t local, *clients;
    if (vm->FindPubvarByName("MaxClients", &index) != SP_ERROR_NONE ||
        vm->GetPubvarAddrs(index, &local, &clients) != SP_ERROR_NONE) return 1;
    *clients = maxClients;
    cell_t result = -1;
    auto run = vm->GetFunctionByName("RunTests");
    if (!run || !run->Invoke(&result) || result || debug.failed) {
        std::fprintf(stderr, "%s failed at check %d\n", argv[2], result);
        return 1;
    }
    return 0;
}
