#!/usr/bin/env bash
# Create the four realm databases and apply this realm's changes.
#
#   tools/setup-db.sh            refuses if the databases already exist
#   tools/setup-db.sh --replace  drops and recreates them (characters too!)
#
# MariaDB must be running (tools/mariadb.sh start). In a source checkout this
# installs the stock world from world-db/ with CMaNGOS's InstallFullDB.sh, then
# runs sql/apply.sh. In a release package it imports the ready-made dump in
# sql/. Logs in as root (DB_ROOT_PWD, default mangos) on DB_HOST:DB_PORT.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
CLIENT=$(mdb_client)
REPLACE=0
[ "${1:-}" = --replace ] && REPLACE=1
DATABASES=(classicrealmd classiccharacters classiclogs classicmangos)

db_up || die "Can't log in to MariaDB on $DB_HOST:$DB_PORT as root: is it running (tools/mariadb.sh start)?"
sql() { MYSQL_PWD=$DB_ROOT_PWD "$CLIENT" -h "$DB_HOST" -P "$DB_PORT" -u root "$@"; }

names=$(printf "'%s'," "${DATABASES[@]}")
existing=$(sql -N -e "SELECT IFNULL(GROUP_CONCAT(schema_name), '') FROM information_schema.schemata
                      WHERE schema_name IN (${names%,})")
if [ -n "$existing" ] && [ $REPLACE = 0 ]; then
    die "These databases already exist: $existing. Run with --replace to drop them, accounts and characters included."
fi

REPO=$(cd "$HERE/.." && pwd)
if [ "$ROOT" != "$HERE" ] && [ -f "$REPO/world-db/InstallFullDB.sh" ]; then
    # Source checkout: CMaNGOS's installer, then this realm's scripts.
    [ -d "$REPO/core/src/modules/PlayerBots/sql" ] ||
        die "core/src/modules/PlayerBots is missing; see the install steps in docs/server-guide.md."
    cat > "$REPO/world-db/InstallFullDB.config" <<CFG
# Written by tools/setup-db.sh
MYSQL_HOST="$DB_HOST"
MYSQL_PORT="$DB_PORT"
MYSQL_USERNAME="mangos"
MYSQL_PASSWORD="mangos"
MYSQL_USERIP="localhost"
WORLD_DB_NAME="classicmangos"
REALM_DB_NAME="classicrealmd"
CHAR_DB_NAME="classiccharacters"
LOGS_DB_NAME="classiclogs"
MYSQL_PATH="$CLIENT"
MYSQL_DUMP_PATH="$(dirname "$CLIENT")/mariadb-dump"
CORE_PATH="$REPO/core"
LOCALES="YES"
FORCE_WAIT="NO"
DEV_UPDATES="NO"
AHBOT="YES"
PLAYERBOTS_DB="YES"
CFG
    (cd "$REPO/world-db" && ./InstallFullDB.sh -InstallAll root "$DB_ROOT_PWD" DeleteAll)
    MARIADB=$CLIENT DB_HOST=$DB_HOST DB_PORT=$DB_PORT "$REPO/sql/apply.sh"
else
    # Release package: the dump made by packaging/make-db-dump.sh.
    for db in "${DATABASES[@]}"; do
        [ -s "$ROOT/sql/$db.sql" ] || die "Missing $ROOT/sql/$db.sql"
    done
    for db in "${DATABASES[@]}"; do
        echo "Importing $db..."
        sql -e "DROP DATABASE IF EXISTS \`$db\`; CREATE DATABASE \`$db\` DEFAULT CHARACTER SET utf8mb3"
        sql --default-character-set=utf8mb3 "$db" < "$ROOT/sql/$db.sql"
    done
    sql -e "CREATE USER IF NOT EXISTS 'mangos'@'localhost' IDENTIFIED BY 'mangos';
            CREATE USER IF NOT EXISTS 'mangos'@'127.0.0.1' IDENTIFIED BY 'mangos';
            GRANT ALL PRIVILEGES ON \`classic%\`.* TO 'mangos'@'localhost';
            GRANT ALL PRIVILEGES ON \`classic%\`.* TO 'mangos'@'127.0.0.1';"
fi
echo "Databases ready. Create your game account from the world console:"
echo "  account create NAME PASSWORD"
