#pragma once

#include "userconf/mempatches.h"
#include "page_access.h"
#include <cstring>

class MemoryPatch {
public:
	MemoryPatch(uintptr_t base, const MemPatchGameConfig::MemoryPatchInfo &info)
		: pAddress(base && info.offset <= UINTPTR_MAX - base ? base + info.offset : 0),
		  config(info) {}

	bool Verify() {
		if (!pAddress || config.vecPatch.empty())
			return false;
		if (config.restorePermissions &&
			!pages.Inspect(pAddress, config.vecPatch.size(), config.vecVerify.size()))
			return false;
		const auto *data = reinterpret_cast<const uint8_t *>(pAddress);
		for (size_t i = 0; i < config.vecVerify.size(); ++i) {
			const auto expected = config.vecVerify[i];
			if (expected != '*' && data[i] != expected)
				return false;
		}
		return true;
	}

	bool Enable() {
		if (!original.empty() || !Verify())
			return false;

		const auto *data = reinterpret_cast<const uint8_t *>(pAddress);
		ByteVector replacement = config.vecPatch;
		original.assign(data, data + replacement.size());
		for (size_t i = 0; i < replacement.size() && i < config.vecPreserve.size(); ++i) {
			const uint8_t mask = config.vecPreserve[i];
			replacement[i] = (replacement[i] & ~mask) | (original[i] & mask);
		}

		// Existing consumers may write through MemoryPatch.Address after Enable.
		if (config.restorePermissions ? !pages.Open() :
			!SourceHook::SetMemAccess(reinterpret_cast<void *>(pAddress), replacement.size(),
				SH_MEM_READ | SH_MEM_WRITE | SH_MEM_EXEC)) {
			original.clear();
			return false;
		}
		if (Write(replacement))
			return true;

		// The bytes changed but flushing or closing the pages failed. Keep
		// the backup until a successful rollback, including on handle close.
		if (!Disable())
			smutils->LogError(myself, "Rollback failed for patch '%s'", config.signature.c_str());
		return false;
	}

	bool Disable() {
		if (!pages.Restore())
			return false;
		if (original.empty())
			return true;
		if (config.restorePermissions &&
			(!pages.Inspect(pAddress, original.size(), 0) || !pages.Open()))
			return false;
		if (!Write(original))
			return false;
		original.clear();
		return true;
	}

	~MemoryPatch() {
		if (!Disable())
			smutils->LogError(myself, "Cleanup failed for patch '%s'", config.signature.c_str());
	}

	const uintptr_t pAddress;

private:
	bool Write(const ByteVector &bytes) {
		auto *target = reinterpret_cast<uint8_t *>(pAddress);
		std::memcpy(target, bytes.data(), bytes.size());
		if (!config.restorePermissions)
			return true;
		const bool restored = pages.Restore();
#ifdef WIN32
		return FlushInstructionCache(GetCurrentProcess(), target, bytes.size()) && restored;
#else
		__builtin___clear_cache(reinterpret_cast<char *>(target),
			reinterpret_cast<char *>(target + bytes.size()));
		return restored;
#endif
	}

	const MemPatchGameConfig::MemoryPatchInfo config;
	ByteVector original;
	PatchPages pages;
};
