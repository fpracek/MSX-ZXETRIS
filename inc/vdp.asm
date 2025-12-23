; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** SCREEN.ASM ***

; ------ ROUTINES ------

;---------------------------------------------------------------------------
; Set screen 2
; INPUT: -
; OUTPUT: -
; MODIFIES: A, DE, HL, BC
;---------------------------------------------------------------------------
VDP_SetScreen2:
    DI                    
    LD   A,2
    CALL CHGMOD     ; SCREEN 2
	LD   A, 1       
	LD   C, 7       
	CALL WRTVDP     ; Set borders color to black
    EI
    RET
;------------------------------------------------------------------------
; Load tiles from ROM to VRAM
; INPUT: -
; OUTPUT: -
; MODIFIES: DE, HL, BC
;------------------------------------------------------------------------
VDP_LoadTiles:  


        ; ------- page 0 (0x0000 + 0x0100) ------------
        LD   HL,TILES          ; RAM address
        LD   DE,0100h          ; VRAM address
        LD   BC,600            ; 64*8 byte
        CALL LDIRVM     

        ; ------- page 1 (0x0800 + 0x0100) ------------
        LD   HL,TILES
        LD   DE,0900h
        LD   BC,600
        CALL LDIRVM     

        ; ------- page 2  (0x1000 + 0x0100) ------------
        LD   HL,TILES
        LD   DE,1100h
        LD   BC,600
        CALL LDIRVM

        RET


;------------------------------------------------------------------------
; Clear screen
; INPUT: -
; OUTPUT: -
; MODIFIES: A, DE, HL, BC
;------------------------------------------------------------------------
VDP_ClearScreen:
	LD   A,0                 ; pattern 0 = spazio
	LD   BC,768              ; 32 × 24 celle
	LD   HL,1800h            ; Name Table base
	CALL FILVRM               ; FILVRM   (BIOS)
	RET
;------------------------------------------------------------------------
; Set pattern colors
; INPUT: -
; OUTPUT: -
; MODIFIES: A, DE, HL, BC
;------------------------------------------------------------------------
SetPatternColors:
    ; Clear name table
    LD      A, 0xF1
    LD      BC, 6144           ; 256 patterns * 3 banks
    LD      HL, $2000
    CALL    FILVRM
	; Set pattern tiles colors       
	LD      D, TILE_BLOCK_BLUE
    LD      E, TILE_COLOR_BLUE
    CALL    VDP_SetPatternColor
	LD      D, TILE_BLOCK_RED
    LD      E, TILE_COLOR_RED
    CALL    VDP_SetPatternColor
	LD      D, TILE_BLOCK_MAGENTA
    LD      E, TILE_COLOR_MAGENTA
    CALL    VDP_SetPatternColor
	LD      D, TILE_BLOCK_GREEN
    LD      E, TILE_COLOR_GREEN
    CALL    VDP_SetPatternColor
	LD      D, TILE_BLOCK_CYAN
    LD      E, TILE_COLOR_CYAN
    CALL    VDP_SetPatternColor
	LD      D, TILE_BLOCK_YELLOW
    LD      E, TILE_COLOR_YELLOW
    CALL    VDP_SetPatternColor
	LD      D, TILE_BLOCK_WHITE
    LD      E, TILE_COLOR_WHITE
    CALL    VDP_SetPatternColor
	LD      D, TILE_HORIZONTAL_WALL
    LD      E, 0xF6
    CALL    VDP_SetPatternColor
	LD      D, TILE_VERTICAL_WALL
    LD      E, 0xF6
    CALL    VDP_SetPatternColor
	LD      D, TILE_BLOCK_ROW_COMPLETED
    LD      E, 0x66
    CALL    VDP_SetPatternColor
	LD      D, TILE_BLOCK_ROW_EMPTY
    LD      E, 0x11
    CALL    VDP_SetPatternColor
	
	RET
; --------------------------------------------------------------------------
; Sets the color for a full pattern (8 lines) in SCREEN 2
;
; INPUT:
;   D = pattern number (0–255)
;   E = color byte: high nibble = background, low nibble = foreground
; OUTPUT: -
; MODIFIES:
;   A, HL, BC
; --------------------------------------------------------------------------
VDP_SetPatternColor:
	; Calculate VRAM address: $2000 + (pattern * 8)
	LD      A, D
	LD      L, A
	LD      H, 0
	ADD     HL, HL           ; *2
	ADD     HL, HL           ; *4
	ADD     HL, HL           ; *8 → HL = D * 8
	PUSH    DE
	LD      DE, $2000
	ADD     HL, DE           ; HL = final address in Color Table
	POP     DE
	PUSH	HL
	; Write E (color byte) 8 times for page 0
	LD      B, 8
.SetLoopPage0:
	LD      A, E
	CALL    WRTVRM
	INC     HL
	DJNZ    .SetLoopPage0
	POP     HL
	PUSH	DE
	LD      DE, 2048
	ADD     HL, DE           ; HL = final address in Color Table
	POP		DE
	PUSH	HL
	; Write E (color byte) 8 times for page 1
	LD      B, 8
.SetLoopPage1:
	LD      A, E
	CALL    WRTVRM
	INC     HL
	DJNZ    .SetLoopPage1
	POP     HL
	PUSH	DE
	LD      DE, 2048
	ADD     HL, DE           ; HL = final address in Color Table
	POP		DE
	; Write E (color byte) 8 times for page 2
	LD      B, 8
.SetLoopPage2:
	LD      A, E
	CALL    WRTVRM
	INC     HL
	DJNZ    .SetLoopPage2		
	RET
		
; ------------------------------------------------------------------
; Put a character on  screen
; INPUT:
;  A = ASCII code
;  D = Row
;  E = Column 
;  OUTPUT: -
;  MODIFY: -
; ------------------------------------------------------------------
VDP_PutChar:

	PUSH	AF
	PUSH	BC
	PUSH	DE
	PUSH	HL
    ; HL = D * 32
    LD      H, 0
    LD      L, D
    ADD     HL, HL           ; *2
    ADD     HL, HL           ; *4
    ADD     HL, HL           ; *8
    LD      B, H
    LD      C, L             ; save HL = D*8 into BC
    ADD     HL, HL           ; *16
    ADD     HL, BC           ; +8 = *24
    ADD     HL, BC           ; +8 = *32 → HL = D * 32
    LD      B, 0
    LD      C, E             ; C = col
    ADD     HL, BC           ; HL = D*32 + E
    LD      DE, $1800
    ADD     HL, DE           ; HL = VRAM address
    CALL    WRTVRM
	POP     HL
	POP		DE
	POP		BC
	POP     AF
    RET

;------------------------------------------------------------------------
; Print string
; INPUT:
;  HL: String address
;  D: Y position
;  E: X position
; OUTPUT: -
; MODIFIES: DE, HL, BC
;------------------------------------------------------------------------
VDP_PrintString:
    LD      A, (HL)            ; Load address of current string position to A
    OR      A                  ; Flag updating in base of A value
    RET     Z          
    PUSH    AF
    ;SUB     27
    CALL 	VDP_PutChar
    POP     AF
    INC     E
    INC     HL                 	; Current string position address set to next element
    JR   	VDP_PrintString     ; Loop repeat







; ------ CONSTANTS ------
VDP_DATA    EQU 098h        ; porta dati
VDP_CTRL    EQU 099h        ; porta controllo

NAME_BASE   EQU 1800h        ; base della Name Table in SCREEN 2