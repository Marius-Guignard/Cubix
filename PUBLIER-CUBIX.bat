@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ===== Envoi de Cubix sur GitHub =====
where git >nul 2>nul
if errorlevel 1 (
  echo Git n'est pas installe. Installe "Git pour Windows" sur git-scm.com puis relance ce fichier.
  pause
  exit /b
)
if not exist ".git" git init -b main
git config user.name "Marius-Guignard"
git config user.email "marius@cubix.local"
git config core.autocrlf false
git branch -M main
git remote remove origin >nul 2>nul
git remote add origin https://github.com/Marius-Guignard/Cubix.git
if not exist ".gitignore" (
  echo dist/> .gitignore
  echo node_modules/>> .gitignore
)
if not exist docs mkdir docs
copy /y index.html docs\jouer.html >nul
git add -A
git commit -m "Mise a jour Cubix"
git push -u origin main
if errorlevel 1 (
  echo.
  echo L'envoi a echoue. Si une fenetre GitHub s'ouvre, connecte-toi puis relance ce fichier.
  pause
  exit /b 1
)
echo.
echo [1/3] La nouvelle version du jeu est envoyee : les applications Cubix deja installees
echo       la recevront toutes seules au prochain lancement (le site aussi, en 1 a 2 minutes).
echo.
echo ===== Creation du nouvel installateur =====
where npm >nul 2>nul
if errorlevel 1 (
  echo Node.js n'est pas installe : l'installateur n'est pas cree. Installe Node.js sur nodejs.org puis relance.
  pause
  exit /b 1
)
call npm install
if errorlevel 1 goto erreur
call npm run dist
if errorlevel 1 goto erreur
if not exist "dist\Cubix-Setup-1.0.0.exe" goto erreur
echo.
echo [2/3] Le nouvel installateur est pret : dist\Cubix-Setup-1.0.0.exe
echo.
echo ===== Deux questions =====
echo.
echo Question 1 : remplacer l'ancien installateur du dossier dist ^(dist\Cubix-Setup.exe^) par le nouveau ?
choice /c YN /n /m "   Y = oui, N = non : "
set "REP1=%errorlevel%"
echo.
echo Question 2 : mettre ce nouvel installateur sur le site ^(bouton "Installer Cubix"^) ?
echo   Si tu dis N, le bouton du site garde l'installateur precedent, mais les applications
echo   deja installees recoivent quand meme la nouvelle version.
choice /c YN /n /m "   Y = oui, N = non : "
set "REP2=%errorlevel%"
echo.
if "%REP1%"=="1" (
  copy /y "dist\Cubix-Setup-1.0.0.exe" "dist\Cubix-Setup.exe" >nul
  if errorlevel 1 goto erreur
  echo L'ancien installateur est remplace par le nouveau : dist\Cubix-Setup.exe
)
if not "%REP2%"=="1" (
  echo.
  echo Installateur du site non modifie. Les applications installees ont la nouvelle version.
  pause
  exit /b 0
)
echo ===== Remplacement de l'installateur sur le site =====
where gh >nul 2>nul
if errorlevel 1 (
  echo Installation de l'outil GitHub ^(une seule fois^)...
  winget install --id GitHub.cli -e --accept-package-agreements --accept-source-agreements
  echo.
  echo L'outil GitHub vient d'etre installe : FERME cette fenetre puis relance PUBLIER-CUBIX.bat.
  pause
  exit /b 0
)
gh auth status >nul 2>nul
if errorlevel 1 (
  echo Connexion a GitHub ^(une seule fois^) : choisis GitHub.com, HTTPS, puis "Login with a web browser".
  gh auth login
)
gh release view v1 --repo Marius-Guignard/Cubix >nul 2>nul
if errorlevel 1 gh release create v1 --repo Marius-Guignard/Cubix --title "Cubix" --notes "Installateur Cubix"
if exist "%TEMP%\cubix-up" rmdir /s /q "%TEMP%\cubix-up"
mkdir "%TEMP%\cubix-up"
copy /y "dist\Cubix-Setup-1.0.0.exe" "%TEMP%\cubix-up\Cubix-Setup.exe" >nul
if errorlevel 1 goto erreur
gh release upload v1 "%TEMP%\cubix-up\Cubix-Setup.exe" --clobber --repo Marius-Guignard/Cubix
if errorlevel 1 goto erreur
echo.
echo [3/3] Termine ! Le bouton "Installer Cubix" du site telecharge maintenant le nouvel installateur.
pause
exit /b 0
:erreur
echo.
echo Une erreur est survenue. Fais une capture de cette fenetre.
pause
exit /b 1
