#!/usr/bin/env python3
"""Builds the PC-1350 ROM dumper: dump1350.bin and .lst (cuasm) and the BASIC program dump1350.bas, which POKEs the code.

    python3 make_dump1350.py [--check]      # --check: change nothing, fail if a file would change
"""

import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ASM = HERE / "dump1350.asm"
ORIGIN, BUFFER, PART = 0x2F00, 0x3000, 0x2000   # as in dump1350.asm
PER_LINE = 14                                   # an input line holds 79 characters


def basic(code: bytes) -> str:
    pokes = [code[i:i + PER_LINE] for i in range(0, len(code), PER_LINE)]
    lines = [f"POKE {ORIGIN + i * PER_LINE}," + ",".join(map(str, p)) for i, p in enumerate(pokes)]
    ask = 10 * (len(lines) + 3)
    lines += [
        f"S=0:FOR A={ORIGIN} TO {ORIGIN + len(code) - 1}:S=S+PEEK A:NEXT A",
        f'IF S<>{sum(code)} PRINT "CHECKSUM ERROR":END',
        'INPUT "PART 1-5? ";P',
        f"A={BUFFER}:IF P=1 CALL {ORIGIN}:GOTO {ask + 30}",
        f"A=32768+{PART}*(P-2)",
        'INPUT "RECORD, THEN ENTER";R',
        f"CSAVE M A,A+{PART - 1}:GOTO {ask}",
    ]
    return "".join(f"{10 * n} {line}\n" for n, line in enumerate(lines, 1))


def build(out: Path) -> dict[str, bytes]:
    """Assembles a copy of the source in out (cuasm writes the listing beside it) and returns the files."""
    src = out / ASM.name
    src.write_bytes(ASM.read_bytes())
    subprocess.run(["cuasm", "--raw", "--list", src.name], check=True, cwd=out)
    code = (out / "dump1350.bin").read_bytes()
    return {"dump1350.bin": code, "dump1350.lst": (out / "dump1350.lst").read_bytes(),
            "dump1350.bas": basic(code).encode()}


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
