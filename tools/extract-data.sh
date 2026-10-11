#!/usr/bin/env bash
# Extract the server's game data from your own 1.12.1 client into <server>/bin:
# dbc, maps, Cameras, vmaps and mmaps.
#
#   tools/extract-data.sh /path/to/WoW [THREADS]
#   tools/extract-data.sh --no-mmaps /path/to/WoW   skip the movement maps (only
#                                                   for testing: the world
#                                                   server needs them)
#
# Runs the CMaNGOS extractors installed in <server>/bin/tools (built with
# BUILD_EXTRACTORS=ON). Nothing is written into the client folder. Movement
# maps (mmaps) take hours; THREADS defaults to every CPU. Everything it writes
# is Blizzard's data: keep it out of git and don't share it.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

MMAPS=1
[ "${1:-}" = --no-mmaps ] && { MMAPS=0; shift; }
CLIENT=${1:-}
THREADS=${2:-$(nproc)}
[ -n "$CLIENT" ] || die "usage: $0 /path/to/WoW [THREADS]"
CLIENT=$(cd "$CLIENT" && pwd)
[ -d "$CLIENT/Data" ] || die "$CLIENT has no Data folder: point at the folder holding WoW.exe."
TOOLS=$ROOT/bin/tools
for t in ad vmap_extractor vmap_assembler MoveMapGen; do
    [ -x "$TOOLS/$t" ] || die "Missing $TOOLS/$t: build with -DBUILD_EXTRACTORS=ON and make install."
done
for d in dbc maps vmaps Cameras $( ((MMAPS)) && echo mmaps); do
    [ -e "$ROOT/bin/$d" ] && die "$ROOT/bin/$d already exists; move the old data away first."
done

# Work in a scratch folder next to bin, so a failed run leaves bin untouched.
WORK=$(mktemp -d "$ROOT/.extract.XXXXXX")
echo "Working in $WORK; logs: $WORK/*.log"
cd "$WORK"
cp "$TOOLS/offmesh.txt" .
[ -f "$TOOLS/config.json" ] && cp "$TOOLS/config.json" .

step() { echo; echo "== $(date +%H:%M) $*"; }
step "dbc, maps and Cameras"
"$TOOLS/ad" -i "$CLIENT" -o "$WORK" > ad.log 2>&1 || die "ad failed, see $WORK/ad.log"
step "vmaps"
"$TOOLS/vmap_extractor" -d "$CLIENT/Data" -o "$WORK" > vmap_extractor.log 2>&1 ||
    die "vmap_extractor failed, see $WORK/vmap_extractor.log"
mkdir -p vmaps
"$TOOLS/vmap_assembler" Buildings vmaps > vmap_assembler.log 2>&1 ||
    die "vmap_assembler failed, see $WORK/vmap_assembler.log"
if ((MMAPS)); then
    step "mmaps with $THREADS threads (this is the part that takes hours)"
    mkdir -p mmaps
    args=(--silent --threads "$THREADS" --offMeshInput offmesh.txt --workdir "$WORK/" --buildGameObjects)
    [ -f config.json ] && args+=(--configInputPath config.json)
    "$TOOLS/MoveMapGen" "${args[@]}" > MoveMapGen.log 2>&1 || die "MoveMapGen failed, see $WORK/MoveMapGen.log"
fi

step "moving the results into $ROOT/bin"
for d in dbc maps vmaps mmaps Cameras; do
    [ -d "$d" ] && mv "$d" "$ROOT/bin/"
done
cd "$ROOT" && rm -rf "$WORK"
du -sh "$ROOT"/bin/{dbc,maps,vmaps,mmaps,Cameras} 2>/dev/null
echo "Done."
