#ifndef UNICODE
#define UNICODE
#endif
#ifndef _UNICODE
#define _UNICODE
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif

#include <windows.h>
#include <dwmapi.h>
#include <objidl.h>
#include <gdiplus.h>
#include <shellapi.h>
#include <algorithm>
#include <memory>
#include <string>

#ifndef DWMWA_USE_IMMERSIVE_DARK_MODE
#define DWMWA_USE_IMMERSIVE_DARK_MODE 20
#endif
#ifndef WM_DPICHANGED
#define WM_DPICHANGED 0x02E0
#endif

namespace {

std::wstring g_display_name = L"Oryvex Game";
std::unique_ptr<Gdiplus::PrivateFontCollection> g_fonts;

bool LoadMemoryFont(HINSTANCE hInstance, int resId) {
  if (!g_fonts) return false;
  HRSRC hRes = FindResourceW(hInstance, MAKEINTRESOURCEW(resId), RT_RCDATA);
  if (!hRes) return false;
  DWORD size = SizeofResource(hInstance, hRes);
  if (size == 0) return false;
  HGLOBAL hMem = LoadResource(hInstance, hRes);
  if (!hMem) return false;
  void* data = LockResource(hMem);
  if (!data) return false;
  return g_fonts->AddMemoryFont(data, static_cast<INT>(size)) == Gdiplus::Ok;
}

std::unique_ptr<Gdiplus::Font> MakeFont(const wchar_t* preferredFamily,
                                        float sizePx,
                                        INT style) {
  if (g_fonts) {
    Gdiplus::FontFamily fam(preferredFamily, g_fonts.get());
    if (fam.IsAvailable()) {
      INT useStyle = fam.IsStyleAvailable(style) ? style : Gdiplus::FontStyleRegular;
      return std::make_unique<Gdiplus::Font>(&fam, sizePx, useStyle, Gdiplus::UnitPixel);
    }
  }
  Gdiplus::FontFamily fallback(L"Segoe UI");
  return std::make_unique<Gdiplus::Font>(&fallback, sizePx, style, Gdiplus::UnitPixel);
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

void AddRoundedRect(Gdiplus::GraphicsPath& path, Gdiplus::RectF r, float radius) {
  float d = std::min(radius * 2.0f, std::min(r.Width, r.Height));
  path.AddArc(r.X, r.Y, d, d, 180.0f, 90.0f);
  path.AddArc(r.X + r.Width - d, r.Y, d, d, 270.0f, 90.0f);
  path.AddArc(r.X + r.Width - d, r.Y + r.Height - d, d, d, 0.0f, 90.0f);
  path.AddArc(r.X, r.Y + r.Height - d, d, d, 90.0f, 90.0f);
  path.CloseFigure();
}

void PaintWindow(HWND hwnd, HDC hdc) {
  RECT rc;
  GetClientRect(hwnd, &rc);
  int w = rc.right - rc.left;
  int h = rc.bottom - rc.top;
  if (w <= 0 || h <= 0) return;

  // Double-buffered bitmap to guarantee zero flicker during resize
  HDC memDC = CreateCompatibleDC(hdc);
  HBITMAP memBmp = CreateCompatibleBitmap(hdc, w, h);
  HGDIOBJ oldBmp = SelectObject(memDC, memBmp);

  const float scale = static_cast<float>(GetWindowDpiSafe(hwnd)) / 96.0f;
  const float wf = static_cast<float>(w);
  const float hf = static_cast<float>(h);

  Gdiplus::Graphics g(memDC);
  g.SetSmoothingMode(Gdiplus::SmoothingModeAntiAlias);
  g.SetPixelOffsetMode(Gdiplus::PixelOffsetModeHighQuality);
  g.SetTextRenderingHint(Gdiplus::TextRenderingHintClearTypeGridFit);

  // Obsidian canvas (#06080C)
  Gdiplus::SolidBrush bgBrush(Gdiplus::Color(255, 6, 8, 12));
  g.FillRectangle(&bgBrush, 0.0f, 0.0f, wf, hf);

  // Subtle architectural dot grid
  Gdiplus::SolidBrush dotBrush(Gdiplus::Color(26, 59, 143, 255));
  float step = 22.0f * scale;
  for (float y = step * 0.5f; y < hf; y += step) {
    for (float x = step * 0.5f; x < wf; x += step) {
      g.FillEllipse(&dotBrush, x, y, 1.8f * scale, 1.8f * scale);
    }
  }

  // Top electric-blue accent hairline (#0A6CFF)
  Gdiplus::SolidBrush accentBrush(Gdiplus::Color(255, 10, 108, 255));
  g.FillRectangle(&accentBrush, 0.0f, 0.0f, wf, 3.0f * scale);

  // Responsive inner Obsidian card (#0F131A + #2A3240 border)
  float outerPad = std::max(14.0f * scale, std::min(28.0f * scale, wf * 0.04f));
  Gdiplus::RectF card(outerPad, outerPad + 3.0f * scale,
                      wf - outerPad * 2.0f, hf - outerPad * 2.0f - 3.0f * scale);
  Gdiplus::GraphicsPath cardPath;
  AddRoundedRect(cardPath, card, 18.0f * scale);
  Gdiplus::SolidBrush cardFill(Gdiplus::Color(255, 15, 19, 26));
  Gdiplus::Pen cardBorder(Gdiplus::Color(255, 42, 50, 64), 1.0f * scale);
  g.FillPath(&cardFill, &cardPath);
  g.DrawPath(&cardBorder, &cardPath);

  // Responsive typography scaled cleanly to both DPI and window width
  float widthFactor = std::clamp(wf / (540.0f * scale), 0.84f, 1.25f);
  auto titleFont = MakeFont(L"Inter Display", 24.0f * scale * widthFactor, Gdiplus::FontStyleBold);
  auto pillFont = MakeFont(L"Inter SemiBold", 12.5f * scale * widthFactor, Gdiplus::FontStyleRegular);
  auto hintFont = MakeFont(L"Inter", 12.0f * scale * widthFactor, Gdiplus::FontStyleRegular);

  Gdiplus::StringFormat centerSingle;
  centerSingle.SetAlignment(Gdiplus::StringAlignmentCenter);
  centerSingle.SetLineAlignment(Gdiplus::StringAlignmentCenter);
  centerSingle.SetTrimming(Gdiplus::StringTrimmingEllipsisCharacter);
  centerSingle.SetFormatFlags(Gdiplus::StringFormatFlagsNoWrap);

  Gdiplus::StringFormat centerWrap;
  centerWrap.SetAlignment(Gdiplus::StringAlignmentCenter);
  centerWrap.SetLineAlignment(Gdiplus::StringAlignmentNear);

  float innerX = card.X + 24.0f * scale;
  float innerW = std::max(40.0f, card.Width - 48.0f * scale);

  // Vertically center the 3-row stack inside the card
  float titleH = 34.0f * scale * widthFactor;
  float pillH = 28.0f * scale * widthFactor;
  float hintH = 36.0f * scale * widthFactor;
  float gap1 = 12.0f * scale;
  float gap2 = 14.0f * scale;
  float totalH = titleH + gap1 + pillH + gap2 + hintH;
  float startY = card.Y + std::max(14.0f * scale, (card.Height - totalH) * 0.5f);

  // 1. Game Title
  Gdiplus::SolidBrush titleBrush(Gdiplus::Color(255, 244, 246, 250));
  Gdiplus::RectF titleRc(innerX, startY, innerW, titleH);
  g.DrawString(g_display_name.c_str(), -1, titleFont.get(), titleRc, &centerSingle, &titleBrush);

  // 2. Emerald Status Pill ("Active Discord Presence · Oryvex Launcher")
  const wchar_t* statusText = L"Active Discord Presence  \u00B7  Oryvex Launcher";
  Gdiplus::RectF measured;
  g.MeasureString(statusText, -1, pillFont.get(), Gdiplus::PointF(0, 0), &measured);
  float dotD = 7.5f * scale;
  float pillPadX = 14.0f * scale;
  float pillW = std::min(innerW, measured.Width + dotD + 10.0f * scale + pillPadX * 2.0f);
  float pillX = card.X + (card.Width - pillW) * 0.5f;
  float pillY = startY + titleH + gap1;
  Gdiplus::RectF pillRc(pillX, pillY, pillW, pillH);

  Gdiplus::GraphicsPath pillPath;
  AddRoundedRect(pillPath, pillRc, pillH * 0.5f);
  Gdiplus::SolidBrush pillBg(Gdiplus::Color(34, 52, 199, 89));
  Gdiplus::Pen pillBorder(Gdiplus::Color(110, 52, 199, 89), 1.0f * scale);
  g.FillPath(&pillBg, &pillPath);
  g.DrawPath(&pillBorder, &pillPath);

  Gdiplus::SolidBrush greenBrush(Gdiplus::Color(255, 52, 199, 89));
  float dotX = pillRc.X + pillPadX;
  float dotY = pillRc.Y + (pillH - dotD) * 0.5f;
  g.FillEllipse(&greenBrush, dotX, dotY, dotD, dotD);

  Gdiplus::RectF pillTextRc(dotX + dotD + 7.0f * scale, pillRc.Y,
                            pillRc.Width - (pillPadX * 2.0f + dotD + 7.0f * scale), pillH);
  Gdiplus::StringFormat leftSingle;
  leftSingle.SetAlignment(Gdiplus::StringAlignmentNear);
  leftSingle.SetLineAlignment(Gdiplus::StringAlignmentCenter);
  leftSingle.SetTrimming(Gdiplus::StringTrimmingEllipsisCharacter);
  leftSingle.SetFormatFlags(Gdiplus::StringFormatFlagsNoWrap);
  g.DrawString(statusText, -1, pillFont.get(), pillTextRc, &leftSingle, &greenBrush);

  // 3. Wrapped Hint Text
  Gdiplus::SolidBrush hintBrush(Gdiplus::Color(255, 148, 163, 184));
  Gdiplus::RectF hintRc(innerX, pillY + pillH + gap2, innerW, card.Y + card.Height - (pillY + pillH + gap2) - 8.0f * scale);
  g.DrawString(L"Close this window or click Stop Playing in Oryvex to end session.",
               -1, hintFont.get(), hintRc, &centerWrap, &hintBrush);

  BitBlt(hdc, 0, 0, w, h, memDC, 0, 0, SRCCOPY);
  SelectObject(memDC, oldBmp);
  DeleteObject(memBmp);
  DeleteDC(memDC);
}

LRESULT CALLBACK WindowProc(HWND hwnd, UINT uMsg, WPARAM wParam, LPARAM lParam) {
  switch (uMsg) {
    case WM_ERASEBKGND:
      return 1;

    case WM_SIZE:
      InvalidateRect(hwnd, nullptr, FALSE);
      return 0;

    case WM_GETMINMAXINFO: {
      auto* mmi = reinterpret_cast<MINMAXINFO*>(lParam);
      UINT dpi = GetWindowDpiSafe(hwnd);
      mmi->ptMinTrackSize.x = MulDiv(420, static_cast<int>(dpi), 96);
      mmi->ptMinTrackSize.y = MulDiv(190, static_cast<int>(dpi), 96);
      return 0;
    }

    case WM_DPICHANGED: {
      const auto* suggested = reinterpret_cast<const RECT*>(lParam);
      SetWindowPos(hwnd, nullptr, suggested->left, suggested->top,
                   suggested->right - suggested->left,
                   suggested->bottom - suggested->top,
                   SWP_NOZORDER | SWP_NOACTIVATE);
      InvalidateRect(hwnd, nullptr, FALSE);
      return 0;
    }

    case WM_PAINT: {
      PAINTSTRUCT ps;
      HDC hdc = BeginPaint(hwnd, &ps);
      PaintWindow(hwnd, hdc);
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

  Gdiplus::GdiplusStartupInput gdipInput;
  ULONG_PTR gdipToken = 0;
  Gdiplus::GdiplusStartup(&gdipToken, &gdipInput, nullptr);

  g_fonts = std::make_unique<Gdiplus::PrivateFontCollection>();
  LoadMemoryFont(hInstance, 201);  // InterDisplay-Bold.ttf ("Inter Display")
  LoadMemoryFont(hInstance, 202);  // Inter-SemiBold.ttf ("Inter SemiBold")
  LoadMemoryFont(hInstance, 203);  // Inter-Regular.ttf ("Inter")

  const wchar_t kClassName[] = L"OryvexDummyGameWindowClass";
  WNDCLASSEXW wc = {};
  wc.cbSize = sizeof(wc);
  wc.style = CS_HREDRAW | CS_VREDRAW;
  wc.lpfnWndProc = WindowProc;
  wc.hInstance = hInstance;
  wc.lpszClassName = kClassName;
  wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
  wc.hIcon = LoadIcon(hInstance, MAKEINTRESOURCE(101));
  wc.hIconSm = LoadIcon(hInstance, MAKEINTRESOURCE(101));
  RegisterClassExW(&wc);

  const int baseW = 560;
  const int baseH = 236;
  const int screenW = GetSystemMetrics(SM_CXSCREEN);
  const int screenH = GetSystemMetrics(SM_CYSCREEN);

  HWND hwnd = CreateWindowExW(
      0, kClassName, g_display_name.c_str(),
      WS_OVERLAPPEDWINDOW,
      (screenW - baseW) / 2, (screenH - baseH) / 2, baseW, baseH,
      nullptr, nullptr, hInstance, nullptr);

  if (hwnd == nullptr) {
    g_fonts.reset();
    Gdiplus::GdiplusShutdown(gdipToken);
    return 1;
  }

  UINT dpi = GetWindowDpiSafe(hwnd);
  int scaledW = MulDiv(baseW, static_cast<int>(dpi), 96);
  int scaledH = MulDiv(baseH, static_cast<int>(dpi), 96);
  SetWindowPos(hwnd, nullptr,
               (screenW - scaledW) / 2, (screenH - scaledH) / 2,
               scaledW, scaledH, SWP_NOZORDER | SWP_NOACTIVATE);

  BOOL useDark = TRUE;
  DwmSetWindowAttribute(hwnd, DWMWA_USE_IMMERSIVE_DARK_MODE, &useDark, sizeof(useDark));

  ShowWindow(hwnd, nCmdShow);
  UpdateWindow(hwnd);

  MSG msg = {};
  while (GetMessageW(&msg, nullptr, 0, 0)) {
    TranslateMessage(&msg);
    DispatchMessageW(&msg);
  }

  g_fonts.reset();
  Gdiplus::GdiplusShutdown(gdipToken);
  return 0;
}
