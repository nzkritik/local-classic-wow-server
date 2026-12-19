#!/usr/bin/env bash
# realmd, the login server (port 3724), in the foreground. Ctrl+C stops it.
source "$(dirname "$0")/portable-env.sh"
cd "$(dirname "$0")/bin" && exec ./realmd -c ../etc/realmd.conf
