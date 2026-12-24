# PC-1360 ROM dumper

Reads the ROM of a PC-1360 and writes it to the CE-140F's disks with `SAVE M`, one file per part:

| Part | File | Size | What |
|---|---|---|---|
| 1 | `CPU1360.ROM` | 8 KB | the CPU's internal ROM, 0000–1FFF |
| 2–9 | `B0-1360.ROM` … `B7-1360.ROM` | 16 KB each | the eight banks of the system ROM, 4000–7FFF |
| 10–25 | `K0-0000.ROM` … `K3-C000.ROM` | 16 KB each | the PC-1360K's kanji ROM: pages 0–3 (`Kp`), 64 KB each in four pieces (`-0000`, `-4000`, `-8000`, `-C000`) |

Each file has the CE-140F's 16-byte header (`FF 30 00 00 10 …`) in front of the ROM bytes. Parts 1–9 should be the
images in [`dumps/pc1360/`](../../dumps/pc1360) (`cpu-1360.rom`, `b0-1360.rom` …).

**Used on a real PC-1360** (2026-12-15): parts 1–9 gave a complete dump of a machine with ROM version 2 (Christian Becker's, serial 67048577),
[`dumps/pc1360v2/`](../../dumps/pc1360v2) (so on such a machine they differ from `dumps/pc1360/`, which is version 5).
In Calc-U-1600's PC-1360, parts 1–9 come out byte-identical to `dumps/pc1360/`.

## What you need

- A PC-1360 or PC-1360K with a **32 KB RAM card in slot 1** and slot 2 empty. The program, the code at 9000 and a
  16 KB buffer at A000 all have to fit.
- A CE-140F and formatted disks. Each side holds three 16 KB parts, so parts 1–9 take three sides, and all 25 parts
  take eight.
- To load the dumper the first time: a CE-126P and [sde](https://github.com/tinue/Sharp-Data-Exchange) on a computer,
  with a cable from the computer's headphone output to the CE-126P's tape input.

**This replaces the program in the machine's memory.** Save anything you want to keep first.

## 1. Put the dumper on a disk (once)

On the PC-1360, in RUN mode with a formatted disk in the drive:

1. Type `CLOAD M` and press ENTER, then on the computer run `sde put dump1360.tap`. This loads the code to 9000.
2. Type `CLOAD` and press ENTER, then run `sde put -d pc1403 dump1360.bas`. This loads the BASIC program.
3. `SAVE M "X:DUMP1360.BIN",&9000,&9089` and `SAVE "X:DUMP1360"` write both to the disk.

With a floppy emulator, or any other way to copy files to a CE-140F disk, skip these steps: copy
[`disk/DUMP1360.BIN`](disk/DUMP1360.BIN) and [`disk/DUMP1360.BAS`](disk/DUMP1360.BAS) to the disk. They are the
two files exactly as these steps leave them there, written by Calc-U-1600's PC-1360.

## 2. Dump

1. `LOAD M "X:DUMP1360.BIN"`, then `LOAD "X:DUMP1360"`. Then type `RUN`.
2. `FIRST PART 1-25?` Press ENTER for 1, or type the number of the part to start with.
3. `LAST PART?` Press ENTER for 25, or type a number: 9 dumps the ROM without the kanji ROM.
4. The program shows `PART n. name` for each part and saves it to the disk.
5. If the free space on the disk is too small for the next part, it shows `DISK FULL. NEW DISK? Y`. Turn the
   disk over or put in another one, type `Y` and press ENTER.

If it shows `LOAD M DUMP1360.BIN`, the code at 9000 is missing or damaged: load it again (step 1).
To repeat a part, `RUN` it again with the same number as both the first and the last part.

## The kanji ROM

Only the PC-1360K has one. Bank 6 reads it with the undocumented instruction `LDPC` (56) at the address in DP, after
writing a page 0–3 to the register 3600 (`KROM_PAGE_SET`, bank 6 at 6A3E). The dumper reads it the same way. It is
not known what a PC-1360 without kanji returns there. Nor is it known how large the ROM is: 128 KB according to one
source, more according to another. All four pages are dumped, so mirrored pages show up as identical files.

Before you dump all sixteen parts, dump part 10 alone (`FIRST` 10, `LAST` 10) and look at it:

- **Every byte is 26:** `LDPC` returned the byte after itself in the dumper (opcode 26, `IYS`), not the ROM. This is
  also how Calc-U-1600 models the instruction, so the emulator's parts 10–25 are all 26.
- **Every byte is FF or the same value:** nothing answers on this machine.
- **Anything else:** please dump all sixteen parts and report it.

## Files

| File | What |
|---|---|
| `dump1360.asm` | the code (cuasm): copies one part into the buffer at A000; reads the CPU ROM and the banks with `DATA` (35), the kanji ROM with `LDPC` |
| `dump1360.bin`, `dump1360.lst` | the code assembled for 9000 (`cuasm --raw`), and its listing |
| `dump1360.tap` | the code as a `CSAVE M` tape image, for `CLOAD M` |
| `dump1360.bas` | the BASIC program: checks the code, asks for the parts, calls the code and saves each part |
| `disk/DUMP1360.BIN` | the code as the PC-1360's `SAVE M` writes it to the disk: the 16-byte header `FF 30 00 00 10 8A 00 00 00 90 …`, then the bytes of `dump1360.bin`; `LOAD M "X:DUMP1360.BIN"` loads it to 9000 |
| `disk/DUMP1360.BAS` | the BASIC program as the PC-1360's `SAVE` writes it to the disk: the header `FF 30 00 00 21 …`, then the program tokenized the PC-1360's way; `LOAD "X:DUMP1360"` loads it |
| `make_dump1360.py` | writes `dump1360.bin`, `.lst`, `.tap` and `.bas` (cuasm, sde); `--check` changes nothing and fails if a file would change |

`disk/` is written by the test in PC-1403-ROM-Dev (`dumper/test/test_dump1360_calcu.py`, with
`DUMP1360_UPDATE=1`). It loads both tapes into Calc-U-1600's PC-1360 and writes both files to a disk. Then it runs all 25
parts from that disk, swapping disks when they are full, and compares parts 1–9 with `dumps/pc1360/`.

`dump1360.bas` uses only keywords the PC-1403 also has. `sde` tokenizes the tape the PC-1403's way, and the PC-1360
converts the codes while loading. A PC-1360-only keyword such as `CLS` would be stored as plain letters: the PC-1360
lists them as the keyword but stops on them with ERROR 9.
