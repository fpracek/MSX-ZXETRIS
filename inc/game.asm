; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** GAME.ASM ***

; ------ ROUTINES ------

Game_Interaction:
    CALL    Utils_ReadKeyboard
    CP      KBD_KEY_ESC
    JP      Z, .Pause
    CP      KBD_KEY_DOWN
    JP      Z, .MoveBlockToBottom
    CP      KBD_KEY_SPACE
    JP      Z, .BlockRotation
    CP      KBD_KEY_LEFT
    JP      Z, .MoveBlockLeft
    CP      KBD_KEY_UP
    JP      Z, .BlockRotation
    CP      KBD_KEY_RIGHT
    JP      Z, .MoveBlockRight
    CP      0
    JR      Z, .MoveDown
    JR      .Done
.Ok:
    LD      A, (SavedY)
    LD      D, A
    LD      A, (SavedX)           ; Increment the Y position
    LD      E, A           ; Get the X position
    CALL    Game_PlaceBlock
    
    JR      .Done
.MoveDown:
    XOR     A
    LD      (BlockLeftMoving), A

    LD  A,(Level)        ; Level da 1 a 10
    DEC A                ; → 0–9 (indice)
    LD  HL,LEVEL_DELAYS
    LD  B,0
    LD  C,A
    ADD HL,BC
    LD  A,(HL)           ; A = ritardo in frame

    LD  B,A              ; Salva A in B
    LD  A,(BlockFrameCounter) ; 0–99
    CP  B
    JR  C,.Done       ; Se A < B → salta

    CALL    MoveBlockDown

.Done:
    CALL    Game_PrintMatrix             
    RET

.Pause:
    LD     E, 11
    LD     D, 11
    LD     HL, TEXT_GAME_OVER_1
    CALL   VDP_PrintString
    LD     E, 11
    LD     D, 12
    LD     HL, TEXT_PAUSE
    CALL   VDP_PrintString
    LD     E, 11
    LD     D, 13
    LD     HL, TEXT_GAME_OVER_1
    CALL   VDP_PrintString
.PauseLoop:
    HALT
    CALL    Utils_ReadKeyboard
    CP      KBD_KEY_ESC
    JP      Z, .PauseDone
    JR      .PauseLoop
.PauseDone:
    LD      A, 1
    LD      (ForcePrintMatrixRepaintAll), A
    CALL    Game_PrintMatrix
    JP      Game_Interaction


.MoveBlockRight:
    LD      A, (CurrentMatrixOrientation)
    CP      ORIENT_WEST
    JP      Z, .MoveBlockRightContinue
    CP      ORIENT_NORTH
    JP      Z, .MoveBlockRightContinue
    JP      .MoveBlockLeftContinue
.MoveBlockRightContinue:
    CALL    BakcupMatrix
    LD      A, 2
    LD      (BlockLeftMoving), A
    CALL    RemoveCurrentBlock
    LD      A, (SavedY)
    LD      D, A
    LD      A, (SavedX)           ; Increment the Y position
    LD      E, A           ; Get the X position
    CALL    Game_UpdateCurrentBlockTable
    CALL    CheckBlocksCollision
    CP      0
    JP      Z, .MoveBlockRightContinueEnd
    CALL    RestoreMatrix
    JP      .MoveDown
.MoveBlockRightContinueEnd:
    XOR     A
    LD      (BlockLeftMoving), A
    LD      A, (CurrentBlock)
    LD      B, A
    LD      A, (CurrentBlockRotation) ; A = rotazione (0..3)
    LD      L, B                       ; L = ID salvato prima
    SLA     L
    SLA     L                          ; L = ID*4
    ADD     A, L                       ; A = (ID*4) + rot
    LD      L, A
    LD      H, 0
    LD      DE, BLOCKS_WIDTH
    ADD     HL, DE                      ; HL => DW con l'indirizzo giusto
    LD      B, (HL)                     ; Current block width
    LD      A, (SavedX)
    ADD     B
    CP      10
    JP      Z, .Ok
    LD      A, (SavedX)
    INC     A
    LD      (SavedX), A
    JP      .Ok





.MoveBlockLeft:
    LD      A, (CurrentMatrixOrientation)
    CP      ORIENT_WEST
    JP      Z, .MoveBlockLeftContinue
    CP      ORIENT_NORTH
    JP      Z, .MoveBlockLeftContinue
    JP      .MoveBlockRightContinue
.MoveBlockLeftContinue:
    CALL    BakcupMatrix
    LD      A, 1
    LD      (BlockLeftMoving), A
    CALL    RemoveCurrentBlock
    LD      A, (SavedX)
    CP      0
    JP      Z, .Ok
    DEC     A
    LD      E, A
    LD      A, (SavedY)
    LD      D, A
    CALL    Game_UpdateCurrentBlockTable
    LD      A, (SavedX)
    INC     A
    LD      (SavedX), A
    CALL    CheckBlocksCollision
    CP      0
    JP      Z, .MoveBlockLeftContinueEnd
    CALL    RestoreMatrix
    JP      .MoveDown
.MoveBlockLeftContinueEnd:

    XOR     A
    LD      (BlockLeftMoving), A
    LD      A, (SavedX)
    DEC     A
    LD      (SavedX), A
    JP      .Ok









.BlockRotation:
    CALL    RemoveCurrentBlock
    LD      A, (SavedX)
    ;CP      0
    ;JP      Z, M2RoutineKeyOk
    LD      E, A
    LD      A, (SavedY)
    LD      D, A
    CALL    Game_UpdateCurrentBlockTable
    CALL    CheckBlocksCollision
    CP      1
    JP      Z, .MoveDown
    LD      A,  (CurrentBlockRotation)
    INC     A
    CP      4
    JR      NZ, .BlockRotationContinue
    LD      A, 0
.BlockRotationContinue:
    
    LD      D, A
    LD      A, (SavedX)
    CP      7
    JP      NC, .BlockRotationIBlock
    CP      8
    JP      C, .BlockRotationContinueEnd
.BlockRotationContinue1:
    PUSH    DE
    LD      A, (CurrentBlock)
    LD      B, A

    LD      A, D

    LD      L, B                       ; L = ID salvato prima
    SLA     L
    SLA     L                          ; L = ID*4
    ADD     A, L                       ; A = (ID*4) + rot
    LD      L, A
    LD      H, 0
    LD      DE, BLOCKS_WIDTH
    ADD     HL, DE                      ; HL => DW con l'indirizzo giusto
    LD      B, (HL)                     ; Current block width
    LD      A, (SavedX)
    ADD     B
    POP     DE
    CP      13
    JR      C, .BlockRotationContinue2
    CP      12
    JR      C, .BlockRotationContinue2
    CP      12
    JP      NC, .Ok
.BlockRotationContinue2:
    LD      A, 10
    SUB     B
    LD      (SavedX), A
.BlockRotationContinueEnd:
    LD      A, (CurrentBlockRotation)
    LD      E, A
    LD      A, D
    LD      (CurrentBlockRotation), A
    PUSH    DE
    LD      A, (SavedX)
    LD      E, A
    LD      A, (SavedY)
    LD      D, A
    LD      HL, BLOCK_3x3
    LD      (CurrentBlockTable), HL
    LD      A, (CurrentBlock)
    CP      BLOCK_I
    JR      NZ, .BlockRotationContinueEnd1
    LD      HL, BLOCK_4x4
    LD      (CurrentBlockTable), HL
.BlockRotationContinueEnd1:

    CALL    CheckBlocksCollision
    POP     DE
    CP      1
    JP      NZ, .Ok
    LD      A, E
    LD      (CurrentBlockRotation), A
    JP      .Ok
.BlockRotationIBlock:
    LD      A, (CurrentBlock)
    CP      BLOCK_I
    JR      NZ, .BlockRotationContinue1
    LD      A, D
    CP      2
    JP      Z, .BlockRotationContinue1
    CP      4
    JP      Z, .BlockRotationContinue1
    LD      A, (SavedX)
    CP      7
    JP      C, .BlockRotationContinue1
    LD      A, 6
    LD      (SavedX), A
    JP      .BlockRotationContinue1

.MoveBlockToBottom:
    LD      A, 1
    LD      (MoveToBottomInAction), A
    LD      A, (SavedY)
.MoveBlockToBottomLoop:
    CP      19
    JP      Z, .MoveBlockToBottomLoopEnd
    PUSH    AF
    CALL    MoveBlockDown
    POP     AF
    INC     A
    JP      .MoveBlockToBottomLoop
.MoveBlockToBottomLoopEnd:
    LD      A, 1 ; Force all matrix repaint
    LD      (ForcePrintMatrixRepaintAll), A
    JP      .Done


;----------------------------------------------------------------------
; Backup game matrix
;  INPUT: -
;  OUTPUT: -
;  MODIFY: AF, BC, DE, HL
;----------------------------------------------------------------------
BakcupMatrix:
    LD      HL, Matrix
    LD      DE, TempMatrix
    LD      BC, 200
    LDIR
    RET
;----------------------------------------------------------------------
; Restore game matrix
;  INPUT: -
;  OUTPUT: -
;  MODIFY: AF, BC, DE, HL
;----------------------------------------------------------------------
RestoreMatrix:
    LD      HL, TempMatrix
    LD      DE, Matrix
    LD      BC, 200
    LDIR
    RET

;----------------------------------------------------------------------
;  Print matrix
;  INPUT: 
;    A: 250 Refresh all matrix
;  OUTPUT: -
;  MODIFY: AF, BC, DE, HL
;----------------------------------------------------------------------
Game_PrintMatrix:
    LD      A, (ForcePrintMatrixRepaintAll)
    CP      1
    JR      NZ, .SetLimits
    LD      A, 0
    LD      (ForcePrintMatrixRepaintAll), A
    LD      A, 20
    LD      (PrintMatrixMaxRow), A
    LD      B, 0
    JR      .Continue2
.SetLimits:
    

    LD      A, (SavedY)
    CP      0
    JR      Z, .Continue
    DEC     A
.Continue:
    LD      B, A           ; C = column (0..9)
    INC     A
    INC     A
    INC     A
    INC     A
    INC     A
    LD      (PrintMatrixMaxRow), A
    CP      21
    JR      C, .Continue2
    LD      A, 20
    LD      (PrintMatrixMaxRow), A
.Continue2:
    LD      A, (CurrentMatrixOrientation)
    CP      ORIENT_NORTH
    JP      Z, PrintMatrixNorth
    CP      ORIENT_SOUTH
    JP      Z, PrintMatrixSouth
    CP      ORIENT_EAST
    JP      Z, PrintMatrixEast
    CP      ORIENT_WEST
    JP      Z, PrintMatrixWest
    RET
;----------------------------------------------------------------------
;  Print Matrix (North orientation)
;  - Shows the matrix as is (20 rows, 10 columns).
;  - We center it: offset row = 2, offset col = 11.
;  - For each (r,c), we read matrix[r*10 + c].
;    Then we print at (2 + r, 11 + c).
;----------------------------------------------------------------------
PrintMatrixNorth:
    DI
    ;LD      B, 0           ; B = row (0..19)
.RowLoop:
    LD      C, 0           ; C = column (0..9)
.ColLoop:
    ; Calculate address = Matrix + (B*10 + C)
    PUSH    BC
    LD      A, B
    LD      H, 0
    LD      L, A
    LD      DE, 10
    CALL    Math_MultiplyHLbyDE     ; HL = B*10
    LD      A, C
    LD      E, A
    LD      D, 0
    ADD     HL, DE             ; HL = B*10 + C
    LD      DE, Matrix          ; <-- Load base address of Matrix in DE
    ADD     HL, DE              ; HL = Matrix + (B*10 + C)
    POP     BC

    ;LD      A, (HL)             ; A = cell value (0..8)

    ; Calculate screen row/column
    ; Row (D) = 2 + B
    LD      D, B
    INC     D
    INC     D
    ; Col (E) = 11 + C
    LD      E, C
    LD      A, E
    ADD     A, 11
    LD      E, A

    ; Restore A with the cell color
    LD      A, (HL)
    ;PUSH    DE
    ;PUSH    BC
    CP      0xFF
    JR      NZ, .Continue
    LD      A, ' '
    ;LD      A, TILE_BLOCK_ROW_COMPETED
.Continue:
    CALL    VDP_PutChar
    ;POP     BC
    ;POP     DE
    INC     C
    LD      A, C
    CP      10
    JR      NZ, .ColLoop

    INC     B
    LD      A, (PrintMatrixMaxRow)
    PUSH    DE
    LD      D, A
    LD      A, B
    CP      D
    POP     DE
    JR      NZ, .RowLoop
    EI
    RET

;----------------------------------------------------------------------
;  Print Matrix (South orientation)
;  - Shows the matrix upside down (180°).
;  - We center it the same way (offset row=2, col=11).
;  - For (r,c), screen row = 2 + (19 - r), col = 11 + (9 - c).
;----------------------------------------------------------------------
PrintMatrixSouth:
    ;LD      B, 0
.RowLoop:
    LD      C, 0
.ColLoop:
    PUSH    BC
    LD      A, B
    LD      H, 0
    LD      L, A
    LD      DE, 10
    CALL    Math_MultiplyHLbyDE
    LD      A, C
    LD      E, A
    LD      D, 0
    ADD     HL, DE
    LD      DE, Matrix
    ADD     HL, DE
    POP     BC

    LD      A, (HL)

    ; R = 2 + (19 - B)
    LD      D, B
    LD      A, 19
    SUB     D
    ADD     A, 2
    LD      D, A

    ; C = 11 + (9 - C)
    LD      E, C
    LD      A, 9
    SUB     E
    ADD     A, 11
    LD      E, A

    LD      A, (HL)
    PUSH    DE
    PUSH    BC
    CP      0xFF
    JR      NZ, .Continue
    LD      A, ' '
.Continue:
    CALL    VDP_PutChar
    POP     BC
    POP     DE

    INC     C
    LD      A, C
    CP      10
    JR      NZ, .ColLoop

    INC     B
    LD      A, (PrintMatrixMaxRow)
    LD      D, A
    LD      A, B
    CP      D
    JR      NZ, .RowLoop
    RET

;----------------------------------------------------------------------
;  Print Matrix (East orientation)
;  - Shows the matrix rotated 90° right.
;  - Now it becomes 10 rows x 20 columns.
;  - Center offsets: row=7, col=6.
;  - For (r,c): new_row = c + 7, new_col = (19 - r) + 6.
;----------------------------------------------------------------------
PrintMatrixEast:
    ;LD      B, 0         ; B = r
.RowLoop:
    LD      C, 0         ; C = c
.ColLoop:
    PUSH    BC
    LD      A, B
    LD      H, 0
    LD      L, A
    LD      DE, 10
    CALL    Math_MultiplyHLbyDE
    LD      A, C
    LD      E, A
    LD      D, 0
    ADD     HL, DE
    LD      DE, Matrix          ; <-- Load base address of Matrix in DE
    ADD     HL, DE
    POP     BC

    LD      A, (HL)

    ; R = 7 + C
    LD      D, C
    LD      A, D
    ADD     A, 7
    LD      D, A

    ; C = 6 + (19 - B)
    LD      E, B
    LD      A, 19
    SUB     E
    ADD     A, 6
    LD      E, A

    LD      A, (HL)
    PUSH    DE
    PUSH    BC
    CP      0xFF
    JR      NZ, .Continue
    LD      A, ' '
.Continue:
    CALL    VDP_PutChar
    POP     BC
    POP     DE

    INC     C
    LD      A, C
    CP      10
    JR      NZ, .ColLoop

    INC     B
    LD      A, (PrintMatrixMaxRow)
    LD      D, A
    LD      A, B
    CP      D
    JR      NZ, .RowLoop
    RET

;----------------------------------------------------------------------
;  Print Matrix (West orientation)
;  - Shows the matrix rotated 90° left.
;  - Now it becomes 10 rows x 20 columns.
;  - Center offsets: row=7, col=6.
;  - For (r,c): new_row = (9 - c) + 7, new_col = r + 6.
;----------------------------------------------------------------------
PrintMatrixWest:
    ;LD      B, 0
.RowLoop:
    LD      C, 0
.ColLoop:
    PUSH    BC
    LD      A, B
    LD      H, 0
    LD      L, A
    LD      DE, 10
    CALL    Math_MultiplyHLbyDE
    LD      A, C
    LD      E, A
    LD      D, 0
    ADD     HL, DE
    LD      DE, Matrix          ; <-- Load base address of Matrix in DE
    ADD     HL, DE
    POP     BC

    LD      A, (HL)

    ; R = 7 + (9 - C)
    LD      D, C
    LD      A, 9
    SUB     D
    ADD     A, 7
    LD      D, A

    ; C = 6 + B
    LD      E, B
    LD      A, E
    ADD     A, 6
    LD      E, A

    LD      A, (HL)
    PUSH    DE
    PUSH    BC
    CP      0xFF
    JR      NZ, .Continue
    LD      A, ' '
.Continue:
    CALL    VDP_PutChar
    POP     BC
    POP     DE

    INC     C
    LD      A, C
    CP      10
    JR      NZ, .ColLoop

    INC     B
    LD      A, (PrintMatrixMaxRow)
    LD      D, A
    LD      A, B
    CP      D
    JR      NZ, .RowLoop
    RET



















; ---------------------------------------------------------------------
; Remove completed rows
; ---------------------------------------------------------------------
Game_RemoveCompletedRows:
    LD      B, 19               ; Start from row 19 (bottom row)
.Loop:
    LD      A, B
    CP      0                   ; stop if row equals to zero
    JR      Z, .End

    ; Check the first column of the current row
    PUSH    BC
    CALL    CheckFirstColumnFF  ; Z=1 if the first row is 0xFF
    POP     BC
    CP      0
    JR      Z, .SkipRow         ; If Z=0, go to the next row
    CALL    ShiftRowsDown
    
.SkipRow:
    DEC     B                   ; Go to the top row
    JR      .Loop               ; Continue
.End:
    LD      A, 0x1
    LD      (ForcePrintMatrixRepaintAll), A
    RET
; ---------------------------------------------------------------------
; Move all rows above the current row down, fills the first row with
; INPUT:
;   B = numero della riga corrente (da spostare verso il basso)
; OUTPUT: -
; MODIFY: AF, BC, DE, HL
; ---------------------------------------------------------------------
ShiftRowsDown:
    PUSH    BC
    DEC     B                   ; Passa alla riga corrente
    LD      C, B
    LD      B, 0
    PUSH    BC
    CALL    ComputeOffset
    POP     BC
    LD      DE, Matrix
    ADD     HL, DE   ; HL=Start position to copy from
    PUSH    HL
    XOR     A
.Loop:
    LD      C, A
    LD      A, (HL) ; Value to copy
    INC     HL
    INC     HL
    INC     HL
    INC     HL
    INC     HL
    INC     HL
    INC     HL
    INC     HL
    INC     HL
    INC     HL
    LD      (HL), A ; Copy value to the next row
    DEC     HL
    DEC     HL
    DEC     HL
    DEC     HL
    DEC     HL
    DEC     HL
    DEC     HL
    DEC     HL
    DEC     HL
    LD      A, C
    INC     A
    CP      10
    JR      Z, .Done
    JR      .Loop
.Done:
    POP     HL
    POP     BC
    LD      A, B
    DEC     A
    CP      0
    RET     Z
    ;LD      B, 20
    LD      A, 0xFF
    LD      (HL), A ; Fill the first row with 0xFF
    RET
; ---------------------------------------------------------------------
; Chek if the first column of first row is 0xFF.
; INPUT:
;   B = Row number
; OUTPUT:
;   Z=1 if first column is 0xFF, Z=0 if first column is not 0xFF
; ---------------------------------------------------------------------
CheckFirstColumnFF:

    LD      C, B
    LD      B, 0
    CALL    ComputeOffset
    LD      DE, Matrix
    ADD     HL, DE
    LD      A, (HL)
    CP      0xFF                
    JR      Z, .Continue
    XOR     A
    JR      .Done
.Continue:
    LD      A, 1
.Done:
    RET
;--------------------------------------------------
; Compute Place block offset
; INPUT:  
;   B: Column
;   C: Row
; OUTPUT:
;   HL: Row*10 + column
; MODIFY: AF, BC, HL
;--------------------------------------------------
ComputeOffset:
        LD   A, C
        PUSH  BC
        CALL MulByteBy10  ; => HL = row*10
        POP  BC
        LD   A, B         ; col
        ADD  A, L         ; L += col
        LD   L, A
        RET
;--------------------------------------------------
; Multiply A by 10
; INPUT:
;   A: Value 0..255
; OUTPUT:
;   HL: A * 10 (16 bit)
;   MODIFY: AF, BC, HL
;--------------------------------------------------
MulByteBy10:
    LD   B, A         
    LD   H, 0
    LD   L, B         ; HL = val
    ADD  HL, HL       ; *2
    ADD  HL, HL       ; *4
    ADD  HL, HL       ; *8
    LD   A, B
    ADD  A, A         ; *2
    LD   B, A
    LD   A, L
    ADD  A, B         ; HL.low + r*2 => r*8 + r*2 = r*10
    LD   L, A
    RET
;------------------------------------------------------------------------
; Initialize matrix
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;------------------------------------------------------------------------
Game_MatrixInit:
    LD      HL,Matrix       ; HL -> start of the area to fill
    LD      DE,200          ; number of bytes to fill
.Loop:
    LD      (HL), 0          ; store A into (HL)
    INC     HL              ; move to next byte
    DEC     DE              ; decrement counter
    LD      A,D             ; check if DE = 0
    OR      E
    JP      NZ,.Loop 
    LD      A,1
    LD      (ForcePrintMatrixRepaintAll), A
    RET
;--------------------------------------------------
; Game over
; INPUT: -
; OUTPUT: -
; MODIFY: AF, BC, DE, HL
;--------------------------------------------------
Game_ShowGameOver:

    XOR     A
    LD      (GameSessionActive), A      ; Set game session to inactive

    LD      HL, Matrix                  ; Get the address of the game matrix
    LD      B,0
    LD      C, 200                      ; Set amount of bytes to 200


.NextByte:
    LD      A, (HL)                     ; Get current value
    CP      0                           ; Is it black?
    JR      Z, .SkipReplace             ; Se sì, salta
    LD      (HL), TILE_BLOCK_WHITE      ; If not, set it to white

.SkipReplace:
    INC     HL                          ; Go to the next byte
    DEC     BC
    LD      A, B
    OR      C
    JP      NZ, .NextByte               ; Until BC ≠ 0

    LD     A, 1
    LD     (ForcePrintMatrixRepaintAll), A
    CALL   Game_PrintMatrix
    
    LD     E, 11
    LD     D, 11
    LD     HL, TEXT_GAME_OVER_1
    CALL   VDP_PrintString

    LD     E, 11
    LD     D, 12
    LD     HL, TEXT_GAME_OVER_2
    CALL   VDP_PrintString

    LD     E, 11
    LD     D, 13
    LD     HL, TEXT_GAME_OVER_3
    CALL   VDP_PrintString

    LD     E, 11
    LD     D, 14
    LD     HL, TEXT_GAME_OVER_1
    CALL   VDP_PrintString
    CALL   Sounds_GameOver
.KeyPress:
    CALL   Utils_ReadKeyboard
    CP     KBD_KEY_SPACE
    JP     Z, ShowMenu
    JR     .KeyPress



;--------------------------------------------------
; Check and mark completed rows
; INPUT: -
; OUTPUT: -
; MODIFY: AF, BC, DE, HL
;--------------------------------------------------
Game_CheckAndMarkCompletedRows:
    XOR     A                       ; A = 0 (no rows completed)
    LD      (CompletedRows), A
    LD      HL, Matrix              ; Get game matrix address
    LD      B, 20                   ; 20 rows to check
.CheckRowLoop:                       ; Backup HL
    PUSH    HL                      
    LD      C, 10                   ; Columns counter (10 columns)
    LD      A, 0                    ; Completed row flag (A=0: completed, A!=0: not completed)
.CheckColumnLoop:    
    LD      D, (HL)                 ; Read current byte
    CP      D                       ; Check if the byte is 0
    JR      Z, .RowNotCompleted      ; If there is a byte equals to 0 the row is not completed
    INC     HL                      ; Go to the next byte
    DEC     C                       ; Column counter decrement
    JR      NZ, .CheckColumnLoop    ; Row cheching loop
    ; If all colums are different from zero, mark the row as completed
    POP     HL                      ; Restore HL
    LD      C, 10                   ; Column counter reset
    LD      A, 0XFF                 ; Completed row value
.MarkRowCompleted:
    LD      (HL), A                 ; Set current byte to TILE_BLOCK_ROW_COMPLETED
    INC     HL                      ; Go to the next byte
    DEC     C                       ; Decrement column counter
    DEC     C                       ; Decrement column counter
    JR      NZ, .MarkRowCompleted   ; Next row column to mark as completed
    LD      A, (CompletedRows)      ; A = equals to current CompletedRows value
    ADD     1                       ; Add a unit to the completed rows
    LD      (CompletedRows), A      ; Update CompletedRows value
    JR      .NextTitleRow           ; Go to the next row
.RowNotCompleted:
    POP     HL                      ; Restore HL
    LD      DE, 10                  ; DE = 10 (columns per row)
    ADD     HL, DE                  ; HL = HL + DE (next row)
.NextTitleRow:
    DEC     B                       ; Decrement rows counter
    JR      NZ, .CheckRowLoop        ; Check next row
    RET         

;------------------------------------------------------------------------
; Show next block
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;------------------------------------------------------------------------
Game_ShowNextBlockOnBox:
    CALL    ClearNextBlockArea
    LD      HL, (NextBlockTable)
.Loop:
    LD      A, (HL)
    CP      0xFF
    JR      Z, .Done
    LD      A, (NextBlockYPosition)
    LD      B, A
    LD      A, (HL)
    ADD     B
    LD      D, A
    INC     HL
    LD      A, (NextBlockXPosition)
    LD      B, A
    LD      A, (HL)
    ADD     B
    LD      E, A
    PUSH    HL
    LD      HL, NextBlockColor
    LD      A, (HL)
    CALL    VDP_PutChar
    POP     HL
    INC     HL
    JR      .Loop
.Done:
    RET
;------------------------------------------------------------------------
; Get new block start position
; INPUT:
;   A: Block ID
; OUTPUT:
;   A: Block start position in the matrix
; MODIFY: -
;------------------------------------------------------------------------
GetBlockXStartPosition:
    CP      BLOCK_I
    JP      Z, .PosI
    CP      BLOCK_O
    JP      Z, .PosO
    CP      BLOCK_S
    JP      Z, .PosS
    CP      BLOCK_T
    JP      Z, .PosT
    CP      BLOCK_Z
    JP      Z, .PosZ
    CP      BLOCK_J
    JP      Z, .PosJ
    CP      BLOCK_L
    JP      Z, .PosL
    RET

.PosI: 
    LD      A, 3
    RET

.PosO: 
    LD      A, 4
    RET

.PosT: 
    LD      A, 0
    RET
.PosS: 
    LD      A, 3
    RET
.PosZ: 
    LD      A, 3
    RET

.PosJ: 
    LD      A, 4
    RET

.PosL: 
    LD      A, 4
    RET
;------------------------------------------------------------------------
; Place block at top
; INPUT: -
; OUTPUT: -
; MODIFY: DE, HL, AF
;------------------------------------------------------------------------
Game_PlaceBlockAtTop:

    LD      A, (LevelBlocksCounter)
    CP      5
    CALL    Z, ChangeOrientation
    CP      15
    CALL    Z, ChangeOrientation
    CP      25
    CALL    Z, ChangeOrientation
    CP      35
    CALL    Z, ChangeOrientation
    CP      45
    CALL    Z, ChangeOrientation
    CP      55
    CALL    Z, ChangeOrientation
    CP      65
    CALL    Z, ChangeOrientation
    CP      75
    CALL    Z, ChangeOrientation
    CP      85
    CALL    Z, ChangeOrientation
    CP      95
    CALL    Z, ChangeOrientation
    XOR     A
    LD      (CurrentBlockRotation), A
    LD      (MoveToBottomInAction), A
    LD      HL, Matrix                  ; Get game matrix address
    CALL    GetBlockXStartPosition      ; Get first block position
    LD      E, A                        ; First column
    LD      D, 0                        ; First row
    EI
    CALL    Game_PlaceBlock              ; Draw block
    DI
    XOR     A                           ; A = 0
    LD      (ShowNextBlock), A          ; Next block
    LD      A, (LevelBlocksCounter)
    INC     A
    CP      100                         ; Check for level up
    JR      NZ, .Done
    LD      A, (SelectedCanGrow)
    CP      1
    JR      NZ, .Continue
    LD      A, (Level)
    CP      10
    JR      Z, .Continue
    INC     A
    LD      (Level), A
    CALL    Game_SetSpeedByLevel
.Continue:
    XOR     A
.Done:
    LD      (LevelBlocksCounter), A  ; Incrementa il contatore dei pezzi
    CALL    DisplayScoreUpdate
    LD      A, (PlacedBlocks)
    CP      0
    RET     Z
    CALL    Sounds_BlockLanded
    RET
;--------------------------------------------------
; Check blocks collision
; INPUT: -
; OUTPUT:
;   A: 1=Yes - 0=No
; MODIFY: AF, HL, BC, DE
;--------------------------------------------------
CheckBlocksCollision:
    LD      A, (SavedX)
    LD      (TempXBlocPosition), A
    LD      HL,(CurrentBlockTable)
    LD      A, (BlockLeftMoving)
    CP      0
    JP      Z, .Loop
    CP      1
    JP      Z, .LoopLeft
    LD      A, (SavedX)
    INC     A
    LD      (TempXBlocPosition), A
    JP      .Loop
.LoopLeft:
    LD      A, (SavedX)
    DEC     A
    LD      (TempXBlocPosition), A
.Loop:
    LD      A, (HL)
    CP      0xFF
    JP      Z, .CollisionNo
    LD      C, A        ; dy
    INC     HL
    LD      A, (HL)     ; dx
    INC     HL
    LD      B, A
    PUSH    HL
    ; r = SavedY + dy
    LD      A, (SavedY)
    ADD     A, C
    LD      C, A

    ; c = SavedX + dx
    LD      A, (TempXBlocPosition)
    ADD     A, B
    LD      B, A

    ; offset = r*10 + c => HL
    CALL    ComputeOffset
    LD      DE, Matrix
    ADD     HL, DE

    LD      A, (HL)
    CP      0
    JR      NZ, .CollisionYes
    POP     HL
    JR      .Loop

.CollisionYes:
    POP     HL
    LD      A, 1
    RET


.CollisionNo:
    XOR A
    RET
;--------------------------------------------------
; Place block into matrix (with collision check)
; INPUT:
;   D: Y position
;   E: X position
; OUTPUT: -
; MODIFY: AF, BC, HL
;--------------------------------------------------
Game_PlaceBlock:
    CALL    Game_UpdateCurrentBlockTable
    CALL    CheckBlocksCollision
    CP      0
    JR      Z, .CheckOk
.Collision:

    LD      (ShowNextBlock), A  
    LD      A, (SavedY)
    CP      0
    JP      Z, .Done
    DEC     A
    LD      (SavedY), A

.CheckOk:
    ; => arrivati a 0xFF => nessuna collisione
    ;XOR     A
    ;ADC     A, A      ; forziamo CF=0 (modo classico: "OR A" + "Ccf" e simili)
    LD      HL,(CurrentBlockTable)
    ;LD      A, (ColorOfBlock)
.Loop:
    LD      A, (HL)
    CP      0xFF
    RET     Z
    LD      C, A        ; dy
    INC     HL
    LD      A, (HL)     ; dx
    INC     HL
    LD      B, A
    PUSH    HL
    ; r = SavedY + dy
    LD      A, (SavedY)
    ADD     A, C
    LD      C, A

    ; c = SavedX + dx
    LD      A, (SavedX)
    ADD     A, B
    LD      B, A

    ; offset = r*10 + c => HL
    CALL    ComputeOffset
    LD      DE, Matrix
    ADD     HL, DE

    LD      A, (ColorOfBlock)
    LD      (HL), A
    POP     HL
    JR      .Loop

.Done: ; GAME OVER
    LD      A, 1
    LD      (GameOver), A
    RET
;------------------------------------------------------------------------
; Change matrix the orientation
; INPUT: -
; OUTPUT: -
; MODIFY: HL, AF
;------------------------------------------------------------------------
ChangeOrientation:
    LD      A, (SelectedOrientation)
    CP      4
    RET     NZ
    LD      B, 3
    CALL    GetRandomValue
    LD      B, A
    LD      A, (CurrentMatrixOrientation)
    CP      B
    RET     Z
    LD      A, B
    LD      (CurrentMatrixOrientation), A
    CALL    Game_ShowGameField
    LD      A, 1
    LD      (ForcePrintMatrixRepaintAll), A
    CALL    Game_PrintMatrix
    CALL    DisplayScoreUpdate
    LD      A, (NextBlock)
    CALL    Game_UpdateNextBlockInfo
    CALL    Game_SetNextBoxPosition
    CALL    Game_ShowNextBlockOnBox
    RET
;---------------------------------------------------------------------
; Display score update
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;---------------------------------------------------------------------
DisplayScoreUpdate:
    LD      A, (CurrentMatrixOrientation)
    CP      ORIENT_EAST
    JP      Z, .East
    CP      ORIENT_WEST
    JP      Z, .West
    CP      ORIENT_NORTH
    JP      Z, .North

.South:
    LD      HL, (Score)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 3
    LD      E, 26
    CALL    VDP_PrintString

    LD      HL, (HighScore)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 8
    LD      E, 26
    CALL    VDP_PrintString


    LD      HL, (PlacedBlocks)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 12
    LD      E, 26
    CALL    VDP_PrintString

    LD      HL, (MaxPlacedBlocks)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 1
    LD      E, 26
    CALL    VDP_PrintString

    LD      A, (Level)
    LD      H, 0
    LD      L, A
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 21
    LD      E, 26
    CALL    VDP_PrintString
    RET
.North:
    LD      HL, (Score)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 3
    LD      E, 1
    CALL    VDP_PrintString

    LD      HL, (HighScore)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 8
    LD      E, 1
    CALL    VDP_PrintString


    LD      HL, (PlacedBlocks)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 12
    LD      E, 1
    CALL    VDP_PrintString

    LD      HL, (MaxPlacedBlocks)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 17
    LD      E, 1
    CALL    VDP_PrintString

    LD      A, (Level)
    LD      H, 0
    LD      L, A
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 21
    LD      E, 1
    CALL    VDP_PrintString

    RET
.East:
    LD      HL, (Score)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 3
    LD      E, 1
    CALL    VDP_PrintString

    LD      HL, (HighScore)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 3
    LD      E, 10
    CALL    VDP_PrintString


    LD      HL, (PlacedBlocks)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 3
    LD      E, 18
    CALL    VDP_PrintString

    LD      HL, (MaxPlacedBlocks)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 3
    LD      E, 26
    CALL    VDP_PrintString

    LD      A, (Level)
    LD      H, 0
    LD      L, A
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 22
    LD      E, 1
    CALL    VDP_PrintString
    RET
.West:
    LD      HL, (Score)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 22
    LD      E, 1
    CALL    VDP_PrintString

    LD      HL, (HighScore)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 22
    LD      E, 10
    CALL    VDP_PrintString


    LD      HL, (PlacedBlocks)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 22
    LD      E, 18
    CALL    VDP_PrintString

    LD      HL, (MaxPlacedBlocks)
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 22
    LD      E, 26
    CALL    VDP_PrintString

    LD      A, (Level)
    LD      H, 0
    LD      L, A
    LD      DE, NumberValue
    CALL    String_NumberToASCII
    LD      HL, NumberValue
    CALL    String_RemoveLeadingZeros
    LD      HL, NumberValue
    LD      D, 2
    LD      E, 26
    CALL    VDP_PrintString

    RET
;------------------------------------------------------------------------
; Choose random orientation
; INPUT: 
;   B: Max value
; OUTPUT:
;   A: Result
; MODIFY: -
;------------------------------------------------------------------------
GetRandomValue:
    LD      A, (Seed)
    ADD     A, 17
    LD      (Seed), A
.Loop:
    CP      B                           
    JR      C, .Done    
    SUB     B                           
    JR      .Loop       

.Done:
    RET
;------------------------------------------------------------------------
; Reset next block position
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;------------------------------------------------------------------------
Game_SetNextBoxPosition:
    LD      A, (BUG_WORKAROUND) ; It's not clear because the first assegnment inside this routine doesn't work
    LD      A, (CurrentMatrixOrientation)
    CP      ORIENT_NORTH
    JP      Z, .North
    CP      ORIENT_SOUTH
    JP      Z, .South
    CP      ORIENT_EAST
    JP      Z, .East

.SetNextBoxPositionWest:
    LD      A, 2
    LD      (NextBlockYPosition), A
    LD      A, (NextBlock)
    CP      BLOCK_O
    JR      NZ, .WestContinue1
    LD      A, 3
    LD      (NextBlockYPosition), A
.WestContinue1:
    LD      A, (NextBlock)
    CP      BLOCK_I
    JR      NZ, .WestContinue2
    LD      A, 1
    LD      (NextBlockYPosition), A    
.WestContinue2:
    LD      A, 7
    LD      (NextBlockXPosition), A
    RET
.North:
    LD      A, 23
    LD      (NextBlockXPosition), A
    LD      A, 3
    LD      (NextBlockYPosition), A
    RET
.South:
    LD      A, 6
    LD      (NextBlockXPosition), A
    LD      A, (NextBlock)
    CP      BLOCK_O
    JR      NZ, .SouthContinue1
    LD      A, 7
    LD      (NextBlockXPosition), A
.SouthContinue1:
    LD      A, (NextBlock)
    CP      BLOCK_I
    JR      NZ, .SouthContinue2
    LD      A, 5
    LD      (NextBlockXPosition), A
    LD      A, 20
    LD      (NextBlockYPosition), A
    RET
.SouthContinue2:
    LD      A, 19
    LD      (NextBlockYPosition), A
    RET
.East:
    LD      A, 23
    LD      (NextBlockXPosition), A
    LD      A, (NextBlock)
    CP      BLOCK_I
    JR      NZ, .EastContinue
    LD      A, 24
    LD      (NextBlockXPosition), A
.EastContinue:
    LD      A, 19
    LD      (NextBlockYPosition), A
    RET


;---------------------------------------------------------------------------
; Set start values
; INPUT: -
; OUTPUT: -
; MODIFIES: A, HL, BC
;---------------------------------------------------------------------------
Game_SetStartValues:
    LD      A, (SelectedOrientation)
    CP      4
    JR      NZ, .Continue
    LD      A, ORIENT_NORTH
.Continue:
    LD      (CurrentMatrixOrientation), A  ; Set the current matrix orientation to north
    LD      A, (SelectedLevel)
    LD      (Level), A
    CALL    Game_SetSpeedByLevel
    RET
;------------------------------------------------------------------------
; Set speed by level
; INPUT: -
; OUTPUT: -
; MODIFY: HL, AF
;------------------------------------------------------------------------
Game_SetSpeedByLevel:
    LD      A, (Level)
    CP      10
    RET     Z
    LD      B, A
    LD      A, 10
    SUB     B
    LD      (BlockSpeed), A
    XOR     A
    LD      (LevelBlocksCounter), A
    RET
;---------------------------------------------------------------------------
; Reset game variables
; INPUT: -
; OUTPUT: -
; MODIFIES: A, HL, BC
;---------------------------------------------------------------------------
Game_ResetVariables:
    XOR     A
    LD      (GameOver), A
    LD      (CompletedRows), A
    LD      (FrameCounter), A
    LD      (SecondsCounter), A
    LD      (MinutesCounter), A
    LD      (ShowNextBlock), A
    LD      (BlockFrameCounter), A  
    LD      H, 0
    LD      L, 0
    LD      (PlacedBlocks), HL              ; Set the number of blocks to 0
    LD      (Score), HL                     ; Set the score to 0
    RET
;----------------------------------------------------------------------
;  Show game field
;  INPUT: -
;  OUTPUT: -
;  MODIFY: AF, BC, DE, HL
;----------------------------------------------------------------------
Game_ShowGameField:
    LD      A, (CurrentMatrixOrientation)
    PUSH    AF                 ; Save AF in AF'
    CALL    VDP_ClearScreen            ; Clear screen
    POP     AF               ; Restore AF
    CP      ORIENT_EAST
    JP      Z, .Horizontal
    CP      ORIENT_WEST
    JP      Z, .Horizontal
    CP      ORIENT_NORTH
    JP      Z, .Vertical
    CP      ORIENT_SOUTH
    JP      Z, .Vertical
    RET
.Vertical:
    LD      A, TILE_HORIZONTAL_WALL
    LD      (CurrentWallTile), A
    CALL    Utils_FillWallArea
    CALL    FillGameAreaV
    CALL    ClearNextBlockArea
    CALL    FillScoreArea
    RET
.Horizontal:
    LD      A, TILE_VERTICAL_WALL
    LD      (CurrentWallTile), A
    CALL    Utils_FillWallArea
    CALL    FillGameAreaH
    CALL    ClearNextBlockArea
    CALL    FillScoreArea
    RET
;---------------------------------------------------------------------
; Fill score area
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;---------------------------------------------------------------------
FillScoreArea:
    LD      A, (CurrentMatrixOrientation)
    CP      ORIENT_EAST
    JP      Z, .East
    CP      ORIENT_WEST
    JP      Z, .West
    CP      ORIENT_NORTH
    JP      Z, .North
.South:
    LD      HL, TEXT_SCORE
    LD      D, 2
    LD      E, 26
    CALL    VDP_PrintString

    LD      HL, TEXT_HIGH_SCORE_1
    LD      D, 6
    LD      E, 26
    CALL    VDP_PrintString
    LD      HL, TEXT_HIGH_SCORE_2
    LD      D, 7
    LD      E, 26
    CALL    VDP_PrintString


    LD      HL, TEXT_BLOCKS
    LD      D, 11
    LD      E, 26
    CALL    VDP_PrintString

    LD      HL, TEXT_MAX_BLOCKS
    LD      D, 15
    LD      E, 26
    CALL    VDP_PrintString
    LD      HL, TEXT_BLOCKS
    LD      D, 16
    LD      E, 26
    CALL    VDP_PrintString

    LD      HL, TEXT_LEVEL
    LD      D, 20
    LD      E, 26
    CALL    VDP_PrintString

    CALL    Game_ScoreUpdate
    RET
.East:
    LD      HL, TEXT_SCORE
    LD      D, 1
    LD      E, 1
    CALL    VDP_PrintString
    LD      HL, TEXT_EMPTY5
    LD      D, 2
    LD      E, 1
    CALL    VDP_PrintString


    LD      HL, TEXT_HIGH_SCORE_1
    LD      D, 1
    LD      E, 10
    CALL    VDP_PrintString
    LD      HL, TEXT_HIGH_SCORE_2
    LD      D, 2
    LD      E, 10
    CALL    VDP_PrintString


    LD      HL, TEXT_BLOCKS
    LD      D, 1
    LD      E, 18
    CALL    VDP_PrintString
    LD      HL, TEXT_EMPTY5
    LD      D, 2
    LD      E, 18
    CALL    VDP_PrintString

    LD      HL, TEXT_MAX_BLOCKS
    LD      D, 1
    LD      E, 26
    CALL    VDP_PrintString
    LD      HL, TEXT_BLOCKS
    LD      D, 2
    LD      E, 26
    CALL    VDP_PrintString

    LD      HL, TEXT_LEVEL
    LD      D, 21
    LD      E, 1
    CALL    VDP_PrintString

    CALL    Game_ScoreUpdate
    RET
.West:
    LD      HL, TEXT_SCORE
    LD      D, 20
    LD      E, 1
    CALL    VDP_PrintString
    LD      HL, TEXT_EMPTY5
    LD      D, 21
    LD      E, 1
    CALL    VDP_PrintString


    LD      HL, TEXT_HIGH_SCORE_1
    LD      D, 20
    LD      E, 10
    CALL    VDP_PrintString
    LD      HL, TEXT_HIGH_SCORE_2
    LD      D, 21
    LD      E, 10
    CALL    VDP_PrintString


    LD      HL, TEXT_BLOCKS
    LD      D, 20
    LD      E, 18
    CALL    VDP_PrintString
    LD      HL, TEXT_EMPTY5
    LD      D, 21
    LD      E, 18
    CALL    VDP_PrintString

    LD      HL, TEXT_MAX_BLOCKS
    LD      D, 20
    LD      E, 26
    CALL    VDP_PrintString
    LD      HL, TEXT_BLOCKS
    LD      D, 21
    LD      E, 26
    CALL    VDP_PrintString

    LD      HL, TEXT_LEVEL
    LD      D, 1
    LD      E, 26
    CALL    VDP_PrintString

    CALL    Game_ScoreUpdate
    RET
.North:
    LD      HL, TEXT_SCORE
    LD      D, 2
    LD      E, 1
    CALL    VDP_PrintString

    LD      HL, TEXT_HIGH_SCORE_1
    LD      D, 6
    LD      E, 1
    CALL    VDP_PrintString
    LD      HL, TEXT_HIGH_SCORE_2
    LD      D, 7
    LD      E, 1
    CALL    VDP_PrintString


    LD      HL, TEXT_BLOCKS
    LD      D, 11
    LD      E, 1
    CALL    VDP_PrintString

    LD      HL, TEXT_MAX_BLOCKS
    LD      D, 15
    LD      E, 1
    CALL    VDP_PrintString
    LD      HL, TEXT_BLOCKS
    LD      D, 16
    LD      E, 1
    CALL    VDP_PrintString

    LD      HL, TEXT_LEVEL
    LD      D, 20
    LD      E, 1
    CALL    VDP_PrintString

    CALL    Game_ScoreUpdate
    RET










;------------------------------------------------------------------------
; Fill game area (Horizontal)
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;-------------------------------------------------------------------------
FillGameAreaH:
    LD      E, 0
    LD      D, 0
    LD      A, 7
.RowLoop:
    CP      17
    RET     Z
    PUSH    AF
    LD      D, A
    LD      A, 6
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

;------------------------------------------------------------------------
; Fill game area (Vertical)
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;-------------------------------------------------------------------------
FillGameAreaV:
    LD      E, 0
    LD      D, 0
    LD      A, 2
.RowLoop:
    CP      22
    RET     Z
    PUSH    AF
    LD      D, A
    LD      A, 11
.ColLoop:
    CP      21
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

;----------------------------------------------------------------------
;  Clear next block area
;  INPUT: -
;  OUTPUT: -
;  MODIFY: AF, BC, DE, HL
;----------------------------------------------------------------------
ClearNextBlockArea:
    LD      A, (CurrentMatrixOrientation)
    CP      ORIENT_EAST
    JP      Z, .East
    CP      ORIENT_WEST
    JP      Z, .West
    CP      ORIENT_NORTH
    JP      Z, .North
    CALL    FillNextBlockAreaBottomLeft
    RET
.North:
    CALL    FillNextBlockAreaTopRight
    RET
.East:
    CALL    FillNextBlockAreaBottomRight
    RET
.West:
    CALL    FillNextBlockAreaTopLeft
    RET

;------------------------------------------------------------------------
; Fill next block area (Bottom Right)
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;-------------------------------------------------------------------------
FillNextBlockAreaBottomRight:
    LD      A, 18
.RowLoop:
    CP      23
    RET     Z
    PUSH    AF
    LD      D, A
    LD      A, 22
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
    JP      .RowLoop


;--------------------------------------------------
; Remove block from matrix (with collision check)
; INPUT:
;   A: ID del pezzo (0..6)
;   D: Y di posizionamento (0..19)
;   E: X di posizionamento (0..9)
; OUTPUT:
;   A: Collision (0=NO, 1=YES);
; MODIFY: AF, BC, HL
;--------------------------------------------------
RemoveCurrentBlock:
    LD      A, (CurrentBlock)       ; Ottieni il colore del pezzo
    LD      B, A                ; Salvo ID in B
    LD      L, A                ; L = ID
    LD      A, (CurrentBlockRotation) ; A = rotazione (0..3)
    LD      L, B                       ; L = ID salvato prima
    SLA     L
    SLA     L                          ; L = ID*4
    ADD     A, L                       ; A = (ID*4) + rot
    LD      L, A
    LD      H, 0
    ADD     HL, HL                     ; HL *= 2 (ogni voce della tabella = 2 byte)
    LD      DE, BLOCKS_TABLE
    ADD     HL, DE                     ; HL => DW con l'indirizzo giusto
    LD      E, (HL)
    INC     HL
    LD      D, (HL)
    EX      DE, HL                   
.Loop:
    LD      A, (HL)
    CP      0xFF
    JP      Z, .Done
    LD      C, A        ; dy
    INC     HL
    LD      A, (HL)     ; dx
    INC     HL
    LD      B, A
    PUSH    HL
    ; r = SavedY + dy
    LD      A, (SavedY)
    ADD     A, C
    LD      C, A

    ; c = SavedX + dx
    LD      A, (SavedX)
    ADD     A, B
    LD      B, A

    ; offset = r*10 + c => HL
    CALL    ComputeOffset
    LD      DE, Matrix
    ADD     HL, DE

    LD      A, 0
    LD      (HL), A
    POP     HL
    JR      .Loop

.Done:
    ; => Piazzato, CF=0
    XOR     A
    RET


;----------------------------------------------------
; Move block down
; INPUT: -
; OUTPUT: -
; MODIFY: AF, BC, HL, DE
;----------------------------------------------------
MoveBlockDown:
    LD      C, 19
    LD      A, (CurrentBlock)
    CP      0
    JR      NZ, .NoIBlock
    LD      C, 20
.NoIBlock:
    LD      B, A
    LD      A, (CurrentBlockRotation) ; A = rotazione (0..3)
    LD      L, B                       ; L = ID salvato prima
    SLA     L
    SLA     L                          ; L = ID*4
    ADD     A, L                       ; A = (ID*4) + rot
    LD      L, A
    LD      H, 0
    LD      DE, BLOCKS_HEIGHT
    ADD     HL, DE                      ; HL => DW con l'indirizzo giusto
    LD      B, (HL)                     ; Current block height
    LD      A, (SavedY)
    ADD     B
    CP      20
    JR      NZ, .CheckBottomLimit       ; Continue moving if not at the bottom
    XOR     A
    LD      (BlockFrameCounter), A
    LD      A, 1                      
    LD      (ShowNextBlock), A  
    RET
.CheckBottomLimit:
    XOR     A   
    LD      (BlockFrameCounter), A 
    LD      A, (SavedY)
    INC     A
    CP      C
    JR      NZ, .Continue       ; Continue moving if not at the bottom
    LD      A, 1                      
    LD      (ShowNextBlock), A 
    RET
.Continue:
    PUSH    AF
    CALL    RemoveCurrentBlock
    POP     AF
    LD      (SavedY), A           ; Increment the Y position
    LD      D, A
    LD      A, (SavedX)           ; Increment the Y position
    LD      E, A           ; Get the X position
    CALL    Game_PlaceBlock
    RET



;------------------------------------------------------------------------
; Fill next block area (Top Left)
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;-------------------------------------------------------------------------
FillNextBlockAreaTopLeft:
    LD      A, 1
.RowLoop:
    CP      6
    RET     Z
    PUSH    AF
    LD      D, A
    LD      A, 6
.ColLoop:
    CP      10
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
    JP      .RowLoop


;------------------------------------------------------------------------
; Fill next block area (Top Right)
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;-------------------------------------------------------------------------
FillNextBlockAreaTopRight:
    LD      A, 2
.RowLoop:
    CP      6
    RET     Z
    PUSH    AF
    LD      D, A
    LD      A, 22
.ColLoop:
    CP      27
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
    JP      .RowLoop
;------------------------------------------------------------------------
; Fill next block area (Bottom Left)
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;-------------------------------------------------------------------------
FillNextBlockAreaBottomLeft:
    LD      A, 18
.RowLoop:
    CP      22
    RET     Z
    PUSH    AF
    LD      D, A
    LD      A, 5
.ColLoop:
    CP      10
    JP      Z, .RowLoopContinue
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



;------------------------------------------------------------------------
; Update next block info
; INPUT: -
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;------------------------------------------------------------------------
Game_UpdateNextBlockInfo:
    LD      A, (CurrentMatrixOrientation)
    CP      ORIENT_NORTH
    JP      Z, .North
    CP      ORIENT_SOUTH
    JP      Z, .South
    CP      ORIENT_EAST
    JP      Z, .East
    CP      ORIENT_WEST
    JP      Z, .West
.North:
    XOR     A
    LD      (CurrentBlockRotation), A
    JR      .Continue
.South:
    LD      A, 2
    LD      (CurrentBlockRotation), A
    JR      .Continue
.East:
    LD      A, 1
    LD      (CurrentBlockRotation), A
    JR      .Continue
.West:
    LD      A, 3
    LD      (CurrentBlockRotation), A
.Continue:
    LD      A, (NextBlock) 
    LD      C, A
    LD      A, (CurrentBlock)
    LD      B, A
    LD      A, C
    LD      (CurrentBlock), A
    LD      A, (ColorOfBlock)
    LD      E, A
    PUSH    DE
    PUSH    BC
   
    CALL    Game_UpdateCurrentBlockTable

    LD      A, (ColorOfBlock)
    LD      (NextBlockColor), A
    LD      (NextBlockTable), HL

    POP     BC
    POP     DE
    LD      A, E
    LD      (ColorOfBlock), A
    LD      A, C
    LD      (NextBlock), A
    LD      A, B
    LD      (CurrentBlock), A
    RET

;--------------------------------------------------
; Update current block table
; INPUT:
;   D: Y position
;   E: X position
; OUTPUT: -
; MODIFY: AF, BC, DE, HL
;--------------------------------------------------
Game_UpdateCurrentBlockTable:
    LD      A, (CurrentBlock)
    LD      B, A                        ; Save ID into B
    LD      L, A                        ; L = ID
    LD      A, D                
    LD      (SavedY), A
    LD      A, E
    LD      (SavedX), A        
    LD      H, 0
    LD      DE, BLOCK_COLORS
    ADD     HL, DE                      ; HL -> &BLOCK_COLORS[ID]
    LD      A, (HL)                     ; A = color
    LD      (ColorOfBlock), A           ; Save color
    LD      A, (CurrentBlockRotation)   ; A = Rotation (0..3)
    LD      L, B                       ; L = Get saved ID from B
    SLA     L
    SLA     L                          ; L = ID*4
    ADD     A, L                       ; A = (ID*4) + rot
    LD      L, A
    LD      H, 0
    ADD     HL, HL                     ; HL *= 2 (each item in table = 2 byte)
    LD      DE, BLOCKS_TABLE
    ADD     HL, DE                     ; HL => DW with correct address
    LD      E, (HL)
    INC     HL
    LD      D, (HL)
    EX      DE, HL                   
    LD      (CurrentBlockTable), HL
    RET
;---------------------------------------------------------------------
; Score update
; INPUT:
;   A: Amount of completed rows
; OUTPUT: -
; MODIFY: AF, DE, HL, BC
;---------------------------------------------------------------------
Game_ScoreUpdate:
    CP      0
    RET     Z
    LD      C, 0    ; Score to add
    LD      B, A    ; B = number of completed rows
    CP      1
    JR      NZ, .Continue1
    LD      C, 10
    JR      .Continue4
.Continue1:
    CP      2
    JR      NZ, .Continue2
    LD      C, 22
    JR      .Continue4
.Continue2:
    CP      3
    JR      NZ, .Continue3
    LD      C, 35
    JR      .Continue4
.Continue3:
    LD      C, 50
.Continue4:
    LD      HL, (Score)
    LD      A, C
    CALL    Math_AddAToHL
    LD      (Score), HL


    LD      HL, (Score)
    LD      BC, (HighScore)
    CALL    Math_CompareHLtoBC
    CP      1
    RET     NZ
    LD      (HighScore), HL  ; Set the maximum number of blocks to the current number of blocks    
    CALL    Sounds_ComplitedRow  
    RET
;----------------------------------------------------------------------
; Init variables
; INPUT: -
; OUTPUT: -
; MODIFIES: A, HL
;----------------------------------------------------------------------
Game_InitVariables:
    LD      H, 0
    LD      L, 0
    LD      (MaxPlacedBlocks), HL           ; Set the maximum number of blocks to 0
    LD      (HighScore), HL                 ; Set the high score to 0
    LD      A, 1
    LD      (SelectedLevel), A
    LD      (SelectedCanGrow), A            ; Init "Can grow" menù value
    LD      A, 0
    LD      (SelectedOrientation), A        ; Init "Orientation" menù value NORTH
    RET


; ------ CONSTANTS ------
ORIENT_NORTH:   EQU 0   ; Matrix as is (20 high, 10 wide)
ORIENT_SOUTH:   EQU 1   ; Upside down (20 high, 10 wide)
ORIENT_EAST:    EQU 2   ; Rotated 90° right (10 high, 20 wide)
ORIENT_WEST:    EQU 3   ; Rotated 90° left  (10 high, 20 wide)
TEXT_SCORE:
    DB "SCORE",0
TEXT_HIGH_SCORE_1:
    DB "HIGH ",0
TEXT_HIGH_SCORE_2:
    DB "SCORE",0
TEXT_LEVEL:
    DB "LEVEL",0
TEXT_GAME_OVER_1:
    DB "          ",0
TEXT_GAME_OVER_2:
    DB "   GAME   ",0
TEXT_GAME_OVER_3:
    DB "   OVER   ",0
TEXT_PAUSE:
    DB "   PAUSE  ",0
TEXT_BLOCKS:
    DB "BLKS ",0
TEXT_MAX_BLOCKS:
    DB "MAX  ",0
TEXT_EMPTY5:
    DB "     ",0
BUG_WORKAROUND:
    DB 0
BLOCK_COLORS:
    DEFB    TILE_BLOCK_BLUE      ; ID=0
    DEFB    TILE_BLOCK_YELLOW    ; ID=1
    DEFB    TILE_BLOCK_CYAN      ; ID=2
    DEFB    TILE_BLOCK_GREEN     ; ID=3
    DEFB    TILE_BLOCK_RED       ; ID=4
    DEFB    TILE_BLOCK_MAGENTA   ; ID=5
    DEFB    TILE_BLOCK_WHITE     ; ID=6
BLOCKS_TABLE:
        ; ID=0 => pezzo I
    DW      BLOCK_I_DEF_0
    DW      BLOCK_I_DEF_90
    DW      BLOCK_I_DEF_180
    DW      BLOCK_I_DEF_270

    ; ID=1 => pezzo O
    DW      BLOCK_O_DEF_0
    DW      BLOCK_O_DEF_90
    DW      BLOCK_O_DEF_180
    DW      BLOCK_O_DEF_270

    ; ID=2 => pezzo T
    DW      BLOCK_T_DEF_0
    DW      BLOCK_T_DEF_90
    DW      BLOCK_T_DEF_180
    DW      BLOCK_T_DEF_270

    ; ID=3 => pezzo S
    DW      BLOCK_S_DEF_0
    DW      BLOCK_S_DEF_90
    DW      BLOCK_S_DEF_180
    DW      BLOCK_S_DEF_270

    ; ID=4 => pezzo Z
    DW      BLOCK_Z_DEF_0
    DW      BLOCK_Z_DEF_90
    DW      BLOCK_Z_DEF_180
    DW      BLOCK_Z_DEF_270

    ; ID=5 => pezzo J
    DW      BLOCK_J_DEF_0
    DW      BLOCK_J_DEF_90
    DW      BLOCK_J_DEF_180
    DW      BLOCK_J_DEF_270

    ; ID=6 => pezzo L
    DW      BLOCK_L_DEF_0
    DW      BLOCK_L_DEF_90
    DW      BLOCK_L_DEF_180
    DW      BLOCK_L_DEF_270

BLOCK_3x3:
    DEFB    0,0
    DEFB    0,1
    DEFB    0,2
    DEFB    1,0
    DEFB    1,1
    DEFB    1,2
    DEFB    2,0
    DEFB    2,1
    DEFB    2,2
    DEFB    0xFF
BLOCK_4x4:
    DEFB    0,0
    DEFB    0,1
    DEFB    0,2
    DEFB    0,3
    DEFB    1,0
    DEFB    1,1
    DEFB    1,2
    DEFB    1,3
    DEFB    2,0
    DEFB    2,1
    DEFB    2,2
    DEFB    2,3
    DEFB    3,0
    DEFB    3,1
    DEFB    3,2 
    DEFB    3,3
    DEFB    0xFF
BLOCK_I_DEF_0:
    DEFB    0, 0   
    DEFB    0, 1   
    DEFB    0, 2   
    DEFB    0, 3   
    DEFB    0xFF   
BLOCK_I_DEF_90:
    DEFB    0,0
    DEFB    1,0
    DEFB    2,0
    DEFB    3,0
    DEFB    0xFF
BLOCK_I_DEF_180:
    DEFB    0,0
    DEFB    0,1
    DEFB    0,2
    DEFB    0,3
    DEFB    0xFF
BLOCK_I_DEF_270:
    DEFB    0,0
    DEFB    1,0
    DEFB    2,0
    DEFB    3,0
    DEFB    0xFF
BLOCK_O_DEF_0:
    DEFB    0,0
    DEFB    0,1
    DEFB    1,0
    DEFB    1,1
    DEFB    0xFF
BLOCK_O_DEF_90:
    DEFB    0,0
    DEFB    0,1
    DEFB    1,0
    DEFB    1,1
    DEFB    0xFF
BLOCK_O_DEF_180:
    DEFB    0,0
    DEFB    0,1
    DEFB    1,0
    DEFB    1,1
    DEFB    0xFF
BLOCK_O_DEF_270:
    DEFB    0,0
    DEFB    0,1
    DEFB    1,0
    DEFB    1,1
    DEFB    0xFF
BLOCK_T_DEF_0:
    DEFB    0, 0   
    DEFB    0, 1   
    DEFB    0, 2   
    DEFB    1, 1   
    DEFB    0xFF   
BLOCK_T_DEF_90:
    DEFB    0,1
    DEFB    1,0
    DEFB    1,1
    DEFB    2,1
    DEFB    0xFF
BLOCK_T_DEF_180:
    DEFB    0,1
    DEFB    1,0
    DEFB    1,1
    DEFB    1,2
    DEFB    0xFF
BLOCK_T_DEF_270:
    DEFB    0,0
    DEFB    1,0
    DEFB    1,1
    DEFB    2,0
    DEFB    0xFF
BLOCK_S_DEF_0:
    DEFB    0, 1   
    DEFB    0, 2   
    DEFB    1, 0   
    DEFB    1, 1   
    DEFB    0xFF   
BLOCK_S_DEF_90:
    DEFB    0,0
    DEFB    1,0
    DEFB    1,1
    DEFB    2,1
    DEFB    0xFF
BLOCK_S_DEF_180:
    DEFB    0,1
    DEFB    0,2
    DEFB    1,0
    DEFB    1,1
    DEFB    0xFF
BLOCK_S_DEF_270:
    DEFB    0,0
    DEFB    1,0
    DEFB    1,1
    DEFB    2,1
    DEFB    0xFF
BLOCK_Z_DEF_0:
    DEFB    0, 0   
    DEFB    0, 1   
    DEFB    1, 1   
    DEFB    1, 2   
    DEFB    0xFF   
BLOCK_Z_DEF_90:
    DEFB    0,1
    DEFB    1,0
    DEFB    1,1
    DEFB    2,0
    DEFB    0xFF
BLOCK_Z_DEF_180:
    DEFB    0,0
    DEFB    0,1
    DEFB    1,1
    DEFB    1,2
    DEFB    0xFF
BLOCK_Z_DEF_270:
    DEFB    0,1
    DEFB    1,0
    DEFB    1,1
    DEFB    2,0
    DEFB    0xFF
BLOCK_J_DEF_0:
    DEFB    0, 0   
    DEFB    0, 1   
    DEFB    0, 2   
    DEFB    1, 0   
    DEFB    0xFF   
BLOCK_J_DEF_90:
    DEFB    0,0
    DEFB    0,1
    DEFB    1,1
    DEFB    2,1
    DEFB    0xFF
BLOCK_J_DEF_180:
    DEFB    0,2
    DEFB    1,0
    DEFB    1,1
    DEFB    1,2
    DEFB    0xFF
BLOCK_J_DEF_270:
    DEFB    0,0
    DEFB    1,0
    DEFB    2,0
    DEFB    2,1
    DEFB    0xFF
BLOCK_L_DEF_0:
    DEFB    0, 0   
    DEFB    0, 1   
    DEFB    0, 2   
    DEFB    1, 2   
    DEFB    0xFF   
BLOCK_L_DEF_90:
    DEFB    0,1
    DEFB    1,1
    DEFB    2,0
    DEFB    2,1
    DEFB    0xFF
BLOCK_L_DEF_180:
    DEFB    0,0
    DEFB    1,0
    DEFB    1,1
    DEFB    1,2
    DEFB    0xFF
BLOCK_L_DEF_270:
    DEFB    0,0
    DEFB    0,1
    DEFB    1,0
    DEFB    2,0
    DEFB    0xFF
BLOCK_T:        EQU 2
BLOCK_I:        EQU 0
BLOCK_O:        EQU 1
BLOCK_S:        EQU 3
BLOCK_Z:        EQU 4
BLOCK_L:        EQU 5
BLOCK_J:        EQU 6

BLOCKS_WIDTH:
    DB  4           ; Block I - 0 Degrees
    DB  1           ; Block I - 90 Degrees
    DB  4           ; Block I - 180 Degrees
    DB  1           ; Block I - 270 Degrees
    DB  2           ; Block O - 0 Degrees
    DB  2           ; Block O - 90 Degrees
    DB  2           ; Block O - 180 Degrees
    DB  2           ; Block O - 270 Degrees
    DB  3           ; Block T - 0 Degrees
    DB  2           ; Block T - 90 Degrees
    DB  3           ; Block T - 180 Degrees
    DB  2           ; Block T - 270 Degrees
    DB  3           ; Block S - 0 Degrees
    DB  2           ; Block S - 90 Degrees
    DB  3           ; Block S - 180 Degrees
    DB  2           ; Block S - 270 Degrees
    DB  3           ; Block Z - 0 Degrees
    DB  2           ; Block Z - 90 Degrees
    DB  3           ; Block Z - 180 Degrees
    DB  2           ; Block Z - 270 Degrees
    DB  3           ; Block J - 0 Degrees
    DB  2           ; Block J - 90 Degrees
    DB  3           ; Block J - 180 Degrees
    DB  2           ; Block J - 270 Degrees
    DB  3           ; Block L - 0 Degrees
    DB  2           ; Block L - 90 Degrees
    DB  3           ; Block L - 180 Degrees
    DB  2           ; Block L - 270 Degrees
BLOCKS_HEIGHT:
    DB  1           ; Block I - 0 Degrees
    DB  4           ; Block I - 90 Degrees
    DB  1           ; Block I - 180 Degrees
    DB  4           ; Block I - 270 Degrees
    DB  2           ; Block O - 0 Degrees
    DB  2           ; Block O - 90 Degrees
    DB  2           ; Block O - 180 Degrees
    DB  2           ; Block O - 270 Degrees
    DB  2           ; Block T - 0 Degrees
    DB  3           ; Block T - 90 Degrees
    DB  2           ; Block T - 180 Degrees
    DB  3           ; Block T - 270 Degrees
    DB  2           ; Block S - 0 Degrees
    DB  3           ; Block S - 90 Degrees
    DB  2           ; Block S - 180 Degrees
    DB  3           ; Block S - 270 Degrees
    DB  2           ; Block Z - 0 Degrees
    DB  3           ; Block Z - 90 Degrees
    DB  2           ; Block Z - 180 Degrees
    DB  3           ; Block Z - 270 Degrees
    DB  2           ; Block J - 0 Degrees
    DB  3           ; Block J - 90 Degrees
    DB  2           ; Block J - 180 Degrees
    DB  3           ; Block J - 270 Degrees
    DB  2           ; Block L - 0 Degrees
    DB  3           ; Block L - 90 Degrees
    DB  2           ; Block L - 180 Degrees
    DB  3           ; Block L - 270 Degrees

LEVEL_DELAYS:
    DB 55,50,45,40,35,30,25,20,10,5    ; Level 1 → 10