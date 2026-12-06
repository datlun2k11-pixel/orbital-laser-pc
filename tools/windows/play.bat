@echo off
rem Orbital Laser on the fork's Windows build.
rem Keeps saves, options, logs and mods in game\ beside this file (via HORIZON_HOME), leaving %APPDATA%\horizon alone.
setlocal
set "HERE=%~dp0"

if not exist "%HERE%horizon\horizon-client.exe" (
  echo Missing horizon\horizon-client.exe beside this file. Unzip the full archive and try again.
  pause
  exit /b 1
)
if not exist "%HERE%horizon\horizon-ctl.exe" (
  echo Missing horizon\horizon-ctl.exe beside this file. Unzip the full archive and try again.
  pause
  exit /b 1
)

if not defined HORIZON_RESOURCES (
  if exist "%HERE%horizon\.local\horizon-client\26.3\horizon-resources.json" (
    set "HORIZON_RESOURCES=%HERE%horizon\.local\horizon-client\26.3"
  ) else if exist "%HERE%horizon\orbital-resources.txt" (
    set /p "HORIZON_RESOURCES=" < "%HERE%horizon\orbital-resources.txt"
  )
)
if not defined HORIZON_RESOURCES set "HORIZON_RESOURCES=%HERE%horizon\.local\horizon-client\26.3"
if "%HORIZON_RESOURCES:~-1%"=="\" if not "%HORIZON_RESOURCES:~-2%"==":\" set "HORIZON_RESOURCES=%HORIZON_RESOURCES:~0,-1%"
if not exist "%HORIZON_RESOURCES%\horizon-resources.json" (
  echo No prepared resources yet. Run prepare.bat first.
  pause
  exit /b 1
)

rem horizon-ctl overrides the client's working directory to HORIZON_HOME (else %APPDATA%\horizon) when
rem prepared resources exist inside horizon\.local, so HORIZON_HOME must be set for game\ to be used.
if not defined HORIZON_HOME set "HORIZON_HOME=%HERE%game"
for %%I in ("%HORIZON_HOME%") do set "HORIZON_HOME=%%~fI"
if "%HORIZON_HOME:~-1%"=="\" if not "%HORIZON_HOME:~-2%"==":\" set "HORIZON_HOME=%HORIZON_HOME:~0,-1%"
if not exist "%HORIZON_HOME%" mkdir "%HORIZON_HOME%"

rem Locate the bundled mod and ensure it is installed into %HORIZON_HOME%\horizon-mods\orbital.
set "MOD_SRC="
if exist "%HERE%orbital\mod.wasm" (
  set "MOD_SRC=%HERE%orbital"
) else if exist "%HERE%game\horizon-mods\orbital\mod.wasm" (
  set "MOD_SRC=%HERE%game\horizon-mods\orbital"
) else if exist "%HERE%dist\orbital\mod.wasm" (
  set "MOD_SRC=%HERE%dist\orbital"
)
set "MOD_DEST=%HORIZON_HOME%\horizon-mods\orbital"
if not defined MOD_SRC goto :check_mod
for %%I in ("%MOD_SRC%") do set "MOD_SRC=%%~fI"
for %%I in ("%MOD_DEST%") do set "MOD_DEST=%%~fI"
if /i "%MOD_SRC%"=="%MOD_DEST%" goto :check_mod
if exist "%MOD_DEST%\mod.wasm" (
  fc /b "%MOD_SRC%\mod.wasm" "%MOD_DEST%\mod.wasm" >nul 2>&1
  if not errorlevel 1 goto :check_mod
)
echo Installing Orbital Laser mod into "%MOD_DEST%"...
if not exist "%HORIZON_HOME%\horizon-mods" mkdir "%HORIZON_HOME%\horizon-mods"
robocopy "%MOD_SRC%" "%MOD_DEST%" /MIR /NFL /NDL /NJH /NJS /NC /NS /NP >nul
if errorlevel 8 (
  echo Failed to copy Orbital Laser mod into "%MOD_DEST%".
  pause
  exit /b 1
)

:check_mod
if not exist "%MOD_DEST%\mod.wasm" (
  echo Missing Orbital Laser mod: "%MOD_DEST%\mod.wasm"
  pause
  exit /b 1
)

rem Horizon keeps every mod off until mod.<id>:true is in horizon-mods.txt beside options.txt.
set "MODS_TXT=%HORIZON_HOME%\horizon-mods.txt"
if not exist "%MODS_TXT%" (
  > "%MODS_TXT%" echo mod.orbital:true
  goto :mods_ready
)
findstr /b /x /c:"mod.orbital:true" "%MODS_TXT%" >nul 2>&1
if not errorlevel 1 goto :mods_ready
> "%MODS_TXT%.tmp" (
  findstr /v /b /c:"mod.orbital:" "%MODS_TXT%" 2>nul
  echo.
  echo mod.orbital:true
)
move /y "%MODS_TXT%.tmp" "%MODS_TXT%" >nul

:mods_ready
rem Horizon's game pings Horizon's own telemetry server once a minute. That server isn't this project's: send nothing.
if not defined HORIZON_TELEMETRY_URL set "HORIZON_TELEMETRY_URL=off"
cd /d "%HORIZON_HOME%"
set "WORLD=%~1"
if "%WORLD%"=="" set "WORLD=OrbitalTest"
"%HERE%horizon\horizon-ctl.exe" launch --world "%WORLD%" --creative --wait --game "%HERE%horizon\horizon-client.exe" --resources "%HORIZON_RESOURCES%"
if errorlevel 1 (
  echo.
  echo Launch failed. Check "%HORIZON_HOME%\logs\latest.log" for details.
  pause
  exit /b 1
)
