#!/usr/bin/env bash
# Make the Windows release package, dist/local-classic-wow-server-windows-x64.zip,
# from build-win/ (build-windows.sh) and the dump from make-db-dump.sh.
#
#   packaging/windows/make-package.sh
#
# MariaDB isn't included: "1 - Setup database.bat" downloads it. The package
# holds no game data and no Warden modules; check_tree refuses to finish if
# any slipped in.
set -euo pipefail
source "$(dirname "$0")/../common.sh"
HERE=$(cd "$(dirname "$0")" && pwd)
WIN=$REPO/build-win
NAME=local-classic-wow-server-windows-x64
PKG=$DIST/$NAME

[ -f "$WIN/mangosd.exe" ] || die "No Windows build in build-win/: run packaging/windows/build-windows.sh first."
for db in "${DATABASES[@]}"; do
    [ -s "$DIST/sql/$db.sql" ] || die "Missing dist/sql/$db.sql: run packaging/make-db-dump.sh first."
done
if [ -f "$WIN/.core-commit" ] && [ "$(cat "$WIN/.core-commit")" != "$(git -C "$REPO/core" rev-parse HEAD)" ]; then
    die "build-win/ was built from another core commit; rebuild it."
fi

rm -rf "$PKG"; mkdir -p "$PKG/tools" "$PKG/database/sql"
cp "$WIN"/*.exe "$WIN"/*.dll "$WIN"/*.conf.dist "$PKG/"
for t in ad.exe vmap_extractor.exe vmap_assembler.exe MoveMapGen.exe offmesh.txt; do cp "$WIN/tools/$t" "$PKG/tools/"; done
cp "$WIN"/tools/*.dll "$PKG/tools/" 2>/dev/null || true   # app-local VC++ runtime for the tools
# the VC++ runtime ships app-local (build.ps1); refuse a build without it
ls "$WIN"/vcruntime140*.dll >/dev/null 2>&1 || die "build-win/ has no VC++ runtime DLLs: rebuild with build-windows.sh."
cp "$REPO/core/contrib/extractor_scripts/config.json" "$PKG/tools/config.json"
release_confs "$WIN" "$PKG"
cp "$DIST"/sql/*.sql "$PKG/database/sql/"
cp "$REPO/tools/get-mariadb.ps1" "$PKG/database/"
# start scripts and text files with Windows line endings
(cd "$HERE/package" && find . -type f) | while read -r f; do
    mkdir -p "$PKG/$(dirname "$f")"
    sed 's/\r\?$/\r/' "$HERE/package/$f" > "$PKG/$f"
done
for f in "$PKG"/*.conf "$PKG"/database/get-mariadb.ps1; do sed -i 's/\r\?$/\r/' "$f"; done
copy_licences "$PKG/LICENSES"
release_version > "$PKG/VERSION.txt"
check_tree "$PKG"

rm -f "$DIST/$NAME.zip"
(cd "$DIST" && 7z a -tzip -mx=9 -bso0 -bsp0 "$NAME.zip" "$NAME")
echo "Done: $DIST/$NAME.zip ($(du -h "$DIST/$NAME.zip" | cut -f1))"
