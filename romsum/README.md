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
| PC-1350 (with a RAM card, 8 KB CE-201M or 16 KB CE-202M) | [`romsum-pc1350.tap`](romsum-pc1350.tap) | `IN` (inside the CPU), `80` (the BASIC ROM) | 2 minutes (estimate) |
| PC-1360 (one RAM card of 8 KB or more in slot 1, slot 2 empty) | [`romsum-pc1360.tap`](romsum-pc1360.tap) | `IN`, `00` … `07` (its eight banks) | 3 minutes (estimate) |
| PC-1475 (one RAM card of 8 KB or more in slot 1, slot 2 empty) | [`romsum-pc1475.tap`](romsum-pc1475.tap) | `IN`, `00` … `07` (its eight banks) | 3 minutes (estimate) |

The PC-1260, and a PC-1350 without a RAM card, have too little memory for the program.

Two ROM versions of the PC-1350, the PC-1360 and the PC-1261/1262 are known. There, a part that differs between the two shows its version
after `OK`: `OK 1` or `OK 0` on the PC-1350, `OK 5` or `OK 2` on the PC-1360, `OK 0` or `OK 1` on
the PC-1261 and PC-1262. A part that is the same in both shows just `OK`. (Sharp numbered the versions of the PC-1350 and PC-1360. The
numbers of the PC-1261 are ours: 0 is the ROM of a real PC-1261, 1 the probably later one in MAME and PockEmul.)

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

   For the PC-1261, PC-1262 and PC-1350 add the tape format, for example `sde put romsum-pc1261.tap -d pc1403`.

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
4. After the last part it asks `BLOCKS 0,8,9,10,11?` (PC-1401/1402/1421/1261/1262/1350: `BLOCKS 0,8?`; PC-1460: `BLOCKS 1-5?`;
   PC-1360 and PC-1475: `BLOCKS 0-7,IN=8?`).
   - **Every part said `OK`:** you are done. Press BRK (the ON key).
   - **A part said `DIFF`:** type the number of that part and press ENTER: `0` for `IN`, `8` for `08` or `80`, and
     on the PC-1403 and PC-1403H `9`, `10`, `11` for `09`, `0A`, `0B`; on the PC-1460 the part's place in the list,
     `1` for `IN` up to `5` for `03`; on the PC-1360 and PC-1475 the bank, `0` to `7`, and `8` for `IN`. It shows lines like
     `40 1A2B 44 3C4D 48 5E6F`. Write each line down and press ENTER for the next; it asks again when that part is
     finished. Do this for every `DIFF` part, then press BRK.

If the program shows `CHECKSUM ERROR`, it did not load correctly: load it again.

The results on our machines, as they appear with the known ROM:

| Machine | Lines |
|---|---|
| PC-1403, PC-1403H | `IN 588C500B OK`, `08 1FA65140 OK`, `09 4A7DA6AB OK`, `0A 9925174F OK`, `0B FA5DF9EC OK` |
| PC-1401, PC-1402 | `IN 44BEE438 OK`, `80 69B9D587 OK` |
| PC-1421 | `IN 1DD08B74 OK`, `80 07DB697E OK` |
| PC-1261 with the ROM of serial 47049109 | `IN F46D23D3 OK`, `80 709E4CE8 OK 0` |
| PC-1261, PC-1262 with the ROM of MAME and PockEmul (expected, not yet seen) | `IN F46D23D3 OK`, `80 6C7E017D OK 1` |
| PC-1350 with ROM version 1 (expected, not yet seen) | `IN 79A924BC OK`, `80 158B28E2 OK 1` |
| PC-1350 with ROM version 0 (expected from the dumps, not yet seen) | `IN 79A924BC OK`, `80 D649D918 OK 0` |
| PC-1360 with ROM version 5 (seen on a PC-1360, serial 17000362, with an earlier program that showed just `OK`) | `IN 8FC9BF75 OK`, `00 AFE1D3D6 OK 5`, `01 83F7E4DD OK 5`, `02 007CF5A6 OK 5`, `03 4170849F OK 5`, `04 0D311E21 OK 5`, `05 F945F3F7 OK 5`, `06 AE823112 OK`, `07 BA7384B6 OK 5` |
| PC-1360 with ROM version 2 (expected from the dump, not yet seen) | `IN 8FC9BF75 OK`, `00 EE33C089 OK 2`, `01 ABB092DB OK 2`, `02 6010485B OK 2`, `03 F3973D34 OK 2`, `04 516DC804 OK 2`, `05 2915476C OK 2`, `06 AE823112 OK`, `07 FC5CECC9 OK 2` |
| PC-1475 (seen on a PC-1475, serial 7701720Y) | `IN 400986AE OK`, `00 27EEEC1A OK`, `01 91604948 OK`, `02 8C0473FC OK`, `03 BD59BC3F OK`, `04 B3B9F69D OK`, `05 46A33036 OK`, `06 7BA9048D OK`, `07 20C771FD OK` |
| PC-1460 (values seen on a PC-1460, serial 67009775) | `IN 01E2D18F OK`, `00 A14FF291 OK`, `01 5DD5597C OK`, `02 5349BABD OK`, `03 8A16197B OK` |

The PC-1460's ROM is known from one machine only, Christian Becker's (`../dumps/pc1460/`); it is not in MAME or PockEmul. An earlier
version of the program compared only `IN` and showed the banks without `OK` or `DIFF`.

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

A PC-1261 or PC-1262 is welcome with any result: only one has been checked so far, and it showed `OK 0`; `OK 1`, the ROM of MAME and PockEmul, has not been seen on a real machine. Books
also describe an older BASIC ROM, of which no copy is known. How to read out blocks that differ:
[`../dumper/pc1261/`](../dumper/pc1261/README.md).

A PC-1475 is just as welcome with any result: only one has been checked so far, Patrick Zumstein's, and it showed every part `OK`, the ROM of PockEmul's images.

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
PC-1360 version returns J = 01 and keeps X and Y. The PC-1475 has the same bank register and uses the same machine code.

The SC61860 has no XOR instruction; the CRC uses x XOR y = (x OR y) − (x AND y) and tables built when the program
starts. The machine code is part of the BASIC program, which writes it into memory, checks it and calls it once per
part.

| File | What it is |
|---|---|
| `romsum-<model>.tap` | the program as a tape image for `sde put` |
| `romsum-<model>.bas` | the same program as text. Without a CE-126P it can be typed in: PRO mode, `NEW`, then every line |
| `romsum.asm` | the SC61860 assembly source of the machine code, the same for every machine but the PC-1360 and PC-1475, which add a few instructions (cuasm; see [Assembling](#assembling)) |
| `romsum-<model>.lst` | the assembly listing of each machine's build: the source with that machine's addresses |

| Machine | BASIC program from | Machine code | Tables | Results | Saved internal RAM |
|---|---|---|---|---|---|
| PC-1403H | 8030 | 9000 | 9801–9C03 | 9F00–9FA3 | 97C0 |
| PC-1403 | E030 | F471 | F601–FA03 | FA04–FAA7 | FAA8 |
| PC-1460 (8 KB card) | E030 | F471 | F601–FA03 | FA04–FAA7 | FAA8 |
| PC-1401 (PC-1402) | 3800 (2000) | 3F71 | 4101–4503 | 4504–455B | 455C |
| PC-1421 | 3800 | 3F4F | 4101–4503 | 4504–455B | 40DF |
| PC-1261, PC-1262 | 4081 | 5E71 | 6001–6403 | 6404–645B | 645C |
| PC-1350 (8 KB card; 16 KB) | 4030 (2030) | 6571 | 6701–6B03 | 6B04–6B5B | 6B5C |
| PC-1360, PC-1475 (8 KB card) | E031 | F26C | F401–F803 | F804–F937 | F938 |

### Assembling

The assembler is [cuasm](https://github.com/tinue/Calc-U-Asm). `cuasm --raw romsum.asm` builds the PC-1403H version
(`romsum.bin`, load address 9000). Every other machine's build sets the machine code's address, the saved internal
RAM and the tables' first page from the table above, for example the PC-1401's:

```sh
cuasm --raw --list -D ORIGIN=0x3F71 -D SAVE=0x455C -D TPAGE=0x41 romsum.asm
```

The PC-1360 and PC-1475 build also names its bank register, where it reads the bank in use, and its extra instructions:

```sh
cuasm --raw --list -D ORIGIN=0xF26C -D SAVE=0xF938 -D TPAGE=0xF4 -D BANKREG=0x3400 -D BANKRD=0x4000 -D PC1360=1 romsum.asm
```

The source declares `.machine pc1403`, so without `--raw` cuasm writes `romsum.tap` instead: the machine code alone
as a `CSAVE M` tape image, for `CLOAD M` (`sde put romsum.tap`, or `sde put romsum.asm`, which assembles and sends
it in one go). The programs above do not need it: they POKE the code themselves.

Before they were published, the programs were run on Calc-U-1600: the PC-1403H, PC-1403, PC-1401 and PC-1402 versions
loaded, run, and every line on the display compared with the values computed on a computer; the PC-1460 version the same
way on an emulated PC-1460. The PC-1421 version ran in MAME's PC-1401 with the ROM of the PC-1421. A variant that restored a fixed bank 0B ran on a real PC-1403H,
PC-1401 and PC-1402; its PC-1403 version ran the `IN` part on a real PC-1460 and then hung it (0B is the wrong bank
there). The PC-1460 version, which restores the bank it found, then ran on that machine (2026-12-05); it compared only `IN`. The published
PC-1403H, PC-1403, PC-1401 and PC-1421 versions, which also restore the bank, have not run on real machines yet.

The PC-1360 version ran on a real PC-1360 with ROM version 5 (2026-12-16), every part `OK`; that program knew only version 5.
The one that tells versions 5 and 2 apart ran on Calc-U with both ROMs, not yet on a real machine. Its tape is in the
PC-1403 format; the PC-1360 loads it as a file of the PC-1350 and converts its keyword codes, which are the same,
while loading. If `CLOAD` fails, please send the message it shows.

The PC-1475 version was loaded with `CLOAD` and run on a real PC-1475 (serial 7701720Y, Patrick Zumstein, 2026-12-24), every part `OK`. Before that it was tried the same way with the PC-1475's ROMs in Calc-U-1600's PC-1360, adapted
for the test, with a card of 8, 16 and 32 KB: every part `OK`, every block sum right, and `DIFF` for a part with one changed byte. If `CLOAD` fails,
please send the message it shows.

The PC-1350 version ran in MAME with both ROM versions, with an 8 KB and a 16 KB card, and with `MEM "B"` and `MEM "C"`; it has
not run on a real machine yet. MAME has no tape, so its loading is untested. If `CLOAD` fails, please send the message it
shows; the program can also be typed in.

The PC-1261 version was loaded and run on a real PC-1261 (serial 47049109, 2026-12-22), when it still compared only with the ROM of MAME and
PockEmul. The published one, which knows both ROMs, ran in MAME with each of them (`OK 0` and `OK 1`), not yet on a real machine.
