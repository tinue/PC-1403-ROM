#!/usr/bin/env python3
"""Put the lines hexdump.bas printed into a copy of a ROM image and check the CRC-32 that romsum showed.

    hexdump.py PRINTOUT IMAGE CRC32 OUTPUT      e.g. print.txt bas1260.rom 709E4CE8 new.rom

A line is "D400 0011223344556677 CC": address, 8 bytes, their sum mod 256. OUTPUT is written only if the CRC-32 is right.
"""
import re
import sys
import zlib
from pathlib import Path


def main() -> None:
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    text = Path(sys.argv[1]).read_bytes().decode("latin-1")
    old = Path(sys.argv[2]).read_bytes()
    new, seen, bad = bytearray(old), set(), []
    for m in re.finditer(r"\b([89A-F][0-9A-F]{3}) ([0-9A-F]{16}) ([0-9A-F]{2})\b", text):
        addr, data = int(m[1], 16), bytes.fromhex(m[2])
        if sum(data) & 0xFF != int(m[3], 16):
            bad.append(m[0])
            continue
        new[addr - 0x8000:addr - 0x8000 + 8] = data
        seen.add(addr)
    print(f"{len(seen)} lines, {min(seen, default=0):04X}-{max(seen, default=0) + 7:04X}; wrong sum: {bad or 'none'}")
    if seen:
        print("missing:", [f"{a:04X}" for a in range(min(seen), max(seen), 8) if a not in seen] or "none")
    for i in range(0, len(old), 8):
        if old[i:i + 8] != new[i:i + 8]:
            print(f"{0x8000 + i:04X}  image {old[i:i + 8].hex(' ').upper()}   machine {new[i:i + 8].hex(' ').upper()}")
    crc = zlib.crc32(new)
    print(f"CRC-32 {crc:08X}, wanted {sys.argv[3].upper()}")
    if crc != int(sys.argv[3], 16):
        sys.exit("not the machine's ROM: nothing written")
    Path(sys.argv[4]).write_bytes(new)
    print("equal:", sys.argv[4], "written")


main()
