# shellcheck shell=bash
# Sourced by the start scripts and tools. Uses the system's libraries where it
# has them, so security updates come with the distribution, and falls back to
# the copies in lib/ (from AlmaLinux 9) where it doesn't:
#   lib/openssl  OpenSSL 3 and its legacy provider (CMaNGOS needs the legacy
#                ciphers). Used unless the system has both libssl.so.3 and a
#                legacy provider built for it; never mixed with the system's.
#   lib/compat   libcrypt.so.1 for the portable MariaDB, on systems without it
_pkg=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
_add=
# Which libcrypto.so.3 the system would give the servers: asked of the bundled
# libmariadb (no RUNPATH, so it resolves like they do), not of bin/realmd. ldd
# runs its target's path in a command line for a moment, and a panel scanning
# for "a process running bin/realmd" then mistakes ldd for the realm server.
_crypto=$(ldd "$_pkg/lib/libmariadb.so.3" 2>/dev/null | awk '$1 == "libcrypto.so.3" && $3 ~ /^\// {print $3}')
_sysok=
if [ -n "$_crypto" ]; then
    for _m in "${_crypto%/*}/ossl-modules/legacy.so" "${_crypto%/*}/openssl-3/ossl-modules/legacy.so"; do
        [ -f "$_m" ] && grep -qa 'libcrypto\.so\.3' "$_m" && _sysok=1 && break
    done
fi
if [ -z "$_sysok" ]; then
    _add=$_pkg/lib/openssl
    export OPENSSL_MODULES=$_pkg/lib/openssl/ossl-modules
fi
_ldc=$(command -v ldconfig || echo /sbin/ldconfig)
"$_ldc" -p 2>/dev/null | grep -q 'libcrypt\.so\.1 ' || _add=${_add:+$_add:}$_pkg/lib/compat
[ -n "$_add" ] && export LD_LIBRARY_PATH="$_add${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
unset _pkg _add _crypto _sysok _m _ldc
