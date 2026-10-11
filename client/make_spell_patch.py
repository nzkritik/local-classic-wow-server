#!/usr/bin/env python3
"""Build patch-3.MPQ: the client's Spell.dbc with 075's and 085's values.

The server reads scaled spells from spell_template, but the client builds their
tooltip text ("Increases healing done by up to 44", "Deals 405 to 675 damage")
from its own Spell.dbc. This copies the stock Spell.dbc, writes the database's
current EffectBasePoints and EffectDieSides into every spell those two scripts
scaled (the rows in custom_spell_scale_backup and custom_proc_scale_backup), and
packs the result as DBFilesClient\\Spell.dbc in an MPQ the 1.12 client loads
after patch.MPQ and patch-2.MPQ.

Die sides matter for 085: a proc that rolls 324-540 is EffectBasePoints 323 with
EffectDieSides 217, and scaling only the base points would leave the tooltip
showing a range that does not match what the server rolls.

    ./make_spell_patch.py                       build client/patch-3.MPQ and verify it
    ./make_spell_patch.py --install CLIENT_DIR  ... then copy it into CLIENT_DIR/Data

Re-run whenever 075 or 085 changes. Needs the database up and StormLib (libstorm.so).

The server folder (with bin/dbc/Spell.dbc, extracted from your own client) is
../server, or $WOW_SERVER. The MariaDB client is $MARIADB, else the portable
copy in the server folder, else mariadb from PATH. The result is built from
Blizzard's data: never commit or share it.
"""

import ctypes
import os
import struct
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SERVER = Path(os.environ.get("WOW_SERVER") or HERE.parent / "server")
STOCK_DBC = SERVER / "bin" / "dbc" / "Spell.dbc"         # extracted from the client, patches included
BUILD_DBC = HERE / "build" / "DBFilesClient" / "Spell.dbc"
MPQ = HERE / "patch-3.MPQ"
_PORTABLE = SERVER / "Database" / "mariadb" / "bin" / "mariadb"
MARIADB = os.environ.get("MARIADB") or (str(_PORTABLE) if _PORTABLE.exists() else "mariadb")
ARCHIVED_NAME = b"DBFilesClient\\Spell.dbc"

# 1.12 Spell.dbc field indices (DBCStructure.h, struct SpellEntry)
F_ID = 0
F_DIE_SIDES = 64                                         # EffectDieSides[3]: 64-66
F_BASE_POINTS = 76                                       # EffectBasePoints[3]: 76-78
F_SPELL_VISUAL = 115                                     # SpellVisual

# Spells whose client-side visual we replace outright, id -> new SpellVisual.
# The server never draws anything: the 1.12 client picks the visual out of its
# own Spell.dbc, so this is the only way to change how a spell looks.
#
# 22580 "Glowy (Yellow)" is the Heart of the Realm's equip visual (080). Its
# stock visual 6592 is a full-body glow, which is heavy for something worn all
# the time. 6662 swaps it for a ring on the ground at the character's feet
# (state kit 6031 -> effect 2902, spells\barkskin_state_base.mdx).
#
# The Glowy family are all the same body glow: their kits attach
# spells\focusedcasting_state_chest.mdx at five points, and the colour comes
# from CharProc params. So 7442 (NoColor) is 6592 untinted, not a smaller
# effect - only the base-attached rings below actually reduce the coverage.
#
# Alternatives, one edit to switch - each line says what it draws:
#   6662  barkskin_state_base         earthy ring        (current)
#   2106  HolyWordShield_State_Base   holy ring
#   7442  focusedcasting_state_chest  untinted body glow
#   7402  MoonBeam_Impact_Base        moonlight column   (louder, not subtler)
#   6592  the stock full-body glow    (set this to undo)
VISUAL_OVERRIDES = {22580: 6662}

# StormLib.h
MPQ_CREATE_LISTFILE = 0x00100000
MPQ_CREATE_ARCHIVE_V1 = 0x00000000
MPQ_FILE_COMPRESS = 0x00000200
MPQ_FILE_REPLACEEXISTING = 0x80000000
MPQ_COMPRESSION_ZLIB = 0x02
MPQ_COMPRESSION_NEXT_SAME = 0xFFFFFFFF
MPQ_OPEN_READ_ONLY = 0x00000100


def query_scaled_spells() -> dict[int, tuple[tuple, tuple, tuple, tuple]]:
    """Spell id -> (stock points, current points, stock sides, current sides).

    Both scaling scripts keep their own backup table and no spell is in both, so
    the two are simply unioned. A missing table is not an error on its own - it
    only means that script has not been applied - but at least one must exist.
    """
    cols = ("b.Id, b.EffectBasePoints1, b.EffectBasePoints2, b.EffectBasePoints3, "
            "s.EffectBasePoints1, s.EffectBasePoints2, s.EffectBasePoints3, "
            "b.EffectDieSides1, b.EffectDieSides2, b.EffectDieSides3, "
            "s.EffectDieSides1, s.EffectDieSides2, s.EffectDieSides3")
    spells = {}
    for table, script in (("custom_spell_scale_backup", "075_equip_spells"),
                          ("custom_proc_scale_backup", "085_proc_spells")):
        sql = f"SELECT {cols} FROM {table} b JOIN spell_template s ON s.Id = b.Id"
        r = subprocess.run([MARIADB, "-h", os.environ.get("DB_HOST", "127.0.0.1"),
                            "-P", os.environ.get("DB_PORT", "3306"),
                            "-u", os.environ.get("DB_USER", "mangos"), "-B", "-N",
                            "classicmangos", "-e", sql],
                           capture_output=True, text=True,
                           env=dict(os.environ, MYSQL_PWD=os.environ.get("MYSQL_PWD", "mangos")))
        if r.returncode:
            if "doesn't exist" in r.stderr:
                print(f"note: {table} is missing - {script} has not been applied, skipping it")
                continue
            sys.exit(r.stderr.strip())
        for line in r.stdout.splitlines():
            v = [int(x) for x in line.split("\t")]
            spells[v[0]] = (tuple(v[1:4]), tuple(v[4:7]), tuple(v[7:10]), tuple(v[10:13]))
    if not spells:
        sys.exit("no scale backup tables - apply 075_equip_spells and 085_proc_spells first")
    return spells


def patch_dbc(spells) -> tuple[int, int, int]:
    data = bytearray(STOCK_DBC.read_bytes())
    magic, records, fields, record_size, _ = struct.unpack_from("<4s4I", data, 0)
    if magic != b"WDBC" or fields != 173 or record_size != 692:
        sys.exit(f"{STOCK_DBC}: unexpected layout {magic} {fields} fields {record_size} bytes - not a 1.12 Spell.dbc")

    patched = mismatched = missing = revisualed = 0
    seen = set()
    for r in range(records):
        base = 20 + r * record_size
        spell_id = struct.unpack_from("<I", data, base + F_ID * 4)[0]
        if spell_id not in spells:
            continue
        seen.add(spell_id)
        stock, current, stock_sides, current_sides = spells[spell_id]
        dbc_points = struct.unpack_from("<3i", data, base + F_BASE_POINTS * 4)
        dbc_sides = struct.unpack_from("<3i", data, base + F_DIE_SIDES * 4)
        if dbc_points != stock or dbc_sides != stock_sides:
            mismatched += 1          # the database corrects this spell; the server's value still wins
        struct.pack_into("<3i", data, base + F_BASE_POINTS * 4, *current)
        struct.pack_into("<3i", data, base + F_DIE_SIDES * 4, *current_sides)
        patched += 1
    missing = len(spells) - len(seen)

    # visual overrides are independent of the scaled set: walk the records again
    if VISUAL_OVERRIDES:
        found = set()
        for r in range(records):
            base = 20 + r * record_size
            spell_id = struct.unpack_from("<I", data, base + F_ID * 4)[0]
            if spell_id not in VISUAL_OVERRIDES:
                continue
            found.add(spell_id)
            struct.pack_into("<i", data, base + F_SPELL_VISUAL * 4, VISUAL_OVERRIDES[spell_id])
            revisualed += 1
        absent = set(VISUAL_OVERRIDES) - found
        if absent:
            sys.exit(f"visual override for {sorted(absent)} - not in the client Spell.dbc, nothing written")

    # a wrong field offset would make nearly every spell disagree with the stock backup
    if patched and mismatched > patched // 10:
        sys.exit(f"{mismatched} of {patched} spells disagree with the stock backup - field layout is wrong, nothing written")

    BUILD_DBC.parent.mkdir(parents=True, exist_ok=True)
    BUILD_DBC.write_bytes(bytes(data))
    return patched, mismatched, missing, revisualed


def storm():
    lib = ctypes.CDLL("libstorm.so")
    H = ctypes.c_void_p
    lib.SFileCreateArchive.argtypes = [ctypes.c_char_p, ctypes.c_uint32, ctypes.c_uint32, ctypes.POINTER(H)]
    lib.SFileCreateArchive.restype = ctypes.c_bool
    lib.SFileAddFileEx.argtypes = [H, ctypes.c_char_p, ctypes.c_char_p, ctypes.c_uint32, ctypes.c_uint32, ctypes.c_uint32]
    lib.SFileAddFileEx.restype = ctypes.c_bool
    lib.SFileCloseArchive.argtypes = [H]
    lib.SFileCloseArchive.restype = ctypes.c_bool
    lib.SFileOpenArchive.argtypes = [ctypes.c_char_p, ctypes.c_uint32, ctypes.c_uint32, ctypes.POINTER(H)]
    lib.SFileOpenArchive.restype = ctypes.c_bool
    lib.SFileOpenFileEx.argtypes = [H, ctypes.c_char_p, ctypes.c_uint32, ctypes.POINTER(H)]
    lib.SFileOpenFileEx.restype = ctypes.c_bool
    lib.SFileGetFileSize.argtypes = [H, ctypes.c_void_p]
    lib.SFileGetFileSize.restype = ctypes.c_uint32
    lib.SFileReadFile.argtypes = [H, ctypes.c_void_p, ctypes.c_uint32, ctypes.POINTER(ctypes.c_uint32), ctypes.c_void_p]
    lib.SFileReadFile.restype = ctypes.c_bool
    lib.SFileCloseFile.argtypes = [H]
    lib.SFileCloseFile.restype = ctypes.c_bool
    return lib


def build_mpq(lib) -> None:
    if MPQ.exists():
        MPQ.unlink()                 # our own build output, rebuilt from scratch every time
    h = ctypes.c_void_p()
    if not lib.SFileCreateArchive(str(MPQ).encode(), MPQ_CREATE_ARCHIVE_V1 | MPQ_CREATE_LISTFILE, 16, ctypes.byref(h)):
        sys.exit(f"SFileCreateArchive failed for {MPQ} (errno {ctypes.get_errno()})")
    ok = lib.SFileAddFileEx(h, str(BUILD_DBC).encode(), ARCHIVED_NAME,
                            MPQ_FILE_COMPRESS | MPQ_FILE_REPLACEEXISTING,
                            MPQ_COMPRESSION_ZLIB, MPQ_COMPRESSION_NEXT_SAME)
    lib.SFileCloseArchive(h)
    if not ok:
        sys.exit("SFileAddFileEx failed")


def read_back(lib) -> bytes:
    h = ctypes.c_void_p()
    if not lib.SFileOpenArchive(str(MPQ).encode(), 0, MPQ_OPEN_READ_ONLY, ctypes.byref(h)):
        sys.exit("could not reopen the new MPQ")
    try:
        f = ctypes.c_void_p()
        if not lib.SFileOpenFileEx(h, ARCHIVED_NAME, 0, ctypes.byref(f)):
            sys.exit("Spell.dbc not found inside the new MPQ")
        size = lib.SFileGetFileSize(f, None)
        buf = ctypes.create_string_buffer(size)
        read = ctypes.c_uint32()
        lib.SFileReadFile(f, buf, size, ctypes.byref(read), None)
        lib.SFileCloseFile(f)
        return buf.raw[:read.value]
    finally:
        lib.SFileCloseArchive(h)


def main() -> None:
    spells = query_scaled_spells()
    patched, mismatched, missing, revisualed = patch_dbc(spells)
    lib = storm()
    build_mpq(lib)
    if read_back(lib) != BUILD_DBC.read_bytes():
        sys.exit("the Spell.dbc read back from the MPQ differs from the one packed")
    print(f"patched {patched} spells in Spell.dbc ({mismatched} already differed from stock in the "
          f"database, {missing} not in the client file)")
    if revisualed:
        print(f"replaced the visual on {revisualed} spell(s): " +
              ", ".join(f"{k} -> {v}" for k, v in sorted(VISUAL_OVERRIDES.items())))
    print(f"built {MPQ} ({MPQ.stat().st_size:,} bytes), read back and verified")

    if "--install" in sys.argv:
        args = sys.argv[sys.argv.index("--install") + 1:]
        if not args or not (Path(args[0]) / "Data").is_dir():
            sys.exit("--install needs the client folder, the one holding Data/")
        target = Path(args[0]) / "Data" / "patch-3.MPQ"
        target.write_bytes(MPQ.read_bytes())
        print(f"installed {target}")


if __name__ == "__main__":
    main()
