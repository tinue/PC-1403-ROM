# Sharp PC-1403H ROM dumps

This repository contains a dump of the complete ROM of the Sharp PC-1403H — the SC61860A31 CPU's internal ROM
(0000–1FFF, 8 KB) and the four 16 KB banks of the BASIC ROM (4000–7FFF) — plus the tools used to produce it. Everything
here was read from our own machine with nothing but the computer itself and a CE-126P printer/cassette interface: a BASIC
program copies one part of the ROM into RAM, `CSAVE M` sends it out as a tape signal, and a decoder on the PC turns the
recording back into a file.

The ROM was dumped with the dumper in this project. The dump is byte-identical to the PC-1403 ROM set that circulates
in MAME and PockEmul (MAME runs the PC-1403H on the PC-1403 set). That settles that the PC-1403H has the PC-1403 ROM;
it differs only in RAM (32 KB at 8000–FFFF against 8 KB at E000–FFFF). No other ROM revision of the PC-1403/1403H is
known.

The Calc-U-1403 emulator reads its ROMs from here. [`disasm/`](disasm/README.md) holds an annotated, byte-identical
disassembly of every dump.

## ROM version

| Model | CPU | Directory | Status |
|---|---|---|---|
| **PC-1403H** | SC61860A31 | [`dumps/pc1403h/`](dumps/pc1403h) | Complete (all 5 files) |

### Source machine

| ROM | Machine | Serial | Dumped |
|---|---|---|---|
| PC-1403H | PC-1403H with CE-126P | 87004083 | 2026-11-28 |

## Contents

| File | What it is |
|---|---|
| `dumps/pc1403h/introm.bin` | SC61860A31 internal ROM, 0000–1FFF (8 KB) |
| `dumps/pc1403h/extrom08.bin` | BASIC ROM bank 08 (latch 3C00 := 08), 4000–7FFF (16 KB) |
| `dumps/pc1403h/extrom09.bin` | bank 09 |
| `dumps/pc1403h/extrom0a.bin` | bank 0A |
| `dumps/pc1403h/extrom0b.bin` | bank 0B (the bank BASIC normally runs in) |
| `disasm/pc1403h/*.asm` | annotated, reassemblable disassemblies of the five dumps (SC61 dialect); see [`disasm/README.md`](disasm/README.md) for contents and how to reassemble |
| `dumper/romcopy.s` | SC61860 assembly source of the copier (SC61 dialect; load address 8400, entry 8406) |
| `dumper/romcopy.bin`, `.lst` | the assembled copier (70 bytes) and its listing |
| `dumper/dumper.bas` | BASIC program that POKEs the copier, checks it and runs it; this is what goes onto the machine |
| `dumper/make_loader.py` | makes `dumper.bas` from `romcopy.bin` |
| `dumper/sharpdec.py`, `decode.sh` | tape decoder: recording → binary, with every block checksum checked |
| `romsum/` | the ROM check: programs for the PC-1403H, PC-1401/1402 and PC-1421 that compare the machine's ROM with the known images (CRC-32 per part, a sum per 1 KB block), their assembly source and listings; see [`romsum/README.md`](romsum/README.md) |

The file names are MAME's, so `dumps/` works directly as a MAME `-rompath` for the `pc1403h` driver.

Want to dump the ROM of your own PC-1403H? Follow [`DUMPING.md`](DUMPING.md).

Only want to know whether your PC-1403H, PC-1401, PC-1402 or PC-1421 has the known ROM? [`romsum/`](romsum/README.md)
checks it on the machine in a few minutes, with one program loaded from the computer.

## Verification

Hashes of the dumps:

| File | Size | CRC32 | MD5 | SHA1 |
|---|---|---|---|---|
| `introm.bin` | 8192 | `588c500b` | `ebc6b1f075881394720d70aa72043c9b` | `2fed9ebede27e20a8ee4b4b03b9f8cd7808ada5c` |
| `extrom08.bin` | 16384 | `1fa65140` | `6d5a89e8c84af6db69266bee8ce7d66f` | `f22a9f114486f69733fc43dfec26fb210643aeff` |
| `extrom09.bin` | 16384 | `4a7da6ab` | `a0f6db4f046ee08f1d2d98b60b6d0d79` | `b50fe8a4ca821244c119147b3ff04cee0fd6ad5c` |
| `extrom0a.bin` | 16384 | `9925174f` | `c159568f047dfb8db9c7c3ce34dc6c79` | `793a79142cd170ed7ac3f7ecb1b6e6f92c8fa4e0` |
| `extrom0b.bin` | 16384 | `fa5df9ec` | `2cdb5ac63c5acb01b57b750ad4a9bd25` | `6ff62c215f510a3a652d61823f54cd4018d6a771` |

The checks made during the dump:

- Every part passed all tape checksums: name, header and one checksum per 120 data bytes (69 blocks for the internal
  ROM, 137 per bank).
- The tape checksum only adds nibbles, so two errors can cancel out (it happened once, on a noisy first recording of
  the internal ROM). The independent check is that all five files are byte-identical to the PC-1403 set from MAME and
  PockEmul, which was read from other machines by other people.
- Before it ran on the real machine, the dumper was tested in MAME (see below): it copies all five parts byte for byte.

## How the dump was made

The user's side, step by step, is in [`DUMPING.md`](DUMPING.md). Here is how it works.

### Reading the ROM

The internal ROM cannot be read with `PEEK` or any normal load; only `MVWP` (opcode 35, also called `DATA`) reaches it.
The PC-1403's own ROM reads its constants that way (internal ROM 0779), and digihori dumped a PC-1470U with the same
idea. `romcopy.s` copies one byte at a time with `MVWP` into a RAM buffer. The banked ROM becomes visible after writing
the bank number (08–0B) to the latch at 3C00; the copier switches back to bank 0B before it returns, as BASIC's `CALL`
requires.

Memory use on the PC-1403H: `CLOAD` puts `dumper.bas` at 8030–8221, the copier sits at 8400 (6-byte parameter block,
then the code), the buffer at 8500–C4FF (16 KB), below the BASIC variables at the top of RAM. `dumper.bas` contains no
`<` or `>`, because the MAME test typed it in with a key helper that cannot produce them.

### Saving to tape

`CSAVE M 34048,<end>` saves the buffer in the new-series machine-code tape format (ID 76): bit cell 2 ms, 0 = 4 cycles
of 2 kHz, 1 = 8 cycles of 4 kHz; nibbles with a start bit, 4 data bits LSB first and stop bits; a checksum after every
120 data bytes; at the end FF (counted in the sum), FF, checksum. A 16 KB bank takes 7 min 18 s, about 26 ms per byte.
The four bytes before the start address in the header vary between saves (33 32 32 34, 33 34 30 35) and are ignored.

### Decoding

`decode.sh` high-pass filters the recording with ffmpeg (2 × 1.5 kHz, against clicks and low-frequency jumps) and runs
`sharpdec.py`. That compares the energy at 4 kHz and 2 kHz over 0.5 ms, reads each 2 ms bit cell in its middle on a
clock that follows the tone edges, and checks the name, header and block checksums, naming any failing block with its
time in the recording. pcwav (from Pokecom GO Plus) found no header in the real recordings, so it is not used.

### MAME test

The dumper was tested in MAME's `pc1403h` before it ran on the real machine: `dumper.bas` typed in key by key gives
the same bytes in RAM as `bas2img`'s image of it (so a `CLOAD` gives the same program), and `RUN` copies all five parts
byte for byte. The test belongs to the maintainer's ROM analysis work and is kept there, not here. The tape step
cannot be tested in MAME (no cassette device).

### Hardware notes

- The CE-126P's **MIC** jack is the record output (to the computer's audio input), **EAR** the playback input (from the
  computer's headphone output, for `CLOAD`), **REMOTE** the motor relay (not used).
- The tape level was about ±0.2 of full scale, which is plenty. A clean line matters more: the first recording had about
  11 clicks per second at up to ±0.8, which corrupt bits. Likely causes are a TS/TRS plug in a 4-pole headset jack, the
  jack's microphone bias voltage, a loose plug or a ground loop through a charger.
- **Other models:** the dumper needs the PC-1403H's 32 KB of RAM (buffer 8500–C4FF). The PC-1403 has 8 KB at E000–FFFF
  and other members of the family less still, so they would need a version that copies and saves in smaller pieces;
  not written yet.

## Copyright

The ROM contents are Sharp Corporation's firmware; they are here for preservation and for emulation. The dumper,
decoder and ROM check are by Martin Erzberger.
