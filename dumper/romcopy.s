; romcopy.s -- copy a ROM region of the PC-1403H or PC-1460 (32 KB) into RAM, so that CSAVE M can save it to tape.
;
; Assemble: ../disasm/tools/bin/sc61 romcopy.s /b   (writes romcopy.bin; load address 8400)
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

        ORG     $8400

PARAM:  DB      $00,$00         ; source
        DB      $FF,$84         ; destination - 1  (buffer starts at 8500)
        DB      $20             ; pages
        DB      $FF             ; bank (FF: none)

START:  LIA     $00             ; K := 0, old K -> A
        LP      $08
        EXAM
        PUSH                    ; save old K
        LIDP    PARAM+4         ; L := pages, old L -> A
        LDD
        LP      $09
        EXAM
        PUSH                    ; save old L
        LIDP    $3C00           ; save the latch for the way back
        LDD
        ANIA    $0F
        PUSH
        LIDP    PARAM           ; X := source, Y := destination - 1
        LP      $04
        LII     $03
        MVWD
        LIDP    PARAM+5         ; bank switch if asked for
        LDD
        CPIA    $FF
        JRZP    PAGE
        LIDP    $3C00
        STD

PAGE:
BYTE:   LIQ     $04             ; BA := X (as the ROM does it)
        LP      $02
        LIJ     $01
        MVB
        LP      $10             ; (10) := (BA), one byte
        LII     $00
        DB      $35             ; MVWP / DATA
        LP      $10             ; A := (10)
        LDM
        IYS                     ; Y := Y + 1, (Y) := A
        IX                      ; X := X + 1
        DECK
        JRNZM   BYTE            ; 256 bytes per page (K runs 00, FF ... 01)
        DECL
        JRNZM   PAGE

        POP                     ; the latch as it was, for BASIC
        LIDP    $3C00
        STD
        POP                     ; restore L
        LP      $09
        EXAM
        POP                     ; restore K
        LP      $08
        EXAM
        RTN
