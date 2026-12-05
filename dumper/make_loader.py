#!/usr/bin/env python3
"""Turn romcopy.bin into the BASIC programs that load and drive the copier: dumper.bas (PC-1403H) and
dumper-pc1460.bas (PC-1460 with a 32 KB card).

    python3 make_loader.py            # writes both and prints them

Each program POKEs the bytes of romcopy.bin to 8400, checks their sum, asks for the part, copies it to the buffer
8500 and shows the CSAVE M command to save it. PC-1403H: 0 = internal ROM, 8-11 = bank 08-0B. PC-1460: 1 = internal
ROM, 2-5 = bank 00-03 (the numbering of romsum on the PC-1460). CLOAD puts the program itself at 8030; it ends well
below 8400. Send it with bas2img/bin2wav or sde, or type it in PRO mode.
"""
import os
HERE = os.path.dirname(os.path.abspath(__file__))
ORG, ENTRY, BUF = 0x8400, 0x8406, 0x8500
NOBANK = 255
data = open(os.path.join(HERE, "romcopy.bin"), "rb").read()
code_sum = sum(data[ENTRY - ORG:])

# name: file, prompt, the internal ROM's answer, the banks' answers, latch value = answer - offset
MACHINES = {
    "pc1403h": ("dumper.bas", "0,8,9,10,11", 0, (8, 9, 10, 11), 0),
    "pc1460": ("dumper-pc1460.bas", "1-5", 1, (2, 3, 4, 5), 2),
}


def program(prompt: str, internal: int, banks: tuple, offset: int) -> str:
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
    # No < or > in the program: the key helper of the MAME test cannot type them, and the test must type exactly
    # this file.
    n = num
    product = "*".join(f"(P-{b})" for b in banks)
    bank = "P" if offset == 0 else f"P-{offset}"
    lines += [
        f"{n} S=0:FOR A={ENTRY} TO {last}:S=S+PEEK A:NEXT A",
        f"{n + 10} IF S={code_sum} GOTO {n + 30}",
        f"{n + 20} PRINT \"CHECKSUM ERROR\":END",
        f"{n + 30} INPUT \"PART {prompt}? \";P",
        f"{n + 40} N=32:B={NOBANK}:IF P={internal} GOTO {n + 60}",
        f"{n + 50} N=64:B={bank}:IF {product} GOTO {n + 30}",
        # source high byte: 00 for the internal ROM (N=32), 40 = 64 for a bank (N=64)
        f"{n + 60} POKE {ORG},0,N+N-64,{(BUF - 1) % 256},{(BUF - 1) // 256},N,B:CALL {ENTRY}",
        f"{n + 70} IF P={internal} PRINT \"CSAVE M {BUF},{BUF + 0x2000 - 1}\":END",
        f"{n + 80} PRINT \"CSAVE M {BUF},{BUF + 0x4000 - 1}\":END",
    ]
    return "\n".join(lines) + "\n"


for name, (file, *args) in MACHINES.items():
    text = program(*args)
    open(os.path.join(HERE, file), "w").write(text)
    print(f"--- {file}")
    print(text, end="")
print(f"(code sum {code_sum})")
