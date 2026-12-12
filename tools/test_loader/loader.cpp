// Tests only: a stand-in for another mod's DLL loader (such as "dinput8.dll hooks" on Nexus), to check that DDDA
// Coop runs when such a loader loads it as coop_dinput8.dll. It is the game's dinput8.dll: it forwards
// DirectInput8Create to the system DLL and loads every DLL named in loader_test.ini (one per line, next to the
// game) from its DllMain; a line "late" first loads them at the first DirectInput8Create call instead.
// Build: tools\test_loader\build.ps1 -> build\test_loader\dinput8.dll
#include <windows.h>

#include <cstdio>
#include <cstring>

using DirectInput8Create_t = HRESULT(WINAPI *)(HINSTANCE, DWORD, REFIID, LPVOID *, LPUNKNOWN);
static DirectInput8Create_t g_real = nullptr;
static bool g_late = false, g_loaded = false;

static void load_listed()
{
    if (g_loaded)
        return;
    g_loaded = true;
    FILE *f = fopen("loader_test.ini", "r");
    if (!f)
        return;
    char line[MAX_PATH];
    while (fgets(line, sizeof line, f)) {
        line[strcspn(line, "\r\n")] = 0;
        if (!line[0] || line[0] == ';' || strcmp(line, "late") == 0)
            continue;
        if (strcmp(line, "tls_fill") == 0) { // take TLS indexes up to 64, as other mods may: the next DLL gets 64+
            DWORD i = 0, n = 0;
            while ((i = TlsAlloc()) != TLS_OUT_OF_INDEXES && i < 63)
                ++n;
            FILE *o = fopen("loader_test.log", "a");
            if (o) {
                fprintf(o, "tls_fill: %lu indexes taken, last %lu\n", n + 1, i);
                fclose(o);
            }
            continue;
        }
        HMODULE m = LoadLibraryA(line);
        FILE *o = fopen("loader_test.log", "a");
        if (o) {
            fprintf(o, "loaded %s: %p (error %lu)\n", line, (void *)m, m ? 0ul : GetLastError());
            fclose(o);
        }
    }
    fclose(f);
}

extern "C" __declspec(dllexport) HRESULT WINAPI DirectInput8Create(HINSTANCE inst, DWORD ver, REFIID riid, LPVOID *out, LPUNKNOWN outer)
{
    if (g_late)
        load_listed();
    if (!g_real) {
        char path[MAX_PATH];
        GetSystemDirectoryA(path, MAX_PATH);
        lstrcatA(path, "\\dinput8.dll");
        if (HMODULE h = LoadLibraryA(path))
            g_real = reinterpret_cast<DirectInput8Create_t>(GetProcAddress(h, "DirectInput8Create"));
    }
    return g_real ? g_real(inst, ver, riid, out, outer) : E_FAIL;
}

BOOL WINAPI DllMain(HINSTANCE inst, DWORD reason, LPVOID)
{
    if (reason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(inst);
        FILE *f = fopen("loader_test.ini", "r");
        char line[64];
        while (f && fgets(line, sizeof line, f))
            if (strncmp(line, "late", 4) == 0)
                g_late = true;
        if (f)
            fclose(f);
        if (!g_late)
            load_listed();
    }
    return TRUE;
}
