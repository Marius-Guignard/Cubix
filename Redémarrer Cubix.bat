@echo off
chcp 65001 >nul
echo ===== Redemarrage de Cubix =====
taskkill /F /IM Cubix.exe >nul 2>nul
timeout /t 2 /nobreak >nul
set "EXE="
if exist "%LOCALAPPDATA%\Programs\Cubix\Cubix.exe" set "EXE=%LOCALAPPDATA%\Programs\Cubix\Cubix.exe"
if not defined EXE if exist "%ProgramFiles%\Cubix\Cubix.exe" set "EXE=%ProgramFiles%\Cubix\Cubix.exe"
if not defined EXE if exist "%ProgramFiles(x86)%\Cubix\Cubix.exe" set "EXE=%ProgramFiles(x86)%\Cubix\Cubix.exe"
if defined EXE (
  start "" "%EXE%"
  echo Cubix relance.
  timeout /t 2 /nobreak >nul
  exit /b
)
if exist "%~dp0dist\win-unpacked\Cubix.exe" (
  start "" "%~dp0dist\win-unpacked\Cubix.exe"
  exit /b
)
for %%L in ("%APPDATA%\Microsoft\Windows\Start Menu\Programs\Cubix.lnk" "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Cubix.lnk" "%USERPROFILE%\Desktop\Cubix.lnk") do (
  if exist %%L (
    start "" %%L
    exit /b
  )
)
echo Cubix est introuvable. Installe-le avec Cubix-Setup.exe puis relance ce fichier.
pause
