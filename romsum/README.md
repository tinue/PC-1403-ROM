# romsum: does your pocket computer have the known ROM?

`romsum` is a small program for your Sharp pocket computer. It reads the machine's ROM, computes a checksum of each
part and compares it with the known ROM images (from MAME and PockEmul, or read from a real machine). You load it once from your computer and read
the answer off the display: no recording, no decoding, a few minutes in all.

If every part says `OK`, your machine holds exactly the same ROM. If a part says `DIFF`, your machine has a ROM
version that is not known yet, which is the interesting case.

## Which program

The model name is printed on the front of the machine.

| Your machine | Program | Parts it checks | Takes about |
|---|---|---|---|
| PC-1403H | [`romsum-pc1403h.tap`](romsum-pc1403h.tap) | `IN` (inside the CPU), `08`, `09`, `0A`, `0B` (the four banks of the BASIC ROM) | 1½ minutes |
| PC-1403 (without H) | [`romsum-pc1403.tap`](romsum-pc1403.tap) | as the PC-1403H: `IN`, `08`, `09`, `0A`, `0B` | 1½ minutes |
| PC-1460 (with an 8 KB card such as the CE-212M) | [`romsum-pc1460.tap`](romsum-pc1460.tap) | `IN`, `00`, `01`, `02`, `03` (its four banks) | 1½ minutes |
| PC-1401 or PC-1402 | [`romsum-pc1401.tap`](romsum-pc1401.tap) | `IN` (inside the CPU), `80` (the BASIC ROM) | 3 minutes |
| PC-1421 | [`romsum-pc1421.tap`](romsum-pc1421.tap) | `IN` (inside the CPU), `80` (the BASIC ROM) | 3 minutes |
| PC-1261 or PC-1262 | [`romsum-pc1261.tap`](romsum-pc1261.tap) | `IN` (inside the CPU), `80` (the BASIC ROM) | 1½ minutes |
| PC-1360 (one RAM card of 8 KB or more in slot 1, slot 2 empty) | [`romsum-pc1360.tap`](romsum-pc1360.tap) | `IN`, `00` … `07` (its eight banks) | 3 minutes (estimate) |

The PC-1260 has too little memory for the program.

## What you need

- The pocket computer and a **CE-126P** (the printer with the cassette interface).
- A cable from your computer's **headphone output** to the CE-126P's **EAR** socket (the one that normally goes to
  the cassette recorder's earphone output).
- **sde** (Sharp Data Exchange) on your computer: download it for macOS, Windows or Linux from
  <https://github.com/tinue/Sharp-Data-Exchange/releases> (the latest release; on a Mac the `.pkg` installs it).
- The program for your machine from the table above (on GitHub: open the file, then "Download raw file").

**Loading the program replaces the program in the pocket computer's memory.** Save anything you want to keep first.

## Load it

1. On your computer, once: run

   ```
   sde config
   ```

   It asks a few questions; the one that matters here is the audio output: pick the one the cable is plugged into.
2. Connect the pocket computer to the CE-126P and switch both on. On the pocket computer type `CLOAD` and press
   ENTER.
3. On your computer, run (with the name of your program):

   ```
   sde put romsum-pc1403h.tap
   ```

   For the PC-1261 and PC-1262 add the tape format: `sde put romsum-pc1261.tap -d pc1403`.

   The program plays as a tape for about a minute. When the pocket computer shows its prompt again, the program is
   loaded. If nothing happens or it shows an error, turn the computer's volume up (to about the maximum) and start
   again at step 2.

## Run it

1. Put the pocket computer in RUN mode (the BASIC key switches between RUN and PRO; the
   PC-1261 and PC-1262 have a slide switch), type `RUN` and press ENTER.
2. Wait. The PC-1401, PC-1402 and PC-1421 first show `LOADING` for about two minutes while they unpack the program;
   the left half of the display shows a jumble meanwhile, that is normal. The PC-1261
   and PC-1262 show `RUN` for about half a minute. Then each machine shows `PART IN` while it
   checks the first part.
3. The first result appears, for example:

   ```
   IN 588C500B OK
   ```

   That is the part, its checksum and `OK` (same as the known ROM) or `DIFF` (different). Write the line down and
   press ENTER for the next part. Each part takes between 15 and 45 seconds.
4. After the last part it asks `BLOCKS 0,8,9,10,11?` (PC-1401/1402/1421/1261/1262: `BLOCKS 0,8?`; PC-1460: `BLOCKS 1-5?`;
   PC-1360: `BLOCKS 0-7,IN=8?`).
   - **Every part said `OK`:** you are done. Press BRK (the ON key).
   - **A part said `DIFF`:** type the number of that part and press ENTER: `0` for `IN`, `8` for `08` or `80`, and
     on the PC-1403 and PC-1403H `9`, `10`, `11` for `09`, `0A`, `0B`; on the PC-1460 the part's place in the list,
     `1` for `IN` up to `5` for `03`; on the PC-1360 the bank, `0` to `7`, and `8` for `IN`. It shows lines like
     `40 1A2B 44 3C4D 48 5E6F`. Write each line down and press ENTER for the next; it asks again when that part is
     finished. Do this for every `DIFF` part, then press BRK.

If the program shows `CHECKSUM ERROR`, it did not load correctly: load it again.

The results on our machines, as they appear with the known ROM:

| Machine | Lines |
|---|---|
| PC-1403, PC-1403H | `IN 588C500B OK`, `08 1FA65140 OK`, `09 4A7DA6AB OK`, `0A 9925174F OK`, `0B FA5DF9EC OK` |
| PC-1401, PC-1402 | `IN 44BEE438 OK`, `80 69B9D587 OK` |
| PC-1421 | `IN 1DD08B74 OK`, `80 07DB697E OK` |
| PC-1261 with the ROM of serial 47049109 | `IN F46D23D3 OK`, `80 709E4CE8 OK` |
| PC-1261, PC-1262 with the ROM of MAME and PockEmul (expected, not yet seen) | `IN F46D23D3 OK`, `80 6C7E017D DIFF`, in the block lines only `D4 E4E0` instead of `D4 1966` |
| PC-1360 (seen on a PC-1360, serial 17000362) | `IN 8FC9BF75 OK`, `00 AFE1D3D6 OK`, `01 83F7E4DD OK`, `02 007CF5A6 OK`, `03 4170849F OK`, `04 0D311E21 OK`, `05 F945F3F7 OK`, `06 AE823112 OK`, `07 BA7384B6 OK` |
| PC-1360 with ROM version 2 (expected from the dump, not yet seen) | `IN 8FC9BF75 OK`, `00 EE33C089 DIFF`, `01 ABB092DB DIFF`, `02 6010485B DIFF`, `03 F3973D34 DIFF`, `04 516DC804 DIFF`, `05 2915476C DIFF`, `06 AE823112 OK`, `07 FC5CECC9 DIFF` |

The PC-1460 is different: its ROM was dumped from one machine (`../dumps/pc1460/`), not yet in MAME or PockEmul. Christian Becker's PC-1460 (serial
67009775) showed `IN 01E2D18F OK`, `00 A14FF291`, `01 5DD5597C`, `02 5349BABD`, `03 8A16197B`; the program compares
`IN` with that value and shows the banks without `OK` or `DIFF`. If your PC-1460 shows other values, please send them, with the block lines of the parts that differ.

## What to send back

Send your result the way you were asked to. Please give:

- the model (e.g. PC-1401),
- every part line exactly as shown (e.g. `IN 44BEE438 OK`),
- for every `DIFF` part, the block lines you wrote down,
- if you are comfortable with it: the serial number from the label on the back of the machine. It helps to tell
  which machines were built with which ROM. Your result is just as welcome without it.

For example:

```
PC-1401, serial 47146648
IN 44BEE438 OK
80 69B9D587 OK
```

A `DIFF` on a PC-1401 is especially welcome: an early version of the PC-1401 had a different ROM, of which no copy is
known.

A PC-1261 or PC-1262 is welcome with any result: only one has been checked so far, and it does not have the ROM of MAME and PockEmul. Books
also describe an older BASIC ROM, of which no copy is known. How to read out blocks that differ:
[`../dumper/pc1261/`](../dumper/pc1261/README.md).

## How it works

`romsum` reads each part of the ROM 16 bytes at a time with `MVWP`, the only instruction that reaches the ROM inside
the CPU, and computes:

- per part the **CRC-32** (the zlib/PKZIP CRC, the same value MAME lists for the ROM file). A different ROM gives the
  same CRC-32 only with a probability of 1 in 4 billion; any one changed byte always changes it.
- per 1 KB block a **16-bit sum** (s1 := s1 + byte, s2 := s2 + s1, both modulo 256; shown as s2·256 + s1). It only
  shows *where* a part differs from the known ROM.

For a part in a ROM bank (PC-1403, PC-1403H, PC-1460) it writes the bank number to the bank latch at 3C00, reads the
part, and writes back the value it read from the latch before: BASIC expects its own bank back when the machine code
returns. That value is 0B on the PC-1403 and 03 on the PC-1460, where writing 0B instead hangs the machine. The
PC-1360's bank register is at 3400 and cannot be read; every bank holds its own number at 4000, so the program reads
the bank in use there. Its CALL also wants J = 01 back, and with logical addresses it does not restore X, so the
PC-1360 version returns J = 01 and keeps X and Y.

The SC61860 has no XOR instruction; the CRC uses x XOR y = (x OR y) − (x AND y) and tables built when the program
starts. The machine code is part of the BASIC program, which writes it into memory, checks it and calls it once per
part.

| File | What it is |
|---|---|
| `romsum-<model>.tap` | the program as a tape image for `sde put` |
| `romsum-<model>.bas` | the same program as text. Without a CE-126P it can be typed in: PRO mode, `NEW`, then every line |
| `romsum.asm` | the SC61860 assembly source of the machine code, the same for every machine but the PC-1360, which adds a few instructions (cuasm; see [Assembling](#assembling)) |
| `romsum-<model>.lst` | the assembly listing of each machine's build: the source with that machine's addresses |

| Machine | BASIC program from | Machine code | Tables | Results | Saved internal RAM |
|---|---|---|---|---|---|
| PC-1403H | 8030 | 9000 | 9801–9C03 | 9F00–9FA3 | 97C0 |
| PC-1403 | E030 | F471 | F601–FA03 | FA04–FAA7 | FAA8 |
| PC-1460 (8 KB card) | E030 | F471 | F601–FA03 | FA04–FAA7 | FAA8 |
| PC-1401 (PC-1402) | 3800 (2000) | 3F71 | 4101–4503 | 4504–455B | 455C |
| PC-1421 | 3800 | 3F4F | 4101–4503 | 4504–455B | 40DF |
| PC-1261, PC-1262 | 4081 | 5E71 | 6001–6403 | 6404–645B | 645C |
| PC-1360 (8 KB card) | E031 | F26C | F401–F803 | F804–F937 | F938 |

### Assembling

The assembler is [cuasm](https://github.com/tinue/Calc-U-Asm). `cuasm --raw romsum.asm` builds the PC-1403H version
(`romsum.bin`, load address 9000). Every other machine's build sets the machine code's address, the saved internal
RAM and the tables' first page from the table above, for example the PC-1401's:

```sh
cuasm --raw --list -D ORIGIN=0x3F71 -D SAVE=0x455C -D TPAGE=0x41 romsum.asm
```

The PC-1360 build also names its bank register, where it reads the bank in use, and its extra instructions:

```sh
cuasm --raw --list -D ORIGIN=0xF26C -D SAVE=0xF938 -D TPAGE=0xF4 -D BANKREG=0x3400 -D BANKRD=0x4000 -D PC1360=1 romsum.asm
```

The source declares `.machine pc1403`, so without `--raw` cuasm writes `romsum.tap` instead: the machine code alone
as a `CSAVE M` tape image, for `CLOAD M` (`sde put romsum.tap`, or `sde put romsum.asm`, which assembles and sends
it in one go). The programs above do not need it: they POKE the code themselves.

Before they were published, the programs were run on Calc-U-1403: the PC-1403H, PC-1403, PC-1401 and PC-1402 versions
loaded, run, and every line on the display compared with the values computed on a computer; the PC-1460 version on
an emulated PC-1403, for its flow (there is no PC-1460 emulator). The PC-1421 version is the PC-1401 one at other
addresses; no emulator has a PC-1421. A variant that restored a fixed bank 0B ran on a real PC-1403H,
PC-1401 and PC-1402; its PC-1403 version ran the `IN` part on a real PC-1460 and then hung it (0B is the wrong bank
there). The programs as published, which restore the bank they found, have not run on real machines yet.

The PC-1360 version ran on a real PC-1360 with ROM version 5 (2026-12-16), every part `OK`. Its tape is in the
PC-1403 format; the PC-1360 loads it as a file of the PC-1350 and converts its keyword codes, which are the same,
while loading. If `CLOAD` fails, please send the message it shows.

The PC-1261 version was loaded and run on a real PC-1261 (serial 47049109, 2026-12-22), when it still compared with the ROM of MAME and
PockEmul. The published one differs only in the reference value of part `80`; it ran in MAME with the ROM of that machine, both parts `OK`.
