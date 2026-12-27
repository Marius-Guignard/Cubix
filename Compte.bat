@echo off
chcp 65001 >nul
title Comptes existants - Cubix
cd /d "%~dp0"
set "DATA=%~dp0..\Teams\server\data.json"
cls
echo ==============================
echo    COMPTES EXISTANTS (Cubix)
echo ==============================
echo.
if not exist "%DATA%" (
  echo Fichier des comptes introuvable :
  echo   %DATA%
  echo Verifie que le dossier Teams est a cote du dossier Cubix.
  echo.
  pause
  exit /b
)
powershell -NoProfile -Command "$d=Get-Content -Raw -Encoding UTF8 $env:DATA | ConvertFrom-Json; $n=0; foreach($p in $d.users.PSObject.Properties){ $u=$p.Value; $n++; $t= if($u.essai){'essai'}else{'definitif'}; Write-Host ('  {0,2}. {1} {2}  ({3}, {4})' -f $n,$u.pre,$u.nom,$u.ville,$t) -ForegroundColor Cyan }; Write-Host ''; Write-Host ('  Total : '+$n+' compte(s)') -ForegroundColor Green"
echo.
echo Pour te connecter dans Cubix : bouton "Se connecter", prenom + mot de passe.
echo.
pause
