#!/usr/bin/env bash
# Download a portable MariaDB into <server>/Database/mariadb, check it against a
# pinned SHA-256, and create an empty database in its data/ folder.
#
#   tools/get-mariadb.sh
#
# The database listens on 127.0.0.1:3306 only. Its root password is "mangos"
# (DB_ROOT_PWD to change it) and it gets the CMaNGOS user mangos/mangos with
# rights on the classic* databases. No root (OS) access is needed: the socket,
# pid file and data all live inside that folder. Start it with mariadb.sh.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

VER=12.3.2
TARBALL=mariadb-$VER-linux-systemd-x86_64.tar.gz
SHA256=4a18365541d7280bbe947762e341bab94bc49f3ed31e6b5caf4e21f26246e458
URL=https://archive.mariadb.org/mariadb-$VER/bintar-linux-systemd-x86_64/$TARBALL
CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/local-classic-wow-server

[ "$(uname -m)" = x86_64 ] || die "Only x86_64 Linux is supported; install MariaDB from your distribution instead."
if [ -x "$MDB/bin/mariadbd" ]; then
    echo "MariaDB is already in $MDB."
else
    mkdir -p "$CACHE"
    if [ ! -f "$CACHE/$TARBALL" ]; then
        echo "Downloading MariaDB $VER (about 400 MB)..."
        curl -fL --progress-bar -o "$CACHE/$TARBALL.part" "$URL"
        mv "$CACHE/$TARBALL.part" "$CACHE/$TARBALL"
    fi
    have=$(sha256sum "$CACHE/$TARBALL" | cut -d' ' -f1)
    if [ "$have" != "$SHA256" ]; then
        rm -f "$CACHE/$TARBALL"
        die "SHA-256 mismatch for $TARBALL (got $have); the download was deleted, try again."
    fi
    echo "Unpacking into $MDB..."
    mkdir -p "$ROOT/Database"
    tmp=$(mktemp -d "$ROOT/Database/.unpack.XXXXXX")
    tar -xzf "$CACHE/$TARBALL" -C "$tmp"
    mv "$tmp/mariadb-$VER-linux-systemd-x86_64" "$MDB"
    rmdir "$tmp"
fi

# A socket path must stay under about 100 characters.
SOCK=$MDB/run/mysqld.sock
[ ${#SOCK} -lt 100 ] || SOCK=${XDG_RUNTIME_DIR:-/tmp}/local-classic-wow-mariadb.sock
mkdir -p "$MDB/run"
cat > "$MDB/my.cnf" <<CNF
# Written by tools/get-mariadb.sh. Only this computer can connect.
[mysqld]
basedir=$MDB
datadir=$MDB/data
socket=$SOCK
pid-file=$MDB/run/mariadbd.pid
bind-address=127.0.0.1
port=$DB_PORT
innodb_buffer_pool_size=1G
max_allowed_packet=256M
character-set-server=utf8mb3
collation-server=utf8mb3_general_ci

[client]
socket=$SOCK
port=$DB_PORT
CNF

if [ -d "$MDB/data/mysql" ]; then
    echo "The database in $MDB/data already exists; left as it is."
    exit 0
fi

echo "Creating the database..."
"$MDB/scripts/mariadb-install-db" --defaults-file="$MDB/my.cnf" --auth-root-authentication-method=normal >/dev/null
# socket only while setting up, so a database already on the port doesn't matter
"$MDB/bin/mariadbd" --defaults-file="$MDB/my.cnf" --skip-networking > "$MDB/run/setup.log" 2>&1 &
pid=$!
up=0
for _ in $(seq 60); do
    "$MDB/bin/mariadb-admin" --defaults-file="$MDB/my.cnf" -u root ping >/dev/null 2>&1 && { up=1; break; }
    kill -0 "$pid" 2>/dev/null || break
    sleep 1
done
((up)) || die "MariaDB did not start; see $MDB/run/setup.log"
# mariadb-install-db makes root@localhost, @127.0.0.1, @::1 and @<hostname>,
# all without a password. Keep two root logins, both with the password, drop
# the rest (and any anonymous user), and add mangos.
"$MDB/bin/mariadb" --defaults-file="$MDB/my.cnf" -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_ROOT_PWD';
CREATE OR REPLACE USER 'root'@'127.0.0.1' IDENTIFIED BY '$DB_ROOT_PWD';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
CREATE USER IF NOT EXISTS 'mangos'@'localhost' IDENTIFIED BY 'mangos';
CREATE USER IF NOT EXISTS 'mangos'@'127.0.0.1' IDENTIFIED BY 'mangos';
GRANT ALL PRIVILEGES ON \`classic%\`.* TO 'mangos'@'localhost';
GRANT ALL PRIVILEGES ON \`classic%\`.* TO 'mangos'@'127.0.0.1';
SQL
adm() { MYSQL_PWD=$DB_ROOT_PWD "$MDB/bin/mariadb" --defaults-file="$MDB/my.cnf" -u root "$@"; }
adm -N -e "SELECT CONCAT('DROP USER \`', user, '\`@\`', host, '\`;') FROM mysql.user
           WHERE (user = 'root' AND host NOT IN ('localhost', '127.0.0.1')) OR user = ''" | adm
left=$(adm -N -e "SELECT COUNT(*) FROM mysql.user
                  WHERE authentication_string = '' AND user NOT IN ('mariadb.sys', 'PUBLIC')")
[ "$left" = 0 ] || die "a database login without a password is left; see mysql.user"
kill "$pid"; wait "$pid" || true
echo "Done. Start it with $(dirname "$0")/mariadb.sh start."
