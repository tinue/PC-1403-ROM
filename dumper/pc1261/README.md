# PC-1261: printing a part of the ROM as a hex dump

When [`romsum`](../../romsum/README.md) shows that the BASIC ROM of a PC-1261 or PC-1262 differs from a known image in a few 1 KB blocks,
those blocks are all that has to be read. `hexdump.bas` prints them; `hexdump.py` puts them into a copy of the known image and
checks the result against the CRC-32 that `romsum` showed on the machine.

You need the PC-1261, a cassette interface to load the program, and the Sharp Pocket Interface with
[sde](https://github.com/tinue/Sharp-Data-Exchange) to receive what the machine prints.

**Loading the program replaces the program in the machine's memory.**

1. Set the block in line 10 of `hexdump.bas`: `B` is its address, `N` the number of lines of 8 bytes. As it stands it prints
   D400-D7FF (`B=54272`, `N=128`). `hexdump.tap` is that program as a tape.
2. Type `CLOAD` on the PC-1261, then on the computer:

   ```sh
   sde put hexdump.tap -d pc1403        # or your changed hexdump.bas
   ```
3. Start the receiver, then type `RUN` in RUN mode:

   ```sh
   sde printer > print.txt
   ```

   The lines look like `D400 410303925950DB51 AE`: address, 8 bytes, their sum modulo 256. 128 lines take about 10 minutes, the whole
   32 KB would take about 5 hours. After the last line press Ctrl-C on the computer.
4. Put the lines into a copy of the known image (here MAME's `bas1260.rom`), with the CRC-32 of the part `80` from `romsum`:

   ```sh
   python3 hexdump.py print.txt bas1260.rom 709E4CE8 new.rom
   ```

   It checks every line, shows what differs, and writes `new.rom` only if its CRC-32 is the machine's.

The internal ROM (0000-1FFF) cannot be read this way: `PEEK` does not reach it.

## What it was used for

On 2026-12-22 a PC-1261 (serial 47049109) showed `IN F46D23D3` and `80 709E4CE8`. The internal ROM is that of MAME and PockEmul, the BASIC
ROM (theirs: `6C7E017D`) differed in block D4 only. This program printed the block, and the image made from it has the CRC-32 `709E4CE8`.
Only one routine is different, D4AA-D5A0, which chooses the part of the text shown while an `INPUT` waits.
