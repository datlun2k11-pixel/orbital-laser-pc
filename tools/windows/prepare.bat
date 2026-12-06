@echo off
rem Makes the game's resources from your own Minecraft: run once.
rem Needs Minecraft Java Edition 26.3 played once from the official launcher, Java 25 (a JDK), and the 26.3 server.jar.
rem Usage: prepare.bat [path\to\server.jar] [path\to\.minecraft]
setlocal
set "HERE=%~dp0"

if not exist "%HERE%horizon\horizon-prepare.exe" (
  echo Missing horizon\horizon-prepare.exe beside this file. Unzip the full archive and try again.
  pause
  exit /b 1
)

set "JAR=%~1"
set "MC_DIR=%~2"
if not defined MC_DIR if defined HORIZON_MINECRAFT_DIR set "MC_DIR=%HORIZON_MINECRAFT_DIR%"

if "%JAR%"=="" (
  echo Tip: Find the 26.3 server.jar link as downloads.server.url in:
  echo   %%APPDATA%%\.minecraft\versions\26.3\26.3.json
  echo You can drag and drop server.jar into this window, then press Enter.
  echo.
  set /p "JAR=Path to the 26.3 server.jar: "
)
if defined JAR set "JAR=%JAR:"=%"
if "%JAR%"=="" (
  echo No server.jar path was given.
  pause
  exit /b 1
)
if not exist "%JAR%" (
  echo File not found: "%JAR%"
  pause
  exit /b 1
)

if defined MC_DIR set "MC_DIR=%MC_DIR:"=%"
if defined MC_DIR if "%MC_DIR:~-1%"=="\" if not "%MC_DIR:~-2%"==":\" set "MC_DIR=%MC_DIR:~0,-1%"

cd /d "%HERE%horizon"
if defined MC_DIR (
  horizon-prepare.exe --prepare --server-jar "%JAR%" --minecraft-dir "%MC_DIR%"
) else (
  horizon-prepare.exe --prepare --server-jar "%JAR%"
)
if errorlevel 1 (
  echo.
  echo Preparing failed: see the message above.
  echo If it says "a 26.3 version file Horizon does not know yet", run:  python orbital-setup.py
  pause
  exit /b 1
)

echo.
echo Copying Minecraft sounds...
if defined MC_DIR (
  horizon-prepare.exe sounds --minecraft-dir "%MC_DIR%"
) else (
  horizon-prepare.exe sounds
)
if errorlevel 1 (
  echo.
  echo Warning: sounds could not be copied, so vanilla sounds may be silent.
  echo Everything else is ready. Run play.bat to start the game.
  pause
  exit /b 0
)

echo.
echo Resources are ready. Double-click play.bat to play Orbital Laser.
pause
