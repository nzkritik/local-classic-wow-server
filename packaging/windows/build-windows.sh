#!/usr/bin/env bash
# Build the Windows server from this checkout's core/ and playerbots/ (branch
# custom) on a Windows machine over SSH, and copy the result to build-win/.
#
#   WIN_HOST=user@host packaging/windows/build-windows.sh [--reconfigure]
#
# The Windows machine (a VM is fine) needs OpenSSH server, Visual Studio 2026
# with the "Desktop development with C++" workload, and 64-bit static Boost in
# C:\local\boost_1_92_0 (see README.md). WIN_VM names a libvirt VM to start
# first, if the machine is one. The password is asked once per run.
set -euo pipefail

HOST=${WIN_HOST:?set WIN_HOST=user@host for the Windows build machine}
VM=${WIN_VM:-}
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../.." && pwd)
CORE=$REPO/core
BOTS=$REPO/playerbots
OUT=$REPO/build-win
WORK=$(mktemp -d)
CTL=${WIN_CTL:-${XDG_RUNTIME_DIR:-/tmp}/wowwin-%C}
REMOTE_ARGS=""
[[ ${1:-} == --reconfigure ]] && REMOTE_ARGS="-Reconfigure"

VMGIT='C:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\TeamFoundation\Team Explorer\Git\cmd\git.exe'
SSH=(ssh -o ControlPath="$CTL" -o LogLevel=ERROR)
SCP=(scp -q -o ControlPath="$CTL" -o LogLevel=ERROR)
OWN_MASTER=0
cleanup() { (( OWN_MASTER )) && "${SSH[@]}" -O exit "$HOST" 2>/dev/null; rm -rf "$WORK"; }
trap cleanup EXIT

if [[ -n $VM ]] && [[ $(virsh -c qemu:///system domstate "$VM") != running ]]; then
    echo "Starting $VM..."
    virsh -c qemu:///system start "$VM" >/dev/null
    for _ in $(seq 120); do
        timeout 2 bash -c "</dev/tcp/${HOST#*@}/22" 2>/dev/null && break
        sleep 2
    done
fi

# reuse an open connection on the same control path, else log in once
if ! "${SSH[@]}" -O check "$HOST" 2>/dev/null; then
    echo "Log in to $HOST:"
    "${SSH[@]}" -fNM -o ControlPersist=yes "$HOST"
    OWN_MASTER=1
fi

# bundle only what the build machine lacks; a rewritten branch goes in full
make_bundle() {   # repo name remote-path
    local repo=$1 name=$2 remote=$3 have
    have=$("${SSH[@]}" "$HOST" "\"$VMGIT\" -C $remote rev-parse HEAD" 2>/dev/null | tr -d '\r' || true)
    if [[ -n $have ]] && [[ $(git -C "$repo" rev-parse HEAD) == "$have" ]]; then
        echo "$name: up to date ($have)"; return
    fi
    if [[ -n $have ]] && git -C "$repo" merge-base --is-ancestor "$have" HEAD 2>/dev/null; then
        git -C "$repo" bundle create -q "$WORK/$name.bundle" HEAD "^$have"
    else
        git -C "$repo" bundle create -q "$WORK/$name.bundle" HEAD
    fi
    echo "$name: sending $(du -h "$WORK/$name.bundle" | cut -f1)"
}
"${SSH[@]}" "$HOST" "mkdir C:\\Build\\bundles 2>nul & exit 0" >/dev/null
make_bundle "$CORE" core 'C:/Build/mangos-classic'
make_bundle "$BOTS" bots 'C:/Build/mangos-classic/src/modules/PlayerBots'
shopt -s nullglob
bundles=("$WORK"/*.bundle)
(( ${#bundles[@]} )) && "${SCP[@]}" "${bundles[@]}" "$HOST:C:/Build/bundles/"
"${SCP[@]}" "$HERE/build.ps1" "$HOST:C:/Build/build.ps1"

echo "Building on $HOST (this takes a while)..."
"${SSH[@]}" "$HOST" "powershell -NoProfile -ExecutionPolicy Bypass -File C:\\Build\\build.ps1 $REMOTE_ARGS" \
    | tee "$OUT.log" | grep -E --line-buffered 'error|BUILD OK|failed|^[0-9a-f]{7,} ' || true
grep -q 'BUILD OK' "$OUT.log" || { echo "Windows build FAILED, see $OUT.log"; exit 1; }

echo "Copying C:\\Build\\install to $OUT..."
rm -rf "$OUT.new"; mkdir -p "$OUT.new"
"${SCP[@]}" -r "$HOST:C:/Build/install/*" "$OUT.new/"
chmod -R u=rwX,go=rX "$OUT.new"   # scp maps the Windows ACLs to odd modes
rm -rf "$OUT"; mv "$OUT.new" "$OUT"
git -C "$CORE" rev-parse HEAD > "$OUT/.core-commit"
git -C "$BOTS" rev-parse HEAD > "$OUT/.playerbots-commit"
echo "Done: $(ls "$OUT" | wc -l) files in $OUT"
