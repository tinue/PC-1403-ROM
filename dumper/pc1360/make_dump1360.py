#!/usr/bin/env python3
"""Builds the PC-1360 ROM dumper: dump1360.bin and .lst (cuasm), dump1360.tap (sde) and the BASIC driver dump1360.bas
with the checksum of the code. DUMP1360.BIN, the disk file, is written by the PC-1360 itself (README.md).

    python3 make_dump1360.py [--check]      # --check: change nothing, fail if a file would change
"""

import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ASM = HERE / "dump1360.asm"
ORIGIN, START = 0x9000, 0x9007   # the code ends at SAVE (from the listing)

# name on the disk (7 characters at most: a fixed string variable holds 7), bank (FF: none), kanji page (FF: none), source high byte, pages
PARTS = [("CPU1360", 255, 255, 0x00, 32)] + \
        [(f"B{b}-1360", b, 255, 0x40, 64) for b in range(8)] + \
        [(f"K{p}-{h:02X}00", 255, p, h, 64) for p in range(4) for h in (0x00, 0x40, 0x80, 0xC0)]


def symbol(lst: str, name: str) -> int:
    for line in lst.splitlines():
        f = line.split()
        if len(f) >= 3 and f[0] == name and f[2] == "label":
            return int(f[1], 16)
    raise SystemExit(f"no {name} in the listing")


def basic(code: bytes, save: int) -> str:
    total = sum(code[START - ORIGIN:save - ORIGIN])
    lines = [
        f"10 CLEAR:WAIT 0:S=0:FOR A=&{START:04X} TO &{save - 1:04X}:S=S+PEEK A:NEXT A",
        f'20 IF S<>{total} PRINT "LOAD M DUMP1360.BIN":END',
        f'30 P=1:Q={len(PARTS)}:INPUT "FIRST PART 1-{len(PARTS)}? ";P',
        '40 INPUT "LAST PART? ";Q',
        "50 RESTORE 1000:FOR I=1 TO Q:READ N$,B,K,H,G:IF I<P GOTO 120",
        "60 Z=G*256+512",
        "70 IF DSKF(1)>=Z GOTO 90",
        '80 INPUT "DISK FULL. NEW DISK? Y ";R$:GOTO 70',
        '90 PRINT "PART ";I;" ";N$',
        "100 POKE &9000,0,H,255,&9F,G,B,K:CALL &9007",
        '110 SAVE M "X:"+N$+".ROM",&A000,&9FFF+G*256',
        "120 NEXT I",
        '130 PRINT "DONE":END',
    ]
    for n, (name, bank, page, high, pages) in enumerate(PARTS):
        lines.append(f'{1000 + 10 * n} DATA "{name}",{bank},{page},{high},{pages}')
    return "\n".join(lines) + "\n"


def build(out: Path) -> dict[str, bytes]:
    """Assembles a copy of the source in out (cuasm writes the listing beside it) and returns the files."""
    src = out / ASM.name
    src.write_bytes(ASM.read_bytes())
    subprocess.run(["cuasm", "--raw", "--list", src.name], check=True, cwd=out)
    subprocess.run(["sde", "convert", "--name", "DUMP360", src.name], check=True, capture_output=True, cwd=out)
    lst = (out / "dump1360.lst").read_text()
    code = (out / "dump1360.bin").read_bytes()
    return {"dump1360.bin": code, "dump1360.lst": lst.encode(),
            "dump1360.tap": (out / "dump1360.tap").read_bytes(),
            "dump1360.bas": basic(code, symbol(lst, "SAVE")).encode()}


def main() -> int:
    check = "--check" in sys.argv[1:]
    with tempfile.TemporaryDirectory() as t:
        files = build(Path(t))
    changed = [n for n, b in files.items() if not (HERE / n).exists() or (HERE / n).read_bytes() != b]
    if check:
        for n in changed:
            print(f"{n} would change")
        return 1 if changed else 0
    for n, b in files.items():
        (HERE / n).write_bytes(b)
    print("written:", ", ".join(files))
    return 0


if __name__ == "__main__":
    sys.exit(main())
