@echo off
chcp 65001 >nul
rem Unlocks .secrets\ via git-crypt. Run once per clone; asks for the age passphrase.
setlocal
cd /d "%~dp0.."
where git-crypt >nul 2>&1 || (echo git-crypt fehlt: winget install AGWA.git-crypt & exit /b 1)
where age >nul 2>&1 || (echo age fehlt: winget install FiloSottile.age & exit /b 1)
if not exist git-crypt-key.age (echo git-crypt-key.age fehlt, zuerst git pull & exit /b 1)
rem Already unlocked when the git-crypt key exists in this clone
for /f %%i in ('git rev-parse --git-dir') do set GITDIR=%%i
if exist "%GITDIR%\git-crypt\keys\default" (echo Bereits entsperrt. & exit /b 0)
set KEYTMP=%TEMP%\git-crypt-key.%RANDOM%.tmp
echo.
echo Private Notizen von guetzli.github.io entsperren (.secrets\, git-crypt).
echo Gesucht ist die Passphrase, mit der git-crypt-key.age verschlüsselt wurde
echo (gewählt bei der Einrichtung im früheren Repo IoTools, kein neues Passwort).
echo Die Eingabe bleibt unsichtbar. Abbrechen: Fenster schliessen.
echo.
age -d -o "%KEYTMP%" git-crypt-key.age || (del "%KEYTMP%" 2>nul & exit /b 1)
git-crypt unlock "%KEYTMP%"
set RC=%ERRORLEVEL%
del "%KEYTMP%" 2>nul
if %RC%==0 (echo Entsperrt.) else (echo Entsperren fehlgeschlagen.)
exit /b %RC%
