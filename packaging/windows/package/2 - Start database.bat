@echo off
rem MariaDB in this window; close it with "Stop database.bat", not the X.
title Local Classic - MariaDB
cd /d "%~dp0database"
if not exist data\mysql (
    echo Run "1 - Setup database.bat" first.
    pause
    exit /b 1
)
rem --datadir again here: my.ini holds the path the setup ran from, so the
rem folder can be moved
"%cd%\mariadb\bin\mariadbd.exe" --defaults-file="%cd%\data\my.ini" --datadir="%cd%\data" --console
pause
