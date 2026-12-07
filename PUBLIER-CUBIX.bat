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
echo [1/2] Le jeu en ligne du site est envoye (il se met a jour tout seul en 1 a 2 minutes).
echo.
echo ===== Creation du nouvel installateur =====
where npm >nul 2>nul
if errorlevel 1 (
  echo Node.js n'est pas installe : l'installateur n'est pas remplace. Installe Node.js sur nodejs.org puis relance.
  pause
  exit /b 1
)
call npm install
if errorlevel 1 goto erreur
call npm run dist
if errorlevel 1 goto erreur
copy /y "dist\Cubix-Setup-1.0.0.exe" "dist\Cubix-Setup.exe" >nul
if errorlevel 1 goto erreur
echo.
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
gh release upload v1 "dist\Cubix-Setup.exe" --clobber --repo Marius-Guignard/Cubix
if errorlevel 1 goto erreur
echo.
echo [2/2] Termine ! Le bouton "Installer Cubix" du site telecharge maintenant le nouvel installateur.
pause
exit /b 0
:erreur
echo.
echo Une erreur est survenue. Fais une capture de cette fenetre.
pause
exit /b 1
