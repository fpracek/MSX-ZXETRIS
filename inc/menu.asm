; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** MENU.ASM ***

; ------ ROUTINES ------

;------------------------------------------------------------------------
; Show menu
; INPUT: -
; OUTPUT: -
; MODIFY: A, DE, HL, BC
;-------------------------------------------------------------------------
Menu_Show:

    CALL    Sounds_PSG_StartMenuTune
    XOR     A
    LD      (GameSessionActive), A  ; Set game session to inactive
    ;   Init menu title matrix
    LD      HL, TITLE_MATRIX     
    LD      DE, TitleMatrix      
    LD      BC, 175              
    LDIR

    XOR     A
    LD      (PressSpaceToStartLabel), A
    LD      (BlinkingCounter), A

    CALL    VDP_ClearScreen

    LD      A, TILE_HORIZONTAL_WALL
    LD      (CurrentWallTile), A
    CALL    Utils_FillWallArea

    LD      A, 11
    LD      (SelectedOption), A
    CALL    FillOptionsArea
    CALL    UpdateOptions
    LD      HL, TEXT_COPYRIGHT
    LD      D, 22
    LD      E, 6
    CALL    VDP_PrintString

    XOR     A
    LD      (TitleTimer), A
.KeyboardLoop:
    LD      A, (TitleTimer)
    CP      250
    JR      NZ, .KeyboardLoopContinue
    LD      A, (BlinkingCounter)
    INC     A
    LD      (BlinkingCounter), A
    CP      5
    JP      NZ, .KeyboardLoopDrawTitle
    XOR     A
    LD      (BlinkingCounter), A
    LD      HL, TEXT_COMMANDS_SPACE_TO_START
    LD      A, (PressSpaceToStartLabel)
    CP      0
    JR      Z, .KeyboardLoopCopyrightEmpty
    LD      A, 0
    LD      (PressSpaceToStartLabel), A
    LD      HL, TEXT_COMMANDS_SPACE_TO_START_EMPTY
    JR      .KeyboardLoopCopyright
.KeyboardLoopCopyrightEmpty:
    LD      A, 1
    LD      (PressSpaceToStartLabel), A
.KeyboardLoopCopyright:
    LD      D, 19
    LD      E, 5
    CALL    VDP_PrintString
.KeyboardLoopDrawTitle:
    CALL    DrawMenuTitle
    XOR     A
    LD      (TitleTimer), A
.KeyboardLoopContinue:
    LD      A, (TitleTimer)
    INC     A
    LD      (TitleTimer), A
    CALL    Utils_ReadKeyboard
    CP      KBD_KEY_SPACE
    JP      Z, .Exit
    CP      KBD_KEY_LEFT
    JP      Z, .ChangeCurrentOptionValueLeft
    CP      KBD_KEY_DOWN
    JP      Z, .KeyboardChangeSelectedOptionDown
    CP      KBD_KEY_UP
    JP      Z, .KeyboardChangeSelectedOptionUp
    CP      KBD_KEY_RIGHT
    JP      Z, .ChangeCurrentOptionValueRight

    JR      .KeyboardLoop
.KeyboardChangeSelectedOptionDown:
    LD      A, (SelectedOption)
    INC     A
    INC     A
    CP      17
    JR      NZ, .KeyboardChangeSelectedOptionDownContinue
    LD      A, 11
.KeyboardChangeSelectedOptionDownContinue:
    LD      (SelectedOption), A
    CALL    UpdateOptions
    JP      .KeyboardLoop

.KeyboardChangeSelectedOptionUp:
    LD      A, (SelectedOption)
    DEC     A
    DEC     A
    CP      9
    JR      NZ, .KeyboardChangeSelectedOptionUpContinue
    LD      A, 15
.KeyboardChangeSelectedOptionUpContinue:
    LD      (SelectedOption), A
    CALL    UpdateOptions
    JP      .KeyboardLoop

.ChangeCurrentOptionValueLeft:
    LD      A, (SelectedOption)
    CP      11
    JR      Z, .ChangeCurrentOptionValueLeftLevel
    CP      13
    JR      Z, .ChangeCurrentOptionValueLeftCanGrow
    CP      15
    JR      Z, .ChangeCurrentOptionValueLeftOrientation
.ChangeCurrentOptionValueLeftLevel:
    LD      A, (SelectedLevel)
    DEC     A
    CP      0
    JP      Z, .KeyboardLoop
    LD      (SelectedLevel), A
    CALL    UpdateOptions
    JP      .KeyboardLoop

.ChangeCurrentOptionValueLeftCanGrow:
    XOR     A
    LD      (SelectedCanGrow), A
    CALL    UpdateOptions
    JP      .KeyboardLoop
.ChangeCurrentOptionValueLeftOrientation:
    LD      A, (SelectedOrientation)
    CP      0
    JP      Z, .KeyboardLoop
    DEC     A
    LD      (SelectedOrientation), A
    CALL    UpdateOptions
    JP      .KeyboardLoop




.ChangeCurrentOptionValueRight:
    LD      A, (SelectedOption)
    CP      11
    JR      Z, .ChangeCurrentOptionValueRightLevel
    CP      13
    JR      Z, .ChangeCurrentOptionValueRightCanGrow
    CP      15
    JR      Z, .ChangeCurrentOptionValueRightOrientation
.ChangeCurrentOptionValueRightLevel:
    LD      A, (SelectedLevel)
    INC     A
    CP      11
    JP      Z, .KeyboardLoop
    LD      (SelectedLevel), A
    CALL    UpdateOptions
    JP      .KeyboardLoop

.ChangeCurrentOptionValueRightCanGrow:
    LD      A, 1
    LD      (SelectedCanGrow), A
    CALL    UpdateOptions
    JP      .KeyboardLoop
.ChangeCurrentOptionValueRightOrientation:
    LD      A, (SelectedOrientation)
    INC     A
    CP      5
    JP      Z, .KeyboardLoop
    LD      (SelectedOrientation), A
    CALL    UpdateOptions
    JP      .KeyboardLoop



.Exit:
    XOR     A
    LD      (GameSessionActive), A
    CALL    Sounds_PSG_AllOff
    CALL    Sounds_PSG_HardMuteSafe
    RET

;----------------------------------------------------------------------
; Update options
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;----------------------------------------------------------------------
UpdateOptions:
    LD      D, 11
    LD      A, ' '
    LD      E, 5
    CALL    VDP_PutChar
    LD      D, 13
    LD      A, ' '
    LD      E, 5
    CALL    VDP_PutChar
    LD      D, 15
    LD      A, ' '
    LD      E, 5
    CALL    VDP_PutChar

    LD      D, 11
    LD      E, 23
    LD      HL, TILE_BLOCK_ROW_EMPTY
    CALL    VDP_PutChar
    LD      A, (SelectedLevel)
    LD      H, 0
    LD      L, A
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      D, 11
    LD      E, 24
    LD      A, (SelectedLevel)
    CP      10
    JR      NZ, .Continue0
    LD      E, 23
.Continue0:
    CALL    VDP_PrintString
    LD      D, 11
    LD      E, 26
    LD      A, TILE_HORIZONTAL_WALL
    CALL    VDP_PutChar
    LD      D, 11
    LD      E, 25
    LD      A, ' '
    CALL    VDP_PutChar
    LD      HL, TEXT_YES                ; Print selected level option
    LD      A, (SelectedCanGrow)
    CP      1
    JR      Z, .Continue1
    LD      HL, TEXT_NO
.Continue1:
    LD      D, 13
    LD      E, 22
    CALL    VDP_PrintString          ; Print selected "Can grow" option
    LD      A, (SelectedOrientation)
    CP      ORIENT_NORTH
    JR      Z, .ContinueNorth
    CP      ORIENT_SOUTH
    JR      Z, .ContinueSouth
    CP      ORIENT_EAST
    JR      Z, .ContinueEast
    CP      ORIENT_WEST
    JR      Z, .ContinueWest
    LD      HL, TEXT_CHAOS
    JR      .Continue2
.ContinueNorth:
    LD      HL, TEXT_NORTH
    JR      .Continue2
.ContinueSouth:
    LD      HL, TEXT_SOUTH
    JR      .Continue2
.ContinueEast:
    LD      HL, TEXT_EAST
    JR      .Continue2
.ContinueWest:
    LD      HL, TEXT_WEST
    JR      .Continue2
.Continue2:
    LD      D, 15
    LD      E, 20
    CALL    VDP_PrintString        ; Print selected orientation option

    LD      A, (SelectedOption)
    LD      D, A
    LD      A, '*'
    LD      E, 5
    CALL    VDP_PutChar
    RET

;------------------------------------------------------------------------
; Fill options area 
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;-------------------------------------------------------------------------
FillOptionsArea:
    LD      E, 0
    LD      D, 0
    LD      A, 10
.RowLoop:
    CP      17
    JP      Z, .Continue
    PUSH    AF
    LD      D, A
    LD      A, 5
.ColLoop:
    CP      26
    JR      Z, .RowLoopContinue
    PUSH    AF
    LD      E, A
    LD      A, TILE_BLOCK_ROW_EMPTY
    CALL    VDP_PutChar
    POP     AF
    INC     A
    JR      .ColLoop
.RowLoopContinue:
    POP     AF
    INC     A
    JR      .RowLoop
.Continue:
    LD      HL, TEXT_START_LEVEL
    LD      D, 11
    LD      E, 6
    CALL    VDP_PrintString

    LD      HL, TEXT_LEVEL_GROWING
    LD      D, 13
    LD      E, 6
    CALL    VDP_PrintString

    LD      HL, TEXT_ORIENTATION
    LD      D, 15
    LD      E, 6
    CALL    VDP_PrintString

    RET

;------------------------------------------------------------------------
; Draw menu title
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;------------------------------------------------------------------------
DrawMenuTitle:
    CALL    RandomizeMatrixBlocks
    LD      HL, TitleMatrix  
    LD      D, 1                       ; Row 1

NextRow:
    LD      E, 3                       ; Column 3

NextColumn:
    LD      A, (HL)                    ; Get the current title matrix byte
    CP      0
    JR      Z, SkipSet                 ; If zero, skip printing character

    CALL    VDP_PutChar                ; Print the character

SkipSet:
    INC     HL                         ; Prossimo byte
    INC     E                          ; Prossima colonna
    LD      A, E
    CP      28
    JR      NZ, NextColumn             ; Continua finché E < 25

    INC     D                          ; Riga successiva
    LD      A, D
    CP      8
    JR      NZ, NextRow                ; Continua finché D < 7
    RET
;----------

;--------------------------------------------------
; Randomize matrix blocks
; INPUT: -
; OUTPUT: -
; MODIFY: HL, AF, BC
;--------------------------------------------------
RandomizeMatrixBlocks:
    LD   HL, TitleMatrix       ; Start matrix poin
    LD   BC, 175                ; Byte counter

.NextByte:
    LD   A, (HL)                ; Current value
    OR   A
    JR   Z, .SkipReplace        ; Skip if zero

    CALL Utils_ChooseRandomBlock      ; A = 0-6
    LD   E, A
    LD   D, 0
    LD   IX, TITLE_COLORS_TABLE
    ADD  IX, DE
    LD   A, (IX)                ; A = attributo colore
    LD   (HL), A                ; Save color into title matrix

.SkipReplace:
    INC  HL                     ; Next byte
    DEC  BC
    LD   A, B
    OR   C
    JP   NZ, .NextByte          ; Continue if BC != 0

    RET


; ------ CONSTANTS ------
TITLE_COLORS_TABLE:
    DEFB TILE_BLOCK_BLUE
    DEFB TILE_BLOCK_YELLOW
    DEFB TILE_BLOCK_CYAN
    DEFB TILE_BLOCK_GREEN
    DEFB TILE_BLOCK_RED
    DEFB TILE_BLOCK_MAGENTA
    DEFB TILE_BLOCK_WHITE
TEXT_START_LEVEL:
    DB "START LEVEL",0
TEXT_ORIENTATION:
    DB "DIRECTION",0
TEXT_LEVEL_GROWING:
    DB "LEVEL GROWING",0
TEXT_YES:
    DB "YES",0
TEXT_NO:
    DB " NO",0
TEXT_NORTH:
    DB "NORTH",0
TEXT_SOUTH:
    DB "SOUTH",0
TEXT_EAST:
    DB " EAST",0
TEXT_WEST:
    DB " WEST",0
TEXT_CHAOS:
     DB "CHAOS",0
TEXT_COPYRIGHT:
    DB "2025  FAUSTO PRACEK",0
TEXT_COMMANDS:
    DB "4=LEFT  5=ROTATE  6=RIGHT",0
TEXT_COMMANDS_SPACE:
    DB "SPACE=PULL DOWN",0
TEXT_COMMANDS_SPACE_TO_START:
    DB "PRESS SPACE  TO START",0
TEXT_COMMANDS_SPACE_TO_START_EMPTY:
    DB "                     ",0
TITLE_MATRIX:
    DEFB 255, 255, 255, 0,   255, 0,   255, 0,   255, 255, 255, 0,   255, 255, 255, 0,   255, 255, 255, 0,   255, 0,   255, 255, 255
    DEFB   0,   0, 255, 0,   255, 0,   255, 0,   255,   0,   0,   0,     0, 255,   0,   0,   255,   0,   255,   0,   255,   0,   255,   0,   0
    DEFB   0,   0, 255, 0,   255, 0,   255, 0,   255,   0,   0,   0,     0, 255,   0,   0,   255,   0,   255,   0,   255,   0,   255,   0,   0
    DEFB   0, 255,   0,   0,   0, 255,   0,   0,   255, 255,   0,   0,     0, 255,   0,   0,   255, 255, 255,   0,   255,   0,   0,   255,   0
    DEFB 255,   0,   0,   0, 255,   0, 255,   0,   255,   0,   0,   0,     0, 255,   0,   0,   255, 255,   0,   0,   255,   0,   0,   0, 255
    DEFB 255,   0,   0,   0, 255,   0, 255,   0,   255,   0,   0,   0,     0, 255,   0,   0,   255,   0,   255,   0,   255,   0,   0,   0, 255
    DEFB 255, 255, 255, 0,   255, 0,   255, 0,   255, 255, 255, 0,     0, 255,   0,   0,   255,   0,   255,   0,   255,   0,   255, 255, 255
