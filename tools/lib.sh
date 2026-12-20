# shellcheck shell=bash
# Shared by the tools in this folder; sourced, not run.
#
# ROOT is the server folder: bin/, etc/, Database/. In a source checkout that
# is ../server; in a release package it is the package folder itself.
# $WOW_SERVER overrides both.

HERE=$(cd "$(dirname "${BASH_SOURCE[1]}")" && pwd)
if [ -n "${WOW_SERVER:-}" ]; then
    ROOT=$WOW_SERVER
elif [ -d "$HERE/bin" ]; then              # a release package
    ROOT=$HERE
else
    ROOT=$HERE/../server
fi
mkdir -p "$ROOT"
ROOT=$(cd "$ROOT" && pwd)
# portable Linux package: OpenSSL fallback for the tools (see portable-env.sh)
[ -f "$ROOT/portable-env.sh" ] && source "$ROOT/portable-env.sh"

MDB=$ROOT/Database/mariadb
DB_HOST=${DB_HOST:-127.0.0.1}
DB_PORT=${DB_PORT:-3306}
# The portable server's root password. Like the CMaNGOS default for the
# mangos user, it only protects a database that listens on 127.0.0.1.
DB_ROOT_PWD=${DB_ROOT_PWD:-mangos}

die() { echo "$*" >&2; exit 1; }

# the client to use: the portable one if it is there, else mariadb from PATH
mdb_client() {
    if [ -x "$MDB/bin/mariadb" ]; then echo "$MDB/bin/mariadb"; else command -v mariadb || die "no mariadb client"; fi
}

db_up() {
    MYSQL_PWD=$DB_ROOT_PWD "$(mdb_client)" -h "$DB_HOST" -P "$DB_PORT" -u root -e 'SELECT 1' >/dev/null 2>&1
}

# Write $MDB/my.cnf for this folder. It holds absolute paths, so mariadb.sh
# rewrites it when the server folder has been moved (or the package was
# unzipped somewhere else); edits to the [mysqld] values are not kept then.
write_mycnf() {
    # A socket path must stay under about 100 characters.
    local sock=$MDB/run/mysqld.sock
    [ ${#sock} -lt 100 ] || sock=${XDG_RUNTIME_DIR:-/tmp}/local-classic-wow-mariadb.sock
    mkdir -p "$MDB/run"
    cat > "$MDB/my.cnf" <<CNF
# Written by tools/lib.sh (write_mycnf). Only this computer can connect.
[mysqld]
basedir=$MDB
datadir=$MDB/data
socket=$sock
pid-file=$MDB/run/mariadbd.pid
bind-address=127.0.0.1
port=$DB_PORT
innodb_buffer_pool_size=1G
max_allowed_packet=256M
character-set-server=utf8mb3
collation-server=utf8mb3_general_ci

[client]
socket=$sock
port=$DB_PORT
CNF
}
