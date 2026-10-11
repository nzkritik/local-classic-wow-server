@echo off
rem Extracts the data the server needs (dbc, maps, Cameras, vmaps, mmaps) from
rem YOUR OWN World of Warcraft 1.12.1 client into this folder. Run it once.
rem Movement maps (mmaps) take hours. Nothing is written into the client folder.
setlocal
title Local Classic - extract game data
cd /d "%~dp0"
set CLIENT=%~1
if "%CLIENT%"=="" set /p CLIENT=Path to your WoW 1.12.1 folder (the one with WoW.exe): 
if not exist "%CLIENT%\Data" (
    echo "%CLIENT%" has no Data folder.
    pause
    exit /b 1
)
for %%d in (dbc maps vmaps mmaps Cameras) do if exist %%d (
    echo %%d already exists here; move the old data away first.
    pause
    exit /b 1
)
set WORK=%cd%\extract-work
if exist "%WORK%" rmdir /s /q "%WORK%"
mkdir "%WORK%\vmaps" "%WORK%\mmaps"
copy /y tools\offmesh.txt "%WORK%\" >nul
if exist tools\config.json copy /y tools\config.json "%WORK%\" >nul

echo [%time%] dbc, maps and Cameras ...
tools\ad.exe -i "%CLIENT%" -o "%WORK%" > "%WORK%\ad.log" 2>&1 || goto fail
echo [%time%] vmaps ...
tools\vmap_extractor.exe -d "%CLIENT%\Data" -o "%WORK%" > "%WORK%\vmap_extractor.log" 2>&1 || goto fail
tools\vmap_assembler.exe "%WORK%\Buildings" "%WORK%\vmaps" > "%WORK%\vmap_assembler.log" 2>&1 || goto fail
echo [%time%] mmaps (this is the part that takes hours) ...
pushd "%WORK%"
set CFG=
if exist config.json set CFG=--configInputPath config.json
"%~dp0tools\MoveMapGen.exe" --silent --threads %NUMBER_OF_PROCESSORS% --offMeshInput offmesh.txt --workdir "%WORK%\\" --buildGameObjects %CFG% > MoveMapGen.log 2>&1 || (popd & goto fail)
popd

for %%d in (dbc maps vmaps mmaps Cameras) do if exist "%WORK%\%%d" move "%WORK%\%%d" . >nul
rmdir /s /q "%WORK%"
echo [%time%] Done.
pause
exit /b 0

:fail
echo.
echo EXTRACTION FAILED. The logs are in %WORK%.
pause
exit /b 1
