@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
set "CFG=%~dp0chemin-cubix.txt"
set "EXE="
if exist "%CFG%" set /p EXE=<"%CFG%"
if defined EXE (
  if not exist "!EXE!" (
    echo L'emplacement enregistre n'existe plus, choisis-le de nouveau.
    set "EXE="
  )
)
if not defined EXE (
  echo Premiere fois : choisis le dossier ou Cubix est installe.
  echo ^(le dossier qui contient Cubix.exe, par exemple C:\Program Files\Cubix^)
  set "DIR="
  for /f "usebackq delims=" %%D in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $f=New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description='Dossier ou Cubix est installe (celui qui contient Cubix.exe)'; $f.SelectedPath='C:\Program Files'; if($f.ShowDialog() -eq 'OK'){$f.SelectedPath}"`) do set "DIR=%%D"
  if not defined DIR (
    echo Aucun dossier choisi.
    pause
    exit /b 1
  )
  if exist "!DIR!\Cubix.exe" set "EXE=!DIR!\Cubix.exe"
  if not defined EXE if exist "!DIR!\Cubix\Cubix.exe" set "EXE=!DIR!\Cubix\Cubix.exe"
  if not defined EXE (
    echo Cubix.exe est introuvable dans ce dossier. Relance ce fichier et choisis le bon dossier.
    pause
    exit /b 1
  )
  >"%CFG%" echo(!EXE!
  echo Emplacement enregistre : il ne sera plus demande.
)
echo ===== Redemarrage de Cubix =====
taskkill /F /IM Cubix.exe >nul 2>nul
timeout /t 2 /nobreak >nul
start "" "!EXE!"
echo Cubix relance.
timeout /t 2 /nobreak >nul
exit /b 0
