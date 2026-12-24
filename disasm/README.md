# Disassemblies of the ROM dumps

The dumps in [`../dumps/`](../dumps) have annotated disassemblies here, each in the folder of its dump:

| Dump | Listing | Seen at |
|---|---|---|
| `dumps/pc1403h/introm.bin` | [`pc1403h/PC1403-INTROM.asm`](pc1403h/PC1403-INTROM.asm) | 0000–1FFF, SC61860A31 internal ROM |
| `dumps/pc1403h/extrom08.bin` | [`pc1403h/PC1403-BANK08.asm`](pc1403h/PC1403-BANK08.asm) | 4000–7FFF, bank 08 (3C00 := 08) |
| `dumps/pc1403h/extrom09.bin` | [`pc1403h/PC1403-BANK09.asm`](pc1403h/PC1403-BANK09.asm) | 4000–7FFF, bank 09 |
| `dumps/pc1403h/extrom0a.bin` | [`pc1403h/PC1403-BANK0A.asm`](pc1403h/PC1403-BANK0A.asm) | 4000–7FFF, bank 0A |
| `dumps/pc1403h/extrom0b.bin` | [`pc1403h/PC1403-BANK0B.asm`](pc1403h/PC1403-BANK0B.asm) | 4000–7FFF, bank 0B |
| `dumps/pc1401/sc61860.a08` | [`pc1401/PC1401-CPU.asm`](pc1401/PC1401-CPU.asm) | 0000–1FFF, SC61860A08 internal ROM (PC-1401, PC-1402) |
| `dumps/pc1401/sc613256.d30` | [`pc1401/PC1401-BAS.asm`](pc1401/PC1401-BAS.asm) | 8000–FFFF, BASIC ROM |
| `dumps/pc1421/sc61860.a12` | [`pc1421/PC1421-CPU.asm`](pc1421/PC1421-CPU.asm) | 0000–1FFF, SC61860A12 internal ROM |
| `dumps/pc1421/bas-1421.rom` | [`pc1421/PC1421-BAS.asm`](pc1421/PC1421-BAS.asm) | 8000–FFFF, BASIC ROM |
| `dumps/pc1460/introm.bin` | [`pc1460/PC1460-INTROM.asm`](pc1460/PC1460-INTROM.asm) | 0000–1FFF, internal ROM |
| `dumps/pc1460/extrom00.bin` | [`pc1460/PC1460-BANK00.asm`](pc1460/PC1460-BANK00.asm) | 4000–7FFF, bank 00 (3C00 := 00) |
| `dumps/pc1460/extrom01.bin` | [`pc1460/PC1460-BANK01.asm`](pc1460/PC1460-BANK01.asm) | 4000–7FFF, bank 01 |
| `dumps/pc1460/extrom02.bin` | [`pc1460/PC1460-BANK02.asm`](pc1460/PC1460-BANK02.asm) | 4000–7FFF, bank 02 |
| `dumps/pc1460/extrom03.bin` | [`pc1460/PC1460-BANK03.asm`](pc1460/PC1460-BANK03.asm) | 4000–7FFF, bank 03 |
| `dumps/pc1261/cpu-1261.rom` | [`pc1261/PC1260-CPU.asm`](pc1261/PC1260-CPU.asm) | 0000–1FFF, internal ROM (PC-1260, PC-1261, PC-1262) |
| `dumps/pc1261/bas-1261.rom` | [`pc1261/PC1260-BAS.asm`](pc1261/PC1260-BAS.asm) | 8000–FFFF, BASIC ROM |
| `dumps/pc1350/cpu-1350.rom` | [`pc1350/PC1350-CPU.asm`](pc1350/PC1350-CPU.asm) | 0000–1FFF, SC61860A13 internal ROM (ROM versions 1 and 0) |
| `dumps/pc1350/bas-1350.rom` | [`pc1350/PC1350-BAS.asm`](pc1350/PC1350-BAS.asm) | 8000–FFFF, BASIC ROM, version 1 |
| `dumps/pc1350v0/bas-1350.rom` | [`pc1350v0/PC1350V0-BAS.asm`](pc1350v0/PC1350V0-BAS.asm) | 8000–FFFF, BASIC ROM, version 0 |
| `dumps/pc1360/cpu-1360.rom` | [`pc1360/PC1360-CPU.asm`](pc1360/PC1360-CPU.asm) | 0000–1FFF, SC61860A23 internal ROM (ROM versions 5 and 2) |
| `dumps/pc1360/b0-1360.rom` | [`pc1360/PC1360-B0.asm`](pc1360/PC1360-B0.asm) | 4000–7FFF, bank 0 (3400 := 0) |
| `dumps/pc1360/b1-1360.rom` | [`pc1360/PC1360-B1.asm`](pc1360/PC1360-B1.asm) | 4000–7FFF, bank 1 |
| `dumps/pc1360/b2-1360.rom` | [`pc1360/PC1360-B2.asm`](pc1360/PC1360-B2.asm) | 4000–7FFF, bank 2 |
| `dumps/pc1360/b3-1360.rom` | [`pc1360/PC1360-B3.asm`](pc1360/PC1360-B3.asm) | 4000–7FFF, bank 3 |
| `dumps/pc1360/b4-1360.rom` | [`pc1360/PC1360-B4.asm`](pc1360/PC1360-B4.asm) | 4000–7FFF, bank 4 |
| `dumps/pc1360/b5-1360.rom` | [`pc1360/PC1360-B5.asm`](pc1360/PC1360-B5.asm) | 4000–7FFF, bank 5 |
| `dumps/pc1360/b6-1360.rom` | [`pc1360/PC1360-B6.asm`](pc1360/PC1360-B6.asm) | 4000–7FFF, bank 6 (ROM versions 5 and 2) |
| `dumps/pc1360/b7-1360.rom` | [`pc1360/PC1360-B7.asm`](pc1360/PC1360-B7.asm) | 4000–7FFF, bank 7 |
| `dumps/pc1360v2/b0-1360.rom` | [`pc1360v2/PC1360V2-B0.asm`](pc1360v2/PC1360V2-B0.asm) | 4000–7FFF, bank 0, ROM version 2 |
| `dumps/pc1360v2/b1-1360.rom` | [`pc1360v2/PC1360V2-B1.asm`](pc1360v2/PC1360V2-B1.asm) | 4000–7FFF, bank 1, ROM version 2 |
| `dumps/pc1360v2/b2-1360.rom` | [`pc1360v2/PC1360V2-B2.asm`](pc1360v2/PC1360V2-B2.asm) | 4000–7FFF, bank 2, ROM version 2 |
| `dumps/pc1360v2/b3-1360.rom` | [`pc1360v2/PC1360V2-B3.asm`](pc1360v2/PC1360V2-B3.asm) | 4000–7FFF, bank 3, ROM version 2 |
| `dumps/pc1360v2/b4-1360.rom` | [`pc1360v2/PC1360V2-B4.asm`](pc1360v2/PC1360V2-B4.asm) | 4000–7FFF, bank 4, ROM version 2 |
| `dumps/pc1360v2/b5-1360.rom` | [`pc1360v2/PC1360V2-B5.asm`](pc1360v2/PC1360V2-B5.asm) | 4000–7FFF, bank 5, ROM version 2 |
| `dumps/pc1360v2/b7-1360.rom` | [`pc1360v2/PC1360V2-B7.asm`](pc1360v2/PC1360V2-B7.asm) | 4000–7FFF, bank 7, ROM version 2 |

The PC-1360's version 2 shares its internal ROM and bank 6 with version 5 (`dumps/pc1360v2/cpu-1360.rom` and
`b6-1360.rom` are the same images as those of `dumps/pc1360/`), so their listings are those of `pc1360/`.
The PC-1350's version 0 shares its internal ROM with version 1 in the same way.
The PC-1460's ROM is mostly the PC-1403's, with banks 00–03 for 08–0B; bank 01 also holds the plotter statements, taken
over from the PC-1360. What differs, and its bugs: [`PC-1460-ROM.md`](https://github.com/tinue/PC-1403-Ref/blob/main/PC-14x5-1475/PC-1460-ROM.md) in PC-1403-Ref.

The PC-1261's BASIC ROM is that of our machine; the one in MAME and PockEmul has another version of one routine, `SHOW_INPUT_LINE`
(D4AA–D5A0). The differences and the bugs of both: [`PC-1260-ROM.md`](https://github.com/tinue/PC-1403-Ref/blob/main/PC-125x-126x/PC-1260-ROM.md) in PC-1403-Ref.

All sources reassemble **byte-identical** to their dumps (see [Assembling](#assembling-back-into-bin)). Each
file names its dump and that dump's MD5 in its first lines. Beside each source is its debug info `<name>.dbg.json`
(what `cuasm --debug` writes: the address of every line and symbol), which Calc-U's debugger reads.

- **Labels and comments.** Every routine has a name and a header comment that describes its interface (inputs,
  outputs, registers and flags changed). The comments come from the code. The names follow the machines' system
  handbooks and the keyword tables in the ROM where those give one. Lines marked `***` flag suspected ROM bugs
  and quirks. Behaviour that is derived from the code but not yet tested on hardware is marked as a prediction.
- **Citations.**
  - `[S:SCHULZE-1403-SPB p.…]`: Schulze, *PC-1403/PC-1404 System- und Programmbuch* (Becker & Partner).
  - `[S:LAUE-1403-SH]`: Laue, *Sharp PC-1403 Systemhandbuch* (Fischel, 1987).
  - `[ROM:<folder>/<file>@<addr>]`: a byte in one of the images, by the annotation project's folder and file names
    (`pc1403/` is `dumps/pc1403h/`, the PC-1403 and PC-1403H having the same ROM; `pc1401/bas-1401.rom` is
    `dumps/pc1401/sc613256.d30`; `pc1360/B0-1360.rom` is `dumps/pc1360/b0-1360.rom`).
  - Any other `[S:…]` key: an entry of PC-1403-Ref's bibliography (`sources/Bibliography.md`).
- **Origin.** The files are generated by a separate annotation project. Lines such as "generated by
  disasm/tools/sc61860.py from ….ann -- do not edit" belong to that project, which does not exist in this
  repository. References to `PC-1403-Ref/…` name [PC-1403-Ref](https://github.com/tinue/PC-1403-Ref), the hardware
  reference.
- **Thanks.** ffxx68's partial disassembly (`ffxx68/sharp-pc-software`) and the books above served as hints. The
  comments themselves were written from the code.

## What the PC-1403's ROMs contain

The internal ROM is always mapped. Bank 0B is the bank BASIC normally runs in. The other banks are reached through
far calls that switch the latch at 3C00 and keep a small bank stack in RAM.

| File | Contents |
|---|---|
| `PC1403-INTROM` | Reset and power-on (the 55 marker check of banks 09 and 0B), power off. The BCD float arithmetic and the constant table for the transcendental functions (log10(1+10⁻ᵏ), atn(10⁻ᵏ), log10 e, 180/π, π). The number reader, variable lookup and array elements, the far-call and bank-stack routines, the keyboard scan, tape write, and the serial port pads. 1E80–1FCF: a table of JP slots and bank stubs, including the matrix entries that BASIC reaches with `CALL &1F48` …. |
| `PC1403-BANK08` | The BASIC interpreter: 66 entry vectors, the keyword tables (main 446E, second table 485A for the EF tokens), the key tables, the tokenizer and line editor, the expression evaluator, the statement loop (FOR and GOSUB frames, TRON, BREAK), the statement handlers and the numeric and string functions, DELETE and RENUM. Also holds relocated PC-1425 code that nothing reaches. |
| `PC1403-BANK09` | Display and printing: the 5×7 character generator (ASCII, katakana, CAL-mode glyphs), the LCD renderer and cursor, PRINT USING, program-line listing, the CE-126P printer and the serial printer. Half of the bank is empty. |
| `PC1403-BANK0A` | Cold start, RAM probe and MEMORY ALL CLEAR. Tape read, the 11-pin port device select, the complete CE-140F floppy protocol (OPEN, CLOSE, FILES, LOAD/SAVE, INPUT#/PRINT#, COPY, KILL, NAME, SET, INIT, EOF/LOF/LOC/DSKF), and the PC-1460-style serial port (bit-banged, 300/600/1200 baud). |
| `PC1403-BANK0B` | CAL mode (the calculator: operator stack, %, HEX, D.MS, statistics), romaji kana input, the matrix operations (X+Y … det, X⁻¹ by adjugate or Gauss-Jordan), PASS, CALL, POKE and DIM. |

## Assembling back into .bin

Assembler: **cuasm** ([Calc-U-Asm](https://github.com/tinue/Calc-U-Asm)).

Each listing starts with an `.org`. cuasm writes the bytes from there to the last byte into `<name>.bin` next to the
source, so the output is exactly the 8 KB or 16 KB image:

```sh
cd pc1403h
cuasm PC1403-INTROM.asm              # -> PC1403-INTROM.bin (--list: a .lst, --debug: a .dbg.json)
cmp PC1403-INTROM.bin ../../dumps/pc1403h/introm.bin
```

The same works for every listing, against the dump the table above names (`PC1403-BANK08.asm` → `extrom08.bin`,
`PC1401-BAS.asm` → `sc613256.d30`, …).

The mnemonics are PC-1403-Ref's. Opcodes it has no name for, and its alternative encodings (the second NOPs), would
be written as `.db` with the mnemonic in a comment; none of them occurs in the PC-1403's ROM. Opcode 35 (`data`), which the
ROM uses to read its own constants, assembles normally.

### Check

Compare the result with the dump (`cmp`), or its MD5 with the one in the source header and in the top-level
[README](../README.md#verification).
