#!/usr/bin/env bash
# Make the Linux release package, dist/local-classic-wow-server-linux-x64.tar.zst,
# from an installed build and the dump from make-db-dump.sh.
#
#   packaging/linux/make-package.sh
#
# SERVER_DIR picks another install than server/ (build-portable.sh sets it
# to its AlmaLinux 9 build, which bundles lib/). The binaries need the glibc
# of the machine that built them or newer; REQUIRES-GLIBC in the package says
# which, and its README tells users of older systems how to build their own.
#
# The package holds no game data and no Warden modules; check_tree refuses
# to finish if any slipped in.
set -euo pipefail
source "$(dirname "$0")/../common.sh"
HERE=$(cd "$(dirname "$0")" && pwd)
SRV=$(cd "${SERVER_DIR:-$REPO/server}" && pwd)
NAME=local-classic-wow-server-linux-x64
PKG=$DIST/$NAME

for f in bin/mangosd bin/realmd bin/tools/ad bin/tools/MoveMapGen etc/mangosd.conf.dist; do
    [ -e "$SRV/$f" ] || die "Missing server/$f: build and make install first."
done
for db in "${DATABASES[@]}"; do
    [ -s "$DIST/sql/$db.sql" ] || die "Missing dist/sql/$db.sql: run packaging/make-db-dump.sh first."
done

rm -rf "$PKG"; mkdir -p "$PKG/bin/tools" "$PKG/etc" "$PKG/sql"
cp "$SRV/bin/mangosd" "$SRV/bin/realmd" "$PKG/bin/"
[ -d "$SRV/lib" ] && cp -a "$SRV/lib" "$PKG/lib"   # bundled libraries (portable build)
for t in ad vmap_extractor vmap_assembler MoveMapGen offmesh.txt; do cp "$SRV/bin/tools/$t" "$PKG/bin/tools/"; done
cp "$REPO/core/contrib/extractor_scripts/config.json" "$PKG/bin/tools/config.json"
cp "$SRV"/etc/*.conf.dist "$PKG/etc/"
release_confs "$SRV/etc" "$PKG/etc"
cp "$DIST"/sql/*.sql "$PKG/sql/"
cp "$REPO"/tools/{lib.sh,get-mariadb.sh,mariadb.sh,setup-db.sh,extract-data.sh} "$PKG/"
cp "$HERE"/package/* "$PKG/"
copy_licences "$PKG/LICENSES"
release_version > "$PKG/VERSION"
[ -n "${NO_STRIP:-}" ] || strip "$PKG/bin/mangosd" "$PKG/bin/realmd" "$PKG"/bin/tools/{ad,vmap_extractor,vmap_assembler,MoveMapGen}
GLIBC=$(objdump -T "$PKG/bin/mangosd" | grep -o 'GLIBC_[0-9.]*' | sort -V | tail -1 | cut -d_ -f2)
echo "glibc $GLIBC or newer" > "$PKG/REQUIRES-GLIBC"
echo "The binaries need glibc $GLIBC or newer."
check_tree "$PKG"

rm -f "$DIST/$NAME.tar.zst"
tar -C "$DIST" -cf - "$NAME" | zstd -q -19 -T0 -o "$DIST/$NAME.tar.zst"
echo "Done: $DIST/$NAME.tar.zst ($(du -h "$DIST/$NAME.tar.zst" | cut -f1))"
