; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** UTILS.ASM ***

; ------ ROUTINES ------

; ---------------------------------------------------------------------------
; Reads keyboard and returns a code if one of the arrows or SPACE is pressed.
; OUTPUT:
;   A = KEY_XXX constant, or 0 if no relevant key is pressed
; MODIFIES:
;   AF, BC, HL
; ---------------------------------------------------------------------------

; ------ ROUTINES ------
Utils_ReadKeyboard:
    LD      A,(NEWKEY+8)

    BIT     5, A
    JR      Z, .KeyUp

    BIT     6, A
    JR      Z, .KeyDown

    BIT     4, A
    JR      Z, .KeyLeft

    BIT     7, A
    JR      Z, .KeyRight

    BIT     0, A
    JR      Z, .KeySpace

    LD      A,(NEWKEY+7)
    BIT     2,A                     ; ESC
    JR      Z,.KeyEsc         

    LD      (LastKbdKeyPressed), A
.KeyNone
    LD      A, KBD_KEY_NONE
    RET

.KeyUp:     
    LD      A, (LastKbdKeyPressed)
    CP      KBD_KEY_UP
    JR      Z, .KeyNone
    LD      A, KBD_KEY_UP
    LD      (LastKbdKeyPressed), A
    RET
.KeyDown:   
    LD      A, (LastKbdKeyPressed)
    CP      KBD_KEY_DOWN
    JR      Z, .KeyNone
    LD      A, KBD_KEY_DOWN
    LD      (LastKbdKeyPressed), A
    RET
.KeyLeft:
    LD      A, (LastKbdKeyPressed)
    CP      KBD_KEY_LEFT
    JR      Z, .KeyNone
    LD      A, KBD_KEY_LEFT
    LD      (LastKbdKeyPressed), A
    RET
.KeyRight:
    LD      A, (LastKbdKeyPressed)
    CP      KBD_KEY_RIGHT
    JR      Z, .KeyNone
    LD      A, KBD_KEY_RIGHT
    LD      (LastKbdKeyPressed), A
    RET
.KeySpace:
    LD      A, (LastKbdKeyPressed)
    CP      KBD_KEY_SPACE
    JR      Z, .KeyNone
    LD      A, KBD_KEY_SPACE
    LD      (LastKbdKeyPressed), A
    RET
.KeyEsc:
    LD      A, (LastKbdKeyPressed)
    CP      KBD_KEY_ESC
    JR      Z, .KeyNone
    LD      A, KBD_KEY_ESC
    LD      (LastKbdKeyPressed), A
    RET

;------------------------------------------------------------------------
; Choose random block
; INPUT: -
; OUTPUT:
;   A: Block ID (0..6)
; MODIFY: AF, BC
;------------------------------------------------------------------------
Utils_ChooseRandomBlock:
    LD      A, (Seed)
    ADD     A, 17
    LD      (Seed), A
.Loop:
    CP      7                           
    JR      C, .Done    
    SUB     7                    
    JR      .Loop       
.Done:
    LD      (NextBlock), A
    RET

;------------------------------------------------------------------------
; Fill wall area with current wall tile
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;-------------------------------------------------------------------------
Utils_FillWallArea:
    LD      A, (CurrentWallTile)
    LD      B, A
    LD      E, 0
    LD      D, 0
    XOR     A
.RowLoop:
    CP      24
    RET     Z
    PUSH    AF
    LD      D, A
    XOR     A
.ColLoop:
    CP      32
    JR      Z, .RowLoopContinue
    PUSH    AF
    LD      E, A
    LD      A, B
    CALL    VDP_PutChar
    POP     AF
    INC     A
    JR      .ColLoop
.RowLoopContinue:
    POP     AF
    INC     A
    JR      .RowLoop

; ------ CONSTANTS ------
KBD_KEY_NONE   EQU 0
KBD_KEY_UP     EQU 1
KBD_KEY_DOWN   EQU 2
KBD_KEY_LEFT   EQU 3
KBD_KEY_RIGHT  EQU 4
KBD_KEY_SPACE  EQU 5
KBD_KEY_ESC    EQU 6