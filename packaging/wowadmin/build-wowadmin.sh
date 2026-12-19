#!/usr/bin/env bash
# Build wowadmin as a stand-alone program for each package, and the release
# archives that unpack into a realm package folder as wowadmin/:
#
#   dist/wowadmin-linux-x64.tar.zst     built in an AlmaLinux 9 container
#   dist/wowadmin-windows-x64.zip       built on the Windows build machine
#
#   packaging/wowadmin/build-wowadmin.sh [linux] [windows]     (default: both)
#
# WOWADMIN_DIR is the wowadmin checkout (default ~/Work/wowadmin); its HEAD is
# built, so commit first. Windows needs WIN_HOST (and optionally WIN_CTL), as
# for packaging/windows/build-windows.sh; it uses a portable Python from
# nuget.org in C:\Build\wowadmin\python and installs nothing on the machine.
# PyInstaller --onedir, not --onefile: on Windows every server's console
# holder is another wowadmin.exe, which would otherwise unpack itself anew.
set -euo pipefail
source "$(dirname "$0")/../common.sh"
HERE=$(cd "$(dirname "$0")" && pwd)
WA=$(cd "${WOWADMIN_DIR:-$HOME/Work/wowadmin}" && pwd)
OUT=${BUILD_ROOT:-$HOME/Work/build/local-classic-wow-server}/wowadmin
ENGINE=${ENGINE:-$(command -v podman || command -v docker || true)}
TARGETS=("$@"); (( ${#TARGETS[@]} )) || TARGETS=(linux windows)
PYINSTALLER='pyinstaller>=6.10,<7'
PSUTIL='psutil>=5.9,<8'
WIN_PY=3.13.1

[ -f "$WA/app.py" ] || die "No wowadmin checkout at $WA (set WOWADMIN_DIR)."
[ -z "$(git -C "$WA" status --porcelain)" ] || die "$WA has uncommitted changes; the build uses HEAD, so commit first."
WA_VER=$(git -C "$WA" describe --tags --always)
mkdir -p "$OUT"
git -C "$WA" archive --format=tar -o "$OUT/src.tar" HEAD

# stage TARGET BUILT_DIR CONFIG: the archive tree, <stage>/wowadmin/...
stage() {
    local target=$1 built=$2 cfg=$3 st=$OUT/stage-$1
    rm -rf "$st"; mkdir -p "$st/wowadmin/LICENSES"
    cp -a "$built/." "$st/wowadmin/"
    cp "$HERE/$cfg" "$st/wowadmin/wowadmin.toml"
    cp "$HERE/README.txt" "$st/wowadmin/README.txt"
    tar -xf "$OUT/src.tar" -C "$st/wowadmin" tools LICENSE
    mv "$st/wowadmin/LICENSE" "$st/wowadmin/LICENSES/wowadmin-MIT.txt"
    if [ "$target" = windows ]; then
        rm -f "$st/wowadmin/tools/"*.sh "$st/wowadmin/tools/"*.in
        for f in "$st/wowadmin/"*.txt "$st/wowadmin/"*.toml; do sed -i 's/\r\?$/\r/' "$f"; done
    else
        rm -f "$st/wowadmin/tools/"*.ps1
    fi
    mv "$st/wowadmin/_licenses/"* "$st/wowadmin/LICENSES/" && rmdir "$st/wowadmin/_licenses"
    { echo "wowadmin $WA_VER, configured for local-classic-wow-server $(release_version)"
      cat "$st/wowadmin/_versions.txt"; } > "$st/wowadmin/VERSION.txt"
    rm "$st/wowadmin/_versions.txt"
    [ "$target" = windows ] && sed -i 's/\r\?$/\r/' "$st/wowadmin/VERSION.txt"
    echo "$st"
}

build_linux() {
    [ -n "$ENGINE" ] || die "Needs podman or docker for the Linux build."
    "$ENGINE" build -q -t local-classic-wow-server-wowadmin:alma9 -f "$HERE/Containerfile" "$HERE" >/dev/null
    rm -rf "$OUT/linux"; mkdir -p "$OUT/linux"
    local userns=(); [[ $ENGINE == *podman ]] && userns=(--userns=keep-id)
    "$ENGINE" run --rm "${userns[@]}" -v "$OUT:/out:z" -e HOME=/tmp \
        local-classic-wow-server-wowadmin:alma9 bash -euo pipefail -c "
        mkdir /tmp/src && tar -xf /out/src.tar -C /tmp/src && cd /tmp/src
        python3.12 -m venv /tmp/venv && . /tmp/venv/bin/activate
        pip install -q --disable-pip-version-check '$PYINSTALLER' '$PSUTIL'
        pyinstaller --noconfirm --clean --onedir --console --name wowadmin \
            --add-data /tmp/src/static:static --distpath /tmp/dist --workpath /tmp/work \
            --specpath /tmp/work app.py >/tmp/pyi.log 2>&1 || { tail -30 /tmp/pyi.log; exit 1; }
        cp -a /tmp/dist/wowadmin/. /out/linux/
        mkdir -p /out/linux/_licenses
        cp /usr/lib64/python3.12/LICENSE.txt /out/linux/_licenses/Python-PSF.txt
        cp /tmp/venv/lib/python3.12/site-packages/psutil-*.dist-info/licenses/LICENSE /out/linux/_licenses/psutil-BSD-3.txt 2>/dev/null ||
            cp /tmp/venv/lib/python3.12/site-packages/psutil-*.dist-info/LICENSE /out/linux/_licenses/psutil-BSD-3.txt
        cp /tmp/venv/lib/python3.12/site-packages/pyinstaller-*.dist-info/licenses/COPYING.txt /out/linux/_licenses/PyInstaller-COPYING.txt 2>/dev/null ||
            cp /tmp/venv/lib/python3.12/site-packages/pyinstaller-*.dist-info/COPYING.txt /out/linux/_licenses/PyInstaller-COPYING.txt
        { echo \"Python \$(python -c 'import platform; print(platform.python_version())'), \$(pip list 2>/dev/null | grep -iE '^(pyinstaller|psutil) ' | tr -s ' ' | paste -sd, -)\"
          echo 'built on AlmaLinux 9: needs glibc 2.34 or newer'; } > /out/linux/_versions.txt
    "
    local st; st=$(stage linux "$OUT/linux" wowadmin-linux.toml)
    rm -f "$DIST/wowadmin-linux-x64.tar.zst"
    tar -C "$st" -cf - wowadmin | zstd -q -19 -T0 -o "$DIST/wowadmin-linux-x64.tar.zst"
    echo "Done: $DIST/wowadmin-linux-x64.tar.zst ($(du -h "$DIST/wowadmin-linux-x64.tar.zst" | cut -f1))"
}

build_windows() {
    local host=${WIN_HOST:?set WIN_HOST=user@host for the Windows build machine}
    local ctl=${WIN_CTL:-${XDG_RUNTIME_DIR:-/tmp}/wowwin-%C}
    local ssh=(ssh -o ControlPath="$ctl" -o LogLevel=ERROR) scp=(scp -q -o ControlPath="$ctl" -o LogLevel=ERROR)
    "${ssh[@]}" -O check "$host" 2>/dev/null || { echo "Log in to $host:"; "${ssh[@]}" -fNM -o ControlPersist=600 "$host"; }
    "${ssh[@]}" "$host" "mkdir C:\\Build\\wowadmin 2>nul & exit 0" >/dev/null
    "${scp[@]}" "$OUT/src.tar" "$host:C:/Build/wowadmin/src.tar"
    sed "s/@WIN_PY@/$WIN_PY/; s/@PYINSTALLER@/$PYINSTALLER/; s/@PSUTIL@/$PSUTIL/" "$HERE/build-wowadmin.ps1" > "$OUT/build-wowadmin.ps1"
    "${scp[@]}" "$OUT/build-wowadmin.ps1" "$host:C:/Build/wowadmin/build-wowadmin.ps1"
    "${ssh[@]}" "$host" "powershell -NoProfile -ExecutionPolicy Bypass -File C:\\Build\\wowadmin\\build-wowadmin.ps1" | tee "$OUT/windows.log" | tail -3
    grep -q 'WOWADMIN BUILD OK' "$OUT/windows.log" || die "Windows wowadmin build failed, see $OUT/windows.log"
    rm -rf "$OUT/windows"; mkdir -p "$OUT/windows"
    "${scp[@]}" -r "$host:C:/Build/wowadmin/dist/wowadmin/*" "$OUT/windows/"
    chmod -R u=rwX,go=rX "$OUT/windows"
    local st; st=$(stage windows "$OUT/windows" wowadmin-windows.toml)
    rm -f "$DIST/wowadmin-windows-x64.zip"
    (cd "$st" && 7z a -tzip -mx=9 -bso0 -bsp0 "$DIST/wowadmin-windows-x64.zip" wowadmin)
    echo "Done: $DIST/wowadmin-windows-x64.zip ($(du -h "$DIST/wowadmin-windows-x64.zip" | cut -f1))"
}

for t in "${TARGETS[@]}"; do
    case $t in linux) build_linux ;; windows) build_windows ;; *) die "unknown target: $t" ;; esac
done
