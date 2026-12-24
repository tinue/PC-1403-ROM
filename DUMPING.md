# How to dump the ROM of your PC-1403H

This guide walks you through reading the ROM out of your own Sharp PC-1403H and saving it as files on your computer.
You need the PC-1403H, a CE-126P (the printer with the cassette interface), two audio cables, and a computer that can
record and play audio. The recordings take about 35 minutes in total.

You will end up with five files: the internal ROM (8 KB) and four ROM banks (16 KB each). The dumps in
[`dumps/pc1403h/`](dumps/pc1403h) are what you should get.

**The PC-1403H, and the PC-1460 with a 32 KB RAM card.** The dumper needs 32 KB of RAM; the PC-1403 (8 KB) has
too little. On the PC-1460 a few steps differ: see [PC-1460](#pc-1460) at the end. The PC-1360 and the
PC-1350 have their own dumpers: [`dumper/pc1360/`](dumper/pc1360/README.md), [`dumper/pc1350/`](dumper/pc1350/README.md).

**This replaces the program in the PC-1403H's memory.** Save anything you want to keep first.

## 1. Connect the CE-126P

- **EAR** of the CE-126P to the computer's headphone output: for loading the dumper program onto the PC-1403H.
- **MIC** of the CE-126P to the computer's audio input: for recording the ROM.
- **REMOTE**: leave it unconnected.

The level matters less than a clean line. If decoding later reports checksum errors, the usual causes are a plain
stereo plug in a 4-pole headset jack, a loose plug, or a charger connected to the computer. A USB audio adapter with a
line input, and the computer on battery, avoid most of them.

## 2. Load the dumper program

The program is [`dumper/dumper.bas`](dumper/dumper.bas), 13 lines. Either send it by tape or type it in.

**By tape:** with **sde** (Sharp Data Exchange: download it for macOS, Windows or Linux from
<https://github.com/tinue/Sharp-Data-Exchange/releases>; run `sde config` once and pick the audio output the cable is
plugged into). On the PC-1403H type `CLOAD` and press ENTER, then on the computer:

```sh
sde put -d pc1403 dumper/dumper.bas
```

sde tokenizes the program and plays it as a tape. When the PC-1403H shows its prompt again, the program is loaded; if
it shows an error, turn the computer's volume up and start again.

**By hand:** switch to PRO mode (BASIC key) and type the 13 lines from `dumper.bas`, each followed by ENTER.

## 3. Copy one part into RAM

1. Switch to RUN mode (BASIC key) and type `RUN`.
2. After a few seconds the program asks `PART 0,8,9,10,11?`. If it prints `CHECKSUM ERROR` instead, the program was
   loaded or typed wrongly: load it again.
3. Type `0` for the internal ROM, or `8`, `9`, `10` or `11` for one of the banks, and press ENTER.
4. After a few seconds it shows the command that saves this part:

   | You typed | It shows |
   |---|---|
   | `0` | `CSAVE M 34048,42239` |
   | `8`, `9`, `10` or `11` | `CSAVE M 34048,50431` |

## 4. Record the part

1. Press ENTER.
2. Start recording on the computer: mono, 16-bit, any sample rate (48 kHz is fine).
3. Type the `CSAVE M` command that was shown, and press ENTER.
4. Stop recording when the BUSY sign goes off: about 4 minutes for the internal ROM, about 7½ minutes for a bank.

Save each recording under its own name, for example `0.wav`, `8.wav` … `11.wav`.

## 5. Repeat

`RUN` again and choose the next part, until you have all five recordings.

## 6. Decode the recordings

You need `ffmpeg` and `uv`. In this repository:

```sh
dumper/decode.sh 0.wav introm
dumper/decode.sh 8.wav bank08
dumper/decode.sh 9.wav bank09
dumper/decode.sh 10.wav bank0A
dumper/decode.sh 11.wav bank0B
```

Each run writes the file to `dumper/out/` and prints something like this:

```
8192 bytes, 69 of 69 blocks pass their checksum
wrote dumper/out/introm.bin  SHA1 2fed9ebede27e20a8ee4b4b03b9f8cd7808ada5c
identical to dumps/pc1403h/introm.bin (the reference PC-1403H dump)
```

- **All blocks pass and the file is identical:** done with that part.
- **A block fails:** record that part again (step 3 and 4). The decoder names the failing blocks with their time in
  the recording, so you can listen to the spot.
- **All blocks pass but the file differs:** that would be a different ROM version, which is interesting. Record that
  part a second time; if both recordings give the same bytes, please report it.

## PC-1460

One PC-1460 has been dumped this way (serial 67009775, 2026-12-05): [`dumps/pc1460/`](dumps/pc1460).
The dumper is the same copier, run by its own program [`dumper/dumper-pc1460.bas`](dumper/dumper-pc1460.bas). The
steps above apply, with these differences:

- **RAM:** a 32 KB card (CE-2H32M or equal). With it, `MEM` after `NEW` should show about 31 thousand bytes; if it
  shows much less, stop: the program and the buffer would not fit.
- **`CSAVE M`:** the PC-1460 has it, though its manual does not mention it (the PC-1403's does not either).
- **Load:** `CLOAD` on the PC-1460, then on the computer `sde put -d pc1403 dumper/dumper-pc1460.bas`.
- **Parts:** the program asks `PART 1-5?`: `1` for the internal ROM, `2`, `3`, `4`, `5` for the banks 00, 01, 02,
  03 (the numbering of `romsum` on the PC-1460). The `CSAVE M` commands it shows are the same as on the PC-1403H.
- **Decode** with the PC-1460 part names:

  ```sh
  dumper/decode.sh 1.wav pc1460-introm
  dumper/decode.sh 2.wav pc1460-bank00
  dumper/decode.sh 3.wav pc1460-bank01
  dumper/decode.sh 4.wav pc1460-bank02
  dumper/decode.sh 5.wav pc1460-bank03
  ```

  The files go to `dumper/out/pc1460/`. Each part's CRC-32 is compared with that of the known dump, which
  is also what `romsum` showed on that PC-1460 (`IN 01E2D18F`, `00 A14FF291`, `01 5DD5597C`,
  `02 5349BABD`, `03 8A16197B`). All blocks passing and the same CRC-32 means the part is read correctly.
  Another CRC-32 with all blocks passing may be another ROM version: record that part again, and if both recordings give
  the same bytes, please report it.
