#include "extension.h"
#include "mempatch.h"

#include "memory_patch.h"

HandleType_t g_MemoryPatchType = 0;

void MemoryPatchHandler::OnHandleDestroy(HandleType_t type, void* object) {
	delete (MemoryPatch*) object;
}

HandleError ReadMemoryPatchHandle(Handle_t hndl, MemoryPatch **memoryPatch) {
	HandleSecurity sec(NULL, myself->GetIdentity());
	return g_pHandleSys->ReadHandle(hndl, g_MemoryPatchType, &sec, (void **) memoryPatch);
}

/* static MemoryPatch FromGameConfig(Handle gamedata, const char[] name); */
cell_t sm_MemoryPatchLoadFromConfig(IPluginContext *pContext, const cell_t *params) {
	// TODO look up name in g_MemPatchCache, store reference to handle on success
	char *name;
	pContext->LocalToString(params[2], &name);
	
	const MemPatchGameConfig::MemoryPatchInfo* pInfo = g_MemPatchConfig.GetInfo(name);
	if (!pInfo) {
		return pContext->ThrowNativeError("Invalid patch name %s", name);
	}
	
	const auto& info = *pInfo;
	
	Handle_t hndl = static_cast<Handle_t>(params[1]);
	
	HandleError err;
	IGameConfig *pConfig = gameconfs->ReadHandle(hndl, nullptr, &err);
	if (!pConfig) {
		return pContext->ThrowNativeError("Invalid game config handle %x (error %d)", hndl, err);
	}
	void* addr;
	if (!pConfig->GetMemSig(info.signature.c_str(), &addr)) {
		return pContext->ThrowNativeError("Failed to locate signature for '%s' (mempatch '%s')", info.signature.c_str(), name);
	}
	
	MemoryPatch *pMemoryPatch = new MemoryPatch((uintptr_t) addr, info);
	
	return g_pHandleSys->CreateHandle(g_MemoryPatchType, pMemoryPatch,
			pContext->GetIdentity(), myself->GetIdentity(), NULL);
}

cell_t sm_MemoryPatchValidate(IPluginContext *pContext, const cell_t *params) {
	Handle_t hndl = static_cast<Handle_t>(params[1]);
	
	MemoryPatch *pMemoryPatch;
	HandleError err;
	if ((err = ReadMemoryPatchHandle(hndl, &pMemoryPatch)) != HandleError_None) {
		return pContext->ThrowNativeError("Invalid MemoryPatch handle %x (error %d)", hndl, err);
	}
	
	return pMemoryPatch->Verify();
}

cell_t sm_MemoryPatchEnable(IPluginContext *pContext, const cell_t *params) {
	Handle_t hndl = static_cast<Handle_t>(params[1]);
	
	MemoryPatch *pMemoryPatch;
	HandleError err;
	if ((err = ReadMemoryPatchHandle(hndl, &pMemoryPatch)) != HandleError_None) {
		return pContext->ThrowNativeError("Invalid MemoryPatch handle %x (error %d)", hndl, err);
	}
	return pMemoryPatch->Enable();
}

cell_t sm_MemoryPatchDisable(IPluginContext *pContext, const cell_t *params) {
	Handle_t hndl = static_cast<Handle_t>(params[1]);
	
	MemoryPatch *pMemoryPatch;
	HandleError err;
	if ((err = ReadMemoryPatchHandle(hndl, &pMemoryPatch)) != HandleError_None) {
		return pContext->ThrowNativeError("Invalid MemoryPatch handle %x (error %d)", hndl, err);
	}
	
	if (!pMemoryPatch->Disable())
		return pContext->ThrowNativeError("Failed to restore MemoryPatch bytes or permissions");
	return true;
}

cell_t sm_MemoryPatchPropAddressGet(IPluginContext *pContext, const cell_t *params) {
#ifndef PLATFORM_64BITS
	Handle_t hndl = static_cast<Handle_t>(params[1]);
	
	MemoryPatch *pMemoryPatch;
	HandleError err;
	if ((err = ReadMemoryPatchHandle(hndl, &pMemoryPatch)) != HandleError_None) {
		return pContext->ThrowNativeError("Invalid MemoryPatch handle %x (error %d)", hndl, err);
	}
	
	return pMemoryPatch->pAddress;
#else
	return pContext->ThrowNativeError("MemoryPatch.Address is not implemented for 64-bit platforms");
#endif
}