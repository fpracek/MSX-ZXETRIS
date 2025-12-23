; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** BIOS.ASM ***

; ------ ROUTINES ADDRESSES ------
CHGMOD          EQU 0x005F     ; Screen mode change
LDIRVM          EQU 0x005C     ; block transfer RAM→VRAM
HTIMI           EQU 0xFD9F     ; VBLANK hook address
WRTVRM          EQU 0x004D     ; Write to VRAM
FILVRM          EQU 0x0056     ; Fill VRAM with a byte
WRTVDP          EQU 0x0047     ; Write to VDP register
CLIKSW	        EQU 0xF3DB	   ; Set keyboard click sound on/off (0 = off, 255 = on)
WRTPSG          EQU 0x0093     ; Write to PSG register


; ------ VALEUS ADDRESSES ------
NEWKEY:			EQU 0xFBE5										; Pressed key