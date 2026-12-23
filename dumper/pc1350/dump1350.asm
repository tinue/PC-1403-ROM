; dump1350.asm -- copy the CPU ROM of the PC-1350 (0000-1FFF) to 3000-4FFF on a 16 KB card, so that CSAVE M can save it.
;
; Assemble: cuasm --raw dump1350.asm   (make_dump1350.py does it and puts the bytes into the POKE lines of dump1350.bas)
;
; Only DATA (opcode 35, also called MVWP) reads the CPU ROM; PEEK and CSAVE M do not. The BASIC ROM 8000-FFFF needs no
; copy: CSAVE M reads it where it is.
; Calls no ROM routine, so it does not depend on the ROM version. Returns with J = 01, as BASIC's CALL wants it.
; Changes I, A, B, X, Y and internal RAM 10; CALL restores X itself.
        .cpu    sc61860
        .machine pc1403
        .org    0x2F00

START:  lia     0x00            ; X := 0000, the source
        lp      0x05
        exam
        lp      0x04
        anim    0x00
        lia     0x2F            ; Y := 2FFF, destination - 1
        lp      0x07
        exam
        lia     0xFF
        lp      0x06
        exam

BYTE:   liq     0x04            ; BA := X
        lp      0x02
        lij     0x01
        mvb
        lp      0x10            ; (10) := (BA), one byte
        lii     0x00
        data
        lp      0x10            ; A := (10)
        ldm
        iys                     ; Y := Y + 1, (Y) := A
        ix                      ; X := X + 1
        lp      0x06            ; until Y = 4FFF
        cpim    0xFF
        jrnzm   BYTE
        lp      0x07
        cpim    0x4F
        jrnzm   BYTE
        rtn
