# How to dump the ROM of your PC-1403H

This guide walks you through reading the ROM out of your own Sharp PC-1403H and saving it as files on your computer.
You need the PC-1403H, a CE-126P (the printer with the cassette interface), two audio cables, and a computer that can
record and play audio. The recordings take about 35 minutes in total.

You will end up with five files: the internal ROM (8 KB) and four ROM banks (16 KB each). The dumps in
[`dumps/pc1403h/`](dumps/pc1403h) are what you should get.

**Only the PC-1403H works so far.** The dumper needs its 32 KB of RAM; the PC-1403 (8 KB) and the other models of the
family have too little.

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

**By tape:** turn it into a WAV with PocketTools and play it:

```sh
cd dumper
bas2img -p 1403 dumper.bas
bin2wav -p 1403 dumper.img
```

On the PC-1403H type `CLOAD` and press ENTER, then play `dumper.wav` on the computer.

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
