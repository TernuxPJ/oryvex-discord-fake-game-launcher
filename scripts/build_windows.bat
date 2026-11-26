@echo off
setlocal
echo ============================================================
echo   Oryvex Discord Fake Game Launcher - Local Windows Build
echo ============================================================

flutter config --enable-windows-desktop
flutter create --platforms=windows --project-name=oryvex_discord_fake_game_launcher .
flutter pub get
flutter build windows --release --dart-define=APP_VERSION=1.0.0
if errorlevel 1 exit /b 1

cmake -S windows/dummy_game -B build/dummy_game -A x64
if errorlevel 1 exit /b 1
cmake --build build/dummy_game --config Release
if errorlevel 1 exit /b 1

if not exist "build\windows\x64\runner\Release\data\dummy" mkdir "build\windows\x64\runner\Release\data\dummy"
copy /Y "build\dummy_game\Release\oryvex_dummy_game.exe" "build\windows\x64\runner\Release\data\dummy\oryvex_dummy_game.exe" >nul

echo.
echo Build complete: build\windows\x64\runner\Release\oryvex_discord_fake_game_launcher.exe
endlocal
