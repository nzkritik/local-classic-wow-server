#!/usr/bin/env bash
# Make the realm's .conf files: each <name>.conf.dist from the server's etc
# folder, with the keys in <name>.overrides set.
#
#   ./apply-config.sh [ETC_DIR]     default ../server/etc
#
# A key is set where it stands uncommented; failing that, a commented-out
# "# Key = ..." line is replaced; failing that, it is appended. An existing
# <name>.conf is kept as <name>.conf.prev first. Configs without an
# .overrides file (realmd, ahbot, anticheat) are copied from .dist unchanged
# if they don't exist yet.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
ETC=${1:-$HERE/../server/etc}
[ -d "$ETC" ] || { echo "$ETC: no such folder (run make install first)" >&2; exit 1; }

shopt -s nullglob
for dist in "$ETC"/*.conf.dist; do
    name=$(basename "$dist" .conf.dist)
    conf=$ETC/$name.conf
    over=$HERE/$name.overrides
    if [ ! -f "$over" ]; then
        [ -f "$conf" ] || { cp "$dist" "$conf"; echo "$name.conf: copied from .dist"; }
        continue
    fi
    [ -f "$conf" ] && cp "$conf" "$conf.prev"
    awk '
        FNR == NR {                                   # the overrides file
            if ($0 ~ /^[ \t]*(#|$)/) next
            k = $0; sub(/[ \t]*=.*/, "", k); sub(/^[ \t]+/, "", k)
            v = $0; sub(/^[^=]*=[ \t]*/, "", v); sub(/[ \t\r]+$/, "", v)
            want[k] = v; order[++n] = k
            next
        }
        { line[++m] = $0 }
        END {
            for (i = 1; i <= m; i++) {
                k = line[i]
                if (k ~ /^[ \t]*#?[ \t]*[A-Za-z][A-Za-z0-9_.]*[ \t]*=/) {
                    commented = (k ~ /^[ \t]*#/)
                    sub(/^[ \t]*#?[ \t]*/, "", k); sub(/[ \t]*=.*/, "", k)
                    if (k in want) {
                        if (!commented && !(k in live)) live[k] = i
                        else if (commented && !(k in dead)) dead[k] = i
                    }
                }
            }
            for (j = 1; j <= n; j++) {
                k = order[j]
                at = (k in live) ? live[k] : ((k in dead) ? dead[k] : 0)
                if (at) line[at] = k " = " want[k]
                else extra = extra k " = " want[k] "\n"
            }
            for (i = 1; i <= m; i++) print line[i]
            if (extra != "") printf "\n# Added by apply-config.sh\n%s", extra
        }
    ' "$over" "$dist" > "$conf.tmp"
    mv "$conf.tmp" "$conf"
    echo "$name.conf: .dist + $(grep -cEv '^[[:space:]]*(#|$)' "$over") settings from $name.overrides"
done
