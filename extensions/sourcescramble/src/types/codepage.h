#pragma once

class CodePageHandler : public IHandleTypeDispatch {
public:
	void OnHandleDestroy(HandleType_t type, void *object) override;
};

extern HandleType_t g_CodePageType;
extern const sp_nativeinfo_t g_CodePageNatives[];
