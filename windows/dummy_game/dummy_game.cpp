#ifndef UNICODE
#define UNICODE
#endif
#ifndef _UNICODE
#define _UNICODE
#endif

#include <windows.h>
#include <dwmapi.h>
#include <shellapi.h>
#include <string>
#include <vector>

#ifndef DWMWA_USE_IMMERSIVE_DARK_MODE
#define DWMWA_USE_IMMERSIVE_DARK_MODE 20
#endif

namespace {

std::wstring g_display_name = L"Oryvex Game";
HFONT g_title_font = nullptr;
HFONT g_sub_font = nullptr;
HFONT g_hint_font = nullptr;
std::vector<HANDLE> g_font_handles;
bool g_loaded_inter_display = false;
bool g_loaded_inter = false;

bool LoadEmbeddedFont(HINSTANCE hInstance, int resId) {
  HRSRC hRes = FindResourceW(hInstance, MAKEINTRESOURCEW(resId), RT_RCDATA);
  if (!hRes) return false;
  DWORD size = SizeofResource(hInstance, hRes);
  if (size == 0) return false;
  HGLOBAL hMem = LoadResource(hInstance, hRes);
  if (!hMem) return false;
  void* data = LockResource(hMem);
  if (!data) return false;
  DWORD installed = 0;
  HANDLE hFont = AddFontMemResourceEx(data, size, nullptr, &installed);
  if (hFont && installed > 0) {
    g_font_handles.push_back(hFont);
    return true;
  }
  return false;
}

void EnablePerMonitorDpiAwareness() {
  HMODULE user32 = GetModuleHandleW(L"user32.dll");
  if (!user32) return;
  using SetDpiCtxFn = BOOL(WINAPI*)(DPI_AWARENESS_CONTEXT);
  auto fn = reinterpret_cast<SetDpiCtxFn>(
      GetProcAddress(user32, "SetProcessDpiAwarenessContext"));
  if (fn) {
    fn(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
  }
}

int ScalePx(int px, UINT dpi) {
  return MulDiv(px, static_cast<int>(dpi), 96);
}

void CreateFontsForDpi(UINT dpi) {
  if (g_title_font) DeleteObject(g_title_font);
  if (g_sub_font) DeleteObject(g_sub_font);
  if (g_hint_font) DeleteObject(g_hint_font);

  const wchar_t* displayFace = g_loaded_inter_display
      ? L"Inter Display"
      : (g_loaded_inter ? L"Inter" : L"Segoe UI");
  const wchar_t* sansFace = g_loaded_inter ? L"Inter" : L"Segoe UI";

  g_title_font = CreateFontW(
      -ScalePx(24, dpi), 0, 0, 0, FW_BOLD, FALSE, FALSE, FALSE,
      DEFAULT_CHARSET, OUT_TT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY,
      DEFAULT_PITCH | FF_SWISS, displayFace);
  g_sub_font = CreateFontW(
      -ScalePx(13, dpi), 0, 0, 0, FW_SEMIBOLD, FALSE, FALSE, FALSE,
      DEFAULT_CHARSET, OUT_TT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY,
      DEFAULT_PITCH | FF_SWISS, sansFace);
  g_hint_font = CreateFontW(
      -ScalePx(12, dpi), 0, 0, 0, FW_NORMAL, FALSE, FALSE, FALSE,
      DEFAULT_CHARSET, OUT_TT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY,
      DEFAULT_PITCH | FF_SWISS, sansFace);
}

UINT GetWindowDpiSafe(HWND hwnd) {
  HMODULE user32 = GetModuleHandleW(L"user32.dll");
  if (user32) {
    using GetDpiFn = UINT(WINAPI*)(HWND);
    auto fn = reinterpret_cast<GetDpiFn>(GetProcAddress(user32, "GetDpiForWindow"));
    if (fn) {
      UINT d = fn(hwnd);
      if (d > 0) return d;
    }
  }
  return 96;
}

LRESULT CALLBACK WindowProc(HWND hwnd, UINT uMsg, WPARAM wParam, LPARAM lParam) {
  switch (uMsg) {
    case WM_PAINT: {
      PAINTSTRUCT ps;
      HDC hdc = BeginPaint(hwnd, &ps);
      UINT dpi = GetWindowDpiSafe(hwnd);

      RECT rc;
      GetClientRect(hwnd, &rc);

      // OryvexVPN Obsidian canvas (#06080C)
      HBRUSH bg = CreateSolidBrush(RGB(6, 8, 12));
      FillRect(hdc, &rc, bg);
      DeleteObject(bg);

      // Top electric-blue accent bar (#0A6CFF)
      RECT bar = {0, 0, rc.right, ScalePx(3, dpi)};
      HBRUSH accent = CreateSolidBrush(RGB(10, 108, 255));
      FillRect(hdc, &bar, accent);
      DeleteObject(accent);

      // Inner Obsidian card (#0F131A) with hairline border (#2A3240)
      int pad = ScalePx(16, dpi);
      RECT card = {pad, pad + ScalePx(3, dpi), rc.right - pad, rc.bottom - pad};
      HBRUSH cardBrush = CreateSolidBrush(RGB(15, 19, 26));
      HPEN cardPen = CreatePen(PS_SOLID, 1, RGB(42, 50, 64));
      HGDIOBJ oldBrush = SelectObject(hdc, cardBrush);
      HGDIOBJ oldPen = SelectObject(hdc, cardPen);
      int rad = ScalePx(16, dpi);
      RoundRect(hdc, card.left, card.top, card.right, card.bottom, rad, rad);
      SelectObject(hdc, oldBrush);
      SelectObject(hdc, oldPen);
      DeleteObject(cardBrush);
      DeleteObject(cardPen);

      SetBkMode(hdc, TRANSPARENT);
      int innerPad = ScalePx(28, dpi);

      // Game title
      SelectObject(hdc, g_title_font);
      SetTextColor(hdc, RGB(244, 246, 250));
      RECT title_rc = {
          card.left + innerPad,
          card.top + ScalePx(22, dpi),
          card.right - innerPad,
          card.top + ScalePx(60, dpi),
      };
      DrawTextW(hdc, g_display_name.c_str(), -1, &title_rc,
                DT_CENTER | DT_VCENTER | DT_SINGLELINE | DT_END_ELLIPSIS);

      // Active status subtitle with emerald indicator
      SelectObject(hdc, g_sub_font);
      SetTextColor(hdc, RGB(52, 199, 89));
      RECT sub_rc = {
          card.left + innerPad,
          card.top + ScalePx(66, dpi),
          card.right - innerPad,
          card.top + ScalePx(92, dpi),
      };
      DrawTextW(hdc, L"\u25CF  Active Discord Presence  \u00B7  Oryvex Launcher", -1,
                &sub_rc, DT_CENTER | DT_VCENTER | DT_SINGLELINE | DT_END_ELLIPSIS);

      // Hint (wrapped cleanly so it never clips at any DPI)
      SelectObject(hdc, g_hint_font);
      SetTextColor(hdc, RGB(148, 163, 184));
      RECT hint_rc = {
          card.left + innerPad,
          card.top + ScalePx(100, dpi),
          card.right - innerPad,
          card.bottom - ScalePx(14, dpi),
      };
      DrawTextW(hdc,
                L"Close this window or click Stop Playing in Oryvex to end session.",
                -1, &hint_rc, DT_CENTER | DT_WORDBREAK);

      EndPaint(hwnd, &ps);
      return 0;
    }

    case WM_DESTROY:
      PostQuitMessage(0);
      return 0;
  }
  return DefWindowProcW(hwnd, uMsg, wParam, lParam);
}

}  // namespace

int WINAPI wWinMain(HINSTANCE hInstance, HINSTANCE, PWSTR, int nCmdShow) {
  EnablePerMonitorDpiAwareness();

  int argc = 0;
  LPWSTR* argv = CommandLineToArgvW(GetCommandLineW(), &argc);
  if (argv != nullptr) {
    if (argc > 1 && argv[1] != nullptr && wcslen(argv[1]) > 0) {
      g_display_name = argv[1];
    }
    LocalFree(argv);
  }

  // Load bundled TrueType fonts directly from embedded EXE resources
  g_loaded_inter_display = LoadEmbeddedFont(hInstance, 201);
  bool interSemi = LoadEmbeddedFont(hInstance, 202);
  bool interReg = LoadEmbeddedFont(hInstance, 203);
  g_loaded_inter = interSemi || interReg;

  const wchar_t kClassName[] = L"OryvexDummyGameWindowClass";
  WNDCLASSEXW wc = {};
  wc.cbSize = sizeof(wc);
  wc.lpfnWndProc = WindowProc;
  wc.hInstance = hInstance;
  wc.lpszClassName = kClassName;
  wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
  wc.hIcon = LoadIcon(hInstance, MAKEINTRESOURCE(101));
  wc.hIconSm = LoadIcon(hInstance, MAKEINTRESOURCE(101));
  RegisterClassExW(&wc);

  const int width = 540;
  const int height = 224;
  const int screen_w = GetSystemMetrics(SM_CXSCREEN);
  const int screen_h = GetSystemMetrics(SM_CYSCREEN);
  const int pos_x = (screen_w - width) / 2;
  const int pos_y = (screen_h - height) / 2;

  HWND hwnd = CreateWindowExW(
      0, kClassName, g_display_name.c_str(),
      WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX,
      pos_x, pos_y, width, height, nullptr, nullptr, hInstance, nullptr);

  if (hwnd == nullptr) return 1;

  UINT dpi = GetWindowDpiSafe(hwnd);
  CreateFontsForDpi(dpi);
  SetWindowPos(hwnd, nullptr,
               (screen_w - ScalePx(width, dpi)) / 2,
               (screen_h - ScalePx(height, dpi)) / 2,
               ScalePx(width, dpi),
               ScalePx(height, dpi),
               SWP_NOZORDER | SWP_NOACTIVATE);

  BOOL use_dark = TRUE;
  DwmSetWindowAttribute(hwnd, DWMWA_USE_IMMERSIVE_DARK_MODE, &use_dark,
                        sizeof(use_dark));

  ShowWindow(hwnd, nCmdShow);
  UpdateWindow(hwnd);

  MSG msg = {};
  while (GetMessageW(&msg, nullptr, 0, 0)) {
    TranslateMessage(&msg);
    DispatchMessageW(&msg);
  }

  if (g_title_font) DeleteObject(g_title_font);
  if (g_sub_font) DeleteObject(g_sub_font);
  if (g_hint_font) DeleteObject(g_hint_font);
  for (HANDLE h : g_font_handles) {
    RemoveFontMemResourceEx(h);
  }
  return 0;
}
