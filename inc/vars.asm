; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** VARS.ASM ***

    ORG 0xC000  

; General variables
Seed:                       EQU $
NumberValue:                EQU Seed + 1            ; 6 byte (5+1 terminatore)
LastKbdKeyPressed:          EQU NumberValue + 6
GameSessionActive:          EQU LastKbdKeyPressed + 1
RefreshGameField:           EQU GameSessionActive + 1

; Game variables
Matrix:                     EQU RefreshGameField + 1
TempMatrix:                 EQU Matrix + 200
CurrentBlockRotation:       EQU TempMatrix + 200
SavedY:                     EQU CurrentBlockRotation + 1
SavedX:                     EQU SavedY + 1
MaxPlacedBlocks:            EQU SavedX + 1
SelectedLevel:              EQU MaxPlacedBlocks + 2
SelectedCanGrow:            EQU SelectedLevel + 1
SelectedOrientation:        EQU SelectedCanGrow + 1
NextBlock:                  EQU SelectedOrientation + 1
GameOver:                   EQU NextBlock + 1
CompletedRows:              EQU GameOver + 1
FrameCounter:               EQU CompletedRows + 1
SecondsCounter:             EQU FrameCounter + 1
MinutesCounter:             EQU SecondsCounter + 1
PlacedBlocks:               EQU MinutesCounter + 1
Score:                      EQU PlacedBlocks + 2
HighScore:                  EQU Score + 2
BlockSpeed:                 EQU HighScore + 2
BlockFrameCounter:          EQU BlockSpeed + 1
Level:                      EQU BlockFrameCounter + 1
ShowNextBlock:              EQU Level + 1
CurrentMatrixOrientation:   EQU ShowNextBlock + 1
ForcePrintMatrixRepaintAll: EQU CurrentMatrixOrientation + 1
CurrentBlock:               EQU ForcePrintMatrixRepaintAll + 1
ColorOfBlock:               EQU CurrentBlock + 1
CurrentBlockTable:          EQU ColorOfBlock + 1     ; 2 words = 4 bytes
NextBlockTable:             EQU CurrentBlockTable + 4
PrintMatrixMaxRow:          EQU NextBlockTable + 4
NextBlockXPosition:         EQU PrintMatrixMaxRow + 1
NextBlockYPosition:         EQU NextBlockXPosition + 1
MoveToBottomInAction:       EQU NextBlockYPosition + 1

; Tiles variables
CurrentWallTile:            EQU MoveToBottomInAction + 1
LevelBlocksCounter:         EQU CurrentWallTile + 1
NextBlockColor:             EQU LevelBlocksCounter + 1
TempXBlocPosition:          EQU NextBlockColor + 1
BlockLeftMoving:            EQU TempXBlocPosition + 1

; Hooks variables
OldHook:                    EQU BlockLeftMoving + 1   ; 5 bytes
TitleTimer:                 EQU OldHook + 5

; Menu variables
TitleMatrix:                EQU TitleTimer + 1        ; 175 bytes
SelectedOption:             EQU TitleMatrix + 175
PressSpaceToStartLabel:     EQU SelectedOption + 1
BlinkingCounter:            EQU PressSpaceToStartLabel + 1

; Sound variables
SongStart:                  EQU BlinkingCounter + 1
SongNow:                    EQU SongStart + 2
SongTickCounter:            EQU SongNow + 2
PsgChannel:                 EQU SongTickCounter + 1

; ───────── Music Engine (PSG) ─────────
Psg_TickPerCroma:          EQU PsgChannel + 1        ; quanti frame vale 1 croma (adattato a 50/60 Hz)

; Canale A (melodia)
Psg_A_Ptr:                 EQU Psg_TickPerCroma + 1  ; 2 byte - puntatore corrente
Psg_A_Base:                EQU Psg_A_Ptr + 2         ; 2 byte - inizio pattern (per loop)
Psg_A_Ticks:               EQU Psg_A_Base + 2        ; 1 byte - tick rimanenti

; Canale B (arpeggio)
Psg_B_Ptr:                 EQU Psg_A_Ticks + 1
Psg_B_Base:                EQU Psg_B_Ptr + 2
Psg_B_Ticks:               EQU Psg_B_Base + 2

; Canale C (basso)
Psg_C_Ptr:                 EQU Psg_B_Ticks + 1
Psg_C_Base:                EQU Psg_C_Ptr + 2
Psg_C_Ticks:               EQU Psg_C_Base + 2

; Volumi runtime (0..15) — opzionali, per fare fade o bilanci
Psg_VolA:                  EQU Psg_C_Ticks + 1
Psg_VolB:                  EQU Psg_VolA + 1
Psg_VolC:                  EQU Psg_VolB + 1

Psg_Playing:               EQU Psg_VolC + 1
__RAM_END:                 EQU Psg_Playing + 1
RAM_Size:                  EQU __RAM_END - $C000





