@echo off
rem First run only: downloads MariaDB, creates the database in database\data
rem and imports the realm from database\sql. Takes several minutes.
setlocal
title Local Classic - database setup
cd /d "%~dp0database"
set BIN=%cd%\mariadb\bin
if exist data\mysql (
    echo The database is already set up in %cd%\data.
    echo To start over, stop MariaDB, delete that folder and run this again.
    pause
    exit /b 0
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%cd%\get-mariadb.ps1" || goto fail

echo Creating the database in %cd%\data ...
"%BIN%\mariadb-install-db.exe" --datadir="%cd%\data" --password=mangos --config="%cd%\my-template.ini" || goto fail

echo Starting MariaDB for the import ...
start "MariaDB (setup)" /min "%BIN%\mariadbd.exe" --defaults-file="%cd%\data\my.ini" --datadir="%cd%\data" --console
set /a tries=0
:wait
set /a tries+=1
if %tries% gtr 60 goto fail
ping -n 2 127.0.0.1 >nul
"%BIN%\mariadb-admin.exe" -uroot -pmangos ping >nul 2>&1 || goto wait

echo Creating user mangos ...
"%BIN%\mariadb.exe" -uroot -pmangos -e "CREATE USER IF NOT EXISTS 'mangos'@'localhost' IDENTIFIED BY 'mangos'; CREATE USER IF NOT EXISTS 'mangos'@'127.0.0.1' IDENTIFIED BY 'mangos'; GRANT ALL PRIVILEGES ON `classic%%`.* TO 'mangos'@'localhost'; GRANT ALL PRIVILEGES ON `classic%%`.* TO 'mangos'@'127.0.0.1';" || goto fail_running

for %%d in (classicrealmd classiccharacters classiclogs classicmangos) do (
    echo Importing %%d ...
    "%BIN%\mariadb.exe" -uroot -pmangos -e "CREATE DATABASE `%%d` DEFAULT CHARACTER SET utf8mb3" || goto fail_running
    "%BIN%\mariadb.exe" -uroot -pmangos --default-character-set=utf8mb3 %%d < "sql\%%d.sql" || goto fail_running
)

"%BIN%\mariadb-admin.exe" -uroot -pmangos shutdown
echo.
echo Done. Start the realm with 2, 3 and 4, in that order.
pause
exit /b 0

:fail_running
"%BIN%\mariadb-admin.exe" -uroot -pmangos shutdown >nul 2>&1
:fail
echo.
echo SETUP FAILED. See the messages above. Delete %cd%\data before trying again.
pause
exit /b 1
