#!/usr/bin/env python3
"""Turn romcopy.bin into dumper.bas, the BASIC program that loads and drives the copier on the PC-1403/1403H.

    python3 make_loader.py            # writes dumper.bas and prints it

The program POKEs the 70 bytes of romcopy.bin to 8400, checks their sum, asks for the part (0 = internal ROM,
8-11 = bank 08-0B), copies it to the buffer 8500 and shows the CSAVE M command to save it. CLOAD puts the program
itself at 8030; it ends well below 8400. Send it with bas2img/bin2wav (load1403.sh) or type it in PRO mode.
"""
import os
HERE = os.path.dirname(os.path.abspath(__file__))
ORG, ENTRY, BUF = 0x8400, 0x8406, 0x8500
data = open(os.path.join(HERE, "romcopy.bin"), "rb").read()
code_sum = sum(data[ENTRY - ORG:])

lines, num, addr, i = [], 10, ORG, 0
while i < len(data):
    line = f"{num} POKE {addr}"
    while i < len(data) and len(line) + 1 + len(str(data[i])) <= 76:   # stay under the 80-character line
        line += f",{data[i]}"
        i += 1
    lines.append(line)
    num += 10
    addr = ORG + i
last = ORG + len(data) - 1
# No < or > in the program: the key helper of the MAME test cannot type them, and the test must type exactly this file.
n = num
lines += [
    f"{n} S=0:FOR A={ENTRY} TO {last}:S=S+PEEK A:NEXT A",
    f"{n + 10} IF S={code_sum} GOTO {n + 30}",
    f"{n + 20} PRINT \"CHECKSUM ERROR\":END",
    f"{n + 30} INPUT \"PART 0,8,9,10,11? \";P",
    f"{n + 40} N=32:IF P=0 GOTO {n + 60}",
    f"{n + 50} N=64:IF (P-8)*(P-9)*(P-10)*(P-11) GOTO {n + 30}",
    # source high byte: 00 for the internal ROM (N=32), 40 = 64 for a bank (N=64)
    f"{n + 60} POKE {ORG},0,N+N-64,{(BUF - 1) % 256},{(BUF - 1) // 256},N,P:CALL {ENTRY}",
    f"{n + 70} IF P=0 PRINT \"CSAVE M {BUF},{BUF + 0x2000 - 1}\":END",
    f"{n + 80} PRINT \"CSAVE M {BUF},{BUF + 0x4000 - 1}\":END",
]
text = "\n".join(lines) + "\n"
open(os.path.join(HERE, "dumper.bas"), "w").write(text)
print(text, end="")
print(f"(code sum {code_sum})")
