; romsum.s -- checksums of one ROM part of a PC-1403H, PC-1401/1402 or PC-1421, so that a machine can be compared
; with known ROM images without dumping it.
;
; Assemble with the SC61 cross assembler: sc61 romsum.s /b   (as it stands: the PC-1403H build, load address 9000).
; Each machine's build has its own values of the four EQUs below; romsum-<model>.lst is its listing.
;
; For one part it computes
;   - the CRC-32 of the whole part (the zlib/PKZIP CRC: reflected polynomial EDB88320, start and final XOR
;     FFFFFFFF), the value MAME lists for the ROM file, and
;   - per 1 KB block a 16-bit sum: s1 := s1 + byte, s2 := s2 + s1, both mod 256, value s2*256 + s1. It only
;     shows where two parts differ; position-weighted, so moved bytes count too.
;
; The SC61860 has no XOR: x XOR y = (x OR y) - (x AND y). The CRC is table-driven, one table per byte of the
; 32-bit entries, built on the first call. Bytes are read 16 at a time with MVWP (DATA, opcode 35), the only
; instruction that reaches the internal ROM 0000-1FFF; for a PC-1403 bank the bank number goes to the latch 3C00
; first.
;
; Parameter block at ORIGIN (POKE it before CALL ORIGIN+7):
;   +0,1  start address of the part, low / high
;   +2    number of 1 KB blocks (1-255)
;   +3    bank to write to the latch 3C00 (PC-1403: 08-0B, PC-1460: 00-03), or FF for no bank switch
;   +4,5  result address - 1, low / high; the results are
;           +0..3   the CRC-32, high byte first
;           +4..    per block s2, s1
;   +6    A5 once the tables are built (00 in the program, so the first call builds them)
;
; Tables: Tk (k = 0..3) holds byte k of the table value of i at (TPAGE+k)*256 + i + k + 1, so T0 at TP:01-TP+1:00
; up to T3 at TP+3:04-TP+4:03, 1027 bytes in all. From X = TP:i, IXL reads T0[i]; each further "XH := XH + 1, IXL"
; reads the next table (see LOOKUP). SAVE takes internal RAM 08-29 (34 bytes), all the code uses.
;
; Returns with internal RAM 08-29 as it was and, if it switched a bank, with the latch as it read before (AND 0F,
; without the ACK bit): BASIC's CALL handler runs in a bank and expects it back. That is 0B on the PC-1403 and 03
; on the PC-1460, where writing 0B instead hangs the machine [HW:2026-12-05 PC-1460]. Clobbers I, J, A, B, X, Y.
;
; Internal RAM while running (saved and restored):
;   08 K    chunks of 16 bytes left in the block       0A M  buffer pointer (10-1F)
;   09 L    blocks left                                0B N  bit counter (table build)
;   10-1F   16 bytes read from the part
;   20-23   CRC, low byte first (table build: the value being built)
;   24, 25  s1, s2 (table build: 24 = i)
;   26      the latch value read before the bank switch, written back at the end; FF: no switch
;   27      scratch of the XOR
;   28, 29  address of the next 16 bytes

ORIGIN  EQU     $9000           ; PC-1403H build (make_romsum.py sets these per machine)
SAVE    EQU     $97C0
TPAGE   EQU     $98
PARAM   EQU     ORIGIN

        ORG     ORIGIN

        DB      $00,$00         ; start address
        DB      $08             ; blocks
        DB      $FF             ; bank (FF: none)
        DB      $00,$00         ; result address - 1
FLAG:   DB      $00             ; A5: tables built

START:  LIDP    SAVE            ; save internal RAM 08-29 (exchanged back at the end)
        LP      $08
        LII     $21
        EXWD
        LIDP    FLAG
        LDD
        CPIA    $A5
        JRZP    HAVETAB
        CALL    MKTAB
        LIDP    FLAG
        LIA     $A5
        STD

HAVETAB: LIDP   PARAM           ; (28,29) := start address
        LP      $28
        LII     $01
        MVWD
        LIDP    PARAM+2         ; L := blocks
        LDD
        LP      $09
        EXAM
        LIDP    PARAM+4         ; Y := result address - 1 + 4: the block sums follow the CRC
        LP      $06
        LII     $01
        MVWD
        LIA     $04
        LIB     $00
        LP      $06
        ADB
        LIDP    PARAM+3         ; bank switch if asked for
        LDD
        CPIA    $FF
        JRZP    NOBANK
        EXAB                    ; B := the bank
        LIDP    $3C00
        LDD                     ; A := the latch as it is (b7 = ACK)
        ANIA    $0F
        EXAB                    ; A := the bank, B := the old value
        STD                     ; switch
        EXAB                    ; A := the old value
NOBANK: LP      $26             ; (26) := the old value, or FF
        EXAM
        LP      $20             ; CRC := FFFFFFFF
        LII     $03
        LIA     $FF
        FILM

BLOCK:  LP      $24             ; s1 := s2 := 0
        LII     $01
        LIA     $00
        FILM
        LP      $08             ; K := 64 chunks of 16 bytes
        LIA     $40
        EXAM

CHUNK:  LIQ     $28             ; BA := address
        LP      $02
        LIJ     $01
        MVB
        LP      $10             ; (10..1F) := 16 bytes from (BA)
        LII     $0F
        DB      $35             ; MVWP / DATA
        LIA     $10             ; address := address + 16
        LIB     $00
        LP      $28
        ADB
        LP      $0A             ; M := 10, the first byte
        LIA     $10
        EXAM

BYTE:   LP      $0A             ; A := the byte at M
        LDM
        STP
        LDM
        LP      $24             ; s1 := s1 + byte
        ADM
                                ; (20) := (20) XOR byte: CRC byte 0 becomes the table index
        EXAB                    ; B := byte
        LP      $20
        LDM
        LP      $27             ; (27) := c0
        EXAM
        EXAB                    ; A := byte
        LP      $20
        ORMA                    ; c0 OR byte
        LP      $27
        ANMA                    ; c0 AND byte
        LDM
        LP      $20
        SBM                     ; (OR) - (AND) = XOR
        LP      $24             ; s2 := s2 + s1
        LDM
        LP      $25
        ADM
                                ; X := TP:i, i = (20)
        LP      $20
        LDM
        LP      $04
        EXAM
        LP      $05
        LIA     TPAGE
        EXAM
                                ; CRC := (CRC >> 8) XOR T[i]; each new byte k is old byte k+1 XOR Tk[i]
                                ; LOOKUP: IXL reads TP:i+1 (T0); XH+1 and IXL read TP+1:i+2 (T1), and so on.
                                ; X is 16 bits, so the carry of i+1 = 100 is no special case.
        IXL                     ; A := T0[i]
        EXAB                    ; (20) := (21) XOR A, (21) destroyed
        LP      $21
        LDM
        LP      $20
        EXAM
        EXAB
        ORMA
        LP      $21
        ANMA
        LDM
        LP      $20
        SBM
        LP      $05
        ADIM    $01
        IXL                     ; A := T1[i]
        EXAB                    ; (21) := (22) XOR A
        LP      $22
        LDM
        LP      $21
        EXAM
        EXAB
        ORMA
        LP      $22
        ANMA
        LDM
        LP      $21
        SBM
        LP      $05
        ADIM    $01
        IXL                     ; A := T2[i]
        EXAB                    ; (22) := (23) XOR A
        LP      $23
        LDM
        LP      $22
        EXAM
        EXAB
        ORMA
        LP      $23
        ANMA
        LDM
        LP      $22
        SBM
        LP      $05
        ADIM    $01
        IXL                     ; (23) := T3[i]
        LP      $23
        EXAM

        LP      $0A             ; next byte of the 16
        ADIM    $01
        CPIM    $20
        JPNZ    BYTE
        DECK                    ; next chunk
        JPNZ    CHUNK
        LP      $25             ; store s2, s1 of the block
        LDM
        IYS
        LP      $24
        LDM
        IYS
        DECL                    ; next block
        JPNZ    BLOCK

        LIDP    PARAM+4         ; Y := result address - 1
        LP      $06
        LII     $01
        MVWD
        LP      $23             ; store NOT CRC, high byte first
        CALL    NOTOUT
        LP      $22
        CALL    NOTOUT
        LP      $21
        CALL    NOTOUT
        LP      $20
        CALL    NOTOUT

        LP      $26             ; a bank was switched: the old latch value back for BASIC
        LDM
        CPIA    $FF
        JRZP    RESTORE
        LIDP    $3C00
        STD
RESTORE: LIDP   SAVE            ; internal RAM 08-29 back
        LP      $08
        LII     $21
        EXWD
        RTN

; NOTOUT: store FF - (P), which is (P) XOR FF, through Y. Clobbers A, B, (27).
NOTOUT: LDP                     ; B := P
        EXAB
        LIA     $FF
        LP      $27
        EXAM                    ; (27) := FF
        EXAB                    ; P := the byte's address again
        STP
        LDM
        LP      $27
        SBM                     ; (27) := FF - byte
        LDM
        IYS
        RTN

; MKTAB: the CRC-32 table, bitwise. For i = 0..255: v := i; 8 times: v := v >> 1, XOR EDB88320 if the bit shifted
; out was 1. Byte k of v goes to Tk[i], at the addresses LOOKUP reads. v in (20-23), i in (24), N counts bits.
MKTAB:  LP      $24
        LIA     $00
        EXAM
NEXTI:  LP      $20             ; v := i
        LII     $03
        LIA     $00
        FILM
        LP      $24
        LDM
        LP      $20
        EXAM
        LP      $0B             ; N := 8
        LIA     $08
        EXAM
BIT:    RC                      ; v := v >> 1, the low bit into C
        LP      $23
        LDM
        SR
        EXAM
        LP      $22
        LDM
        SR
        EXAM
        LP      $21
        LDM
        SR
        EXAM
        LP      $20
        LDM
        SR
        EXAM
        JRNCP   NOPOLY
        LP      $20             ; v := v XOR EDB88320, byte by byte: (v OR n) - (v AND n)
        LDM
        LP      $27
        EXAM
        LP      $20
        ORIM    $20
        LP      $27
        ANIM    $20
        LDM
        LP      $20
        SBM
        LP      $21
        LDM
        LP      $27
        EXAM
        LP      $21
        ORIM    $83
        LP      $27
        ANIM    $83
        LDM
        LP      $21
        SBM
        LP      $22
        LDM
        LP      $27
        EXAM
        LP      $22
        ORIM    $B8
        LP      $27
        ANIM    $B8
        LDM
        LP      $22
        SBM
        LP      $23
        LDM
        LP      $27
        EXAM
        LP      $23
        ORIM    $ED
        LP      $27
        ANIM    $ED
        LDM
        LP      $23
        SBM
NOPOLY: DECN
        JRNZM   BIT
                                ; Y := TP:i; IYS writes TP:i+1, then XH+1 and IYS TP+1:i+2 ... (as LOOKUP)
        LP      $24
        LDM
        LP      $06
        EXAM
        LP      $07
        LIA     TPAGE
        EXAM
        LP      $20
        LDM
        IYS
        LP      $07
        ADIM    $01
        LP      $21
        LDM
        IYS
        LP      $07
        ADIM    $01
        LP      $22
        LDM
        IYS
        LP      $07
        ADIM    $01
        LP      $23
        LDM
        IYS
        LP      $24             ; next i, until it wraps to 00
        ADIM    $01
        JPNZ    NEXTI
        RTN
