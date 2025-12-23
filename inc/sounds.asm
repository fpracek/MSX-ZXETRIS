; ===================================================================
; ZXetris - 2025 Fausto Pracek
; ===================================================================

; *** SOUNDS.ASM ***


; ------ ROUTINES ------



; ----------------------------------------------------------
; Play block landed sound
; INPUT: -
; OUTPUT: -
; MODIFIES: A, B, C, DE, HL
; ----------------------------------------------------------
Sounds_BlockLanded:
        DI
        LD A, 7
        OUT (PSG_ADDR), A
        LD A, %00111110    
        OUT (PSG_DATA), A
        LD A, 0
        OUT (PSG_ADDR), A
        LD A, $60          
        OUT (PSG_DATA), A
        LD A, 1
        OUT (PSG_ADDR), A
        LD A, $01         
        OUT (PSG_DATA), A
        LD A, 8
        OUT (PSG_ADDR), A
        LD A, 15
        OUT (PSG_DATA), A
        LD BC, 2000
.Delay:
        DEC BC
        LD A, B
        OR C
        JP NZ, .Delay
        LD A, 8
        OUT (PSG_ADDR), A
        XOR A
        OUT (PSG_DATA), A
        EI
        RET
; ----------------------------------------------------------
; Play completed row sound
; INPUT: -
; OUTPUT: -
; MODIFIES: A, B, C, DE, HL
; ----------------------------------------------------------
Sounds_ComplitedRow:
        DI
        LD A, 7
        LD C, PSG_ADDR
        OUT (C), A
        LD A, %00111100
        LD C, PSG_DATA
        OUT (C), A
        LD A, 0            
        OUT (PSG_ADDR), A
        LD A, 0xF0         
        OUT (PSG_DATA), A
        LD A, 1            
        OUT (PSG_ADDR), A
        LD A, 0x01
        OUT (PSG_DATA), A
        LD A, 8
        OUT (PSG_ADDR), A
        LD A, 15
        OUT (PSG_DATA), A
        LD A, 6
        OUT (PSG_ADDR), A
        LD A, 0x1F         
        OUT (PSG_DATA), A
        LD A, 9
        OUT (PSG_ADDR), A
        LD A, 10
        OUT (PSG_DATA), A
        LD BC, 8000
.DelayLoop:
        DEC BC
        LD A, B
        OR C
        JP NZ, .DelayLoop
        LD A, 8
        OUT (PSG_ADDR), A
        XOR A
        OUT (PSG_DATA), A

        LD A, 9
        OUT (PSG_ADDR), A
        OUT (PSG_DATA), A
        EI
        RET
; ----------------------------------------------------------
; Play game over sound
; Effetto "game over": tono discendente su canale A
; ----------------------------------------------------------
Sounds_GameOver:
        DI
        LD A, 7
        OUT (PSG_ADDR), A
        LD A, %00111110  
        OUT (PSG_DATA), A
        LD A, 8
        OUT (PSG_ADDR), A
        LD A, 15
        OUT (PSG_DATA), A
        LD DE, 200

.ToneSweepLoop:
        LD A, 0
        OUT (PSG_ADDR), A
        LD A, E
        OUT (PSG_DATA), A
        LD A, 1
        OUT (PSG_ADDR), A
        LD A, D
        OUT (PSG_DATA), A
        LD BC, 70
.Delay:
        DEC BC
        LD A, B
        OR C
        JP NZ, .Delay
        INC DE
        LD A, D
        CP 8   
        JP C, .ToneSweepLoop
        LD A, 8
        OUT (PSG_ADDR), A
        XOR A
        OUT (PSG_DATA), A
        EI
        RET







; ************************************************


; ──────────────────────────────────────────────────────────────
; ZXetris - PSG music (menu) - non-blocking tick-based
; ──────────────────────────────────────────────────────────────

; === BIOS ===
GICINI  EQU #0090
;WRTPSG  EQU #0093
RDPSG   EQU #0096

; === ROM/System ===
DEFHZ   EQU #002B          ; bit0: 1=50Hz, 0=60Hz

; === Costanti ===
REST    EQU 254
ENDPAT  EQU 255

; volumi di default
VOL_A_DEFAULT EQU 10
VOL_B_DEFAULT EQU 8
VOL_C_DEFAULT EQU 8

; ──────────────────────────────────────────────────────────────
; Inizializzazione PSG + tempo
; ──────────────────────────────────────────────────────────────
Sounds_PSG_Init:
        CALL GICINI

        ; Mixer: toni on (A/B/C), noise off; preserva bit 6-7
        LD  A,7
        CALL RDPSG          ; A = val reg#7
        AND %11000000
        OR  %00111000
        LD  E,A
        LD  A,7
        CALL WRTPSG

        ; Volumi iniziali
        LD  A,8   
        LD E,VOL_A_DEFAULT
        CALL WRTPSG
        LD  A,9  
        LD E,VOL_B_DEFAULT
        CALL WRTPSG
        LD  A,10
        LD E,VOL_C_DEFAULT
        CALL WRTPSG

        ; salva volumi runtime
        LD  A,VOL_A_DEFAULT
        LD (Psg_VolA),A
        LD  A,VOL_B_DEFAULT
        LD (Psg_VolB),A
        LD  A,VOL_C_DEFAULT
        LD (Psg_VolC),A

        ; Tick per croma: 12@60Hz, 10@50Hz
        LD  A,(DEFHZ)
        AND 1
        JR  Z,.is60
        LD  A,10
        JR  .set
.is60:  LD  A,12
.set:   LD  (Psg_TickPerCroma),A
        LD  A,0
        LD  (Psg_Playing),A
        RET

; ──────────────────────────────────────────────────────────────
; Avvia il motivo di menu (imposta basi/puntatori/contatori)
; ──────────────────────────────────────────────────────────────
Sounds_PSG_StartMenuTune:
        ; A
        LD  HL,SeqA
        LD  (Psg_A_Base),HL
        LD  (Psg_A_Ptr),HL
        XOR A
        LD  (Psg_A_Ticks),A

        ; B
        LD  HL,SeqB
        LD  (Psg_B_Base),HL
        LD  (Psg_B_Ptr),HL
        XOR A
        LD  (Psg_B_Ticks),A

        ; C
        LD  HL,SeqC
        LD  (Psg_C_Base),HL
        LD  (Psg_C_Ptr),HL
        XOR A
        LD  (Psg_C_Ticks),A
        LD  A,1
        LD  (Psg_Playing),A
        RET

; ──────────────────────────────────────────────────────────────
; Da chiamare 1 volta per frame (VBlank o main loop del titolo)
; ──────────────────────────────────────────────────────────────
Sounds_PSG_Tick:
        LD  A,(Psg_Playing)
        OR  A
        RET Z
        CALL PSG_StepA
        CALL PSG_StepB
        CALL PSG_StepC
        RET

; ── Step generici per canale A/B/C ────────────────────────────
PSG_StepA:
        LD  HL,Psg_A_Ticks
        LD  A,(HL)
        OR  A
        JR  Z,.fetch
        DEC (HL)
        RET
.fetch: LD  HL,(Psg_A_Ptr)
.read:  LD  A,(HL)
        CP  ENDPAT
        JR  NZ,.notend
        LD  HL,(Psg_A_Base)
        LD  (Psg_A_Ptr),HL
        JR  .read
.notend:
        INC HL
        LD  D,(HL)          ; durata in crome
        INC HL
        LD  (Psg_A_Ptr),HL
        CP  REST
        JR  Z,.mute
        CALL GetPeriodHL    ; A=nota -> HL=periodo
        LD   B,0            ; reg base A (0/1)
        CALL WriteToneHL
        ; volume
        LD   A,(Psg_VolA)
        LD E,A
        LD   A,8
        CALL WRTPSG
        JR  .setdur
.mute:  LD   A,8
        LD E,0
        CALL WRTPSG
.setdur:
        LD  A,D
        CALL MulByTick
        LD  (Psg_A_Ticks),A
        RET

PSG_StepB:
        LD  HL,Psg_B_Ticks
        LD  A,(HL)
        OR  A
        JR  Z,.fetch
        DEC (HL)
        RET
.fetch: LD  HL,(Psg_B_Ptr)
.read:  LD  A,(HL)
        CP  ENDPAT
        JR  NZ,.notend
        LD  HL,(Psg_B_Base)
        LD  (Psg_B_Ptr),HL
        JR  .read
.notend:
        INC HL
        LD  D,(HL)
        INC HL
        LD  (Psg_B_Ptr),HL
        CP  REST
        JR  Z,.mute
        CALL GetPeriodHL
        LD   B,2            ; reg base B (2/3)
        CALL WriteToneHL
        LD   A,(Psg_VolB)
        LD E,A
        LD   A,9
        CALL WRTPSG
        JR  .setdur
.mute:  LD   A,9
        LD E,0
        CALL WRTPSG
.setdur:
        LD  A,D
        CALL MulByTick
        LD  (Psg_B_Ticks),A
        RET

PSG_StepC:
        LD  HL,Psg_C_Ticks
        LD  A,(HL)
        OR  A
        JR  Z,.fetch
        DEC (HL)
        RET
.fetch: LD  HL,(Psg_C_Ptr)
.read:  LD  A,(HL)
        CP  ENDPAT
        JR  NZ,.notend
        LD  HL,(Psg_C_Base)
        LD  (Psg_C_Ptr),HL
        JR  .read
.notend:
        INC HL
        LD  D,(HL)
        INC HL
        LD  (Psg_C_Ptr),HL
        CP  REST
        JR  Z,.mute
        CALL GetPeriodHL
        LD   B,4            ; reg base C (4/5)
        CALL WriteToneHL
        LD   A,(Psg_VolC)
        LD E,A
        LD   A,10
        CALL WRTPSG
        JR  .setdur
.mute:  LD   A,10
        LD E,0
        CALL WRTPSG
.setdur:
        LD  A,D
        CALL MulByTick
        LD  (Psg_C_Ticks),A
        RET

; ──────────────────────────────────────────────────────────────
; Utilità PSG
; ──────────────────────────────────────────────────────────────
WriteToneHL:
        ; IN: HL=periodo, B=reg base (0/2/4)
        LD   D,B
        LD   A,D        ; reg low
        LD   E,L
        CALL WRTPSG
        LD   A,D
        INC  A          ; reg high
        LD   D,A
        LD   A,H
        AND  0x0F       ; solo 4 bit
        LD   E,A
        LD   A,D
        CALL WRTPSG
        RET

GetPeriodHL:
        ; IN: A = indice nota (0..59), OUT: HL = periodo
        LD   L,A
        LD   H,0
        ADD  HL,HL
        LD   DE,NotePeriods
        ADD  HL,DE
        LD   E,(HL)
        INC  HL
        LD   D,(HL)
        EX   DE,HL
        RET

MulByTick:
        ; A = n_crome -> A = n_crome * (Psg_TickPerCroma)
        LD   B,A
        XOR  A
        LD   HL,Psg_TickPerCroma
.mlp:   ADD  A,(HL)
        DJNZ .mlp
        RET

Sounds_PSG_AllOff:
        LD A,8
        LD E,0
        CALL WRTPSG
        LD A,9
        LD E,0
        CALL WRTPSG
        LD A,10
        LD E,0
        CALL WRTPSG
        RET

Sounds_PSG_HardMuteSafe:
        ; segnala: non suonare più
        XOR A
        LD  (Psg_Playing),A

        ; disabilita interrupt per evitare che ISR tocchi il PSG durante il mute
        DI

        ; fai 3 pass per sicurezza (3 frame virtuali)
        LD  B,3
.muteloop:

        ; volumi = 0 (bit4=0 => niente envelope)
        LD A,8
        LD E,0
        CALL WRTPSG

        LD A,9
        LD E,0
        CALL WRTPSG

        LD A,10
        LD E,0
        CALL WRTPSG

        ; mixer: disabilita TONE+NOISE su A/B/C, preserva bit 6-7 (I/O)
        LD  A,7
        CALL RDPSG            ; A = reg7 corrente
        AND %11000000         ; preserva I/O
        OR  %00111111         ; 0..5 = 1 => tone off + noise off
        LD  E,A
        LD  A,7
        CALL WRTPSG

        ; envelope off: azzera periodo e (ri)scrivi shape neutra
        ; (non necessario con volumi=0, ma evita code se qualcuno rimette bit4)
        LD  A,11
        LD  E,0
        CALL WRTPSG

        LD  A,12
        LD  E,0
        CALL WRTPSG

        LD  A,13
        LD  E,0
        CALL WRTPSG

        ; opzionale: porta i periodi a valore safe (inutile ma innocuo)
        ; canale A
        LD  A,0
        LD  E,0
        CALL WRTPSG
        LD  A,1
        LD  E,0
        CALL WRTPSG

        ; canale B
        LD  A,2
        LD  E,0
        CALL WRTPSG
        LD  A,3
        LD  E,0
        CALL WRTPSG

        ; canale C
        LD  A,4
        LD  E,0
        CALL WRTPSG
        LD  A,5
        LD  E,0
        CALL WRTPSG

        DJNZ .muteloop

        ; riabilita interrupt
        EI
        RET
; ──────────────────────────────────────────────────────────────
;  TABELLA PERIODI (AY-3-8910, C2..B6) 12*5 = 60 voci, DW little-endian
; ──────────────────────────────────────────────────────────────
NotePeriods:
    DW 1710,1614,1524,1438,1357,1281,1209,1141,1077,1017,960,906
    DW 855,807,762,719,679,641,605,571,539,508,480,453
    DW 428,404,381,360,339,320,302,285,269,254,240,226
    DW 214,202,190,180,170,160,151,143,135,127,120,113
    DW 107,101,95,90,85,80,76,71,67,64,60,57

; ──────────────────────────────────────────────────────────────
;  SEQUENZE NOTE (nota, durata_in_crome) ... ENDPAT=255, REST=254
;  Mappa indici: 0=C2, 1=C#2, ... 12=C3, ... 24=C4, ... 36=C5, ... 48=C6
; ──────────────────────────────────────────────────────────────

; Melodia (E minor feel), 4 battute x 8 crome, finale con 1/4
SeqA:
    DB 40,1,43,1,47,1,52,1,50,1,47,1,48,1,45,1
    DB 43,1,47,1,50,1,55,1,54,1,50,1,52,1,48,1
    DB 47,1,50,1,54,1,59,1,57,1,54,1,55,1,52,1
    DB 50,1,48,1,47,1,45,1,43,1,42,1,43,1,40,2
    DB ENDPAT

; Arpeggio continuo su triadi (8 crome per battuta) x4 battute
SeqB:
    DB 28,1,23,1,28,1,31,1,35,1,31,1,28,1,23,1
    DB 28,1,23,1,28,1,31,1,35,1,31,1,28,1,23,1
    DB 28,1,23,1,28,1,31,1,35,1,31,1,28,1,23,1
    DB 28,1,23,1,28,1,31,1,35,1,31,1,28,1,23,1
    DB ENDPAT

; Basso a mezze battute (4 crome ciascuna)
SeqC:
    DB 16,4,11,4,12,4,7,4,14,4,9,4,11,4,16,4
    DB ENDPAT






; ------ CONSTANTS ------
PSG_ADDR EQU 0xA0   ; Porta indirizzo PSG
PSG_DATA EQU 0xA1   ; Porta dati PSG
SONG:
        INCBIN "music.pt3"

