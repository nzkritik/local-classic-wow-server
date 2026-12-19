#!/usr/bin/env bash
# mangosd, the world server (port 8085), in the foreground with its console.
# Stop it by typing "server shutdown 0"; the first start takes a few minutes.
source "$(dirname "$0")/portable-env.sh"
cd "$(dirname "$0")/bin" && exec ./mangosd -c ../etc/mangosd.conf -a ../etc/ahbot.conf -p ../etc/aiplayerbot.conf
