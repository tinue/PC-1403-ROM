# Sharp PC-1403H, PC-1401/1402, PC-1421, PC-1261, PC-1350, PC-1360, PC-1460 and PC-1475 ROM dumps

This repository contains:

- **ROM images** of ten Sharp pocket computer ROMs, each with the CPU's internal ROM and all of the external ROM ([`dumps/`](dumps)).
- **Annotated disassemblies** of all of them but the PC-1475, which reassemble byte for byte ([`disasm/`](disasm/README.md)).
- **Dumpers**, which read the ROM out of a real machine ([`dumper/`](dumper), instructions in [`DUMPING.md`](DUMPING.md)).
- **`romsum`**, which compares the ROM of a real machine with the images here ([`romsum/`](romsum/README.md)).

The Calc-U-1600 emulator reads its ROMs from here.

## ROM version

| Model | CPU | Directory | Status |
|---|---|---|---|
| **PC-1403H** | SC61860A31 | [`dumps/pc1403h/`](dumps/pc1403h) | Dumped from 1 machine. Identical to the PC-1403 set in MAME and PockEmul |
| **PC-1401, PC-1402** | SC61860A08 | [`dumps/pc1401/`](dumps/pc1401) | Checksum validated on 2 machines (a PC-1401 and a PC-1402). Image from PockEmul, identical in MAME (`pc1401`) |
| **PC-1421** | SC61860A12 | [`dumps/pc1421/`](dumps/pc1421) | Not confirmed on a machine yet. Image from PockEmul; not in MAME |
| **PC-1261** | SC61860 (mask not read) | [`dumps/pc1261/`](dumps/pc1261) | Dumped (block D400–D7FF) and checksum validated (the rest) on 1 machine. The rest of the image is from PockEmul; the BASIC ROM differs from MAME and PockEmul |
| **PC-1350, version 1** | SC61860A13 | [`dumps/pc1350/`](dumps/pc1350) | BASIC ROM not confirmed on a machine yet; the internal ROM is version 0's. Image from PockEmul, identical in MAME (`pc1350`) |
| **PC-1350, version 0** | SC61860A13 | [`dumps/pc1350v0/`](dumps/pc1350v0) | Dumped from 2 machines, one of them with kanji markings on its keys. BASIC ROM not in MAME or PockEmul |
| **PC-1360, version 5** | SC61860A23 | [`dumps/pc1360/`](dumps/pc1360) | Checksum validated on 1 machine. Image from PockEmul, identical in MAME (`pc1360`) |
| **PC-1360, version 2** | SC61860A23 | [`dumps/pc1360v2/`](dumps/pc1360v2) | Dumped from 1 machine. Not in MAME or PockEmul |
| **PC-1460** | SC61860 (mask not read) | [`dumps/pc1460/`](dumps/pc1460) | Dumped from 1 machine. Not in MAME or PockEmul |
| **PC-1475** | SC61860A38 | [`dumps/pc1475/`](dumps/pc1475) | Checksum validated on 1 machine. Image from PockEmul; not in MAME |

Notes on the versions:

- **PC-1403H:** it has the ROM of the PC-1403 and differs only in RAM (32 KB at 8000–FFFF against 8 KB at E000–FFFF). No
  other ROM version of the two is known.
- **PC-1401/1402:** this is the second ROM version, with the factorial keyword `FACT`. No dump of the first (`FAC`) is
  known. The PC-1402 has the same ROM and more RAM.
- **PC-1261:** the BASIC ROM differs from the one in MAME and PockEmul (CRC-32 `6C7E017D`) in one routine, D4AA–D5A0.
  According to PockEmul, the PC-1260 and PC-1262 have the PC-1261's ROM; neither was checked on a machine.
- **PC-1350:** `PEEK &FFF0` gives the version: 206 is version 0, 3 is version 1. The internal ROM is the same in both. The
  machine with kanji markings has the same ROM as the other one.
- **PC-1360:** `PEEK &7FFF` in bank 0 gives the version. The internal ROM and bank 6 are the same in versions 2 and 5.
  The differences, among them a dozen bugs fixed in version 5: [`PC1360-V2-V5.md`](PC1360-V2-V5.md).

### Source machine

Each row is one machine that confirms the ROM. A dump and a validation count the same: "dumped" means that the ROM was read
out of the machine, "validated" that `romsum` ran on it and showed that its ROM is identical to a previous ROM dump.

| ROM | Machine | Serial | How | Date |
|---|---|---|---|---|
| PC-1403H | PC-1403H | 87004083 | Dumped by the author: all 5 parts, to tape | 2026-11-28 |
| PC-1401/1402 | PC-1401 | 47146648 | Validated by the author: both parts | 2026-12-05 |
| PC-1401/1402 | PC-1402 | …05829X (sticker barely legible) | Validated by the author: both parts | 2026-12-05 |
| PC-1460 | PC-1460 | 67009775 | Dumped by a user: all 5 parts, to tape | 2026-12-05 |
| PC-1360, version 2 | PC-1360 | 67048577 | Dumped by a user: all 9 parts, to a CE-140F | 2026-12-15 |
| PC-1360, version 5 | PC-1360 | 17000362 | Validated by a user: all 9 parts | 2026-12-16 |
| PC-1261 | PC-1261 | 47049109 | Dumped by the author: block D400–D7FF of the BASIC ROM, as a printed hex dump; the rest validated | 2026-12-22 |
| PC-1350, version 0 | PC-1350 | 67021649 | Dumped by Patrick Zumstein: all 5 parts, to tape | received 2026-12-23 |
| PC-1350, version 0 | PC-1350, Japanese, with kanji markings | 47010777 | Dumped by Patrick Zumstein: all 5 parts, to tape | received 2026-12-23 |
| PC-1475 | PC-1475 | 7701720Y | Validated by a user: all 9 parts | 2026-12-24 |

## Contents

| File | What it is |
|---|---|
| `dumps/pc1403h/introm.bin` | SC61860A31 internal ROM, 0000–1FFF (8 KB) |
| `dumps/pc1403h/extrom08.bin` | BASIC ROM bank 08 (latch 3C00 := 08), 4000–7FFF (16 KB) |
| `dumps/pc1403h/extrom09.bin` | bank 09 |
| `dumps/pc1403h/extrom0a.bin` | bank 0A |
| `dumps/pc1403h/extrom0b.bin` | bank 0B (the bank BASIC normally runs in) |
| `dumps/pc1401/sc61860.a08` | SC61860A08 internal ROM of the PC-1401 and PC-1402, 0000–1FFF (8 KB) |
| `dumps/pc1401/sc613256.d30` | their BASIC ROM (SC613256), 8000–FFFF (32 KB) |
| `dumps/pc1421/sc61860.a12` | SC61860A12 internal ROM of the PC-1421, 0000–1FFF (8 KB) |
| `dumps/pc1421/bas-1421.rom` | its BASIC ROM with the financial functions, 8000–FFFF (32 KB) |
| `dumps/pc1261/cpu-1261.rom` | internal ROM of the PC-1261, 0000–1FFF (8 KB) |
| `dumps/pc1261/bas-1261.rom` | its BASIC ROM, 8000–FFFF (32 KB) |
| `dumps/pc1350/cpu-1350.rom` | SC61860A13 internal ROM of the PC-1350, 0000–1FFF (8 KB) |
| `dumps/pc1350/bas-1350.rom` | its BASIC ROM (SC613256), 8000–FFFF (32 KB), version 1 |
| `dumps/pc1350v0/cpu-1350.rom`, `bas-1350.rom` | the same parts of a PC-1350 with ROM version 0 |
| `dumps/pc1360/cpu-1360.rom` | SC61860A23 internal ROM of the PC-1360, 0000–1FFF (8 KB) |
| `dumps/pc1360/b0-1360.rom` … `b7-1360.rom` | its system ROM banks 0–7 (register 3400 := 0 … 7), 4000–7FFF (16 KB each), one 128 KB chip |
| `dumps/pc1360v2/cpu-1360.rom`, `b0-1360.rom` … `b7-1360.rom` | the same parts of a PC-1360 with ROM version 2 |
| `dumps/pc1460/introm.bin` | internal ROM of the PC-1460, 0000–1FFF (8 KB) |
| `dumps/pc1460/extrom00.bin` … `extrom03.bin` | its BASIC ROM banks 00–03 (latch 3C00 := 00 … 03), 4000–7FFF (16 KB each); BASIC's `CALL` handler runs in 03 |
| `dumps/pc1475/cpu-1475.rom` | SC61860A38 internal ROM of the PC-1475, 0000–1FFF (8 KB) |
| `dumps/pc1475/b0-1475.rom` … `b7-1475.rom` | its system ROM banks 0–7 (register 3400 := 0 … 7), 4000–7FFF (16 KB each) |
| `disasm/<dump folder>/*.asm` | annotated, reassemblable disassemblies of the dumps of the PC-1403H, PC-1401/1402, PC-1421, PC-1261, PC-1350, PC-1460 and PC-1360 (cuasm), each with its debug info `.dbg.json`; see [`disasm/README.md`](disasm/README.md) for the list and how to reassemble |
| `dumper/romcopy.asm` | SC61860 assembly source of the copier (cuasm, `.machine pc1403`; load address 8400, entry 8406): `cuasm --raw romcopy.asm` writes `romcopy.bin`, `cuasm romcopy.asm` the tape image `romcopy.tap` for `CLOAD M`, which `sde put romcopy.asm` sends in one go |
| `dumper/romcopy.bin`, `.lst` | the assembled copier (76 bytes) and its listing |
| `dumper/dumper.bas` | BASIC program that POKEs the copier, checks it and runs it; this is what goes onto the PC-1403H |
| `dumper/dumper-pc1460.bas` | the same for the PC-1460 with a 32 KB card (parts 1–5: internal ROM, banks 00–03) |
| `dumper/make_loader.py` | makes both programs from `romcopy.bin` |
| `dumper/sharpdec.py`, `decode.sh` | tape decoder: recording → binary, with every block checksum checked |
| `dumper/pc1360/` | the PC-1360 dumper: copies the CPU ROM, each bank and the PC-1360K's kanji ROM into RAM and saves them to the CE-140F's disks with `SAVE M`; the code (`dump1360.asm`, `.bin`, `.tap`, the BASIC program (`dump1360.bas`), and both as files for the disk (`disk/DUMP1360.BIN`, `disk/DUMP1360.BAS`, tokenized); see [`dumper/pc1360/README.md`](dumper/pc1360/README.md) |
| `dumper/pc1350/` | the PC-1350 dumper (16 KB card): saves the CPU ROM and the BASIC ROM to tape in five parts of 8 KB, and decodes and joins the recordings; used on two real machines with ROM version 0; see [`dumper/pc1350/README.md`](dumper/pc1350/README.md) |
| `dumper/pc1261/` | prints blocks of a PC-1261's BASIC ROM as a hex dump and puts them into a known image, checked by CRC-32; see [`dumper/pc1261/README.md`](dumper/pc1261/README.md) |
| `romsum/` | the ROM check: programs for the PC-1403, PC-1403H, PC-1460, PC-1401/1402, PC-1421, PC-1261/1262, PC-1350, PC-1360 and PC-1475 that compare the machine's ROM with the known images (CRC-32 per part, a sum per 1 KB block), their assembly source and listings; see [`romsum/README.md`](romsum/README.md) |

The file names are MAME's, so `dumps/` works directly as a MAME `-rompath` for the `pc1403h`, `pc1401`, `pc1350` and `pc1360` drivers
(`dumps/pc1350v0/` and `dumps/pc1360v2/` as the `pc1350` and `pc1360` sets of a separate rompath).
MAME has no PC-1475 set; the files keep PockEmul's names. It has no PC-1421 set either; its CPU ROM is named after its mask, its BASIC ROM keeps PockEmul's name. The PC-1261 files
have their own names, because the BASIC ROM is not the one in MAME's `pc1261` set.

To dump a ROM:

- PC-1403H, or PC-1460 with a 32 KB card: [`DUMPING.md`](DUMPING.md)
- PC-1360 with a 32 KB card and a CE-140F: [`dumper/pc1360/`](dumper/pc1360/README.md)
- PC-1350 with a 16 KB card: [`dumper/pc1350/`](dumper/pc1350/README.md)

To compare the ROM of a PC-1403, PC-1403H, PC-1401, PC-1402, PC-1421, PC-1460, PC-1261, PC-1262, PC-1350, PC-1360 or PC-1475 with the
images here: [`romsum/`](romsum/README.md). It takes a few minutes and one program loaded from the computer.

## Verification

Hashes of the dumps:

| File | Size | CRC32 | MD5 | SHA1 |
|---|---|---|---|---|
| `pc1403h/introm.bin` | 8192 | `588c500b` | `ebc6b1f075881394720d70aa72043c9b` | `2fed9ebede27e20a8ee4b4b03b9f8cd7808ada5c` |
| `pc1403h/extrom08.bin` | 16384 | `1fa65140` | `6d5a89e8c84af6db69266bee8ce7d66f` | `f22a9f114486f69733fc43dfec26fb210643aeff` |
| `pc1403h/extrom09.bin` | 16384 | `4a7da6ab` | `a0f6db4f046ee08f1d2d98b60b6d0d79` | `b50fe8a4ca821244c119147b3ff04cee0fd6ad5c` |
| `pc1403h/extrom0a.bin` | 16384 | `9925174f` | `c159568f047dfb8db9c7c3ce34dc6c79` | `793a79142cd170ed7ac3f7ecb1b6e6f92c8fa4e0` |
| `pc1403h/extrom0b.bin` | 16384 | `fa5df9ec` | `2cdb5ac63c5acb01b57b750ad4a9bd25` | `6ff62c215f510a3a652d61823f54cd4018d6a771` |
| `pc1401/sc61860.a08` | 8192 | `44bee438` | `7c90426e332cdd788b90eb9e34f51769` | `c5106bc8d848be1b49494ace30a26eeb1cc5e504` |
| `pc1401/sc613256.d30` | 32768 | `69b9d587` | `2ab81b0c528eac2edcb74ae1265b06e2` | `fa0602e7dfee548546f801fb4cca7d73da2d8f18` |
| `pc1421/sc61860.a12` | 8192 | `1dd08b74` | `7e64deec6ce068a516cb88b6d883b19a` | `2a39e940129a24833c47e9729906222bccb7fda4` |
| `pc1421/bas-1421.rom` | 32768 | `07db697e` | `bc32962825e4fce882eeeefdf3d5bced` | `60189cec0fafff032b3dc34dce33c435bdce2992` |
| `pc1261/cpu-1261.rom` | 8192 | `f46d23d3` | `52d34db633c222fc5cd692c816f0b1c8` | `e00c9194570048185ec8358732adeba151c56b33` |
| `pc1261/bas-1261.rom` | 32768 | `709e4ce8` | `b540f44a543f2f37b1cec909b6ba8f4d` | `fde9b200660b922d06482809bac5c3eda1b6e10e` |
| `pc1350/cpu-1350.rom` | 8192 | `79a924bc` | `720d02aaf0c39aa36688b8b776a3f009` | `2eaef0d53d85863ca70a41c8e1eddc5915136b99` |
| `pc1350/bas-1350.rom` | 32768 | `158b28e2` | `e437932e0c21245acc7d388dd2cbcf1e` | `b63b37dd510b3c4d9f16d224f87ae2efb3bcc51f` |
| `pc1350v0/cpu-1350.rom` | 8192 | `79a924bc` | `720d02aaf0c39aa36688b8b776a3f009` | `2eaef0d53d85863ca70a41c8e1eddc5915136b99` |
| `pc1350v0/bas-1350.rom` | 32768 | `d649d918` | `f2a908225a327ca7619eb91c04d1fe7a` | `3cf0ce68be014bc9f1dc47846b4b0f6ee0b671f8` |
| `pc1360/cpu-1360.rom` | 8192 | `8fc9bf75` | `8caabbf24b0a8c0e12eb3349c8193665` | `f803cfecb8179f47031901c4d5bd546ac93118b1` |
| `pc1360/b0-1360.rom` | 16384 | `afe1d3d6` | `4c7099e6aec584d3be6b147fd287e0e7` | `7178fd30dcc7f2777f0539897ef7245832f26152` |
| `pc1360/b1-1360.rom` | 16384 | `83f7e4dd` | `8b6a1ec56520dda67fede66e00356540` | `ae6d133fdb586df8660dd9315c1fdf80b7b8dd57` |
| `pc1360/b2-1360.rom` | 16384 | `007cf5a6` | `9c293dbdf541b968bc75526e3496ee57` | `311d3ceaaed61479bdb00d8ade358fd6a99da170` |
| `pc1360/b3-1360.rom` | 16384 | `4170849f` | `ef24af2d80fb762e125b3509d98e0ef8` | `70eeaa29c008131137bd28e4e957694cdf312413` |
| `pc1360/b4-1360.rom` | 16384 | `0d311e21` | `3dd575fe7348b52f8f917df7ad0e7075` | `55987b7b00ddc666db30f35cbf23500b49e7ff09` |
| `pc1360/b5-1360.rom` | 16384 | `f945f3f7` | `2747e76f396a5112bc7443bb3881d877` | `26116d8277212e14bddb64c531f134fbb5c86f9e` |
| `pc1360/b6-1360.rom` | 16384 | `ae823112` | `c6e7a88e8f9851e43ddbff86fcd37f4c` | `9ab458e70752cacfd5d3ed36a8e89f96c63a6f50` |
| `pc1360/b7-1360.rom` | 16384 | `ba7384b6` | `f77fc00bad6f519a7337ffadf4e193e7` | `95396d506f1d71e66c3ae2d47ffb4b6d10b31401` |
| `pc1360v2/cpu-1360.rom` | 8192 | `8fc9bf75` | `8caabbf24b0a8c0e12eb3349c8193665` | `f803cfecb8179f47031901c4d5bd546ac93118b1` |
| `pc1360v2/b0-1360.rom` | 16384 | `ee33c089` | `653d40e6e698a15b5e73c3f5f1b231fa` | `9a2032c0c8b8107c1e87e9db4ddd8bad567f4690` |
| `pc1360v2/b1-1360.rom` | 16384 | `abb092db` | `ae1716c6da2316383afdcbe9936f5b91` | `1443f6b01011b6f94700e88c02548de78816e65b` |
| `pc1360v2/b2-1360.rom` | 16384 | `6010485b` | `9d33e51c69975f92a6d9863cbc69712c` | `c3b9d70ac897ea76a734b548da7ea27289c87977` |
| `pc1360v2/b3-1360.rom` | 16384 | `f3973d34` | `4d0db274e775cd51119184f911c0f1bc` | `bab4abbbd92215f30b1b93356324928f49331bb5` |
| `pc1360v2/b4-1360.rom` | 16384 | `516dc804` | `2d8367f3af511abf57f8185fbf566f9b` | `46bfc1c7e2c5eef2692e7d6f74643c2aee310103` |
| `pc1360v2/b5-1360.rom` | 16384 | `2915476c` | `08391c2ebaa8b397b5920e11d9622e2e` | `1d463c56b34684c768da0ec6c0b7e8460540ae47` |
| `pc1360v2/b6-1360.rom` | 16384 | `ae823112` | `c6e7a88e8f9851e43ddbff86fcd37f4c` | `9ab458e70752cacfd5d3ed36a8e89f96c63a6f50` |
| `pc1360v2/b7-1360.rom` | 16384 | `fc5cecc9` | `31c9dd3b5f2bebd75aab95659f2f329f` | `b644aac943c15cce6d3f7bf104c27fa253a8c019` |
| `pc1460/introm.bin` | 8192 | `01e2d18f` | `820e33cbbd84d2b0d97cdf1b1300ff79` | `d748222f43a9982c13ca4fcf3e95f7823d0bbc51` |
| `pc1460/extrom00.bin` | 16384 | `a14ff291` | `6da8f3efc6c5d30a97aac54839e92c3b` | `acad77f057f8c4817aebd3437ad9e68b4206186d` |
| `pc1460/extrom01.bin` | 16384 | `5dd5597c` | `56fe3ee2c96ec0b19038e15e4787cf91` | `72fd15c99377a059a5aa5c2a1075f365bbafb81e` |
| `pc1460/extrom02.bin` | 16384 | `5349babd` | `da8602a1f93aaf6b58d4ba0473a2c242` | `3fb169a3a4fdfdb05fb14fb9619ace97bf7aa4f6` |
| `pc1460/extrom03.bin` | 16384 | `8a16197b` | `2093aa1074b8469526be1f4f61fccdb3` | `62a505dfb90845758591c91822e83623642ebc1d` |
| `pc1475/cpu-1475.rom` | 8192 | `400986ae` | `a414496aac5ffb97100a790fd55cecff` | `c577947d72354215b96321fbf45e088323109d93` |
| `pc1475/b0-1475.rom` | 16384 | `27eeec1a` | `218c87934a8af4d102866179c53b3d9b` | `c5df98ff790bd6cd89c3b6aec98ec05549a43b46` |
| `pc1475/b1-1475.rom` | 16384 | `91604948` | `ad6f07f3b06bae56f4d169ef4eb9d3e9` | `1b230626d804ee9fb5ccab22c4f69fa36a34e2b1` |
| `pc1475/b2-1475.rom` | 16384 | `8c0473fc` | `55ab5f14df40121bf2defa386099e081` | `5bbcb0bc65c9f6e1bc85288c71321ff5820976d6` |
| `pc1475/b3-1475.rom` | 16384 | `bd59bc3f` | `03ef4275df220a7af3e3780e204b2dee` | `eccd350d06648990dc6f43e1611a47a0afe62123` |
| `pc1475/b4-1475.rom` | 16384 | `b3b9f69d` | `81570f174e218851947935abb2cbfbfd` | `635d854910ec2dfa9516dda6f2db494ed217b9c4` |
| `pc1475/b5-1475.rom` | 16384 | `46a33036` | `92bfba56fc29f506ceaf6b867d4674c1` | `cbfe9194a95271728749672932e2d57a03ed6228` |
| `pc1475/b6-1475.rom` | 16384 | `7ba9048d` | `9d7a60bed0e5a90a17b7510862ef6d73` | `c627f0c7775442e3c700bacbd8d48df40a955dd5` |
| `pc1475/b7-1475.rom` | 16384 | `20c771fd` | `4302504c030ed669879027018d2fb804` | `dfcd365dc485d4f1926b0a89b9d5bc653d8ec507` |

The images from PockEmul were taken from the GitHub mirror `matsumo/PockEmul`: `resources/pc1401/`, `resources/pc1421/`,
`resources/pc1350/`, `resources/pc1360/`, `resources/pc1475/` and, for the PC-1261, `resources/pc1260/`. PockEmul's author reported having dumped the PC-1421; who
dumped the others is unknown.

The checks made during the PC-1403H dump:

- Every part passed all tape checksums: name, header and one checksum per 120 data bytes (69 blocks for the internal
  ROM, 137 per bank).
- The tape checksum only adds nibbles, so two errors can cancel out (it happened once, on a noisy first recording of
  the internal ROM). The independent check is that all five files are byte-identical to the PC-1403 set from MAME and
  PockEmul, which was read from other machines by other people.
- Before it ran on the real machine, the dumper was tested in MAME (see below): it copies all five parts byte for byte.

## How the PC-1403H dump was made

The user's side, step by step, is in [`DUMPING.md`](DUMPING.md). Here is how it works.

### Reading the ROM

The internal ROM cannot be read with `PEEK` or any normal load; only `MVWP` (opcode 35, also called `DATA`) reaches it.
The PC-1403's own ROM reads its constants that way (internal ROM 0779), and digihori dumped a PC-1470U with the same
idea. `romcopy.asm` copies one byte at a time with `MVWP` into a RAM buffer. The banked ROM becomes visible after writing
the bank number (08–0B; on the PC-1460 00–03) to the latch at 3C00. Before it returns, the copier writes back the
value it read from the latch at the start, as BASIC's `CALL` requires: 0B on the PC-1403H, 03 on the PC-1460, which
hangs if 0B is written instead. (The PC-1403H dump was made with a copier that wrote a fixed 0B, the right value there.)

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
byte for byte. The test is part of the author's ROM analysis work and is not in this repository. The tape step
cannot be tested in MAME (no cassette device). The current version (latch written back as read, and the PC-1460
program) was tested the same way on Calc-U-1600's PC-1403H: both programs copy all five parts byte for byte and leave
the latch as BASIC had it; `decode.sh` was checked on a tape WAV made by sde. The PC-1460 program then dumped a
real PC-1460 (2026-12-05); the current PC-1403H program has not run on a real machine yet.

### Hardware notes

- The CE-126P's **MIC** jack is the record output (to the computer's audio input), **EAR** the playback input (from the
  computer's headphone output, for `CLOAD`), **REMOTE** the motor relay (not used).
- The tape level was about ±0.2 of full scale, which is plenty. A clean line matters more: the first recording had about
  11 clicks per second at up to ±0.8, which corrupt bits. Likely causes are a TS/TRS plug in a 4-pole headset jack, the
  jack's microphone bias voltage, a loose plug or a ground loop through a charger.
- **Other models:** the dumper needs 32 KB of RAM (buffer 8500–C4FF): the PC-1403H, or the PC-1460 with a 32 KB card.
  The PC-1360 and the PC-1350 have their own dumpers (`dumper/pc1360/`, `dumper/pc1350/`). The PC-1403 has only 8 KB at
  E000–FFFF and would need a version that copies and saves in smaller pieces; there is none.

## Copyright

The ROM contents are Sharp Corporation's firmware; they are here for preservation and for emulation. The dumper,
decoder and ROM check are by Martin Erzberger.
