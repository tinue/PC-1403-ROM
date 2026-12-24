# PC-1350 ROM dumper

Reads the ROM of a PC-1350 and saves it to tape with `CSAVE M`, in five parts of 8 KB:

| Part | What | Address on the tape |
|---|---|---|
| 1 | the CPU's internal ROM, 0000–1FFF, copied to the RAM card first | 3000 |
| 2–5 | the BASIC ROM, 8000–FFFF, straight from the ROM | 8000, A000, C000, E000 |

The PC-1350 has no ROM banks, so this is all of it. Each part takes about 3¾ minutes.

The dumper has read two real PC-1350s, both with ROM version 0; the two dumps are identical, and their sums are those in
Sharp's service manual. It has not been used on a real machine with version 1 yet, only in MAME, which has no tape. Record
and decode one part before you do the rest.

To find out only which of the two known versions a machine has, use [`romsum`](../../romsum/README.md).

## What you need

- A PC-1350 with a **16 KB RAM card** (CE-202M).
- A CE-126P, or another cassette interface for the PC-1350, and a computer that can record and play audio. For the
  cables see [`DUMPING.md`](../../DUMPING.md#1-connect-the-ce-126p).
- On the computer: `ffmpeg`, `uv` and Python 3.10 or newer, and [sde](https://github.com/tinue/Sharp-Data-Exchange) to load
  the program by tape.

**This replaces the program in the machine's memory.** Save anything you want to keep first.

## 1. Note three numbers

In RUN mode, type each line and write down what it shows:

| Type | What it is | ROM version 0 shows | ROM version 1 shows |
|---|---|---|---|
| `PEEK &FFF0` | the ROM version | 206 | 3 |
| `CALL 32810` | the sum of the BASIC ROM | 21946 | 39380 |
| `CALL 32813` | the sum of the CPU ROM | 31887 | 31887 |

The two sums take a few seconds. The finished dump must have the same sums, whatever the version.

The commands for the computer below are run in this folder, `dumper/pc1350/`.

## 2. Load the program

Type `NEW` in PRO mode. Then either type the lines of [`dump1350.bas`](dump1350.bas), or type `CLOAD` and run on
the computer:

```sh
sde put -d pc1403 dump1350.bas
```

## 3. Record the parts

1. In RUN mode type `RUN`. If it shows `CHECKSUM ERROR`, lines 10–30 were loaded or typed wrongly.
2. At `PART 1-5?` type the number of the part and press ENTER.
3. At `RECORD, THEN ENTER` start recording on the computer (mono, 16 bit, any sample rate), then press ENTER.
4. When `PART 1-5?` appears again, stop recording and save it as its own file.
5. Go on with the next part. BRK ends the program.

## 4. Decode

Give all recordings, in any order, and the two sums from step 1 (BASIC ROM first; here those of version 1):

```sh
python3 decode1350.py --sums 39380 31887 1.wav 2.wav 3.wav 4.wav 5.wav
```

It recognises each part by its address on the tape, checks every block, and writes `cpu-1350.rom` and `bas-1350.rom` to
`dumper/out/pc1350/`. You can also decode the parts one by one: good parts are kept there until all five are complete.

| It says | What to do |
|---|---|
| `NOT KEPT: record this part again` | the recording has an error; the lines above name the bad blocks |
| `NOT KEPT: DIFFERS from the part …` | two recordings of one part are not the same: delete the file it names and record the part again |
| `WRONG: sum …` | the ROM file is not what is in the machine: record its parts again |
| `the known ROM version 1` | the file is identical to the image in MAME and PockEmul |

The tape's block checksums miss some double errors, and so can the sums. The decoder knows only the image of version 1; with any
other version record every part twice: the decoder compares the second recording with the first.

## Files

| File | What |
|---|---|
| `dump1350.asm` | the copier (cuasm): 40 bytes at 2F00, copies 0000–1FFF to 3000–4FFF with `DATA` (35), the instruction that reaches the CPU ROM |
| `dump1350.bin`, `dump1350.lst` | the copier assembled (`cuasm --raw`), and its listing |
| `dump1350.bas` | the BASIC program: POKEs and checks the copier, asks for the part, saves it |
| `make_dump1350.py` | writes the other three from `dump1350.asm`; `--check` changes nothing and fails if a file would change |
| `decode1350.py` | recordings → ROM files, with [`sharpdec.py`](../sharpdec.py) |

The program works with `MEM "B"` and `MEM "C"`. It calls no ROM routine by address, so it runs on both ROM versions.
The tests are in the maintainer's ROM analysis repository.
