@echo off
rem Stop the world server first ("server shutdown 0" in its window), then this.
"%~dp0database\mariadb\bin\mariadb-admin.exe" -uroot -pmangos shutdown && echo MariaDB stopped.
pause
