; dump1360.asm -- copy a part of the PC-1360's ROM into RAM, so that SAVE M can write it to the CE-140F disk.
;
; Assemble: cuasm --raw dump1360.asm   (dump1360.bin: the plain bytes, load address 9000)
;           cuasm dump1360.asm         (dump1360.tap: a CSAVE M tape image for CLOAD M, `sde put dump1360.tap`)
; DUMP1360.BIN, the same code as a disk file for LOAD M "X:DUMP1360.BIN", is written by the PC-1360 itself
; (SAVE M "X:DUMP1360.BIN",&9000,&9067): see README.md.
;
; Three kinds of part:
;   - the CPU ROM 0000-1FFF: read with DATA (MVWP, opcode 35), the only instruction that reaches the mask ROM;
;   - a bank of the system ROM, 4000-7FFF: DATA as well, after writing the bank to "BANK R" 3400;
;   - the PC-1360K's kanji ROM: read with LDPC (opcode 56) at DP, after writing its page (0-3) to "BANK D" 3600, as
;     bank 6 of the ROM reads its dictionary (B6:4AF8, KROM_PAGE_SET B6:6A3E). The plain PC-1360 has no kanji ROM;
;     what LDPC reads there is what this part shows.
;
; Memory (a 32 KB card in slot 1, 8000-FFFF): BASIC program from 8031, this code 9000-9067, internal RAM saved at
; 9068-9074, the buffer from A000 (16 KB to DFFF), the fixed variables from F9D0.
;
; Parameter block at 9000 (POKE it before CALL &9007):
;   +0,1  source address, low / high
;   +2,3  destination address - 1, low / high
;   +4    number of 256-byte pages (00 = 256 pages)
;   +5    bank 00-07 to write to 3400, or FF for none
;   +6    kanji page 00-03 to write to 3600 and read with LDPC, or FF to read with DATA
; The PC-1360's CALL wants J = 01 and its own X back (with logical addresses it does not reload X, B0:7B00), and the
; bank it runs in: 3400 is write-only, every bank holds its own number at 4000, so that is read first. Internal RAM
; 04-10 (X, Y, K-N, 0C-0F, 10) is saved and restored; I, A, B are clobbered. After a kanji part 3600 is left at 01,
; the page in which bank 6 leaves it (KROM_FONT, B6:6A03).
        .cpu     sc61860
        .machine pc1403         ; the PC-1360 reads its tape format (CLOAD M)
        .entry   START          ; CALL &9007
ORIGIN  =       0x9000
BANKR   =       0x3400          ; system-ROM bank, write-only
BANKD   =       0x3600          ; kanji-ROM page (PC-1360K)

        .org    ORIGIN
PARAM:  .db     0x00,0x00       ; source
        .db     0xFF,0x9F       ; destination - 1 (buffer at A000)
        .db     0x20            ; pages
        .db     0xFF            ; bank (FF: none)
        .db     0xFF            ; kanji page (FF: not the kanji ROM)

START:  lidp    SAVE            ; internal RAM 04-10 out of the way (back at the end)
        lp      0x04
        lii     0x0C
        exwd
        lidp    PARAM           ; X := source, Y := destination - 1
        lp      0x04
        lii     0x03
        mvwd
        lidp    PARAM+4         ; L := pages; K := 00, 256 bytes a page
        ldd
        lp      0x09
        exam
        lia     0x00
        lp      0x08
        exam
        lia     0xFF            ; (0C) := FF: no bank switched
        lp      0x0C
        exam
        lidp    PARAM+5         ; bank switch if asked for
        ldd
        cpia    0xFF
        jrzp    NOBANK
        exab                    ; B := the bank
        lidp    0x4000          ; (0C) := the bank in use
        ldd
        lp      0x0C
        exam
        exab
        lidp    BANKR
        std
NOBANK: lij     0x01
        lidp    PARAM+6
        ldd
        cpia    0xFF
        jrnzp   KANJI

BYTE:   liq     0x04            ; BA := X
        lp      0x02
        mvb
        lp      0x10            ; (10) := (BA), one byte
        lii     0x00
        data
        lp      0x10            ; A := (10)
        ldm
        iys                     ; Y := Y + 1, (Y) := A
        ix                      ; X := X + 1
        deck
        jrnzm   BYTE            ; 256 bytes a page (K runs 00, FF ... 01)
        decl
        jrnzm   BYTE
        jrp     DONE

KANJI:  lidp    BANKD           ; the page
        std
        dx                      ; X := source - 1
KBYTE:  ix                      ; X := X + 1, DP := X
        ldpc                    ; A := (DP) of the kanji ROM
        iys                     ; Y := Y + 1, (Y) := A
        deck
        jrnzm   KBYTE
        decl
        jrnzm   KBYTE
        lia     0x01            ; page 1, as bank 6 leaves it
        lidp    BANKD
        std

DONE:   lp      0x0C            ; the bank back, if one was switched
        ldm
        cpia    0xFF
        jrzp    RESTORE
        lidp    BANKR
        std
RESTORE: lidp   SAVE            ; internal RAM 04-10 back
        lp      0x04
        lii     0x0C
        exwd
        lij     0x01            ; J = 01 for the PC-1360's CALL
        rtn

SAVE:   .ds     13              ; internal RAM 04-10 while the code runs
