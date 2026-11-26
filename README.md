<p align="center">
  <img src="docs/banner.png" alt="Oryvex Discord Fake Game Launcher" width="100%" />
</p>

# Oryvex Discord Fake Game Launcher

A native Windows desktop application built **100% with Flutter** and a lightweight zero-.NET Win32 C++ dummy process engine, styled in the signature **Oryvex Blue & Black Obsidian** design system.

It syncs Discord's detectable games database, generates lightweight dummy executables matching Discord's expected process names/paths, and launches them cleanly so you can test or complete Discord game presence sessions without installing multi-gigabyte titles.

> **Disclaimer:** Intended for educational and personal use. Please respect Discord's Terms of Service and game publishers' rights. Discord is a registered trademark of Discord Inc. Oryvex is not affiliated with or endorsed by Discord Inc.

## Key Features

- **Oryvex Blue & Black Obsidian UI** — Deep midnight surfaces (`#04060A` / `#070A10`), electric blue & cyan accents (`#007BFF` / `#00D4FF`), smooth animated state transitions, live session timer, and zero emojis.
- **100% Offline Bundled Fonts** — `Inter` (Regular, Medium, SemiBold, Bold, ExtraBold), `DejaVuSansMono` (Regular, Bold), and `NotoSansArabic` (Regular, Bold) stored completely inside `assets/fonts/`.
- **Complete Oryvex Logo Suite** — Includes vector SVG, multi-size PNGs (`64px`, `256px`, `1024px`), multi-resolution Windows `.ico`, and repository banner.
- **Zero .NET Dependency** — Replaces the legacy .NET 8 `DummyGame.exe` with a tiny native Win32 C++ executable (`windows/dummy_game/`) compiled automatically alongside the Flutter Windows release.
- **Full Discord Detectable DB Sync** — Live sync from `https://discord.com/api/applications/detectable` with local `gamelist.json` cache, `.bak` backup, instant search across 10,000+ titles, New Detection warning prompt, and Custom `.exe` support.
- **Library & Process Management** — Pin favorites, run multiple fake games simultaneously, inspect live PID & elapsed timer, create Windows Desktop `.lnk` shortcuts, open game folders, and monitor live console telemetry.
- **Full-Auto GitHub Actions CI/CD** — Every push to `main` automatically bumps the SemVer tag (`v1.0.0`, `v1.0.1`, ...), pushes the tag, compiles Flutter Windows + native `oryvex_dummy_game.exe`, builds both an Inno Setup `.exe` installer and a Portable `.zip` with `SHA256SUMS.txt`, and publishes a GitHub Release.

## Full-Auto Tag & Release Workflow

Just push to `main` (or run **Actions → Oryvex Auto Tag, Build & Release → Run workflow**):

- Default commit message → auto-bumps **patch** (`v1.0.0` → `v1.0.1`)
- Include `[minor]` in commit message → auto-bumps **minor** (`v1.0.1` → `v1.1.0`)
- Include `[major]` in commit message → auto-bumps **major** (`v1.1.0` → `v2.0.0`)

Make sure **Settings → Actions → General → Workflow permissions** is set to **Read and write permissions** on your GitHub repository so GitHub Actions can push tags and publish releases automatically.

## Quick Push to GitHub (Windows `cmd`)

```cmd
git init && git config user.name "oryvexofficial" && git config user.email "oryvex_official@proton.me" && git add . && git commit -m "feat: initial Oryvex Discord Fake Game Launcher in Flutter" && git branch -M main && git remote add origin https://github.com/oryvexofficial/oryvex-discord-fake-game-launcher.git && git push -u origin main
```

## Local Windows Build

Requirements: Flutter SDK (3.22+ with Windows desktop enabled) and Visual Studio 2022 (Desktop development with C++).

```cmd
scripts\build_windows.bat
```

Output bundle: `build\windows\x64\runner\Release\oryvex_discord_fake_game_launcher.exe`

## License

MIT License — Copyright (c) 2026 Oryvex (`oryvex_official@proton.me`)
