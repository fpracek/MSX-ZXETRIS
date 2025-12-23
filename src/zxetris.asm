; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** ZXETRIS.ASM ***

; --- INIT ROM ---
	ORG 0x4000
	
	DB "AB"									; ID for auto-executable ROM
	DW Begin								; Main program execution address.
	DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 					; Unused

    INCLUDE "fpmsxlib.asm"					; Include FPMSXLIB librariy
    INCLUDE "bios.asm"						; Include BIOS definitions
	INCLUDE "hooks.asm"						; Include hooks library
    INCLUDE "tiles.asm"                     ; Include tiles definitions
    INCLUDE "vdp.asm"                       ; Include screen library   
    INCLUDE "menu.asm"                      ; Include menu library
    INCLUDE "utils.asm"                     ; Include utilities library
    INCLUDE "game.asm"                      ; Include game library
    ;INCLUDE "PT3play.asm"                   ; Include PT3 player library
    INCLUDE "sounds.asm"                    ; Include sounds library

Begin:
    XOR     A
    LD      HL, NumberValue+5
    LD      (HL), A                    ; Set number value to 0
    LD      A, 0x5A
    LD      (Seed), A                     ; Set random seed

    CALL    Sounds_PSG_Init
    

    ;CALL    Sounds_InitPT3Music             ; Initialize PT3 music
    LD      A, 0
    LD      (CLIKSW), A                     ; Set keyboard click sound off

    CALL    InstallVBlankHook               ; Install the VBlank hook
    CALL    Game_InitVariables              ; Initialize the screen
    
    CALL    VDP_SetScreen2                  ; Screen initialization

    CALL    VDP_LoadTiles                   ; Load tiles into RAM
    CALL    SetPatternColors                ; Set pattern colors

ShowMenu:
    CALL    Menu_Show
GameStart:
    CALL    Game_ResetVariables             ; Reset game variables
    CALL    Game_SetStartValues             ; Set start values
    CALL    Game_ShowGameField              ; Show game field
    CALL    Game_MatrixInit                 ; Initialize game matrix
    CALL    Utils_ChooseRandomBlock         ; Choose a random block
    
    LD      A, 1
    LD      (GameSessionActive), A  ; Set game session to active
GameLoop:
    LD      A, (GameOver)
    CP      1
    JP      Z, Game_ShowGameOver
    LD      A, (ShowNextBlock)
    CP      0
    JR      Z, .Next


    LD      A, 1
    LD      HL, (PlacedBlocks)
    CALL    Math_AddAToHL
    LD      (PlacedBlocks), HL              ; Upgrade placed blocks counter
    LD      BC, (MaxPlacedBlocks)
    CALL    Math_CompareHLtoBC
    CP      1
    JR      NZ, .Next
    LD      (MaxPlacedBlocks), HL 


.Next:
    XOR     A
    LD      (RefreshGameField), A
    CALL    Game_CheckAndMarkCompletedRows
    LD      A, (CompletedRows)
    CP      0
    JR      Z, .Continue
    LD      A, 1
    LD      (RefreshGameField), A
    CALL    Game_RemoveCompletedRows
    CALL    Game_CheckAndMarkCompletedRows
    LD      A, (CompletedRows)
    CP      0
    JR      Z, .Continue
    LD      A, 2
    LD      (RefreshGameField), A
    CALL    Game_RemoveCompletedRows
    CALL    Game_CheckAndMarkCompletedRows
    LD      A, (CompletedRows)
    CP      0
    JR      Z, .Continue
    LD      A, 3
    LD      (RefreshGameField), A
    CALL    Game_RemoveCompletedRows
    CALL    Game_CheckAndMarkCompletedRows
    LD      A, (CompletedRows)
    CP      0
    JR      Z, .Continue
    LD      A, 4
    LD      (RefreshGameField), A
    CALL    Game_RemoveCompletedRows
.Continue:
    LD      A, (RefreshGameField)
    CP      0
    JR      Z, .Continue2
    LD      A, (RefreshGameField)
    CALL    Game_ScoreUpdate
    XOR     A
    LD      (RefreshGameField), A
    LD      A, 1
    LD      (ForcePrintMatrixRepaintAll), A
    CALL    Game_PrintMatrix
.Continue2:
    LD      A, (NextBlock)
    LD      (CurrentBlock), A
    CALL    Utils_ChooseRandomBlock       ; Choose a random block
    LD      A, (NextBlock)
    CALL    Game_UpdateNextBlockInfo
    CALL    Game_SetNextBoxPosition
    CALL    Game_ShowNextBlockOnBox
    CALL    Game_PlaceBlockAtTop         ; Place the block at the top
.MoveBlock:
    LD      A, (ShowNextBlock)
    CP      1
    JP      Z, GameLoop
    CALL    Game_Interaction
    JP      .MoveBlock    
; END ROM
	DS      0x8000 - $               ; Fill the rest of the ROM with 0x00    

; VARIABLES RAM AREA
    INCLUDE "vars.asm"              ; Include variables definitions												

