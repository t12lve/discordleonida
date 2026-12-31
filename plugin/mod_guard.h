// Optional guard: pauses keyboard shortcuts of other loaded mods (vise-luau.asi scripts + third-party .asi plugins)
// while Discord is open in the foreground. Disabled by default; enabled via the in-app menu or phone_discord.ini.
// Never touches files on disk and restores every IAT slot immediately when Discord closes or unloads.
#pragma once
#include <windows.h>
#include <tlhelp32.h>
#include <atomic>
#include <cstring>
#include <string>
#include <vector>

struct ModGuard {
    void set(bool on, void (*log_fn)(const char*) = nullptr) {
        if (on == active) return;
        if (!on) {
            for (auto& s : slots) {
                if (*s.slot != s.ours) continue;
                DWORD old = 0;
                if (VirtualProtect(s.slot, sizeof(void*), PAGE_READWRITE, &old)) {
                    InterlockedExchangePointer(s.slot, s.orig);
                    VirtualProtect(s.slot, sizeof(void*), old, &old);
                }
            }
            slots.clear();
            active = false;
            Sleep(15);
            return;
        }
        if (!real_async) real_async = (decltype(&GetAsyncKeyState))GetProcAddress(GetModuleHandleW(L"user32.dll"), "GetAsyncKeyState");
        if (!real_sync) real_sync = (decltype(&GetKeyState))GetProcAddress(GetModuleHandleW(L"user32.dll"), "GetKeyState");
        if (!real_async) return;

        HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPMODULE, GetCurrentProcessId());
        if (snap == INVALID_HANDLE_VALUE) return;
        MODULEENTRY32W me{sizeof me};
        int count = 0;
        if (Module32FirstW(snap, &me)) {
            do {
                std::wstring n = me.szModule;
                for (auto& c : n) if (c >= L'A' && c <= L'Z') c += 32;
                if (n.size() < 4 || n.compare(n.size() - 4, 4, L".asi") != 0) continue;
                if (n == L"phone_discord.asi" || n == L"vise-mnk.asi" || n == L"vise-vfs.asi" || n == L"vise-textures.asi") continue;
                bool is_luau = (n == L"vise-luau.asi");
                bool patched = false;
                if (is_luau) {
                    patched |= patch_iat(me.hModule, "GetAsyncKeyState", (void*)luau_async);
                } else {
                    patched |= patch_iat(me.hModule, "GetAsyncKeyState", (void*)other_async);
                    if (real_sync) patched |= patch_iat(me.hModule, "GetKeyState", (void*)other_sync);
                }
                if (patched) count++;
            } while (Module32NextW(snap, &me));
        }
        CloseHandle(snap);
        active = !slots.empty();
        if (active && log_fn && !logged_once) {
            logged_once = true;
            std::string msg = "phone_discord: other mod shortcuts paused (" + std::to_string(count) + " module(s))";
            log_fn(msg.c_str());
        }
    }

private:
    struct Slot { void** slot; void* ours; void* orig; };
    std::vector<Slot> slots;
    bool active = false;
    bool logged_once = false;

    static inline decltype(&GetAsyncKeyState) real_async = nullptr;
    static inline decltype(&GetKeyState) real_sync = nullptr;

    // Keys that phone_discord.luau itself still needs through vise.input while Discord is open.
    static bool luau_allowed(int vk) {
        switch (vk) {
        case VK_LBUTTON: case VK_RBUTTON: case VK_RETURN:
        case VK_HOME: case VK_END: case VK_F5:
        case VK_PRIOR: case VK_NEXT:
        case VK_LEFT: case VK_RIGHT: case VK_UP: case VK_DOWN:
        case VK_ESCAPE:
            return true;
        default:
            return false;
        }
    }

    static SHORT WINAPI luau_async(int vk) {
        if (!luau_allowed(vk)) return 0;
        return real_async ? real_async(vk) : 0;
    }

    static SHORT WINAPI other_async(int vk) {
        if (vk >= 8 && vk <= 254 && vk != VK_ESCAPE) return 0;
        return real_async ? real_async(vk) : 0;
    }

    static SHORT WINAPI other_sync(int vk) {
        if (vk >= 8 && vk <= 254 && vk != VK_ESCAPE) return 0;
        return real_sync ? real_sync(vk) : 0;
    }

    bool patch_iat(HMODULE mod, const char* func_name, void* ours) {
        auto* base = (BYTE*)mod;
        auto* dos = (IMAGE_DOS_HEADER*)base;
        if (!dos || dos->e_magic != IMAGE_DOS_SIGNATURE) return false;
        auto* nt = (IMAGE_NT_HEADERS*)(base + dos->e_lfanew);
        if (nt->Signature != IMAGE_NT_SIGNATURE) return false;
        DWORD rva = nt->OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_IMPORT].VirtualAddress;
        if (!rva) return false;
        for (auto* d = (IMAGE_IMPORT_DESCRIPTOR*)(base + rva); d->Name; d++) {
            if (!d->OriginalFirstThunk || !d->FirstThunk) continue;
            auto* orig = (IMAGE_THUNK_DATA*)(base + d->OriginalFirstThunk);
            auto* thunk = (IMAGE_THUNK_DATA*)(base + d->FirstThunk);
            for (; orig->u1.AddressOfData; orig++, thunk++) {
                if (IMAGE_SNAP_BY_ORDINAL(orig->u1.Ordinal)) continue;
                const char* name = ((IMAGE_IMPORT_BY_NAME*)(base + orig->u1.AddressOfData))->Name;
                if (strcmp(name, func_name) != 0) continue;
                void** slot = (void**)&thunk->u1.Function;
                void* prev = *slot;
                if (prev == ours) return true;
                DWORD old = 0;
                if (!VirtualProtect(slot, sizeof(void*), PAGE_READWRITE, &old)) return false;
                InterlockedExchangePointer(slot, ours);
                VirtualProtect(slot, sizeof(void*), old, &old);
                slots.push_back({slot, ours, prev});
                return true;
            }
        }
        return false;
    }
};
