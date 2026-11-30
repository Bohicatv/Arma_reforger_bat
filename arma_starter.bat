@echo off
setlocal EnableExtensions
title [FH] Foxhole - Arma Reforger Server

:: ============================================================================
:: PATHS & SCHEDULED RESTART
:: ============================================================================
set "STEAMCMD_DIR=C:\Users\admin\Desktop\steamCMD"
set "STEAMCMD_PATH=%STEAMCMD_DIR%\steamcmd.exe"
set "SERVER_DIR=%STEAMCMD_DIR%\Arma_Reforger"
set "CONFIG_PATH=%SERVER_DIR%\config.json"
set "MANIFEST_PATH=%SERVER_DIR%\steamapps\appmanifest_1874900.acf"
set "RESTART_TIME=00:00"

:: ============================================================================
:: 1. SETUP FOLDERS & STEAMCMD (SKIPPED AUTOMATICALLY IF ALREADY INSTALLED)
:: ============================================================================
if not exist "%STEAMCMD_DIR%" mkdir "%STEAMCMD_DIR%"

if not exist "%STEAMCMD_PATH%" (
    echo [%date% %time%] Downloading SteamCMD...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $u = 'https://client-update.steamstatic.com/installer/steamcmd.zip'; Invoke-WebRequest -Uri $u -OutFile ($env:STEAMCMD_DIR + '\steamcmd.zip'); Expand-Archive -Path ($env:STEAMCMD_DIR + '\steamcmd.zip') -DestinationPath $env:STEAMCMD_DIR -Force; Remove-Item ($env:STEAMCMD_DIR + '\steamcmd.zip') -Force"
    start /wait "" "%STEAMCMD_PATH%" +quit
)

if not exist "%SERVER_DIR%" mkdir "%SERVER_DIR%"

:: ============================================================================
:: 2. UPDATE & RUN LOOP (VERIFY ONLY ON NEW INSTALL / NEW VERSION)
:: ============================================================================
:loop
set "OLD_BUILD=none"
if exist "%MANIFEST_PATH%" (
    for /f "tokens=2" %%a in ('findstr /C:"\"buildid\"" "%MANIFEST_PATH%"') do set "OLD_BUILD=%%~a"
)

echo [%date% %time%] Checking for Arma Reforger Server updates (Current Build: %OLD_BUILD%)...
"%STEAMCMD_PATH%" +force_install_dir "%SERVER_DIR%" +login anonymous +app_info_update 1 +app_update 1874900 +quit

if not exist "%SERVER_DIR%\ArmaReforgerServer.exe" (
    echo [%date% %time%] SteamCMD failed to download ArmaReforgerServer.exe. Retrying in 5 seconds...
    timeout /t 5 /nobreak >nul
    goto loop
)

set "NEW_BUILD=none"
if exist "%MANIFEST_PATH%" (
    for /f "tokens=2" %%a in ('findstr /C:"\"buildid\"" "%MANIFEST_PATH%"') do set "NEW_BUILD=%%~a"
)

if /I not "%OLD_BUILD%"=="%NEW_BUILD%" (
    echo [%date% %time%] New version installed ^(%OLD_BUILD% -^> %NEW_BUILD%^). Verifying game files...
    "%STEAMCMD_PATH%" +force_install_dir "%SERVER_DIR%" +login anonymous +app_update 1874900 validate +quit
) else (
    echo [%date% %time%] Server is already up to date ^(Build %NEW_BUILD%^). Skipping file verification.
)

for /f %%i in ('powershell -NoProfile -Command "$now = Get-Date; $target = [datetime]::ParseExact('%RESTART_TIME%', 'HH:mm', $null); if ($target -le $now.AddSeconds(30)) { $target = $target.AddDays(1) }; [int]($target - $now).TotalSeconds"') do set "SEC_UNTIL_RESTART=%%i"

echo [%date% %time%] Starting server (Next scheduled restart at %RESTART_TIME% in %SEC_UNTIL_RESTART%s)...
cd /d "%SERVER_DIR%"
"ArmaReforgerServer.exe" -config "%CONFIG_PATH%" -profile "%SERVER_DIR%\profile" -addonDownloadDir "%SERVER_DIR%\addons" -addonsDir "%SERVER_DIR%\addons" -addonsVerify -keepSessionSave -autoreload -freezeCheck -logStats 30000 -autoshutdown %SEC_UNTIL_RESTART%

echo [%date% %time%] Server stopped. Restarting in 5 seconds... (Press Ctrl+C to cancel)
timeout /t 5 /nobreak >nul
goto loop
