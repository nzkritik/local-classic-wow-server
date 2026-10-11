#!/usr/bin/env bash
# Build the Linux release binaries inside a Debian 12 container, so they run on
# any x86_64 distribution with glibc 2.36 or newer (Debian 12, Ubuntu 22.04,
# Fedora 37 and later). A build on a rolling distribution needs that
# distribution's newest glibc and is fine for your own machine only.
#
#   packaging/linux/build-portable.sh      -> build-portable/install
#   SERVER_DIR=build-portable/install packaging/linux/make-package.sh
#
# Needs podman (rootless, preferred) or docker; CONTAINER_ENGINE picks one.
# The source is mounted read-only; build output goes to build-portable/.
set -euo pipefail
source "$(dirname "$0")/../common.sh"
ENGINE=${CONTAINER_ENGINE:-$(command -v podman || command -v docker || true)}
[ -n "$ENGINE" ] || die "Needs podman or docker."
[ -e "$REPO/core/src/modules/PlayerBots" ] ||
    die "core/src/modules/PlayerBots is missing; see the install steps in docs/server-guide.md."
OUT=$REPO/build-portable
mkdir -p "$OUT"

"$ENGINE" run --rm -e HOST_IDS="$(id -u):$(id -g)" \
    -v "$REPO:/src:ro" -v "$OUT:/out" debian:12 bash -euc '
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends build-essential cmake git ca-certificates \
        libboost-program-options-dev libboost-thread-dev libboost-regex-dev \
        libboost-serialization-dev libboost-filesystem-dev libboost-system-dev \
        libssl-dev libmariadb-dev libmariadb-dev-compat zlib1g-dev libbz2-dev >/dev/null
    git config --global --add safe.directory "*"
    cmake -S /src/core -B /out/build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/out/install \
        -DBUILD_PLAYERBOTS=ON -DFETCHCONTENT_SOURCE_DIR_PLAYERBOTS=/src/core/src/modules/PlayerBots \
        -DBUILD_AHBOT=ON -DBUILD_SCRIPTDEV=ON -DBUILD_EXTRACTORS=ON -DBUILD_METRICS=ON -DPCH=ON
    make -C /out/build -j"$(nproc)"
    make -C /out/build install >/dev/null
    chown -R "$HOST_IDS" /out
'
git -C "$REPO/core" rev-parse HEAD > "$OUT/install/.core-commit"
echo "Done: $OUT/install (needs glibc $(objdump -T "$OUT/install/bin/mangosd" | grep -o 'GLIBC_[0-9.]*' | sort -V | tail -1 | cut -d_ -f2) or newer)"
