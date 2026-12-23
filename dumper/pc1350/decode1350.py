#!/usr/bin/env python3
"""Decodes the recordings of the PC-1350 dumper and joins them into the two ROM files.

    python3 decode1350.py [--sums BASIC CPU] [--out FOLDER] RECORDING ...

RECORDING   any audio file ffmpeg reads, one part each, in any order: the part is known from the address on the tape.
            One run may hold some of the parts; the good ones are kept in FOLDER for the next run.
--sums      what CALL 32810 (BASIC ROM) and CALL 32813 (CPU ROM) showed on the machine
--out       default: dumper/out/pc1350 (not in git)

Each recording goes through ffmpeg (high-pass, as in decode.sh) and sharpdec.py; a part with a checksum error is not
kept. With all five parts it writes cpu-1350.rom and bas-1350.rom. Exit status 0 only if every recording is good and,
when the ROM files are written, --sums was given and fits. Needs ffmpeg and uv.
"""
import argparse
import re
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHARPDEC = HERE.parent / "sharpdec.py"
FILTER = "highpass=f=1500:poles=2,highpass=f=1500:poles=2"
SIZE = 0x2000
PARTS = {0x3000: 1, 0x8000: 2, 0xA000: 3, 0xC000: 4, 0xE000: 5}   # start address on the tape: part
KNOWN = {"cpu-1350.rom": 0x79A924BC, "bas-1350.rom": 0x158B28E2}  # ROM version 1, MAME's pc1350


def decode(recording: Path, tmp: Path) -> tuple[int, bytes] | None:
    """The part number and its bytes, or None after saying what is wrong."""
    wav, out = tmp / "rec.wav", tmp / "out.bin"
    out.unlink(missing_ok=True)
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(recording), "-af", FILTER, "-ac", "1",
                    "-sample_fmt", "s16", str(wav)], check=True)
    r = subprocess.run(["uv", "run", "-q", "--script", str(SHARPDEC), str(wav), str(out)],
                       capture_output=True, text=True)
    print(f"{recording.name}:\n  " + "\n  ".join((r.stdout + r.stderr).strip().splitlines()))
    start = re.search(r"start ([0-9A-F]{4}), (\d+) bytes", r.stdout)
    if r.returncode or not start:
        print("  NOT KEPT: record this part again")
        return None
    part = PARTS.get(int(start[1], 16))
    if part is None or int(start[2]) != SIZE:
        print("  NOT KEPT: this is no part of the PC-1350 dumper")
        return None
    return part, out.read_bytes()


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("recordings", nargs="+", type=Path, metavar="RECORDING")
    ap.add_argument("--sums", nargs=2, type=int, metavar=("BASIC", "CPU"))
    ap.add_argument("--out", type=Path, default=HERE.parent / "out" / "pc1350")
    a = ap.parse_args()
    a.out.mkdir(parents=True, exist_ok=True)
    good = True
    with tempfile.TemporaryDirectory() as t:
        for recording in a.recordings:
            result = decode(recording, Path(t))
            if result is None:
                good = False
                continue
            part, data = result
            file = a.out / f"part{part}.bin"
            if file.exists() and file.read_bytes() != data:
                good = False
                print(f"  NOT KEPT: DIFFERS from the part {part} already in {file}. One of them has a read error the "
                      "tape checksum missed, or is of another machine: delete that file and record the part again")
                continue
            print(f"  part {part}: good" + (", the same as the one kept before" if file.exists() else ""))
            file.write_bytes(data)

    missing = [p for p in PARTS.values() if not (a.out / f"part{p}.bin").exists()]
    if missing:
        print("still missing: part", ", ".join(map(str, missing)))
        return 0 if good else 1
    data = [(a.out / f"part{p}.bin").read_bytes() for p in sorted(PARTS.values())]
    images = {"bas-1350.rom": b"".join(data[1:]), "cpu-1350.rom": data[0]}
    for (name, image), call, shown in zip(images.items(), (32810, 32813), a.sums or (None, None)):
        (a.out / name).write_bytes(image)
        total, crc = sum(image) & 0xFFFF, zlib.crc32(image)
        print(f"wrote {a.out / name}  CRC-32 {crc:08X}" + ("  the known ROM version 1" if crc == KNOWN[name] else ""))
        if shown is None:
            good = False
            print(f"  NOT CHECKED: CALL {call} on the PC-1350 must show {total}")
        elif shown == total:
            print(f"  sum {total}: the same as CALL {call} showed")
        else:
            good = False
            print(f"  WRONG: sum {total}, but CALL {call} showed {shown}")
    print(f"PEEK &FFF0 = {images['bas-1350.rom'][0x7FF0]} (3: ROM version 1, 206: version 0)")
    return 0 if good else 1


if __name__ == "__main__":
    sys.exit(main())
