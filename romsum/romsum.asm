; romsum.asm -- checksums of one ROM part of a PC-1403/1403H, PC-1460, PC-1401/1402, PC-1421, PC-1261/1262, PC-1350 or
; PC-1360, so that a machine can be compared with known ROM images without dumping it.
;
; Assemble with cuasm: cuasm --raw romsum.asm   (as it stands: the PC-1403H build, load address 9000; romsum.bin).
; cuasm romsum.asm writes romsum.tap instead, the code alone as a CSAVE M tape image (CLOAD M, `sde put`); the
; programs that use it are the BASIC ones, romsum-<model>.tap, which POKE the code themselves.
; Each machine's build sets ORIGIN, SAVE, TPAGE, BANKREG, BANKRD and PC1360 below with -D (make_romsum.py);
; romsum-<model>.lst is its listing.
;
; For one part it computes
;   - the CRC-32 of the whole part (the zlib/PKZIP CRC: reflected polynomial EDB88320, start and final XOR
;     FFFFFFFF), the value MAME lists for the ROM file, and
;   - per 1 KB block a 16-bit sum: s1 := s1 + byte, s2 := s2 + s1, both mod 256, value s2*256 + s1. It only
;     shows where two parts differ; position-weighted, so moved bytes count too.
;
; The SC61860 has no XOR: x XOR y = (x OR y) - (x AND y). The CRC is table-driven, one table per byte of the
; 32-bit entries, built on the first call. Bytes are read 16 at a time with MVWP (DATA, opcode 35), the only
; instruction that reaches the internal ROM 0000-1FFF; for a bank the bank number goes to the bank register
; BANKREG first: the latch 3C00 on the PC-1403 and PC-1460, "BANK R" 3400 on the PC-1360.
;
; Parameter block at ORIGIN (POKE it before CALL ORIGIN+7):
;   +0,1  start address of the part, low / high
;   +2    number of 1 KB blocks (1-255)
;   +3    bank to write to BANKREG (PC-1403: 08-0B, PC-1460: 00-03, PC-1360: 00-07), or FF for no bank switch
;   +4,5  result address - 1, low / high; the results are
;           +0..3   the CRC-32, high byte first
;           +4..    per block s2, s1
;   +6    A5 once the tables are built (00 in the program, so the first call builds them)
;
; Tables: Tk (k = 0..3) holds byte k of the table value of i at (TPAGE+k)*256 + i + k + 1, so T0 at TP:01-TP+1:00
; up to T3 at TP+3:04-TP+4:03, 1027 bytes in all. From X = TP:i, IXL reads T0[i]; each further "XH := XH + 1, IXL"
; reads the next table (see LOOKUP). SAVE takes internal RAM 08-29 (34 bytes), all the code uses; in the PC-1360
; build 04-29 (38 bytes), X and Y too.
;
; Returns with internal RAM 08-29 as it was and, if it switched a bank, with the bank as it was before: BASIC's CALL
; handler runs in a bank and expects it back. BANKRD tells which: on the PC-1403 and PC-1460 the latch 3C00 itself
; (AND 0F, without the ACK bit), 0B on the PC-1403 and 03 on the PC-1460, where writing 0B instead hangs the machine
; [HW:2026-12-05 PC-1460]. The PC-1360's 3400 is write-only; every bank holds its own number at 4000, so BANKRD =
; 4000 reads it (0 in a CALL). Clobbers I, J, A, B, X, Y.
; The PC-1360 build (PC1360 = 1) also returns J = 01, which the PC-1360's CALL wants back, and keeps X and Y: its
; CALL with logical addresses does not reload X (ROM listing, B0:7B00). The other builds leave these out, so their
; code stays the one tried on the machines (and the PC-1421's still fits above its program).
;
; Internal RAM while running (saved and restored):
;   08 K    chunks of 16 bytes left in the block       0A M  buffer pointer (10-1F)
;   09 L    blocks left                                0B N  bit counter (table build)
;   10-1F   16 bytes read from the part
;   20-23   CRC, low byte first (table build: the value being built)
;   24, 25  s1, s2 (table build: 24 = i)
;   26      the bank read before the bank switch, written back at the end; FF: no switch
;   27      scratch of the XOR
;   28, 29  address of the next 16 bytes
        .cpu     sc61860
        .machine pc1403
        .entry   START          ; CALL ORIGIN+7: metadata for sde's CALL hint
ORIGIN  ?=    0x9000            ; PC-1403H build (make_romsum.py sets these per machine)
SAVE    ?=    0x97C0
TPAGE   ?=    0x98
BANKREG ?=    0x3C00            ; bank register (PC-1360: 3400)
BANKRD  ?=    0x3C00            ; where the current bank is read (PC-1360: 4000)
PC1360  ?=    0                 ; 1: J = 01 at the end, X and Y kept
PARAM   =     ORIGIN

        .org    ORIGIN

        .db     0x00,0x00       ; start address
        .db     0x08            ; blocks
        .db     0xFF            ; bank (FF: none)
        .db     0x00,0x00       ; result address - 1
FLAG:   .db     0x00            ; A5: tables built

START:  lidp    SAVE            ; save internal RAM 08-29, or 04-29 (exchanged back at the end)
        .if     PC1360
        lp      0x04
        lii     0x25
        .else
        lp      0x08
        lii     0x21
        .endif
        exwd
        lidp    FLAG
        ldd
        cpia    0xA5
        jrzp    HAVETAB
        call    MKTAB
        lidp    FLAG
        lia     0xA5
        std

HAVETAB: lidp   PARAM           ; (28,29) := start address
        lp      0x28
        lii     0x01
        mvwd
        lidp    PARAM+2         ; L := blocks
        ldd
        lp      0x09
        exam
        lidp    PARAM+4         ; Y := result address - 1 + 4: the block sums follow the CRC
        lp      0x06
        lii     0x01
        mvwd
        lia     0x04
        lib     0x00
        lp      0x06
        adb
        lidp    PARAM+3         ; bank switch if asked for
        ldd
        cpia    0xFF
        jrzp    NOBANK
        exab                    ; B := the bank
        lidp    BANKRD
        ldd                     ; A := the bank as it is (3C00: b7 = ACK)
        ania    0x0F
        exab                    ; A := the bank, B := the old value
        .if     BANKREG != BANKRD
        lidp    BANKREG
        .endif
        std                     ; switch
        exab                    ; A := the old value
NOBANK: lp      0x26            ; (26) := the old value, or FF
        exam
        lp      0x20            ; CRC := FFFFFFFF
        lii     0x03
        lia     0xFF
        film

BLOCK:  lp      0x24            ; s1 := s2 := 0
        lii     0x01
        lia     0x00
        film
        lp      0x08            ; K := 64 chunks of 16 bytes
        lia     0x40
        exam

CHUNK:  liq     0x28            ; BA := address
        lp      0x02
        lij     0x01
        mvb
        lp      0x10            ; (10..1F) := 16 bytes from (BA)
        lii     0x0F
        .db     0x35            ; MVWP / DATA
        lia     0x10            ; address := address + 16
        lib     0x00
        lp      0x28
        adb
        lp      0x0A            ; M := 10, the first byte
        lia     0x10
        exam

BYTE:   lp      0x0A            ; A := the byte at M
        ldm
        stp
        ldm
        lp      0x24            ; s1 := s1 + byte
        adm
                                ; (20) := (20) XOR byte: CRC byte 0 becomes the table index
        exab                    ; B := byte
        lp      0x20
        ldm
        lp      0x27            ; (27) := c0
        exam
        exab                    ; A := byte
        lp      0x20
        orma                    ; c0 OR byte
        lp      0x27
        anma                    ; c0 AND byte
        ldm
        lp      0x20
        sbm                     ; (OR) - (AND) = XOR
        lp      0x24            ; s2 := s2 + s1
        ldm
        lp      0x25
        adm
                                ; X := TP:i, i = (20)
        lp      0x20
        ldm
        lp      0x04
        exam
        lp      0x05
        lia     TPAGE
        exam
                                ; CRC := (CRC >> 8) XOR T[i]; each new byte k is old byte k+1 XOR Tk[i]
                                ; LOOKUP: IXL reads TP:i+1 (T0); XH+1 and IXL read TP+1:i+2 (T1), and so on.
                                ; X is 16 bits, so the carry of i+1 = 100 is no special case.
        ixl                     ; A := T0[i]
        exab                    ; (20) := (21) XOR A, (21) destroyed
        lp      0x21
        ldm
        lp      0x20
        exam
        exab
        orma
        lp      0x21
        anma
        ldm
        lp      0x20
        sbm
        lp      0x05
        adim    0x01
        ixl                     ; A := T1[i]
        exab                    ; (21) := (22) XOR A
        lp      0x22
        ldm
        lp      0x21
        exam
        exab
        orma
        lp      0x22
        anma
        ldm
        lp      0x21
        sbm
        lp      0x05
        adim    0x01
        ixl                     ; A := T2[i]
        exab                    ; (22) := (23) XOR A
        lp      0x23
        ldm
        lp      0x22
        exam
        exab
        orma
        lp      0x23
        anma
        ldm
        lp      0x22
        sbm
        lp      0x05
        adim    0x01
        ixl                     ; (23) := T3[i]
        lp      0x23
        exam

        lp      0x0A            ; next byte of the 16
        adim    0x01
        cpim    0x20
        jpnz    BYTE
        deck                    ; next chunk
        jpnz    CHUNK
        lp      0x25            ; store s2, s1 of the block
        ldm
        iys
        lp      0x24
        ldm
        iys
        decl                    ; next block
        jpnz    BLOCK

        lidp    PARAM+4         ; Y := result address - 1
        lp      0x06
        lii     0x01
        mvwd
        lp      0x23            ; store NOT CRC, high byte first
        call    NOTOUT
        lp      0x22
        call    NOTOUT
        lp      0x21
        call    NOTOUT
        lp      0x20
        call    NOTOUT

        lp      0x26            ; a bank was switched: the old bank back for BASIC
        ldm
        cpia    0xFF
        jrzp    RESTORE
        lidp    BANKREG
        std
RESTORE: lidp   SAVE            ; internal RAM 08-29, or 04-29, back
        .if     PC1360
        lp      0x04
        lii     0x25
        exwd
        lij     0x01            ; J = 01 for the PC-1360's CALL
        .else
        lp      0x08
        lii     0x21
        exwd
        .endif
        rtn

; NOTOUT: store FF - (P), which is (P) XOR FF, through Y. Clobbers A, B, (27).
NOTOUT: ldp                     ; B := P
        exab
        lia     0xFF
        lp      0x27
        exam                    ; (27) := FF
        exab                    ; P := the byte's address again
        stp
        ldm
        lp      0x27
        sbm                     ; (27) := FF - byte
        ldm
        iys
        rtn

; MKTAB: the CRC-32 table, bitwise. For i = 0..255: v := i; 8 times: v := v >> 1, XOR EDB88320 if the bit shifted
; out was 1. Byte k of v goes to Tk[i], at the addresses LOOKUP reads. v in (20-23), i in (24), N counts bits.
MKTAB:  lp      0x24
        lia     0x00
        exam
NEXTI:  lp      0x20            ; v := i
        lii     0x03
        lia     0x00
        film
        lp      0x24
        ldm
        lp      0x20
        exam
        lp      0x0B            ; N := 8
        lia     0x08
        exam
BIT:    rc                      ; v := v >> 1, the low bit into C
        lp      0x23
        ldm
        sr
        exam
        lp      0x22
        ldm
        sr
        exam
        lp      0x21
        ldm
        sr
        exam
        lp      0x20
        ldm
        sr
        exam
        jrncp   NOPOLY
        lp      0x20            ; v := v XOR EDB88320, byte by byte: (v OR n) - (v AND n)
        ldm
        lp      0x27
        exam
        lp      0x20
        orim    0x20
        lp      0x27
        anim    0x20
        ldm
        lp      0x20
        sbm
        lp      0x21
        ldm
        lp      0x27
        exam
        lp      0x21
        orim    0x83
        lp      0x27
        anim    0x83
        ldm
        lp      0x21
        sbm
        lp      0x22
        ldm
        lp      0x27
        exam
        lp      0x22
        orim    0xB8
        lp      0x27
        anim    0xB8
        ldm
        lp      0x22
        sbm
        lp      0x23
        ldm
        lp      0x27
        exam
        lp      0x23
        orim    0xED
        lp      0x27
        anim    0xED
        ldm
        lp      0x23
        sbm
NOPOLY: decn
        jrnzm   BIT
                                ; Y := TP:i; IYS writes TP:i+1, then XH+1 and IYS TP+1:i+2 ... (as LOOKUP)
        lp      0x24
        ldm
        lp      0x06
        exam
        lp      0x07
        lia     TPAGE
        exam
        lp      0x20
        ldm
        iys
        lp      0x07
        adim    0x01
        lp      0x21
        ldm
        iys
        lp      0x07
        adim    0x01
        lp      0x22
        ldm
        iys
        lp      0x07
        adim    0x01
        lp      0x23
        ldm
        iys
        lp      0x24            ; next i, until it wraps to 00
        adim    0x01
        jpnz    NEXTI
        rtn
