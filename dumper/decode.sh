#!/bin/sh
# Decode one CSAVE M recording of the dumper and compare it with what is known of that part
#
#   dumper/decode.sh <recording.wav|.m4a|...> <part>
#     PC-1403H part: introm | bank08 | bank09 | bank0A | bank0B
#     PC-1460 part:  pc1460-introm | pc1460-bank00 | pc1460-bank01 | pc1460-bank02 | pc1460-bank03
#
# Writes dumper/out/<file> (introm.bin, extrom08.bin, ..., pc1460/extrom00.bin, ...; not in git) and prints its SHA1.
# A PC-1403H part is compared with the reference dump in dumps/pc1403h/ (PC-1403H serial 87004083, 2026-11-28; the
# PC-1403 has the same ROM); a PC-1460 part by its CRC-32 with dumps/pc1460/ (serial 67009775), as romsum showed it there.
# Needs ffmpeg and uv. The recording is high-pass filtered (2 x 1.5 kHz, against clicks and low-frequency jumps) and
# decoded by sharpdec.py, which checks every 120-byte block's checksum. (pcwav found no header in the first real
# recording, so it is not used.) Record each part twice and compare: the tape checksum misses some double errors.
set -e
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
[ $# -eq 2 ] || { sed -n '2,13p' "$0"; exit 2; }
rec=$1; part=$2
case $part in
  introm) file=introm.bin;   len=8192 ;;
  bank08) file=extrom08.bin; len=16384 ;;
  bank09) file=extrom09.bin; len=16384 ;;
  bank0A) file=extrom0a.bin; len=16384 ;;
  bank0B) file=extrom0b.bin; len=16384 ;;
  pc1460-introm) file=pc1460/introm.bin;   len=8192;  crc=01E2D18F ;;
  pc1460-bank00) file=pc1460/extrom00.bin; len=16384; crc=A14FF291 ;;
  pc1460-bank01) file=pc1460/extrom01.bin; len=16384; crc=5DD5597C ;;
  pc1460-bank02) file=pc1460/extrom02.bin; len=16384; crc=5349BABD ;;
  pc1460-bank03) file=pc1460/extrom03.bin; len=16384; crc=8A16197B ;;
  *) echo "unknown part $part"; exit 2 ;;
esac
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
ffmpeg -loglevel error -y -i "$rec" -af "highpass=f=1500:poles=2,highpass=f=1500:poles=2" -ac 1 -sample_fmt s16 "$tmp/rec.wav"
status=0
uv run -q --script "$here/sharpdec.py" "$tmp/rec.wav" "$tmp/out.bin" || status=$?
got=$(wc -c < "$tmp/out.bin" | tr -d ' ')
[ "$got" -eq "$len" ] || { echo "decoded $got bytes, expected $len -- recording incomplete or wrong part?"; exit 1; }
[ "$status" -eq 0 ] || echo "CHECKSUM ERRORS -- the file is written for comparison, but record this part again"
mkdir -p "$(dirname "$here/out/$file")"
cp "$tmp/out.bin" "$here/out/$file"
echo "wrote dumper/out/$file  SHA1 $(shasum "$here/out/$file" | cut -c1-40)"
if [ -n "${crc:-}" ]; then
  got=$(python3 -c 'import sys, zlib; print(f"{zlib.crc32(open(sys.argv[1], "rb").read()):08X}")' "$here/out/$file")
  if [ "$got" = "$crc" ]; then
    echo "CRC-32 $got: the same as romsum showed on a PC-1460"
  else
    echo "CRC-32 $got, romsum showed $crc on a PC-1460 -- a read error, or another ROM; repeat the recording"
  fi
elif cmp -s "$here/out/$file" "$repo/dumps/pc1403h/$file"; then
  echo "identical to dumps/pc1403h/$file (the reference PC-1403H dump)"
else
  echo "DIFFERS from dumps/pc1403h/$file: $(cmp -l "$here/out/$file" "$repo/dumps/pc1403h/$file" | wc -l | tr -d ' ') bytes -- a different ROM, or a read error; repeat the recording before trusting it"
fi
