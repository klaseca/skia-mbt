#if defined(_WIN32) && defined(MOONBIT_SKIA_PROJECT_RUNTIME)
#include <windows.h>
#include "skia-project-runtime.h"

static void __cdecl preload_skia(void) {
    if (LoadLibraryExW(L"libSkiaSharp.dll", NULL,
                       LOAD_LIBRARY_SEARCH_APPLICATION_DIR | LOAD_LIBRARY_SEARCH_SYSTEM32) == NULL) {
        LoadLibraryExW(SKIA_PROJECT_RUNTIME, NULL,
                       LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS);
    }
}

#pragma section(".CRT$XCU", read)
__declspec(allocate(".CRT$XCU"))
void (__cdecl *const moonbit_skia_preload)(void) = preload_skia;
#endif
