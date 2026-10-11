#!/usr/bin/env bash
# Build the realm's databases from scratch and dump them into dist/sql, for
# the release packages: the stock world from world-db/ plus sql/, and empty
# login, character and log databases (no accounts at all).
#
#   packaging/make-db-dump.sh
#
# It runs its own throwaway MariaDB on 127.0.0.1:3307 with a data folder under
# build/, so the realm's real database is never touched and may stay running.
# Needs the portable MariaDB (tools/get-mariadb.sh) and the PlayerBots link
# in core/src/modules (see docs/server-guide.md). Takes several minutes.
set -euo pipefail
source "$(dirname "$0")/common.sh"

MDB=$REPO/server/Database/mariadb
[ -x "$MDB/bin/mariadbd" ] || die "No portable MariaDB: run tools/get-mariadb.sh first."
PORT=3307
TMP=$REPO/build/dbdump
OUT=$DIST/sql
PW=mangos

rm -rf "$TMP"; mkdir -p "$TMP/data" "$OUT"
cat > "$TMP/my.cnf" <<CNF
[mysqld]
basedir=$MDB
datadir=$TMP/data
socket=$TMP/mysqld.sock
pid-file=$TMP/mariadbd.pid
bind-address=127.0.0.1
port=$PORT
innodb_buffer_pool_size=1G
max_allowed_packet=256M
character-set-server=utf8mb3
collation-server=utf8mb3_general_ci
CNF
"$MDB/scripts/mariadb-install-db" --defaults-file="$TMP/my.cnf" --auth-root-authentication-method=normal >/dev/null
"$MDB/bin/mariadbd" --defaults-file="$TMP/my.cnf" > "$TMP/mariadbd.log" 2>&1 &
pid=$!
stop() { kill "$pid" 2>/dev/null && wait "$pid" 2>/dev/null; true; }
trap stop EXIT
up=0
for _ in $(seq 60); do
    "$MDB/bin/mariadb-admin" --socket="$TMP/mysqld.sock" -u root ping >/dev/null 2>&1 && { up=1; break; }
    kill -0 "$pid" 2>/dev/null || break
    sleep 1
done
((up)) || die "MariaDB did not start; see $TMP/mariadbd.log"
"$MDB/bin/mariadb" --socket="$TMP/mysqld.sock" -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '$PW';
CREATE OR REPLACE USER 'root'@'127.0.0.1' IDENTIFIED BY '$PW';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
SQL

echo "Installing the databases (InstallFullDB.sh, then sql/apply.sh)..."
DB_PORT=$PORT DB_ROOT_PWD=$PW WOW_SERVER=$REPO/server "$REPO/tools/setup-db.sh" > "$TMP/setup.log" 2>&1 ||
    die "Setup failed, see $TMP/setup.log"

q() { MYSQL_PWD=$PW "$MDB/bin/mariadb" -h 127.0.0.1 -P $PORT -u root -N "$@"; }
# InstallFullDB creates the stock test accounts (ADMINISTRATOR and friends,
# with well-known passwords); a release ships none. The realm is "Classic".
q classicrealmd -e "DELETE FROM account; DELETE FROM realmcharacters;
                    UPDATE realmlist SET name = 'Classic', address = '127.0.0.1' WHERE id = 1;"
[ "$(q classicrealmd -e 'SELECT COUNT(*) FROM account')" = 0 ] || die "accounts left in classicrealmd"
[ "$(q classiccharacters -e 'SELECT COUNT(*) FROM characters')" = 0 ] || die "characters in a fresh database?"

for db in "${DATABASES[@]}"; do
    echo "Dumping $db..."
    MYSQL_PWD=$PW "$MDB/bin/mariadb-dump" -h 127.0.0.1 -P $PORT -u root --single-transaction \
        --routines --triggers --events --hex-blob --default-character-set=utf8mb3 \
        "$db" > "$OUT/$db.sql.part"
    mv "$OUT/$db.sql.part" "$OUT/$db.sql"
done
stop; trap - EXIT
rm -rf "$TMP"
git -C "$REPO" rev-parse HEAD > "$OUT/.repo-commit"
du -sh "$OUT"/*.sql
