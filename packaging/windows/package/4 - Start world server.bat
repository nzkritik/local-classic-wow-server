@echo off
rem Stop it by typing "server shutdown 0" here; the first start takes a few minutes.
title Local Classic - mangosd
cd /d "%~dp0"
mangosd.exe -c mangosd.conf -a ahbot.conf -p aiplayerbot.conf
pause
