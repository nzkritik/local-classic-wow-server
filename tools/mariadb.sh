#!/usr/bin/env bash
# Run the portable MariaDB from tools/get-mariadb.sh.
#
#   tools/mariadb.sh start    in the foreground; Ctrl+C stops it cleanly
#   tools/mariadb.sh stop     stop one started elsewhere
#   tools/mariadb.sh status
set -euo pipefail
source "$(dirname "$0")/lib.sh"
[ -f "$MDB/my.cnf" ] || die "No portable MariaDB in $MDB: run get-mariadb.sh first."

case ${1:-} in
    start)
        db_up && die "MariaDB is already running on $DB_HOST:$DB_PORT."
        echo "MariaDB on $DB_HOST:$DB_PORT. Press Ctrl+C to stop it."
        exec "$MDB/bin/mariadbd" --defaults-file="$MDB/my.cnf" ;;
    stop)
        MYSQL_PWD=$DB_ROOT_PWD "$MDB/bin/mariadb-admin" -h "$DB_HOST" -P "$DB_PORT" -u root shutdown
        echo "MariaDB stopped." ;;
    status)
        if db_up; then echo "running on $DB_HOST:$DB_PORT"; else echo "not running"; exit 1; fi ;;
    *)
        sed -n '2,7s/^# \{0,1\}//p' "$0"; exit 2 ;;
esac
