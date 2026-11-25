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

#ifndef DWMWA_USE_IMMERSIVE_DARK_MODE
#define DWMWA_USE_IMMERSIVE_DARK_MODE 20
#endif

namespace {

std::wstring g_display_name = L"Oryvex Game";
HFONT g_title_font = nullptr;
HFONT g_sub_font = nullptr;

LRESULT CALLBACK WindowProc(HWND hwnd, UINT uMsg, WPARAM wParam, LPARAM lParam) {
  switch (uMsg) {
    case WM_PAINT: {
      PAINTSTRUCT ps;
      HDC hdc = BeginPaint(hwnd, &ps);

      RECT rc;
      GetClientRect(hwnd, &rc);

      // Obsidian background (#070A10)
      HBRUSH bg = CreateSolidBrush(RGB(7, 10, 16));
      FillRect(hdc, &rc, bg);
      DeleteObject(bg);

      // Top electric-blue accent bar (#007BFF)
      RECT bar = {0, 0, rc.right, 4};
      HBRUSH accent = CreateSolidBrush(RGB(0, 123, 255));
      FillRect(hdc, &bar, accent);
      DeleteObject(accent);

      SetBkMode(hdc, TRANSPARENT);

      // Game title
      SelectObject(hdc, g_title_font);
      SetTextColor(hdc, RGB(240, 246, 255));
      RECT title_rc = {24, 34, rc.right - 24, 78};
      DrawTextW(hdc, g_display_name.c_str(), -1, &title_rc,
                DT_CENTER | DT_VCENTER | DT_SINGLELINE | DT_END_ELLIPSIS);

      // Subtitle
      SelectObject(hdc, g_sub_font);
      SetTextColor(hdc, RGB(56, 189, 248));
      RECT sub_rc = {24, 82, rc.right - 24, 114};
      DrawTextW(hdc, L"Active Discord Presence Process  -  Oryvex Launcher", -1,
                &sub_rc, DT_CENTER | DT_VCENTER | DT_SINGLELINE);

      // Hint
      SetTextColor(hdc, RGB(93, 114, 148));
      RECT hint_rc = {24, 116, rc.right - 24, 144};
      DrawTextW(hdc, L"Close this window or click Stop Playing in Oryvex to end session.",
                -1, &hint_rc, DT_CENTER | DT_VCENTER | DT_SINGLELINE);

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
  int argc = 0;
  LPWSTR* argv = CommandLineToArgvW(GetCommandLineW(), &argc);
  if (argv != nullptr) {
    if (argc > 1 && argv[1] != nullptr && wcslen(argv[1]) > 0) {
      g_display_name = argv[1];
    }
    LocalFree(argv);
  }

  g_title_font = CreateFontW(
      -22, 0, 0, 0, FW_BOLD, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
      OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY,
      DEFAULT_PITCH | FF_SWISS, L"Segoe UI");
  g_sub_font = CreateFontW(
      -13, 0, 0, 0, FW_SEMIBOLD, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
      OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY,
      DEFAULT_PITCH | FF_SWISS, L"Segoe UI");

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

  const int width = 480;
  const int height = 196;
  const int screen_w = GetSystemMetrics(SM_CXSCREEN);
  const int screen_h = GetSystemMetrics(SM_CYSCREEN);
  const int pos_x = (screen_w - width) / 2;
  const int pos_y = (screen_h - height) / 2;

  HWND hwnd = CreateWindowExW(
      0, kClassName, g_display_name.c_str(),
      WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX,
      pos_x, pos_y, width, height, nullptr, nullptr, hInstance, nullptr);

  if (hwnd == nullptr) return 1;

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
  return 0;
}
