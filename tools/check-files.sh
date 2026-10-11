#!/usr/bin/env bash
# Refuse anything that must never be committed: Blizzard data (see
# LICENSING.md), files over 50 MB, and stray configs or credentials.
#
#   tools/check-files.sh            check the files staged for commit
#   tools/check-files.sh --all      check every tracked file
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

if [ "${1:-}" = --all ]; then
    list() { git ls-files -z; }
else
    list() { git diff --cached --name-only --diff-filter=ACMR -z; }
fi

bad=0
while IFS= read -r -d '' f; do
    [ -f "$f" ] || continue                     # submodules are gitlinks
    lower=${f,,}
    case "$lower" in
        *.mpq|*.dbc|*.map|*.vmtree|*.vmtile|*.mmap|*.mmtile|*.wdt|*.adt|*.m2|*.blp)
            echo "refused: $f (Blizzard client data)"; bad=1 ;;
        dbc/*|*/dbc/*|maps/*|*/maps/*|vmaps/*|*/vmaps/*|mmaps/*|*/mmaps/*|cameras/*|*/cameras/*|warden_modules/*|*/warden_modules/*)
            echo "refused: $f (extracted client data folder)"; bad=1 ;;
        */my-template.ini) ;;                   # the Windows package's MariaDB template
        *.conf|*.cnf|*.ini|*.wtf)
            echo "refused: $f (a live config; commit settings to config/*.overrides)"; bad=1 ;;
    esac
    size=$(stat -c %s "$f")
    if [ "$size" -gt $((50 * 1024 * 1024)) ]; then
        echo "refused: $f ($((size / 1024 / 1024)) MB, over 50 MB)"; bad=1
    fi
done < <(list)

exit $bad
