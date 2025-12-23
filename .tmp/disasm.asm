L0000:       equ  0000h
L0D40:       equ  0D40h
L1133:       equ  1133h
L11C6:       equ  11C6h
L1259:       equ  1259h
L1B19:       equ  1B19h
L23D2:       equ  23D2h
L2447:       equ  2447h
LFB29:       equ  FB29h
LFD99:       equ  FD99h
LFECB:       equ  FECBh
LFEDA:       equ  FEDAh


             org 0D4Bh


0D4B L0D4B:
0D4B 25           DEC  H      
0D4C 18 F2        JR   L0D40  


0D4E 24           defb 24h    
0D4F 7C           defb 7Ch    
0D50 B7           defb B7h    
0D51 28           defb 28h    
0D52 15           defb 15h    
0D53 D9           defb D9h    
0D54 BC           defb BCh    
0D55 38           defb 38h    
0D56 05           defb 05h    
0D57 28           defb 28h    
0D58 03           defb 03h    
0D59 D9           defb D9h    
0D5A 18           defb 18h    
0D5B 0C           defb 0Ch    
0D5C 2E           defb 2Eh    
0D5D 00           defb 00h    
0D5E 67           defb 67h    


             org 0E31h


0E31 L0E31:
0E31 CD 5E 0E     CALL L0E5E  
0E34 CD DA FE     CALL LFEDA  
0E37 CD 3D 0F     CALL L0F3D  
0E3A 3E 01        LD   A,01h  
0E3C 32 99 FD     LD   (LFD99),A 
0E3F AF           XOR  A      
0E40 32 29 FB     LD   (LFB29),A 
0E43 CD CB FE     CALL LFECB  
0E46 21 44 26     LD   HL,2644h 
0E49 CD 33 11     CALL L1133  
0E4C C3 19 1B     JP   L1B19  


0E4F 43           defb 43h    
0E50 2D           defb 2Dh    
0E51 42           defb 42h    
0E52 49           defb 49h    
0E53 4F           defb 4Fh    
0E54 53           defb 53h    
0E55 20           defb 20h    
0E56 4C           defb 4Ch    
0E57 6F           defb 6Fh    
0E58 67           defb 67h    
0E59 6F           defb 6Fh    
0E5A 20           defb 20h    
0E5B 52           defb 52h    
0E5C 4F           defb 4Fh    
0E5D 4D           defb 4Dh    


0E5E L0E5E:
0E5E 21 C9 FC     LD   HL,FCC9h 
0E61 11 CA FC     LD   DE,FCCAh 
0E64 01 3F 00     LD   BC,003Fh 
0E67 36 00        LD   (HL),00h 
0E69 ED B0        LDIR        
0E6B 21 C1 FC     LD   HL,FCC1h 
0E6E AF           XOR  A      
0E6F L0E6F:
0E6F E5           PUSH HL     
0E70 B6           OR   (HL)   
0E71 L0E71:
0E71 21 00 40     LD   HL,4000h 
0E74 CD A5 0E     CALL L0EA5  
0E77 CC B2 0E     CALL Z,L0EB2 
0E7A 21 00 80     LD   HL,8000h 
0E7D CD A5 0E     CALL L0EA5  
0E80 CC B2 0E     CALL Z,L0EB2 
0E83 CB 7F        BIT  7,A    
0E85 28 06        JR   Z,L0E8D 
0E87 C6 04        ADD  A,04h  
0E89 CB 67        BIT  4,A    
0E8B 28 E4        JR   Z,L0E71 
0E8D L0E8D:
0E8D E1           POP  HL     
0E8E 23           INC  HL     
0E8F 3C           INC  A      
0E90 E6 03        AND  03h    
0E92 20 DB        JR   NZ,L0E6F 
0E94 C9           RET         


0E95 L0E95:
0E95 47           LD   B,A    
0E96 CD D2 23     CALL L23D2  
0E99 23           INC  HL     
0E9A F5           PUSH AF     
0E9B 78           LD   A,B    
0E9C CD D2 23     CALL L23D2  
0E9F 23           INC  HL     
0EA0 57           LD   D,A    
0EA1 F1           POP  AF     
0EA2 5F           LD   E,A    
0EA3 78           LD   A,B    
0EA4 C9           RET         


0EA5 L0EA5:
0EA5 E5           PUSH HL     
0EA6 CD 95 0E     CALL L0E95  
0EA9 21 41 42     LD   HL,4241h 
0EAC CD C6 11     CALL L11C6  
0EAF 78           LD   A,B    
0EB0 E1           POP  HL     
0EB1 C9           RET         


0EB2 L0EB2:
0EB2 E5           PUSH HL     
0EB3 F5           PUSH AF     
0EB4 21 D2 25     LD   HL,25D2h 
0EB7 CD 33 11     CALL L1133  
0EBA F1           POP  AF     
0EBB F5           PUSH AF     
0EBC 47           LD   B,A    
0EBD E6 03        AND  03h    
0EBF C6 30        ADD  A,30h  
0EC1 CD 59 12     CALL L1259  
0EC4 78           LD   A,B    
0EC5 CB 78        BIT  7,B    
0EC7 28 0F        JR   Z,L0ED8 
0EC9 3E 2E        LD   A,2Eh  
0ECB CD 59 12     CALL L1259  
0ECE 78           LD   A,B    
0ECF 0F           RRCA        
0ED0 0F           RRCA        
0ED1 E6 03        AND  03h    
0ED3 C6 30        ADD  A,30h  
0ED5 CD 59 12     CALL L1259  
0ED8 L0ED8:
0ED8 3E 0D        LD   A,0Dh  
0EDA CD 00 00     CALL L0000  


             org 0EFAh


0EFA L0EFA:
0EFA CD 47 24     CALL L2447  
0EFD F3           DI          
0EFE E1           POP  HL     
0EFF F1           POP  AF     
0F00 0E 00        LD   C,00h  
0F02 CD 34 0F     CALL L0F34  
0F05 28 02        JR   Z,L0F09 
0F07 CB E9        SET  5,C    
0F09 L0F09:
0F09 CD 34 0F     CALL L0F34  
0F0C 28 02        JR   Z,L0F10 
0F0E CB F1        SET  6,C    
0F10 L0F10:
0F10 CD 34 0F     CALL L0F34  
0F13 28 02        JR   Z,L0F17 
0F15 CB F9        SET  7,C    
0F17 L0F17:
0F17 47           LD   B,A    
0F18 E6 0C        AND  0Ch    
0F1A 5F           LD   E,A    
0F1B 78           LD   A,B    
0F1C 07           RLCA        
0F1D 07           RLCA        
0F1E 07           RLCA        
0F1F 07           RLCA        
0F20 E6 30        AND  30h    
0F22 B3           OR   E      
0F23 5F           LD   E,A    
0F24 7C           LD   A,H    
0F25 07           RLCA        
0F26 07           RLCA        
0F27 E6 03        AND  03h    
0F29 B3           OR   E      
0F2A 21 C9 FC     LD   HL,FCC9h 
0F2D 16 00        LD   D,00h  
0F2F 5F           LD   E,A    
0F30 19           ADD  HL,DE  
0F31 71           LD   (HL),C 
0F32 78           LD   A,B    
0F33 C9           RET         


0F34 L0F34:
0F34 C5           PUSH BC     
0F35 CD 95 0E     CALL L0E95  
0F38 7A           LD   A,D    
0F39 B3           OR   E      
0F3A 78           LD   A,B    
0F3B C1           POP  BC     
0F3C C9           RET         


0F3D L0F3D:
0F3D 21 C9 FC     LD   HL,FCC9h 
0F40 06 40        LD   B,40h  
0F42 L0F42:
0F42 7E           LD   A,(HL) 
0F43 CB 7F        BIT  7,A    
0F45 28 08        JR   Z,L0F4F 
0F47 E5           PUSH HL     
0F48 21 E5 25     LD   HL,25E5h 
0F4B CD 33 11     CALL L1133  
0F4E E1           POP  HL     
0F4F L0F4F:
0F4F 23           INC  HL     
0F50 10 F0        DJNZ L0F42  
0F52 C9           RET         


0F53 3E           defb 3Eh    
0F54 00           defb 00h    
0F55 21           defb 21h    
0F56 80           defb 80h    
0F57 F3           defb F3h    
0F58 77           defb 77h    
0F59 11           defb 11h    
0F5A 81           defb 81h    
0F5B F3           defb F3h    
0F5C 01           defb 01h    
0F5D 7D           defb 7Dh    


             org F38Fh


F38F LF38F:
F38F CD 98 F3     CALL LF398  
F392 08           EX   AF,AF' 
F393 F1           POP  AF     
F394 D3 A8        OUT  (00A8h),A 
F396 08           EX   AF,AF' 
F397 C9           RET         


F398 LF398:
F398 DD E9        JP   (IX)   


F39A 00           defb 00h    
F39B 00           defb 00h    
F39C 00           defb 00h    
F39D 00           defb 00h    
F39E 00           defb 00h    
F39F 00           defb 00h    
F3A0 00           defb 00h    
F3A1 00           defb 00h    
F3A2 00           defb 00h    
F3A3 00           defb 00h    
F3A4 00           defb 00h    
F3A5 00           defb 00h    
F3A6 00           defb 00h    
F3A7 00           defb 00h    
F3A8 00           defb 00h    
F3A9 00           defb 00h    
F3AA 00           defb 00h    
F3AB 00           defb 00h    
F3AC 00           defb 00h    
F3AD 00           defb 00h    
F3AE 27           defb 27h    
F3AF 1D           defb 1Dh    
F3B0 1D           defb 1Dh    
F3B1 18           defb 18h    
F3B2 00           defb 00h    
F3B3 00           defb 00h    
F3B4 00           defb 00h    
F3B5 00           defb 00h    
F3B6 00           defb 00h    
F3B7 00           defb 00h    
F3B8 08           defb 08h    
F3B9 00           defb 00h    
F3BA 00           defb 00h    
F3BB 00           defb 00h    
F3BC 00           defb 00h    
F3BD 00           defb 00h    
F3BE 18           defb 18h    
F3BF 00           defb 00h    
F3C0 20           defb 20h    
F3C1 00           defb 00h    
F3C2 00           defb 00h    
F3C3 00           defb 00h    
F3C4 1B           defb 1Bh    
F3C5 00           defb 00h    
F3C6 38           defb 38h    
F3C7 00           defb 00h    
F3C8 18           defb 18h    
F3C9 00           defb 00h    
F3CA 20           defb 20h    
F3CB 00           defb 00h    
F3CC 00           defb 00h    
F3CD 00           defb 00h    
F3CE 1B           defb 1Bh    
F3CF 00           defb 00h    
F3D0 38           defb 38h    
F3D1 00           defb 00h    
F3D2 08           defb 08h    
F3D3 00           defb 00h    
F3D4 00           defb 00h    
F3D5 00           defb 00h    
F3D6 00           defb 00h    
F3D7 00           defb 00h    
F3D8 1B           defb 1Bh    
F3D9 00           defb 00h    
F3DA 38           defb 38h    
F3DB 00           defb 00h    
F3DC 0A           defb 0Ah    
F3DD 01           defb 01h    
F3DE 00           defb 00h    
F3DF 02           defb 02h    
F3E0 E0           defb E0h    
F3E1 06           defb 06h    
F3E2 FF           defb FFh    
F3E3 03           defb 03h    
F3E4 36           defb 36h    
F3E5 07           defb 07h    
F3E6 F4           defb F4h    
F3E7 9F           defb 9Fh    
F3E8 01           defb 01h    
F3E9 0F           defb 0Fh    
F3EA 04           defb 04h    
F3EB 04           defb 04h    
F3EC 00           defb 00h    
F3ED 00           defb 00h    
F3EE 00           defb 00h    
F3EF 00           defb 00h    
F3F0 00           defb 00h    
F3F1 00           defb 00h    
F3F2 07           defb 07h    