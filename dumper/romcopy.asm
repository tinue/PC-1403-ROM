; romcopy.asm -- copy a ROM region of the PC-1403H or PC-1460 (32 KB) into RAM, so that CSAVE M can save it to tape.
;
; Assemble: cuasm --raw romcopy.asm   (writes romcopy.bin, the plain bytes make_loader.py POKEs; load address 8400)
;           cuasm romcopy.asm         (writes romcopy.tap, the CSAVE M tape image for CLOAD M: `sde put romcopy.tap`;
;                                      `sde put romcopy.asm` assembles and sends it in one go)
;
; Reads every byte with MVWP (opcode 35, a.k.a. DATA), the only instruction that reaches the internal ROM 0000-1FFF;
; the ROM itself reads its constants this way (introm 0779: LIQ 04 / LP 02 / LIJ 01 / MVB / LII n / MVWP).
; For the banked ROM 4000-7FFF it first writes the bank number to the gate-array latch 3C00.
;
; 8400 lies above the BASIC program dumper.bas (which CLOAD puts at 8030), the buffer 8500-C4FF below the variables.
;
; Parameter block at PARAM = 8400 (POKE it before CALL &8406 = CALL 33798):
;   PARAM+0,1  source address, low / high
;   PARAM+2,3  destination address - 1, low / high
;   PARAM+4    number of 256-byte pages (00 = 256 pages)
;   PARAM+5    bank to select (PC-1403H: 08-0B, PC-1460: 00-03), or FF for no bank switch
; Returns with the latch as it read before (AND 0F, without the ACK bit 7): BASIC's CALL handler runs in a bank and
; expects it back, 0B on the PC-1403H and 03 on the PC-1460 (writing 0B there hangs the machine), and with internal
; RAM K (08) and L (09) restored. Clobbers I, J, A, B, X, Y and internal RAM 10 (BASIC restores X 10-17 itself).
        .cpu    sc61860
        .machine pc1403
        .entry  START           ; CALL &8406: metadata for sde's CALL hint
        .org    0x8400

PARAM:  .db     0x00,0x00       ; source
        .db     0xFF,0x84       ; destination - 1  (buffer starts at 8500)
        .db     0x20            ; pages
        .db     0xFF            ; bank (FF: none)

START:  lia     0x00            ; K := 0, old K -> A
        lp      0x08
        exam
        push                    ; save old K
        lidp    PARAM+4         ; L := pages, old L -> A
        ldd
        lp      0x09
        exam
        push                    ; save old L
        lidp    0x3C00          ; save the latch for the way back
        ldd
        ania    0x0F
        push
        lidp    PARAM           ; X := source, Y := destination - 1
        lp      0x04
        lii     0x03
        mvwd
        lidp    PARAM+5         ; bank switch if asked for
        ldd
        cpia    0xFF
        jrzp    PAGE
        lidp    0x3C00
        std

PAGE:
BYTE:   liq     0x04            ; BA := X (as the ROM does it)
        lp      0x02
        lij     0x01
        mvb
        lp      0x10            ; (10) := (BA), one byte
        lii     0x00
        data                    ; opcode 35 (MVWP)
        lp      0x10            ; A := (10)
        ldm
        iys                     ; Y := Y + 1, (Y) := A
        ix                      ; X := X + 1
        deck
        jrnzm   BYTE            ; 256 bytes per page (K runs 00, FF ... 01)
        decl
        jrnzm   PAGE

        pop                     ; the latch as it was, for BASIC
        lidp    0x3C00
        std
        pop                     ; restore L
        lp      0x09
        exam
        pop                     ; restore K
        lp      0x08
        exam
        rtn
