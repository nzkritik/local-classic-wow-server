#!/bin/bash
# Apply this realm's custom SQL to its databases.
#
#   ./apply.sh                              apply every NNN_*.sql, in order
#   ./apply.sh 010_city_vendors             apply one (".sql" optional)
#   ./apply.sh --reverse 010_city_vendors   run its reverse script
#
# Connects to $DB_HOST:$DB_PORT (default 127.0.0.1:3306, where the server
# configs look too) as $DB_USER (default mangos) with $MYSQL_PWD (default
# mangos, the CMaNGOS installer's stock password).
#
# Each script names its database on its first line ("-- db: classicmangos")
# and must be idempotent — delete its own id range, then insert — so running
# everything again after a world-database reinstall is always safe.

set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# The MariaDB client: $MARIADB if set, else the portable copy in ../server
# (tools/get-mariadb), else whichever mariadb is on PATH.
CLIENT=${MARIADB:-../server/Database/mariadb/bin/mariadb}
[ -x "$CLIENT" ] || CLIENT=mariadb
DB_HOST=${DB_HOST:-127.0.0.1}
DB_PORT=${DB_PORT:-3306}
DB_USER=${DB_USER:-mangos}
export MYSQL_PWD=${MYSQL_PWD:-mangos}

run() {
    local file=$1 db
    if [ ! -f "$file" ]; then
        echo "$file: no such script" >&2
        exit 1
    fi
    db=$(sed -n '1s/^-- db: *\([A-Za-z0-9_]*\).*/\1/p' "$file")
    if [ -z "$db" ]; then
        echo "$file: first line must be '-- db: <database>'" >&2
        exit 1
    fi
    echo "-> $file ($db)"
    "$CLIENT" -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" "$db" < "$file"
}

reverse=0
if [ "${1:-}" = "--reverse" ]; then
    reverse=1
    shift
fi

if [ $# -eq 0 ]; then
    if [ $reverse = 1 ]; then
        echo "--reverse needs a script name" >&2
        exit 1
    fi
    shopt -s nullglob
    scripts=([0-9][0-9][0-9]_*.sql)
    if [ ${#scripts[@]} -eq 0 ]; then
        echo "No custom scripts yet."
        exit 0
    fi
    for f in "${scripts[@]}"; do
        run "$f"
    done
else
    name=${1%.sql}
    if [ $reverse = 1 ]; then
        run "reverse/$name.sql"
    else
        run "$name.sql"
    fi
fi

echo "Done. Restart the world server to load template changes."
