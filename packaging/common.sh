# shellcheck shell=bash
# Shared by the packaging scripts; sourced, not run.

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DIST=$REPO/dist
DATABASES=(classicrealmd classiccharacters classiclogs classicmangos)

die() { echo "$*" >&2; exit 1; }

# Release version: the tag on HEAD, else a describe string.
release_version() { git -C "$REPO" describe --tags --always --dirty; }

# release_confs DIR_WITH_DISTS OUT_DIR: this realm's .conf files, made from the
# build's .conf.dist files and config/*.overrides. Warden is switched off
# because its modules (Blizzard's code) are never shipped.
release_confs() {
    local from=$1 out=$2 tmp
    tmp=$(mktemp -d)
    cp "$from"/*.conf.dist "$tmp/"
    "$REPO/config/apply-config.sh" "$tmp" >/dev/null
    sed -i 's/^Warden\.Enable *=.*/Warden.Enable = 0/' "$tmp/anticheat.conf"
    grep -q '^Warden.Enable = 0$' "$tmp/anticheat.conf" || die "could not switch Warden off"
    mkdir -p "$out"
    cp "$tmp"/*.conf "$out/"
    rm -rf "$tmp"
}

# The licence texts every package carries.
copy_licences() {
    mkdir -p "$1"
    cp "$REPO"/LICENSES/*.txt "$1/"
    cp "$REPO/LICENSING.md" "$1/"
}

# Refuse a package tree that holds anything that must never ship.
check_tree() {
    local bad
    bad=$(find "$1" \( -iname '*.mpq' -o -iname '*.dbc' -o -iname '*.map' -o -iname '*.vmtree' \
                       -o -iname '*.vmtile' -o -iname '*.mmtile' -o -iname '*.mmap' \
                       -o -iname warden_modules -o -iname '*.cnf' \) -print -quit)
    [ -z "$bad" ] || die "refusing to package: $bad"
}
