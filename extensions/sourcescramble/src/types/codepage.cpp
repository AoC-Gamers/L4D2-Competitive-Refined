#include "extension.h"
#include "codepage.h"
#include "page_access.h"
#include <memory>

HandleType_t g_CodePageType = 0;

void CodePageHandler::OnHandleDestroy(HandleType_t type, void *object) {
	std::unique_ptr<PatchPages> guard(static_cast<PatchPages *>(object));
	if (!guard->RestoreCodePage())
		smutils->LogError(myself, "Failed to restore detour page permissions on handle close");
}

static cell_t Capture(IPluginContext *context, const cell_t *params) {
	HandleError err;
	auto *config = gameconfs->ReadHandle(params[1], nullptr, &err);
	if (!config)
		return context->ThrowNativeError("Invalid game config handle (error %d)", err);
	char *signature;
	context->LocalToString(params[2], &signature);
	void *address = nullptr;
	if (!config->GetMemSig(signature, &address) || !address)
		return BAD_HANDLE;

	auto guard = std::make_unique<PatchPages>();
	if (!guard->CaptureCodePage(reinterpret_cast<uintptr_t>(address)))
		return BAD_HANDLE;
	auto handle = g_pHandleSys->CreateHandle(g_CodePageType, guard.get(),
		context->GetIdentity(), myself->GetIdentity(), &err);
	if (handle != BAD_HANDLE)
		guard.release();
	return handle;
}

static cell_t Restore(IPluginContext *context, const cell_t *params) {
	HandleSecurity security(context->GetIdentity(), myself->GetIdentity());
	void *object = nullptr;
	auto err = g_pHandleSys->ReadHandle(params[1], g_CodePageType, &security, &object);
	if (err != HandleError_None)
		return context->ThrowNativeError("Invalid CodePageGuard handle (error %d)", err);
	return static_cast<PatchPages *>(object)->RestoreCodePage();
}

const sp_nativeinfo_t g_CodePageNatives[] = {
	{ "CodePageGuard.Capture", Capture },
	{ "CodePageGuard.Restore", Restore },
	{ nullptr, nullptr },
};
