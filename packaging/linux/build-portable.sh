#!/usr/bin/env bash
# Build the server in an AlmaLinux 9 container (Podman, or Docker) so the
# binaries run on any distribution with glibc 2.34 or newer, then make the
# portable package with make-package.sh.
#
#   packaging/linux/build-portable.sh            # build + package
#   packaging/linux/build-portable.sh --no-package
#
# Everything the build writes goes to $BUILD_ROOT, outside the repository
# (default ~/Work/build/local-classic-wow-server):
#   build/    the CMake tree        server/  the install prefix
# The repository is mounted read-only; the live realm in server/ is not used.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../.." && pwd)
BUILD_ROOT=${BUILD_ROOT:-$HOME/Work/build/local-classic-wow-server}
IMAGE=local-classic-wow-server-build:alma9
ENGINE=${ENGINE:-$(command -v podman || command -v docker || true)}
[ -n "$ENGINE" ] || { echo "Needs podman or docker to build." >&2; exit 1; }

[ -e "$REPO/core/src/modules/PlayerBots" ] || { echo "Missing core/src/modules/PlayerBots (see README)." >&2; exit 1; }

mkdir -p "$BUILD_ROOT"
"$ENGINE" build -t "$IMAGE" -f "$HERE/Containerfile" "$HERE"

# --userns=keep-id: files in $BUILD_ROOT belong to you, not to a subuid
userns=(); [[ $ENGINE == *podman ]] && userns=(--userns=keep-id)
"$ENGINE" run --rm "${userns[@]}" \
    -v "$REPO:/src:ro,z" -v "$BUILD_ROOT:/out:z" -w /out "$IMAGE" bash -euo pipefail -c '
    cmake -S /src/core -B /out/build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/out/server \
        -DBUILD_PLAYERBOTS=ON -DFETCHCONTENT_SOURCE_DIR_PLAYERBOTS=/src/core/src/modules/PlayerBots \
        -DBUILD_AHBOT=ON -DBUILD_SCRIPTDEV=ON -DBUILD_EXTRACTORS=ON -DBUILD_METRICS=ON -DPCH=ON \
        -DCMAKE_DISABLE_FIND_PACKAGE_BZip2=ON   # the core'"'"'s own bzip2, linked in: distros name libbz2 differently
    make -C /out/build -j"$(nproc)"
    rm -rf /out/server/bin /out/server/lib
    make -C /out/build install >/dev/null

    # Bundle what is not on every distribution: the MariaDB client library
    # and ICU 67 (AlmaLinux'"'"'s static Boost.Regex needs it) always, OpenSSL 3 as a fallback the start scripts use only when the
    # system has no libssl.so.3. Binaries find lib/ through their RUNPATH.
    # lib/compat: libcrypt.so.1 for the portable MariaDB, whose official
    # build needs it while newer distributions only ship libcrypt.so.2.
    mkdir -p /out/server/lib/openssl/ossl-modules /out/server/lib/compat
    cp -L /usr/lib64/libmariadb.so.3 /usr/lib64/libicu{data,uc,i18n}.so.67 /out/server/lib/
    cp -L /usr/lib64/libssl.so.3 /usr/lib64/libcrypto.so.3 /out/server/lib/openssl/
    cp -L /usr/lib64/ossl-modules/legacy.so /out/server/lib/openssl/ossl-modules/
    cp -L /usr/lib64/libcrypt.so.1 /out/server/lib/compat/
    # their licence texts (OpenSSL'"'"'s Apache-2.0 is in LICENSES/ already)
    mkdir -p /out/server/lib/licenses
    cp /usr/share/licenses/libicu/LICENSE /out/server/lib/licenses/ICU-LICENSE.txt
    cp /usr/share/licenses/mariadb-connector-c/COPYING.LIB /out/server/lib/licenses/mariadb-connector-c-LGPL-2.1.txt
    cp /usr/share/licenses/libxcrypt/COPYING.LIB /out/server/lib/licenses/libxcrypt-LGPL-2.1.txt
    cp /usr/share/licenses/libxcrypt/LICENSING /out/server/lib/licenses/libxcrypt-LICENSING.txt
    # strip first: stripping after patchelf can break the binaries
    strip /out/server/bin/{mangosd,realmd} /out/server/bin/tools/{ad,vmap_extractor,vmap_assembler,MoveMapGen}
    for f in /out/server/bin/mangosd /out/server/bin/realmd; do
        patchelf --set-rpath "\$ORIGIN/../lib" "$f"; done
    for t in ad vmap_extractor vmap_assembler MoveMapGen; do
        patchelf --set-rpath "\$ORIGIN/../../lib" /out/server/bin/tools/$t; done
'

echo "Built into $BUILD_ROOT/server"
[ "${1:-}" = --no-package ] || SERVER_DIR=$BUILD_ROOT/server NO_STRIP=1 "$HERE/make-package.sh"
