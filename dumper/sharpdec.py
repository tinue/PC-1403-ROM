# /// script
# requires-python = ">=3.10"
# dependencies = ["numpy"]
# ///
"""Decode a Sharp new-series CSAVE M recording (PC-1401/1402/1403/1403H family).

    uv run --script sharpdec.py <recording.wav> <out.bin>      (16-bit WAV, any rate, mono or stereo)

Written for the dumper because pcwav found no header in a real PC-1403H + CE-126P recording (2026-11-28).
Expects the recording already high-pass filtered (decode.sh does it with ffmpeg, 2 x 1.5 kHz) against the clicks and
low-frequency jumps of a noisy input.

Tape format (PC-1403-Ref, Shared/Tape-Format.md): bit cell 2 ms, 0 = 4 cycles of 2 kHz, 1 = 8 cycles of 4 kHz;
nibble = start bit 0, 4 bits LSB first, >= 1 stop bits; ID 76, then the name (8 bytes low nibble first + checksum), the
header (8 bytes low nibble first: 4 x don't care, start hi/lo, length-1 hi/lo + checksum), the data high nibble first
with a checksum after every 120 bytes; after the last byte the end code FF (summed), FF, then the checksum. Found on this recording: the checksum is per 120-byte block
(not per 8 bytes); header bytes 0-3 vary between saves (33 32 32 34, 33 34 30 35).

Detector: energy at 4 kHz against 2 kHz over 0.5 ms, read in the middle of each 2 ms cell; the cell grid follows the
tone edges. Exit status 0 only if every checksum passes. The checksum only sums nibbles, so it misses some
double errors: compare two recordings of the same part before trusting a byte.
"""
import re
import sys
import wave

import numpy as np


def bits_of(path):
    w = wave.open(path)
    sr, ch = w.getframerate(), w.getnchannels()
    if w.getsampwidth() != 2:
        sys.exit("16-bit WAV expected")
    x = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(float)
    if ch > 1:
        x = x.reshape(-1, ch).mean(axis=1)
    t = np.arange(len(x)) / sr
    k = int(sr * 0.0005)

    def energy(f):
        i = np.convolve(x * np.cos(2 * np.pi * f * t), np.ones(k), "same")
        q = np.convolve(x * np.sin(2 * np.pi * f * t), np.ones(k), "same")
        return i * i + q * q

    hi = energy(4000) > energy(2000)
    edges = np.flatnonzero(np.diff(hi.astype(np.int8))) + 1
    cell = sr * 0.002
    out, times = [], []
    T, ei = (float(edges[0]) % cell if len(edges) else 0.0), 0   # grid phase from the first edge, from the file start
    while T + cell <= len(hi):
        out.append("1" if hi[int(T + 0.25 * cell):int(T + 0.75 * cell)].mean() > 0.5 else "0")
        times.append(T / sr)
        T += cell
        while ei < len(edges) and edges[ei] < T - 0.4 * cell:
            ei += 1
        if ei < len(edges) and abs(edges[ei] - T) < 0.4 * cell:
            T = 0.5 * T + 0.5 * edges[ei]
            ei += 1
    return "".join(out), times


def nibbles_of(b, times):
    m = re.search("1{1000,}", b)
    if not m:
        sys.exit("no leader (a long 4 kHz tone) found")
    i, nib, nt = m.end(), [], []
    while i < len(b) - 5:
        if b[i] == "0":
            nib.append(int(b[i + 1:i + 5][::-1], 2))
            nt.append(times[i])
            i += 5
            while i < len(b) and b[i] == "1":
                i += 1
        else:
            i += 1
    return nib, nt


def add(sm, first, second):
    sm += first
    if sm > 0xFF:
        sm = (sm + 1) & 0xFF
    return (sm + second) & 0xFF


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    nib, nt = nibbles_of(*bits_of(sys.argv[1]))
    pos = 0

    def byte(hi_first):
        nonlocal pos
        if pos + 1 >= len(nib):
            raise EOFError
        a, c = nib[pos], nib[pos + 1]
        pos += 2
        return ((a << 4 | c) if hi_first else (c << 4 | a)), a, c

    def block(n, hi_first, last=False):
        sm, vals = 0, []
        for _ in range(n):
            v, a, c = byte(hi_first)
            vals.append(v)
            sm = add(sm, a, c)
        if last:   # end code: FF (summed), FF (not summed), then the checksum (Tape-Format.md, new series)
            v, a, c = byte(True)
            sm = add(sm, a, c)
            byte(True)
            if v != 0xFF:
                print(f"  end code {v:02X}, expected FF")
        return vals, byte(True)[0] == sm

    ident = byte(True)[0]
    print(f"ID {ident:02X}" + ("" if ident == 0x76 else "  (expected 76 = CSAVE M)"))
    name, ok_n = block(8, False)
    print("name", " ".join(f"{v:02X}" for v in name), "checksum", "ok" if ok_n else "BAD")
    hdr, ok_h = block(8, False)
    start, length = hdr[4] << 8 | hdr[5], (hdr[6] << 8 | hdr[7]) + 1
    print("header", " ".join(f"{v:02X}" for v in hdr), f"-> start {start:04X}, {length} bytes, checksum",
          "ok" if ok_h else "BAD")
    data, bad = bytearray(), []
    try:
        while len(data) < length:
            t0 = nt[pos]
            n = min(120, length - len(data))
            vals, ok = block(n, True, last=len(data) + n == length)
            if not ok:
                bad.append((len(data), t0))
            data += bytes(vals)
    except EOFError:
        print(f"recording ends after {len(data)} of {length} bytes")
    blocks = (length + 119) // 120
    print(f"{len(data)} bytes, {blocks - len(bad)} of {blocks} blocks pass their checksum")
    for off, t0 in bad[:10]:
        print(f"  block at byte {off:04X} (from {t0:.1f} s in the recording) FAILS")
    if len(bad) > 10:
        print(f"  ... {len(bad) - 10} more")
    if len(bad) > 1 and bad[-1][0] - bad[0][0] == 120 * (len(bad) - 1) and bad[-1][0] + 120 >= length:
        print("  (failing from one block to the end: a nibble slipped; later blocks may be good data, but out of step)")
    open(sys.argv[2], "wb").write(data)
    sys.exit(0 if ok_n and ok_h and not bad and len(data) == length else 1)


main()
