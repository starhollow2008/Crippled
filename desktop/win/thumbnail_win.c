#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <shobjidl.h>
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>

int32_t crippled_thumbnail_rgba(
    const uint8_t *path,
    size_t path_len,
    uint32_t max_w,
    uint32_t max_h,
    uint8_t *rgba,
    size_t rgba_cap,
    uint32_t *out_w,
    uint32_t *out_h
) {
    if (out_w == NULL || out_h == NULL) return 0;
    *out_w = 0;
    *out_h = 0;
    if (path == NULL || path_len == 0 || path_len > INT_MAX || max_w == 0 || max_h == 0 || rgba == NULL) return 0;

    int32_t result = 0;
    wchar_t *wide_path = NULL;
    uint8_t *bgra = NULL;
    IShellItemImageFactory *factory = NULL;
    HBITMAP bitmap = NULL;
    bool uninitialize_com = false;

    int wide_len = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, (const char *)path, (int)path_len, NULL, 0);
    if (wide_len <= 0 || (size_t)wide_len > SIZE_MAX / sizeof(wchar_t) - 1) goto cleanup;
    wide_path = (wchar_t *)malloc(((size_t)wide_len + 1) * sizeof(wchar_t));
    if (wide_path == NULL) goto cleanup;
    if (MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, (const char *)path, (int)path_len, wide_path, wide_len) != wide_len) goto cleanup;
    wide_path[wide_len] = L'\0';

    HRESULT apartment = CoInitializeEx(NULL, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    if (SUCCEEDED(apartment)) uninitialize_com = true;
    else if (apartment != RPC_E_CHANGED_MODE) goto cleanup;

    HRESULT hr = SHCreateItemFromParsingName(wide_path, NULL, &IID_IShellItemImageFactory, (void **)&factory);
    if (FAILED(hr) || factory == NULL) goto cleanup;

    SIZE requested = { (LONG)max_w, (LONG)max_h };
    hr = IShellItemImageFactory_GetImage(factory, requested, SIIGBF_THUMBNAILONLY | SIIGBF_RESIZETOFIT, &bitmap);
    if (FAILED(hr) || bitmap == NULL) goto cleanup;

    BITMAP bm = {0};
    if (GetObjectW(bitmap, sizeof(bm), &bm) != sizeof(bm) || bm.bmWidth <= 0 || bm.bmHeight <= 0) goto cleanup;
    uint32_t width = (uint32_t)bm.bmWidth;
    uint32_t height = (uint32_t)bm.bmHeight;
    if (width > max_w || height > max_h || (size_t)width > SIZE_MAX / 4 / (size_t)height) goto cleanup;
    size_t byte_count = (size_t)width * (size_t)height * 4;
    if (byte_count > rgba_cap) goto cleanup;
    bgra = (uint8_t *)malloc(byte_count);
    if (bgra == NULL) goto cleanup;

    BITMAPINFO info = {0};
    info.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
    info.bmiHeader.biWidth = (LONG)width;
    info.bmiHeader.biHeight = -(LONG)height;
    info.bmiHeader.biPlanes = 1;
    info.bmiHeader.biBitCount = 32;
    info.bmiHeader.biCompression = BI_RGB;
    HDC dc = GetDC(NULL);
    if (dc == NULL) goto cleanup;
    int copied = GetDIBits(dc, bitmap, 0, height, bgra, &info, DIB_RGB_COLORS);
    ReleaseDC(NULL, dc);
    if (copied != (int)height) goto cleanup;

    bool any_alpha = false;
    for (size_t i = 3; i < byte_count; i += 4) {
        if (bgra[i] != 0) { any_alpha = true; break; }
    }
    for (size_t i = 0; i < byte_count; i += 4) {
        rgba[i] = bgra[i + 2];
        rgba[i + 1] = bgra[i + 1];
        rgba[i + 2] = bgra[i];
        rgba[i + 3] = any_alpha ? bgra[i + 3] : 255;
    }
    *out_w = width;
    *out_h = height;
    result = 1;

cleanup:
    if (bitmap != NULL) DeleteObject(bitmap);
    if (factory != NULL) IShellItemImageFactory_Release(factory);
    if (uninitialize_com) CoUninitialize();
    free(bgra);
    free(wide_path);
    return result;
}
