#pragma once

#include <sourcehook.h>
#include <sh_memory.h>
#include <cstdint>
#include <vector>

#if !defined(WIN32)
#include <unistd.h>
#endif

// Snapshot permissions for one operation. A failed restore keeps its entries
// so that cleanup can retry without mistaking a temporary permission for the
// original protection. Calls run synchronously on the SourceMod game thread.
class PatchPages {
public:
	bool Inspect(uintptr_t start, size_t writeSize, size_t verifySize) {
		if (!Restore() || !start || !writeSize)
			return false;
		const size_t span = writeSize > verifySize ? writeSize : verifySize;
		if (span - 1 > UINTPTR_MAX - start)
			return false;

#ifdef WIN32
		SYSTEM_INFO system;
		GetSystemInfo(&system);
		pageSize = system.dwPageSize;
#else
		const long size = sysconf(_SC_PAGESIZE);
		if (size <= 0 || size != PAGESIZE)
			return false;
		pageSize = static_cast<size_t>(size);
#endif
		const uintptr_t lastByte = start + (span - 1);
		const uintptr_t lastPage = lastByte - lastByte % pageSize;
		const uintptr_t lastWrite = start + (writeSize - 1);
		for (uintptr_t addr = start - start % pageSize; ; addr += pageSize) {
			Page page{};
			page.address = reinterpret_cast<void *>(addr);
			if (!Query(page)) {
				pages.clear();
				return false;
			}
			if (addr <= lastWrite && page.original != page.writable)
				pages.push_back(page);
			if (addr == lastPage)
				return true;
		}
	}

	// A detour changes its own entry point outside MemoryPatch. Only track a
	// signature that started RX. Never grant execute or revoke existing writes.
	bool CaptureCodePage(uintptr_t address) {
		if (!Inspect(address, 1, 0) || pages.size() != 1)
			return false;
#ifdef WIN32
		return pages.front().original == PAGE_EXECUTE_READ;
#else
		return pages.front().original == (SH_MEM_READ | SH_MEM_EXEC);
#endif
	}

	bool RestoreCodePage() {
		if (pages.size() != 1)
			return false;
		const Page &saved = pages.front();
		Page current{};
		current.address = saved.address;
		if (!Query(current))
			return false;
		if (current.original == saved.original)
			return true;
		return current.original == saved.writable && Set(saved, saved.original);
	}

	bool Open() {
		for (auto &page : pages) {
			if (!Set(page, page.writable)) {
				Restore();
				return false;
			}
			page.changed = true;
		}
		return true;
	}

	bool Restore() {
		bool ok = true;
		for (auto it = pages.rbegin(); it != pages.rend(); ++it) {
			if (!it->changed)
				continue;
			if (Set(*it, it->original))
				it->changed = false;
			else
				ok = false;
		}
		if (ok)
			pages.clear();
		return ok;
	}

	~PatchPages() { Restore(); }

private:
#ifdef WIN32
	using Protection = DWORD;
#else
	using Protection = int;
#endif
	struct Page {
		void *address;
		Protection original, writable;
		bool changed;
	};
	std::vector<Page> pages;
	size_t pageSize = 0;

	static bool Query(Page &page) {
#ifdef WIN32
		MEMORY_BASIC_INFORMATION region{};
		if (!VirtualQuery(page.address, &region, sizeof(region)) || region.State != MEM_COMMIT)
			return false;
		page.original = region.Protect;
		// Reject guard, inaccessible and unusual modifier combinations. Preserve
		// write-copy mappings instead of replacing their sharing semantics.
		switch (page.original) {
			case PAGE_READONLY: page.writable = PAGE_READWRITE; break;
			case PAGE_EXECUTE_READ: page.writable = PAGE_EXECUTE_READWRITE; break;
			case PAGE_READWRITE:
			case PAGE_EXECUTE_READWRITE:
			case PAGE_WRITECOPY:
			case PAGE_EXECUTE_WRITECOPY: page.writable = page.original; break;
			default: return false;
		}
#else
		if (!SourceHook::GetPageBits(page.address, &page.original) || !(page.original & SH_MEM_READ))
			return false;
		page.writable = page.original | SH_MEM_WRITE;
#endif
		return true;
	}

	bool Set(const Page &page, Protection mode) const {
#ifdef WIN32
		DWORD old;
		return VirtualProtect(page.address, pageSize, mode, &old) != 0;
#else
		return SourceHook::SetMemAccess(page.address, pageSize, mode);
#endif
	}
};
