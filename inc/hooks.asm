; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** HOOKS.ASM ***


;----------------------------------------------------------------------
; VBlank hook installation
; INPUT: -
; OUTPUT: -
; MODIFIES: A, DE, HL, BC
;----------------------------------------------------------------------
InstallVBlankHook:
    DI
    ; salva vecchio hook (5 byte!)
    LD  HL, HTIMI
    LD  DE, OldHook
    LD  BC, 5
    LDIR

    ; installa JP VBlankISR
    LD  A, 0C3h           ; JP opcode
    LD  (HTIMI), A
    LD  HL, VBlankISR
    LD  (HTIMI+1), HL
    XOR A                 ; facoltativo ma prudente: pulisci byte 3-4
    LD  (HTIMI+3), A
    LD  (HTIMI+4), A
    EI
    RET

;----------------------------------------------------------------------
; VBlank ISR
; INPUT: -
; OUTPUT: -
; MODIFIES: A, DE, HL, BC
;----------------------------------------------------------------------
VBlankISR:


    PUSH AF
    PUSH BC
    PUSH DE
    PUSH HL
    PUSH IX
    PUSH IY
    EX   AF,AF'
    EXX
    PUSH AF
    PUSH BC
    PUSH DE
    PUSH HL

    PUSH    AF

    LD      A, (FrameCounter)
    INC     A
    CP      51
    JR      NZ, .Continue
    LD      A, (SecondsCounter)
    INC     A
    CP      61
    JR      NZ, .NewMinute
    LD      A, (MinutesCounter)
    INC     A
    LD      (MinutesCounter), A
    XOR     A                            ; Reset the seconds counter
.NewMinute:
    LD      (SecondsCounter), A
    LD      A, 0                            ; Reset the frame counter
.Continue:
    LD      (FrameCounter), A
    LD      A,(BlockFrameCounter)
    INC     A
    CP      100
    JR      NZ, .Continue2
    XOR     A
.Continue2:
    LD      (BlockFrameCounter), A
    LD      A, (GameSessionActive)
    CP      0
    JR      NZ, .Done
    CALL    Sounds_PSG_Tick

.Done:
    POP     AF

    POP  HL
    POP  DE
    POP  BC
    POP  AF
    EXX
    EX   AF,AF'
    POP  IY
    POP  IX
    POP  HL
    POP  DE
    POP  BC
    POP  AF

    JP      OldHook    ; return to the original code (inside the BIOS)