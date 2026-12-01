; MsPacIsBack variation physical chip: pacman.6e
; Raw loader origin $0000; 4096 bytes. Z80; SjASMPlus.
; U5/U6/U7 are scrambled storage, not direct CPU addresses.
; Initial reconstruction: byte declarations with verified reference hints.
; Hints are present only where the flat reference bytes match this region.
; No claim is made that the complete game has been analyzed.
    ORG $0000
CHIP_PACMAN_6E_START:
RESET:
    DI                         ; $0000: startup begins with interrupts disabled.
    LD A,$3F                   ; $0001: stock interrupt-vector page (not bootleg 00).
    LD I,A                     ; $0003: IM2 uses page 3F; do not substitute IM1.
    JP $230B                   ; $0005: startup/self-test entry.
    DB $77 ; $0008 | reference: ld      (hl),a		; store A
    DB $23 ; $0009 | reference: inc     hl		; next memory
    DB $10,$FC ; $000A | reference: djnz    #0008           ; loop until B == #00
    DB $C9 ; $000C | reference: ret     		; return
    DB $C3,$0E,$07 ; $000D | reference: jp      #070e		; sets up difficulty
    DB $85 ; $0010 | reference: add     a,l		; Add L into A
    DB $6F ; $0011 | reference: ld      l,a		; copy result into L
    DB $3E,$00 ; $0012 | reference: ld      a,#00		; A := #00
    DB $8C ; $0014 | reference: adc     a,h		; Add with carry into H
    DB $67 ; $0015 | reference: ld      h,a		; copy result into H
    DB $7E ; $0016 | reference: ld      a,(hl)		; load A with value in HL
    DB $C9 ; $0017 | reference: ret     		; return
    DB $78 ; $0018 | reference: ld	a,b		; load A with B
    DB $87 ; $0019 | reference: add	a,a		; double it
    DB $D7 ; $001A | reference: rst	#10		; A:= data in (HL + 2B), HL := HL + 2B
    DB $5F ; $001B | reference: ld	e,a		; copy result into E
    DB $23 ; $001C | reference: inc	hl		; next HL
    DB $56 ; $001D | reference: ld	d,(hl)		; D := (HL+2B+1)
    DB $EB ; $001E | reference: ex	de,hl		; Exchange DE with HL.
    DB $C9 ; $001F | reference: ret     		; return
    DB $E1,$87,$D7,$5F,$23,$56,$EB,$E9 ; $0020
    DB $E1 ; $0028 | reference: pop     hl		; HL = next byte after call, first data element
    DB $46 ; $0029 | reference: ld      b,(hl)		; load B with first data byte
    DB $23 ; $002A | reference: inc     hl		; next data byte
    DB $4E ; $002B | reference: ld      c,(hl)		; load C with second data byte
    DB $23 ; $002C | reference: inc     hl		; HL now has the proper return address
    DB $E5 ; $002D | reference: push    hl		; push to stack so RET will return properly
    DB $18,$12 ; $002E | reference: jr      #0042           ; continue this sub below
    DB $11,$90,$4C,$06,$10,$C3,$51,$00 ; $0030
    DB $AF,$32,$00,$50 ; $0038
    DB $32,$07,$50 ; $003C | reference: ld      (#5007),a	; junk from pac-man
    DB $C3,$38,$00 ; $003F | reference: jp      #0038		; junk from pac-man
    DB $2A,$80,$4C ; $0042 | reference: ld      hl,(#4c80)	; load HL with address pointing to the beginning of the task list
    DB $70 ; $0045 | reference: ld      (hl),b		; store task
    DB $2C ; $0046 | reference: inc     l		; next address
    DB $71 ; $0047 | reference: ld      (hl),c		; store parameter
    DB $2C ; $0048 | reference: inc     l		; next address
    DB $20,$02 ; $0049 | reference: jr      nz,#004d	; If non zero, skip next step
    DB $2E,$C0 ; $004B | reference: ld      l,#c0		; else load L with C0 to cycle HL back to #4CC0 (spins #C0-#FF)
    DB $22,$80,$4C ; $004D | reference: ld      (#4c80),hl	; store new task pointer back (4c80, 4c81) = hl
    DB $C9 ; $0050 | reference: ret     		; return to program
    DB $1A,$A7,$28,$06,$1C,$1C,$1C,$10,$F7,$C9,$E1,$06,$03,$7E,$12,$23 ; $0051
    DB $1C,$10,$FA,$E9 ; $0061
    JP $BE77 ; convert logical position, then map only playfield coordinates.
    DB $00 ; $0068 | reference: 01 02 03 04 05 06 07
    DB $01,$02,$03,$04,$05,$06,$07 ; $0069
    DB $08 ; $0070 | reference: 09 0a 0b 0c 0d 0e 0f 10 11 12 13 14
    DB $09,$0A,$0B,$0C,$0D,$0E,$0F,$10,$11,$12,$13,$14 ; $0071
    DB $01 ; $007D | reference: 03 04
    DB $03,$04 ; $007E
    DB $06 ; $0080 | reference: 07 08 09 0a 0b 0c 0d 0e 0f 10 11 14
    DB $07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F,$10,$11,$14 ; $0081
    DB $F5 ; $008D | reference: push    af		; save AF [restored at #01DA]
    DB $32,$C0,$50 ; $008E | reference: ld      (#50c0),a	; kick the dog
    DB $AF ; $0091 | reference: xor     a		; 0 -> a
    DB $32,$00,$50 ; $0092 | reference: ld      (#5000),a	; disable hardware interrupts
    DB $F3 ; $0095 | reference: di			; disable cpu interrupts
    DB $C5 ; $0096 | reference: push    bc		; save BC
    DB $D5 ; $0097 | reference: push    de		; save DE
    DB $E5 ; $0098 | reference: push    hl		; save HL
    DB $DD,$E5 ; $0099 | reference: push    ix		; save IX
    DB $FD,$E5 ; $009B | reference: push    iy		; save IY
    DB $21,$8C,$4E,$11,$50,$50,$01,$10,$00,$ED,$B0,$3A,$CC,$4E,$A7,$3A ; $009D
    DB $CF,$4E,$20,$03,$3A,$9F,$4E,$32,$45,$50,$3A,$DC,$4E,$A7,$3A,$DF ; $00AD
    DB $4E,$20,$03,$3A,$AF,$4E,$32,$4A,$50,$3A,$EC,$4E,$A7,$3A,$EF,$4E ; $00BD
    DB $20,$03,$3A,$BF,$4E,$32,$4F,$50 ; $00CD
    DB $21,$02,$4C ; $00D5 | reference: ld      hl,#4c02	; load HL with source address (calculated sprite data)
    DB $11,$22,$4C ; $00D8 | reference: ld      de,#4c22	; load DE with destination (sprite buffer)
    DB $01,$1C,$00 ; $00DB | reference: ld      bc,#001c	; load counter with #1C bytes to copy
    DB $ED,$B0 ; $00DE | reference: ldir    		; copy
    DB $DD,$21,$20,$4C ; $00E0 | reference: ld      ix,#4c20	; load IX with start of sprite buffer
    DB $DD,$7E,$02 ; $00E4 | reference: ld      a,(ix+#02) 	; load A with red ghost sprite
    DB $07 ; $00E7 | reference: rlca
    DB $07 ; $00E8 | reference: rlca			; rotate 2 bits up
    DB $DD,$77,$02 ; $00E9 | reference: ld      (ix+#02),a	; store
    DB $DD,$7E,$04 ; $00EC | reference: ld      a,(ix+#04)	; load A with pink ghost sprite
    DB $07 ; $00EF | reference: rlca
    DB $07 ; $00F0 | reference: rlca    		; rotate 2 bits up
    DB $DD,$77,$04 ; $00F1 | reference: ld      (ix+#04),a	; store
    DB $DD,$7E,$06 ; $00F4 | reference: ld      a,(ix+#06)	; load A with blue (inky) ghost sprite
    DB $07 ; $00F7 | reference: rlca
    DB $07 ; $00F8 | reference: rlca    		; rotate 2 bits up
    DB $DD,$77,$06 ; $00F9 | reference: ld      (ix+#06),a	; store
    DB $DD,$7E,$08 ; $00FC | reference: ld      a,(ix+#08)	; load A with orange ghost sprite
    DB $07 ; $00FF | reference: rlca
    DB $07 ; $0100 | reference: rlca    		; rotate 2 bits up
    DB $DD,$77,$08 ; $0101 | reference: ld      (ix+#08),a	; store
    DB $DD,$7E,$0A ; $0104 | reference: ld      a,(ix+#0a)	; load A with ms pac sprite
    DB $07 ; $0107 | reference: rlca
    DB $07 ; $0108 | reference: rlca    		; rotate 2 bits up
    DB $DD,$77,$0A ; $0109 | reference: ld      (ix+#0a),a	; store
    DB $DD,$7E,$0C ; $010C | reference: ld      a,(ix+#0c)	; load A with fruit sprite
    DB $07 ; $010F | reference: rlca
    DB $07 ; $0110 | reference: rlca    		; rotate 2 bits up
    DB $DD,$77,$0C ; $0111 | reference: ld      (ix+#0c),a	; store
    DB $3A,$D1,$4D ; $0114 | reference: ld      a,(#4dd1)	; load A with killed ghost animation state
    DB $FE,$01 ; $0117 | reference: cp      #01		; is there a ghost being eaten ?
    DB $20,$38 ; $0119 | reference: jr      nz,#0153        ; no , skip ahead
    DB $DD,$21,$20,$4C ; $011B | reference: ld      ix,#4c20	; else load IX with sprite data buffer start
    DB $3A,$A4,$4D ; $011F | reference: ld      a,(#4da4)	; load A with the unhandled killed ghost #
    DB $87 ; $0122 | reference: add     a,a		; A := A * 2
    DB $5F ; $0123 | reference: ld      e,a		; copy to E
    DB $16,$00 ; $0124 | reference: ld      d,#00		; D := #00
    DB $DD,$19 ; $0126 | reference: add     ix,de		; add to index.  now has the eaten ghost sprite
    DB $2A,$24,$4C ; $0128 | reference: ld      hl,(#4c24)	; load HL with start of ghost sprite address
    DB $ED,$5B,$34,$4C ; $012B | reference: ld      de,(#4c34)	; load DE with sprite number and color for spriteram
    DB $DD,$7E,$00 ; $012F | reference: ld      a,(ix+#00)	; load A with eaten ghost sprite
    DB $32,$24,$4C ; $0132 | reference: ld      (#4c24),a	; store
    DB $DD,$7E,$01 ; $0135 | reference: ld      a,(ix+#01)	; load A with next ghost sprite
    DB $32,$25,$4C ; $0138 | reference: ld      (#4c25),a	; store
    DB $DD,$7E,$10 ; $013B | reference: ld      a,(ix+#10)	; load A with eaten ghost spriteram
    DB $32,$34,$4C ; $013E | reference: ld      (#4c34),a	; store
    DB $DD,$7E,$11 ; $0141 | reference: ld      a,(ix+#11)	; load A with next ghost spriteram
    DB $32,$35,$4C ; $0144 | reference: ld      (#4c35),a	; store
    DB $DD,$75,$00 ; $0147 | reference: ld      (ix+#00),l	;
    DB $DD,$74,$01 ; $014A | reference: ld      (ix+#01),h
    DB $DD,$73,$10 ; $014D | reference: ld      (ix+#10),e
    DB $DD,$72,$11 ; $0150 | reference: ld      (ix+#11),d	; store L, H, E, and D
    DB $3A,$A6,$4D ; $0153 | reference: ld      a,(#4da6)	; load A with power pill effect (1=active, 0=no effect)
    DB $A7 ; $0156 | reference: and     a		; is a power pill active ?
    DB $CA,$76,$01 ; $0157 | reference: jp      z,#0176		; no, skip ahead
    DB $ED,$4B,$22,$4C ; $015A | reference: ld      bc,(#4c22)	; else swap pac for first ghost.  load BC with red ghost sprite
    DB $ED,$5B,$32,$4C ; $015E | reference: ld      de,(#4c32)	; load DE with highest sprite for spriteram
    DB $2A,$2A,$4C ; $0162 | reference: ld      hl,(#4c2a)	; load HL with fruit sprite
    DB $22,$22,$4C ; $0165 | reference: ld      (#4c22),hl	; store into highest priority sprite
    DB $2A,$3A,$4C ; $0168 | reference: ld      hl,(#4c3a)	; load HL with ms pac spriteram
    DB $22,$32,$4C ; $016B | reference: ld      (#4c32),hl	; store into highest priority spriteram
    DB $ED,$43,$2A,$4C ; $016E | reference: ld      (#4c2a),bc	; store first ghost sprite
    DB $ED,$53,$3A,$4C ; $0172 | reference: ld      (#4c3a),de	; store first ghost spriteram
    DB $21,$22,$4C ; $0176 | reference: ld      hl,#4c22	; load source address with start of sprites
    DB $11,$F2,$4F ; $0179 | reference: ld      de,#4ff2	; load destiantion address with spriteram2
    DB $01,$0C,$00 ; $017C | reference: ld      bc,#000c	; set counter at #0C bytes
    DB $ED,$B0 ; $017F | reference: ldir    		; copy
    DB $21,$32,$4C ; $0181 | reference: ld      hl,#4c32	; load source address with start of spriteram
    DB $11,$62,$50 ; $0184 | reference: ld      de,#5062	; load destination address with hardware sprite
    DB $01,$0C,$00 ; $0187 | reference: ld      bc,#000c	; set counter at #0C bytes
    DB $ED,$B0 ; $018A | reference: ldir			; copy [write updated sprites to spriteram]
    DB $CD,$DC,$01 ; $018C | reference: call    #01dc		; update all timers
    DB $CD,$21,$02 ; $018F | reference: call    #0221		; check timed tasks and execute them if it is time to do so
    DB $CD,$C8,$03 ; $0192 | reference: call    #03c8		; runs subprograms based on game mode, power-on stuff, attract mode, push start screen, and core loops for game playing
    DB $3A,$00,$4E ; $0195 | reference: ld      a,(#4e00)	; load A with game mode
    DB $A7 ; $0198 | reference: and     a		; is the game still in power-on mode ?
    DB $28,$12 ; $0199 | reference: jr      z,#01ad         ; yes, skip over next calls
    DB $CD,$9D,$03 ; $019B | reference: call    #039d		; check for double size pacman in intermission (pac-man only)
    DB $CD,$90,$14 ; $019E | reference: call    #1490		; when player 1 or 2 is played without cockatil mode, update all sprites
    DB $CD,$1F,$14 ; $01A1 | reference: call    #141f		; when player 2 is played on cockatil mode, update all sprites
    DB $CD,$67,$02 ; $01A4 | reference: call    #0267		; debounce rack input / add credits
    DB $CD,$AD,$02 ; $01A7 | reference: call    #02ad		; debounce coin input / add credits
    DB $CD,$FD,$02 ; $01AA | reference: call    #02fd		; blink coin lights
    DB $3A,$00,$4E ; $01AD | reference: ld      a,(#4e00)	; load A with game mode
    DB $3D ; $01B0 | reference: dec     a		; are we in the demo mode ?
    DB $20,$06 ; $01B1 | reference: jr      nz,#01b9        ; no, skip next 2 steps		; set to jr #01b9 to enable sound in demo
    DB $32,$AC,$4E,$32,$BC,$4E,$CD,$0C,$2D,$CD,$C1,$2C ; $01B3
    DB $FD,$E1 ; $01BF | reference: pop     iy		; restore IY
    DB $DD,$E1 ; $01C1 | reference: pop     ix		; restore IX
    DB $E1 ; $01C3 | reference: pop     hl		; restore HL
    DB $D1 ; $01C4 | reference: pop     de		; restore DE
    DB $C1 ; $01C5 | reference: pop     bc		; restore BC
    DB $3A,$00,$4E ; $01C6 | reference: ld      a,(#4e00)	; load A with game mode
    DB $A7 ; $01C9 | reference: and     a		; is this the initialization?
    DB $28,$08 ; $01CA | reference: jr      z,#01d4         ; yes, skip ahead
    DB $3A,$40,$50 ; $01CC | reference: ld      a,(#5040)	; else load A with IN1
    DB $E6,$10 ; $01CF | reference: and     #10		; is the service mode switch set ?
    DB $CA,$00,$00 ; $01D1 | reference: jp      z,#0000		; yes, reset
    DB $3E,$01 ; $01D4 | reference: ld      a,#01		; else A := #01
    DB $32,$00,$50 ; $01D6 | reference: ld      (#5000),a	; reenable hardware interrupts
    DB $FB ; $01D9 | reference: ei      		; enable cpu interrupts
    DB $F1 ; $01DA | reference: pop     af		; restore AF [was saved at #008D]
    DB $C9 ; $01DB | reference: ret     		; return
    DB $21,$84,$4C ; $01DC | reference: ld      hl,#4c84	; load HL with sound counter address
    DB $34 ; $01DF | reference: inc     (hl)		; increment
    DB $23 ; $01E0 | reference: inc     hl		; load HL with 2nd sound counter address
    DB $35 ; $01E1 | reference: dec     (hl)		; decrement
    DB $23 ; $01E2 | reference: inc     hl		; next address.  HL now has #4C86
    DB $11,$19,$02 ; $01E3 | reference: ld      de,#0219	; load DE with start of table data
    DB $01,$01,$04 ; $01E6 | reference: ld      bc,#0401	; C := #01,  For B = 1 to 4,
    DB $34 ; $01E9 | reference: inc     (hl)		; increase memory
    DB $7E ; $01EA | reference: ld      a,(hl)		; load A with this value
    DB $E6,$0F ; $01EB | reference: and     #0f		; mask bits, now between #00 and #0F
    DB $EB ; $01ED | reference: ex      de,hl		; DE <-> HL
    DB $BE ; $01EE | reference: cp      (hl)		; compare with value in table
    DB $20,$13 ; $01EF | reference: jr      nz,#0204        ; if not equal, break out of loop
    DB $0C ; $01F1 | reference: inc     c		; else C := C + 1
    DB $1A ; $01F2 | reference: ld      a,(de)		; load A with the value
    DB $C6,$10 ; $01F3 | reference: add     a,#10		; add #10
    DB $E6,$F0 ; $01F5 | reference: and     #f0		; mask bits
    DB $12 ; $01F7 | reference: ld      (de),a		; store result
    DB $23 ; $01F8 | reference: inc     hl		; next table value
    DB $BE ; $01F9 | reference: cp      (hl)		; compare with value in table
    DB $20,$08 ; $01FA | reference: jr      nz,#0204        ; if not equal, break out of loop
    DB $0C ; $01FC | reference: inc     c		; else C := C + 1
    DB $EB ; $01FD | reference: ex      de,hl		; DE <-> HL
    DB $36,$00 ; $01FE | reference: ld      (hl),#00	; clear the value in HL
    DB $23 ; $0200 | reference: inc     hl		; next HL
    DB $13 ; $0201 | reference: inc     de		; next table value
    DB $10,$E5 ; $0202 | reference: djnz    #01e9           ; loop
    DB $21,$8A,$4C ; $0204 | reference: ld      hl,#4c8a	; load HL with timer address
    DB $71 ; $0207 | reference: ld      (hl),c		; store C which was computed above
    DB $2C ; $0208 | reference: inc     l		; next address.  HL now has #4C8B
    DB $7E ; $0209 | reference: ld      a,(hl)		; load A with the value from this timer
    DB $87 ; $020A | reference: add     a,a		; A := A * 2
    DB $87 ; $020B | reference: add     a,a		; A := A * 2
    DB $86 ; $020C | reference: add     a,(hl)		; A := A + (HL) (A is now 5 times what it was)
    DB $3C ; $020D | reference: inc     a		; increment.   (A is now 5 times plus 1 what it was)
    DB $77 ; $020E | reference: ld      (hl),a		; store new value
    DB $2C ; $020F | reference: inc     l		; next address.  HL now has #4C8C
    DB $7E ; $0210 | reference: ld      a,(hl)		; load A with the value from this timer
    DB $87 ; $0211 | reference: add     a,a		; A := A * 2
    DB $86 ; $0212 | reference: add     a,(hl)		; A := A + (HL) (A is now 3 times what it was)
    DB $87 ; $0213 | reference: add     a,a		; A := A * 2
    DB $87 ; $0214 | reference: add     a,a		; A := A * 2
    DB $86 ; $0215 | reference: add     a,(hl)		; A := A + (HL) (A is now 13 times what it was)
    DB $3C ; $0216 | reference: inc     a		; increment.  (A is now 13 times plus 1 what it was)
    DB $77 ; $0217 | reference: ld      (hl),a		; store result
    DB $C9 ; $0218 | reference: ret			; return
    DB $06 ; $0219 | reference: A0 0A 60 0A 60 0A A0
    DB $A0,$0A,$60,$0A,$60,$0A,$A0,$21,$90,$4C,$3A,$8A,$4C,$4F,$06,$10 ; $021A
    DB $7E,$A7,$28,$2F,$E6,$C0,$07,$07,$B9,$30,$28,$35,$7E,$E6,$3F,$20 ; $022A
    DB $22,$77,$C5,$E5,$2C,$7E,$2C,$46,$21,$5B,$02,$E5,$E7,$94,$08,$A3 ; $023A
    DB $06,$8E,$05,$72,$12,$00,$10,$0B,$10,$63,$02,$2B,$21,$F0,$21,$B9 ; $024A
    DB $22,$E1,$C1,$2C,$2C,$2C,$10,$C8,$C9 ; $025A
    DB $EF ; $0263 | reference: rst     #28		; insert task #1C, parameter 86 to clear the "READY!" message
    DB $1C ; $0264 | reference: 86				; task data
    DB $86 ; $0265
    DB $C9 ; $0266 | reference: ret     		; return
    DB $3A,$6E,$4E ; $0267 | reference: ld      a,(#4e6e)	; load A with number of  current credits in BCD
    DB $FE,$99 ; $026A | reference: cp      #99		; == #99 ? (99 is max number of credits avail)
    DB $17 ; $026C | reference: rla     		; rotate left A
    DB $32,$06,$50 ; $026D | reference: ld      (#5006),a	; store into #5006 (coin lockout, not used ?)
    DB $1F ; $0270 | reference: rra     		; rotate right A
    DB $D0 ; $0271 | reference: ret     nc		; return if 99 credits
    DB $3A,$00,$50 ; $0272 | reference: ld      a,(#5000)	; load A with IN0 input (joystick, credits, service mode button)
    DB $47 ; $0275 | reference: ld      b,a		; copy to B
    DB $CB,$00 ; $0276 | reference: rlc     b		; rotate left
    DB $3A,$66,$4E ; $0278 | reference: ld      a,(#4e66)	; load A with service mode indicator
    DB $17 ; $027B | reference: rla     		; rotate left with carry
    DB $E6,$0F ; $027C | reference: and     #0f		; and it with #0F
    DB $32,$66,$4E ; $027E | reference: ld      (#4e66),a	; put it back
    DB $D6,$0C ; $0281 | reference: sub     #0c		; subtract #0C.  is the service mode being used to add a credit?
    DB $CC,$DF,$02 ; $0283 | reference: call    z,#02df		; If yes, call #02df  ; add credit
    DB $CB,$00 ; $0286 | reference: rlc     b		; rotate left B
    DB $3A,$67,$4E ; $0288 | reference: ld      a,(#4e67)	; load A with coin input #1
    DB $17 ; $028B | reference: rla     		; rotate left
    DB $E6,$0F ; $028C | reference: and     #0f		; mask bits
    DB $32,$67,$4E ; $028E | reference: ld      (#4e67),a	; put back
    DB $D6,$0C ; $0291 | reference: sub     #0c		; subtract C.  is a coin being inserted?
    DB $C2,$9A,$02 ; $0293 | reference: jp      nz,#029a	; no, skip ahead
    DB $21,$69,$4E ; $0296 | reference: ld      hl,#4e69	; yes, load HL with coin counter
    DB $34 ; $0299 | reference: inc     (hl)		; increase counter
    DB $CB,$00 ; $029A | reference: rlc     b		; rotaate left B
    DB $3A,$68,$4E ; $029C | reference: ld      a,(#4e68)	; load A with coint input #2
    DB $17 ; $029F | reference: rla     		; rotate left
    DB $E6,$0F ; $02A0 | reference: and     #0f		; maks bits
    DB $32,$68,$4E ; $02A2 | reference: ld      (#4e68),a	; put back
    DB $D6,$0C ; $02A5 | reference: sub     #0c		; subtract #0C.  is a coin being inserted?
    DB $C0 ; $02A7 | reference: ret     nz		; no, return
    DB $21,$69,$4E ; $02A8 | reference: ld      hl,#4e69	; else load HL with coin counter
    DB $34 ; $02AB | reference: inc     (hl)		; increase
    DB $C9 ; $02AC | reference: ret     		; return
    DB $3A,$69,$4E ; $02AD | reference: ld      a,(#4e69)	; load A with coin counter
    DB $A7 ; $02B0 | reference: and     a		; == #00 ?
    DB $C8 ; $02B1 | reference: ret     z		; yes, return
    DB $47 ; $02B2 | reference: ld      b,a		; else copy coin counter to B
    DB $3A,$6A,$4E ; $02B3 | reference: ld      a,(#4e6a)	; load A with coin counter timeout
    DB $5F ; $02B6 | reference: ld      e,a		; copy timeout to E
    DB $FE,$00 ; $02B7 | reference: cp      #00		; is the timeout == #00?
    DB $C2,$C4,$02 ; $02B9 | reference: jp      nz,#02c4	; no, skip ahead
    DB $3E,$01 ; $02BC | reference: ld      a,#01		; else A := #01
    DB $32,$07,$50 ; $02BE | reference: ld      (#5007),a	; store into coin counter
    DB $CD,$DF,$02 ; $02C1 | reference: call    #02df		; call coins -> credits routine
    DB $7B ; $02C4 | reference: ld      a,e		; load A with timeout
    DB $FE,$08 ; $02C5 | reference: cp      #08		; is the timeout == #08 ?
    DB $C2,$CE,$02 ; $02C7 | reference: jp      nz,#02ce	; no, skip next 2 steps
    DB $AF ; $02CA | reference: xor     a		; A := #00
    DB $32,$07,$50 ; $02CB | reference: ld      (#5007),a	; clear coin counter
    DB $1C ; $02CE | reference: inc     e		; increment timeout
    DB $7B ; $02CF | reference: ld      a,e		; copy to A
    DB $32,$6A,$4E ; $02D0 | reference: ld      (#4e6a),a	; store into coin counter timeout
    DB $D6,$10 ; $02D3 | reference: sub     #10		; subtract #10.  did the timeout end?
    DB $C0 ; $02D5 | reference: ret     nz		; no, return
    DB $32,$6A,$4E ; $02D6 | reference: ld      (#4e6a),a	; else clear the counter timeout [A now has #00]
    DB $05 ; $02D9 | reference: dec     b		; decrement B, this was a copy of the coin counter
    DB $78 ; $02DA | reference: ld      a,b		; copy to A
    DB $32,$69,$4E ; $02DB | reference: ld      (#4e69),a	; store into coin counter
    DB $C9 ; $02DE | reference: ret     		; return
    DB $3A,$6B,$4E ; $02DF | reference: ld      a,(#4e6b)	; load A with #coins per #credits
    DB $21,$6C,$4E ; $02E2 | reference: ld      hl,#4e6c	; load HL with # of leftover coins
    DB $34 ; $02E5 | reference: inc     (hl)		; add 1
    DB $96 ; $02E6 | reference: sub     (hl)		; subract this value from A
    DB $C0 ; $02E7 | reference: ret     nz		; if not zero, then not enough coins for credits.  return
    DB $77 ; $02E8 | reference: ld      (hl),a		; else store A into leftover coins
    DB $3A,$6D,$4E ; $02E9 | reference: ld      a,(#4e6d)	; load A with #credits per #coins
    DB $21,$6E,$4E ; $02EC | reference: ld      hl,#4e6e	; load HL with #credits
    DB $86 ; $02EF | reference: add     a,(hl)		; add # credits
    DB $27 ; $02F0 | reference: daa     		; decimal adjust
    DB $D2,$F6,$02 ; $02F1 | reference: jp      nc,#02f6	; if no carry, skip ahead
    DB $3E,$99 ; $02F4 | reference: ld      a,#99		; else load a with #99
    DB $77 ; $02F6 | reference: ld      (hl),a		; store #credits, max #99
    DB $21,$9C,$4E ; $02F7 | reference: ld      hl,#4e9c	; load HL with sound register
    DB $CB,$CE ; $02FA | reference: set     1,(hl)		; play credit sound
    DB $C9 ; $02FC | reference: ret     		; return
    DB $21,$CE,$4D ; $02FD | reference: ld      hl,#4dce	; load HL with counter started after insert coin (LED and 1UP/2UP blink)
    DB $34 ; $0300 | reference: inc     (hl)		; increment counter
    DB $7E ; $0301 | reference: ld      a,(hl)		; load A with counter
    DB $E6,$0F ; $0302 | reference: and     #0f		; mask 4 left bits to zero
    DB $20,$1F ; $0304 | reference: jr      nz,#0325        ; skip ahead if result is not zero
    DB $7E ; $0306 | reference: ld      a,(hl)		; load A with counter
    DB $0F ; $0307 | reference: rrca
    DB $0F ; $0308 | reference: rrca
    DB $0F ; $0309 | reference: rrca
    DB $0F ; $030A | reference: rrca 			; shift right 4 times
    DB $47 ; $030B | reference: ld      b,a		; copy A to B
    DB $3A,$D6,$4D ; $030C | reference: ld      a,(#4dd6)	; load A with LED state (1: game waits for 1P/2P start button press)
    DB $2F ; $030F | reference: cpl     		; 1's complement of A
    DB $B0 ; $0310 | reference: or      b		; or with B
    DB $4F ; $0311 | reference: ld      c,a		; load C with result
    DB $3A,$6E,$4E ; $0312 | reference: ld      a,(#4e6e)	; load A with number of credits
    DB $D6,$01 ; $0315 | reference: sub     #01		; subtract one from it.
    DB $30,$02 ; $0317 | reference: jr      nc,#031b        ; if no carry then skip next 2 steps
    DB $AF ; $0319 | reference: xor     a		; A := #00
    DB $4F ; $031A | reference: ld      c,a		; c := #00
    DB $28,$01 ; $031B | reference: jr      z,#031e         ; If zero then skip next step
    DB $79 ; $031D | reference: ld      a,c		; else load A with C
    DB $32,$05,$50 ; $031E | reference: ld      (#5005),a	; Store A into player 2 start lamp
    DB $79 ; $0321 | reference: ld      a,c		; load A with C
    DB $32,$04,$50 ; $0322 | reference: ld      (#5004),a	; store A into player 1 start lamp
    DB $DD,$21,$D8,$43 ; $0325 | reference: ld      ix,#43d8	; load IX with start address where the screen shows "1UP"
    DB $FD,$21,$C5,$43 ; $0329 | reference: ld      iy,#43c5	; load IY with start address where the screen shows "1UP"
    DB $3A,$00,$4E ; $032D | reference: ld      a,(#4e00)	; load A with game mode
    DB $FE,$03 ; $0330 | reference: cp      #03		; is a game being played ?
    DB $CA,$44,$03 ; $0332 | reference: jp      z,#0344		; Yes, Jump ahead
    DB $3A,$03,$4E ; $0335 | reference: ld      a,(#4e03)	; else load A with main routine 2, subroutine #
    DB $FE,$02 ; $0338 | reference: cp      #02		; <= 2 ?
    DB $D2,$44,$03 ; $033A | reference: jp      nc,#0344	; yes, skip ahead
    DB $CD,$69,$03 ; $033D | reference: call    #0369		; else draw "1UP"
    DB $CD,$76,$03 ; $0340 | reference: call    #0376		; draw "2UP"
    DB $C9 ; $0343 | reference: ret     		; return
    DB $3A,$09,$4E ; $0344 | reference: ld      a,(#4e09)	; load A with current player number:  0=P1, 1=P2
    DB $A7 ; $0347 | reference: and     a		; is this player 1 ?
    DB $3A,$CE,$4D ; $0348 | reference: ld      a,(#4dce)	; load A with counter started after insert coin (LED and 1UP/2UP blink)
    DB $C2,$59,$03 ; $034B | reference: jp      nz,#0359	;
    DB $CB,$67 ; $034E | reference: bit     4,a		; test bit 4 of the counter.  is it on?
    DB $CC,$69,$03 ; $0350 | reference: call    z,#0369		; no, draw  "1UP"
    DB $C4,$83,$03 ; $0353 | reference: call    nz,#0383	; yes, clear "1UP"
    DB $C3,$61,$03 ; $0356 | reference: jp      #0361		; skip ahead
    DB $CB,$67 ; $0359 | reference: bit     4,a		; test bit 4 of the counter.  is it on?
    DB $CC,$76,$03 ; $035B | reference: call    z,#0376		; no, draw  "2UP"
    DB $C4,$90,$03 ; $035E | reference: call    nz,#0390	; yes, clear "2UP"
    DB $3A,$70,$4E ; $0361 | reference: ld      a,(#4e70)	; load A with player# (0=player1, 1=player2)
    DB $A7 ; $0364 | reference: and     a		; is this player 1 ?
    DB $CC,$90,$03 ; $0365 | reference: call    z,#0390		; yes, clear "2UP"
    DB $C9 ; $0368 | reference: ret			; return
    DB $DD,$36,$00,$50 ; $0369 | reference: ld      (ix+#00),#50	; 'P'
    DB $DD,$36,$01,$55 ; $036D | reference: ld      (ix+#01),#55	; 'U'
    DB $DD,$36,$02,$31 ; $0371 | reference: ld      (ix+#02),#31	; '1'
    DB $C9 ; $0375 | reference: ret
    DB $FD,$36,$00,$50 ; $0376 | reference: ld      (iy+#00),#50	; 'P'
    DB $FD,$36,$01,$55 ; $037A | reference: ld      (iy+#01),#55	; 'U'
    DB $FD,$36,$02,$32 ; $037E | reference: ld      (iy+#02),#32	; '2'
    DB $C9 ; $0382 | reference: ret
    DB $DD,$36,$00,$40 ; $0383 | reference: ld      (ix+#00),#40	; ' '
    DB $DD,$36,$01,$40 ; $0387 | reference: ld      (ix+#01),#40	; ' '
    DB $DD,$36,$02,$40 ; $038B | reference: ld      (ix+#02),#40	; ' '
    DB $C9 ; $038F | reference: ret
    DB $FD,$36,$00,$40 ; $0390 | reference: ld      (iy+#00),#40	; ' '
    DB $FD,$36,$01,$40 ; $0394 | reference: ld      (iy+#01),#40	; ' '
    DB $FD,$36,$02,$40 ; $0398 | reference: ld      (iy+#02),#40	; ' '
    DB $C9 ; $039C | reference: ret
    DB $3A,$06,$4E ; $039D | reference: ld      a,(#4e06)	; load A with 1st intermission counter
    DB $D6,$05 ; $03A0 | reference: sub     #05		; is big-pac onscreen ?
    DB $D8 ; $03A2 | reference: ret     c		; no, return.  (always returns in ms. pacman)
    DB $2A,$08,$4D ; $03A3 | reference: ld      hl,(#4d08)
    DB $06,$08 ; $03A6 | reference: ld      b,#08
    DB $0E,$10 ; $03A8 | reference: ld      c,#10
    DB $7D ; $03AA | reference: ld      a,l
    DB $32,$06,$4D ; $03AB | reference: ld      (#4d06),a
    DB $32,$D2,$4D ; $03AE | reference: ld      (#4dd2),a
    DB $91 ; $03B1 | reference: sub     c
    DB $32,$02,$4D ; $03B2 | reference: ld      (#4d02),a
    DB $32,$04,$4D ; $03B5 | reference: ld      (#4d04),a
    DB $7C ; $03B8 | reference: ld      a,h
    DB $80 ; $03B9 | reference: add     a,b
    DB $32,$03,$4D ; $03BA | reference: ld      (#4d03),a
    DB $32,$07,$4D ; $03BD | reference: ld      (#4d07),a
    DB $91 ; $03C0 | reference: sub     c
    DB $32,$05,$4D ; $03C1 | reference: ld      (#4d05),a
    DB $32,$D3,$4D ; $03C4 | reference: ld      (#4dd3),a
    DB $C9 ; $03C7 | reference: ret
    DB $3A,$00,$4E ; $03C8 | reference: ld      a,(#4e00)	; load A with game mode
    DB $E7 ; $03CB | reference: rst     #20		; jump based on A
    DB $D4 ; $03CC | reference: 03				;#03D4		;#4E00 = 0	;GAME POWER ON
    DB $03 ; $03CD
    DB $FE ; $03CE | reference: 03				;#03FE		;#4E00 = 1      ;ALL ATTRACT MODES.  this runs until a credit is inserted
    DB $03 ; $03CF
    DB $E5 ; $03D0 | reference: 05				;#05E5		;#4E00 = 2      ;PLAYER 1 OR 2 SCREEN.  draw screen and wait for start to be pressed
    DB $05 ; $03D1
    DB $BE ; $03D2 | reference: 06				;#06BE		;#4E00 = 3      ;PLAYER 1 OR 2 PLAYING.  runs core game loop
    DB $06 ; $03D3
    DB $3A,$01,$4E ; $03D4 | reference: ld	a,(#4e01)	; load A with main routine 0, subroutine #
    DB $E7,$DC,$03,$0C,$00,$EF,$00,$00,$EF,$06,$00 ; $03D7
    DB $EF ; $03E2 | reference: rst     #28		; insert task color the maze
    DB $01 ; $03E3 | reference: 00				; data for above, task #01
    DB $00 ; $03E4
    DB $EF ; $03E5 | reference: rst     #28		; insert task to check all dip switches and assign memories to the settings indicated
    DB $14 ; $03E6 | reference: 00				; data for above, task #14
    DB $00 ; $03E7
    DB $EF ; $03E8 | reference: rst     #28		; insert task - draws "high score" and scores.  clears player 1 and 2 scores to zero.
    DB $18 ; $03E9 | reference: 00				; data for above, task #18
    DB $00 ; $03EA
    DB $EF ; $03EB | reference: rst     #28		; insert task - resets a bunch of memories
    DB $04 ; $03EC | reference: 00				; data for above, task #04
    DB $00 ; $03ED
    DB $EF ; $03EE | reference: rst     #28		; insert task - clear fruit, pacman, and all ghosts
    DB $1E ; $03EF | reference: 00				; data for above, task #1E
    DB $00 ; $03F0
    DB $EF ; $03F1 | reference: rst     #28		; insert task - set game to demo mode
    DB $07 ; $03F2 | reference: 00				; data for above, task #07
    DB $00,$21,$01,$4E,$34 ; $03F3
    DB $21,$01,$50 ; $03F8 | reference: ld      hl,#5001	; load HL with sound address
    DB $36,$01 ; $03FB | reference: ld      (hl),#01	; enable sound
    DB $C9 ; $03FD | reference: ret     		; return
    DB $CD,$A1,$2B ; $03FE | reference: call    #2ba1		; write # of credits on screen
    DB $3A,$6E,$4E ; $0401 | reference: ld      a,(#4e6e)	; load A with # of credits
    DB $A7 ; $0404 | reference: and     a		; == #00 ?
    DB $28,$0C ; $0405 | reference: jr      z,#0413         ; yes, skip ahead
    DB $AF ; $0407 | reference: xor     a		; else A := #00
    DB $32,$04,$4E ; $0408 | reference: ld      (#4e04),a	; clear level state subroutine #
    DB $32,$02,$4E ; $040B | reference: ld      (#4e02),a	; clear main routine 1, subroutine #
    DB $21,$00,$4E ; $040E | reference: ld      hl,#4e00	; load HL with game mode
    DB $34 ; $0411 | reference: inc     (hl)		; increase game mode to press start screen
    DB $C9 ; $0412 | reference: ret     		; return (to #0195)
    DB $3A,$02,$4E ; $0413
    DB $E7 ; $0416 | reference: rst	#20		; jump based on A (pac-man only)
    DB $5F ; $0417 | reference: 04				; #045F	;(#4e02)=#00    ; clear screen, reset memories, clear sprites
    DB $04 ; $0418
    DB $0C ; $0419 | reference: 00	 			; #000C	;(#4e02)=#01	; returns immediately
    DB $00 ; $041A
    DB $71 ; $041B | reference: 04				; #0471 ;(#4e02)=#02	; draw red ghost
    DB $04 ; $041C
    DB $0C ; $041D | reference: 00				; #000C ;(#4e02)=#03	; returns immediately
    DB $00 ; $041E
    DB $7F ; $041F | reference: 04				; #047F ;(#4e02)=#04  	; draw "-SHADOW"
    DB $04 ; $0420
    DB $0C ; $0421 | reference: 00				; #000C ;(#4e02)=#05	; returns immediately
    DB $00 ; $0422
    DB $85 ; $0423 | reference: 04				; #0485 ;(#4e02)=#06	; draw ""BLINKY""
    DB $04 ; $0424
    DB $0C ; $0425 | reference: 00				; #000C ;(#4e02)=#07	; returns immediately
    DB $00 ; $0426
    DB $8B ; $0427 | reference: 04				; #048B ;(#4e02)=#08	; draw pink ghost
    DB $04 ; $0428
    DB $0C ; $0429 | reference: 00				; #000C ;(#4e02)=#09	; returns immediately
    DB $00 ; $042A
    DB $99 ; $042B | reference: 04				; #0499 ;(#4e02)=#0A	; draw "-SPEEDY"
    DB $04 ; $042C
    DB $0C ; $042D | reference: 00				; #000C ;(#4e02)=#0B	; returns immediately
    DB $00 ; $042E
    DB $9F ; $042F | reference: 04				; #049F ;(#4e02)=#0C	; draw ""PINKY""
    DB $04 ; $0430
    DB $0C ; $0431 | reference: 00				; #000C ;(#4e02)=#0D	; returns immediately
    DB $00 ; $0432
    DB $A5 ; $0433 | reference: 04				; #04A5 ;(#4e02)=#0E	; draw blue ghost (inky)
    DB $04 ; $0434
    DB $0C ; $0435 | reference: 00				; #000C ;(#4e02)=#0F	; returns immediately
    DB $00 ; $0436
    DB $B3 ; $0437 | reference: 04				; #04B3 ;(#4E02)=#10	; draw "-BASHFUL"
    DB $04,$0C,$00,$B9,$04,$0C,$00,$BF,$04,$0C,$00,$CD,$04,$0C,$00,$D3 ; $0438
    DB $04,$0C,$00,$D8,$04,$0C,$00,$E0,$04,$0C,$00,$1C,$05,$4B,$05,$56 ; $0448
    DB $05,$61,$05,$6C,$05,$7C,$05 ; $0458
    DB $EF ; $045F | reference: rst     #28		; insert task #00 - clears the maze
    DB $00 ; $0460 | reference: 01
    DB $01 ; $0461
    DB $EF ; $0462 | reference: rst     #28		; insert task #01 - colors the screen
    DB $01 ; $0463
    DB $00 ; $0464
    DB $EF ; $0465 | reference: rst     #28		; insert task #04 - resets a bunch of memories
    DB $04 ; $0466 | reference: 00
    DB $00 ; $0467
    DB $EF ; $0468 | reference: rst     #28		; insert task #1E - clear fruit, pacman and all ghosts
    DB $1E ; $0469 | reference: 00
    DB $00 ; $046A
    DB $0E,$0C ; $046B | reference: ld      c,#0c		; load C with text code for "Ms Pac Man"
    DB $CD,$85,$05 ; $046D | reference: call    #0585		; draw text to screen, increase subroutine #
    DB $C9 ; $0470 | reference: ret     		; return (to #0195)
    DB $21,$04,$43 ; $0471 | reference: ld      hl,#4304	; load HL with starting screen address of stationary red ghost
    DB $3E,$01 ; $0474 | reference: ld      a,#01		; load A with the color code for red
    DB $CD,$BF,$05 ; $0476 | reference: call    #05bf		; draw stationary red ghost on screen
    DB $0E,$0C ; $0479 | reference: ld      c,#0c		; load C with text code for "CHARACTER / NICKNAME"
    DB $CD,$85,$05 ; $047B | reference: call    #0585		; insert task to write text to screen
    DB $C9 ; $047E | reference: ret     		; return
    DB $0E,$14 ; $047F | reference: ld      c,#14		; load C with text code for "-SHADOW"
    DB $CD,$93,$05 ; $0481 | reference: call    #0593		; draw text to screen
    DB $C9 ; $0484 | reference: ret     		; return
    DB $0E,$0D ; $0485 | reference: ld      c,#0d		; load C with text code for ""BLINKY""
    DB $CD,$93,$05 ; $0487 | reference: call    #0593		; draw text to screen
    DB $C9 ; $048A | reference: ret     		; return
    DB $21,$07,$43 ; $048B | reference: ld      hl,#4307	; load HL with starting screen address of stationary pink ghost
    DB $3E,$03 ; $048E | reference: ld      a,#03		; load A with color code for pink
    DB $CD,$BF,$05 ; $0490 | reference: call    #05bf		; draw stationary pink ghost on screen
    DB $0E,$0C ; $0493 | reference: ld      c,#0c		; load C with text code for "CHARACTER / NICKNAME"
    DB $CD,$85,$05 ; $0495 | reference: call    #0585		; insert task to write text to screen
    DB $C9 ; $0498 | reference: ret     		; return
    DB $0E,$16 ; $0499 | reference: ld      c,#16		; load C with text code for "-SPEEDY"
    DB $CD,$93,$05 ; $049B | reference: call    #0593		; draw text to screen
    DB $C9 ; $049E | reference: ret     		; return
    DB $0E,$0F ; $049F | reference: ld      c,#0f		; load C with text code for ""PINKY""
    DB $CD,$93,$05 ; $04A1 | reference: call    #0593		; draw text to screen
    DB $C9 ; $04A4 | reference: ret     		; return
    DB $21,$0A,$43 ; $04A5 | reference: ld      hl,#430a	; load HL with starting screen address of stationary blue ghost (inky)
    DB $3E,$05 ; $04A8 | reference: ld      a,#05		; load A with color code for light blue
    DB $CD,$BF,$05 ; $04AA | reference: call    #05bf		; draw stationary inky on screen
    DB $0E,$0C ; $04AD | reference: ld      c,#0c		; load C with text code for "CHARACTER / NICKNAME"
    DB $CD,$85,$05 ; $04AF | reference: call    #0585		; insert task to write text to screen
    DB $C9 ; $04B2 | reference: ret     		; return
    DB $0E,$33 ; $04B3 | reference: ld      c,#33		; load C with text code for "-BASHFUL"
    DB $CD,$93,$05 ; $04B5 | reference: call    #0593		; draw text to screen
    DB $C9 ; $04B8 | reference: ret     		; return
    DB $0E,$2F ; $04B9 | reference: ld      c,#2f		; load C with text code for ""INKY""
    DB $CD,$93,$05 ; $04BB | reference: call    #0593		; draw text to screen
    DB $C9 ; $04BE | reference: ret     		; return
    DB $21,$0D,$43 ; $04BF | reference: ld      hl,#430d	; load HL with starting screen address of staionary orange ghost
    DB $3E,$07 ; $04C2 | reference: ld      a,#07		; load A with color code for orange
    DB $CD,$BF,$05 ; $04C4 | reference: call    #05bf		; draw stationary orange ghost on screen
    DB $0E,$0C ; $04C7 | reference: ld      c,#0c		; load C with text code for "CHARACTER / NICKNAME"
    DB $CD,$85,$05 ; $04C9 | reference: call    #0585		; insert task to write text to screen
    DB $C9 ; $04CC | reference: ret     		; return
    DB $0E,$35 ; $04CD | reference: ld      c,#35		; load C with text code for "-POKEY"
    DB $CD,$93,$05 ; $04CF | reference: call    #0593		; draw text on screen
    DB $C9 ; $04D2 | reference: ret     		; return
    DB $0E,$31 ; $04D3 | reference: ld      c,#31		; load C with text code for ""CLYDE""
    DB $C3,$80,$05 ; $04D5 | reference: jp      #0580		; draw text and increase game mode
    DB $EF ; $04D8 | reference: rst     #28		; insert task to write text ". 10 Pts"
    DB $1C ; $04D9 | reference: 11
    DB $11,$0E,$12 ; $04DA
    DB $C3,$85,$05 ; $04DD | reference: jp      #0585		; insert task to write text "o 50 Pts"
    DB $0E,$13 ; $04E0 | reference: ld      c,#13		; load C with text code for "(C) MIDWAY MFG CO"
    DB $CD,$85,$05 ; $04E2 | reference: call    #0585		; insert task to write text to screen
    DB $CD,$79,$08 ; $04E5 | reference: call    #0879		; setup game start variables
    DB $35 ; $04E8 | reference: dec     (hl)
    DB $EF ; $04E9 | reference: rst     #28		; set task #11 to clear memories #4d00 through #4dff
    DB $11 ; $04EA | reference: 00
    DB $00 ; $04EB
    DB $EF ; $04EC | reference: rst     #28		; set task #05 to reset ghost home counter
    DB $05 ; $04ED | reference: 01
    DB $01 ; $04EE
    DB $EF ; $04EF | reference: rst	#28		; set task #10 to set up difficulty
    DB $10 ; $04F0 | reference: 14
    DB $14 ; $04F1
    DB $EF ; $04F2 | reference: rst     #28		; set task #04 to reset a bunch of memories and set up sprite locations for demo mode
    DB $04 ; $04F3 | reference: 01
    DB $01,$3E,$01 ; $04F4
    DB $32,$14,$4E ; $04F7 | reference: ld      (#4e14),a	; store into number of lives left
    DB $AF ; $04FA | reference: xor     a		; A := #00
    DB $32,$70,$4E ; $04FB | reference: ld      (#4e70),a	; store into number of players ( 0=1 1=2 )
    DB $32,$15,$4E ; $04FE | reference: ld      (#4e15),a	; store into number of lives displayed
    DB $21,$32,$43 ; $0501 | reference: ld      hl,#4332	; load HL with screen address where energizer is in attract mode
    DB $36,$14 ; $0504 | reference: ld      (hl),#14	; draw energizer
    DB $3E,$FC ; $0506 | reference: ld      a,#fc		; load A with code for invisible maze block
    DB $11,$20,$00 ; $0508 | reference: ld      de,#0020	; load DE with offset for columns
    DB $06,$1C ; $050B | reference: ld      b,#1c		; For B = 1 to #1C
    DB $DD,$21,$40,$40 ; $050D | reference: ld      ix,#4040	; load IX with start address of video memory for playfield
    DB $DD,$77,$11 ; $0511 | reference: ld      (ix+#11),a	; draw invisible maze block
    DB $DD,$77,$13 ; $0514 | reference: ld      (ix+#13),a	; draw invisible maze block
    DB $DD,$19 ; $0517 | reference: add     ix,de		; add offset for next column
    DB $10,$F6 ; $0519 | reference: djnz    #0511           ; Next B
    DB $C9 ; $051B | reference: ret     		; return
    DB $21,$A0,$4D ; $051C | reference: ld      hl,#4da0	; load HL with red ghost substate address
    DB $06,$21 ; $051F | reference: ld      b,#21		; B := #21
    DB $3A,$3A,$4D ; $0521 | reference: ld      a,(#4d3a)	; load A with pacman X tile position
    DB $90 ; $0524 | reference: sub     b		; has pacman/ghost reached the far right side of the screen?
    DB $20,$05 ; $0525 | reference: jr      nz,#052c        ; no, skip ahead and do a core loop
    DB $36,$01 ; $0527 | reference: ld      (hl),#01	; yes, change ghost substate to going for pac-man
    DB $C3,$8E,$05 ; $0529 | reference: jp      #058e		; jump ahead, increase game state and return
    DB $CD,$17,$10 ; $052C | reference: call    #1017		; another core game loop which does many things
    DB $CD,$17,$10 ; $052F | reference: call    #1017		; another core game loop which does many things
    DB $CD,$23,$0E ; $0532 | reference: call    #0e23		; change animation of ghosts every 8th frame
    DB $CD,$0D,$0C ; $0535 | reference: call    #0c0d		; handle power pill flashes
    DB $CD,$D6,$0B ; $0538 | reference: call    #0bd6		; set ghost colors
    DB $CD,$A5,$05 ; $053B | reference: call    #05a5		; check for direction reversal after eating power pill
    DB $CD,$FE,$1E ; $053E | reference: call    #1efe		; check for red ghost direction reversal
    DB $CD,$25,$1F ; $0541 | reference: call    #1f25		; check for pink ghost direction reversal
    DB $CD,$4C,$1F ; $0544 | reference: call    #1f4c		; check for blue ghost (inky) direction reversal
    DB $CD,$73,$1F ; $0547 | reference: call    #1f73		; check for orange ghost direction reversal
    DB $C9 ; $054A | reference: ret
    DB $21,$A1,$4D ; $054B | reference: ld      hl,#4da1	; load HL with pink ghost substate
    DB $06,$20 ; $054E | reference: ld      b,#20		; B := #20
    DB $3A,$32,$4D ; $0550 | reference: ld      a,(#4d32)	; load A with red ghost X tile position 2
    DB $C3,$24,$05 ; $0553 | reference: jp      #0524		; check for reaching position to release next ghost
    DB $21,$A2,$4D ; $0556 | reference: ld      hl,#4da2	; load HL with blue ghost (inky) substate
    DB $06,$22 ; $0559 | reference: ld      b,#22		; B := #22
    DB $3A,$32,$4D ; $055B | reference: ld      a,(#4d32)	; load A with red ghost X tile position 2
    DB $C3,$24,$05 ; $055E | reference: jp      #0524		; check for reaching position to release next ghost
    DB $21,$A3,$4D ; $0561 | reference: ld      hl,#4da3	; load HL with orange ghost substate
    DB $06,$24 ; $0564 | reference: ld      b,#24		; B := #24
    DB $3A,$32,$4D ; $0566 | reference: ld      a,(#4d32)	; load A with red ghost X tile position 2
    DB $C3,$24,$05 ; $0569 | reference: jp      #0524		; check for reaching position to release next ghost
    DB $3A,$D0,$4D ; $056C | reference: ld      a,(#4dd0)	; load A with current number of killed ghosts
    DB $47 ; $056F | reference: ld      b,a		; copy to B
    DB $3A,$D1,$4D ; $0570 | reference: ld      a,(#4dd1)	; load A with killed ghost animation state
    DB $80 ; $0573 | reference: add     a,b		; add to number of killed ghosts
    DB $FE,$06 ; $0574 | reference: cp      #06		; == #06?  (are we done ?)
    DB $CA,$8E,$05 ; $0576 | reference: jp      z,#058e		; yes, skip ahead and increase subroutine number
    DB $C3,$2C,$05 ; $0579 | reference: jp      #052c		; no, loop back again to core loop
    DB $CD,$BE,$06 ; $057C | reference: call    #06be		; jump to new subroutine based on game state
    DB $C9 ; $057F | reference: ret   			; returns to #0195
    DB $3A,$75,$4E ; $0580 | reference: ld      a,(#4e75)	; load A with ghost name mode (0 or 1)
    DB $81 ; $0583 | reference: add     a,c
    DB $4F ; $0584 | reference: ld      c,a
    DB $06,$1C ; $0585 | reference: ld      b,#1c		; load B with task code for text display
    DB $CD,$42,$00 ; $0587 | reference: call    #0042		; insert task to display text, parameter = variable text
    DB $F7 ; $058A | reference: rst     #30		; insert timed task to increase the main routine # (#4E02)
    DB $4A ; $058B | reference: 02 00		    		; timer = #4A, task = 2, parameter = 0
    DB $02,$00 ; $058C
    DB $21,$02,$4E ; $058E | reference: ld      hl,#4E02	; load HL with main routine 1, subroutine #
    DB $34 ; $0591 | reference: inc     (hl)		; increase
    DB $C9 ; $0592 | reference: ret     		; return
    DB $3A,$75,$4E ; $0593 | reference: ld      a,(#4e75)	; Load A with ghost name mode (0 or 1)
    DB $81 ; $0596 | reference: add     a,c		; add to C
    DB $4F ; $0597 | reference: ld      c,a		; load result into C
    DB $06,$1C ; $0598 | reference: ld      b,#1c		; load B with task code for text display
    DB $CD,$42,$00 ; $059A | reference: call    #0042		; set task to display ghost name
    DB $F7 ; $059D | reference: rst     #30		; set timed task to increase the main routine # (#4E02)
    DB $45 ; $059E | reference: 02 00     			; data for rst #30 above.  timer=45, task=2, param=0
    DB $02,$00 ; $059F
    DB $CD,$8E,$05 ; $05A1 | reference: call    #058e		; increase main routine 1, subroutine # (#4E02)
    DB $C9 ; $05A4 | reference: ret     		; return
    DB $3A,$B5,$4D ; $05A5 | reference: ld      a,(#4db5)	; load A with pacman change orientation flag
    DB $A7 ; $05A8 | reference: and     a		; == #00 ?
    DB $C8 ; $05A9 | reference: ret     z		; yes, return
    DB $AF ; $05AA | reference: xor     a		; no, A := #00
    DB $32,$B5,$4D ; $05AB | reference: ld      (#4db5),a	; store into pacman change orientation flag
    DB $3A,$30,$4D ; $05AE | reference: ld      a,(#4d30)	; load A with pacman orientation
    DB $EE,$02 ; $05B1 | reference: xor     #02		; flip bit = change direction
    DB $32,$3C,$4D ; $05B3 | reference: ld      (#4d3c),a	; store into wanted pacman orientation
    DB $47 ; $05B6 | reference: ld      b,a		; store into B
    DB $21,$FF,$32 ; $05B7 | reference: ld      hl,#32ff	; load HL with tile direction table
    DB $DF ; $05BA | reference: rst     #18		; load HL with tile direction based on direction
    DB $22,$26,$4D ; $05BB | reference: ld      (#4d26),hl	; store into wanted pacman tile changes
    DB $C9 ; $05BE | reference: ret     		; return
    DB $36,$B1 ; $05BF | reference: ld      (hl),#b1	; draw first part of ghost
    DB $2C ; $05C1 | reference: inc     l
    DB $36,$B3 ; $05C2 | reference: ld      (hl),#b3	; draw 2nd part of ghost
    DB $2C ; $05C4 | reference: inc     l
    DB $36,$B5 ; $05C5 | reference: ld      (hl),#b5	; draw 3rd part of ghost
    DB $01,$1E,$00 ; $05C7 | reference: ld      bc,#001e	; load BC with offset for next column
    DB $09 ; $05CA | reference: add     hl,bc		; add offset
    DB $36,$B0 ; $05CB | reference: ld      (hl),#b0	; draw 4th part of ghost
    DB $2C ; $05CD | reference: inc     l
    DB $36,$B2 ; $05CE | reference: ld      (hl),#b2	; draw 5th part of ghost
    DB $2C ; $05D0 | reference: inc     l
    DB $36,$B4 ; $05D1 | reference: ld      (hl),#b4	; draw last part of ghost
    DB $11,$00,$04 ; $05D3 | reference: ld      de,#0400
    DB $19 ; $05D6 | reference: add     hl,de		; add offset for color
    DB $77 ; $05D7 | reference: ld      (hl),a		; color last part of ghost
    DB $2D ; $05D8 | reference: dec     l
    DB $77 ; $05D9 | reference: ld      (hl),a		; color 5th part of ghost
    DB $2D ; $05DA | reference: dec     l
    DB $77 ; $05DB | reference: ld      (hl),a		; color 4th part of ghost
    DB $A7 ; $05DC | reference: and     a		; clear carry flag
    DB $ED,$42 ; $05DD | reference: sbc     hl,bc		; subtract offset for previous column
    DB $77 ; $05DF | reference: ld      (hl),a		; color 3rd part of ghost
    DB $2D ; $05E0 | reference: dec     l
    DB $77 ; $05E1 | reference: ld      (hl),a		; color 2nd part of ghost
    DB $2D ; $05E2 | reference: dec     l
    DB $77 ; $05E3 | reference: ld      (hl),a		; color first part of ghost
    DB $C9 ; $05E4 | reference: ret     		; return
    DB $3A,$03,$4E,$E7,$F3,$05,$1B,$06,$74,$06,$0C,$00,$A8,$06,$CD,$A1 ; $05E5
    DB $2B,$EF,$00,$01,$EF,$01,$00,$EF,$1C,$07,$EF,$1C,$0B,$EF,$1E,$00 ; $05F5
    DB $21,$03,$4E,$34,$3E,$01,$32,$D6,$4D,$3A,$71,$4E,$FE,$FF,$C8,$EF ; $0605
    DB $1C,$0A,$EF,$1F,$00,$C9 ; $0615
    DB $CD,$A1,$2B ; $061B | reference: call    #2ba1		; write # of credits on screen
    DB $3A,$6E,$4E ; $061E | reference: ld      a,(#4e6e)	; load A with # of credits
    DB $FE,$01 ; $0621 | reference: cp      #01		; is it 1?
    DB $06,$09 ; $0623 | reference: ld      b,#09		; load B with message #9:  "1 OR 2 PLAYERS"
    DB $20,$02 ; $0625 | reference: jr      nz,#0629        ; if >= 2 credits, skip next step
    DB $06,$08 ; $0627 | reference: ld      b,#08		; load B with message #8:  "1 PLAYER ONLY"
    DB $CD,$5E,$2C ; $0629 | reference: call    #2c5e		; print message
    DB $3A,$6E,$4E ; $062C | reference: ld      a,(#4e6e)	; load A with # of credits
    DB $FE,$01 ; $062F | reference: cp      #01		; 1 credit?
    DB $3A,$40,$50 ; $0631 | reference: ld      a,(#5040)	; load A with IN1 (player start buttons)
    DB $28,$0C ; $0634 | reference: jr      z,#0642         ; don't check p2 with 1 credit
    DB $CB,$77 ; $0636 | reference: bit     6,a		; check for player 2 start button
    DB $20,$08 ; $0638 | reference: jr      nz,#0642        ; if not, pressed, skip ahead to check for player 1 start
    DB $3E,$01 ; $063A | reference: ld      a,#01		; else set 2 players
    DB $32,$70,$4E ; $063C | reference: ld      (#4e70),a	; store into # of players (0=1 player, 1=2 players)
    DB $C3,$49,$06 ; $063F | reference: jp      #0649		; jump ahead
    DB $CB,$6F ; $0642 | reference: bit     5,a		; player 1 start being pressed ?
    DB $C0 ; $0644 | reference: ret     nz		; no, return
    DB $AF ; $0645 | reference: xor     a		; A := #00
    DB $32,$70,$4E ; $0646 | reference: ld      (#4e70),a	; store into # of players (0=1 player, 1=2 players)
    DB $3A,$6B,$4E ; $0649 | reference: ld      a,(#4e6b)	; load A with number of coins per credit
    DB $A7 ; $064C | reference: and     a		; Is free play activated?
    DB $28,$15 ; $064D | reference: jr      z,#0664         ; Yes, skip ahead
    DB $3A,$70,$4E ; $064F | reference: ld      a,(#4e70)	; else load A with # of players
    DB $A7 ; $0652 | reference: and     a		; Is this a 1 player game?
    DB $3A,$6E,$4E ; $0653 | reference: ld      a,(#4e6e)	; load A with number of credits
    DB $28,$03 ; $0656 | reference: jr      z,#065b         ; If 1 player game, skip ahead and only subtract 1 credit
    DB $C6,$99 ; $0658 | reference: add     a,#99		; else subtract 2 credits.  one here...
    DB $27 ; $065A | reference: daa     		; decimal adjust
    DB $C6,$99 ; $065B | reference: add     a,#99		; subtract a credit
    DB $27 ; $065D | reference: daa     		; decimal adjust
    DB $32,$6E,$4E ; $065E | reference: ld      (#4e6e),a	; save result in credits counter
    DB $CD,$A1,$2B ; $0661 | reference: call    #2ba1		; write # of credits on screen
    DB $21,$03,$4E ; $0664 | reference: ld      hl,#4e03	; load HL with main routine 2, subroutine #
    DB $34 ; $0667 | reference: inc     (hl)		; increase
    DB $AF ; $0668 | reference: xor     a		; A := #00
    DB $32,$D6,$4D ; $0669 | reference: ld      (#4dd6),a	; store in LED state ( 1: game waits for 1P/2P start button press)
    DB $3C ; $066C | reference: inc     a		; A := #01
    DB $32,$CC,$4E ; $066D | reference: ld      (#4ecc),a	; store in wave to play (begins intro music tune)
    DB $32,$DC,$4E ; $0670 | reference: ld      (#4edc),a	; store in wave to play (beigns intro music tune)
    DB $C9 ; $0673 | reference: ret     		; return (to #0195)
    DB $EF ; $0674 | reference: rst     #28		; set task #00, parameter #01 - clears the maze
    DB $00 ; $0675 | reference: 01
    DB $00 ; $0676: clear whole new-game screen, including old CREDIT0; scores/HUD redraw below.
    DB $EF ; $0677 | reference: rst     #28		; set task #01, parameter #01 - colors the maze
    DB $01 ; $0678 | reference: 01
    DB $01 ; $0679
    DB $EF ; $067A | reference: rst     #28		; set task #02, parameter #00 - draws the maze
    DB $02 ; $067B | reference: 00
    DB $00 ; $067C
    DB $EF ; $067D | reference: rst     #28		; set task #12, parameter #00 - sets up coded pill and power pill memories
    DB $12 ; $067E | reference: 00
    DB $00 ; $067F
    DB $EF ; $0680 | reference: rst     #28		; set task #03, parameter #00 - draws the pellets
    DB $03 ; $0681 | reference: 00
    DB $00 ; $0682
    DB $EF ; $0683 | reference: rst     #28		; set task #1C, parameter #03 - draws text on screen "PLAYER 1"
    DB $1C ; $0684 | reference: 03
    DB $03 ; $0685
    DB $EF ; $0686 | reference: rst     #28		; set task #1C, parameter #06 - draws text on screen "READY!" and clears the intermission indicator
    DB $1C ; $0687 | reference: 06
    DB $06 ; $0688
    DB $EF ; $0689 | reference: rst     #28		; set task #18, parameter #00 - draws "high score" and scores.  clears player 1 and 2 scores to zero.
    DB $18 ; $068A | reference: 00
    DB $00 ; $068B
    DB $EF ; $068C | reference: rst     #28		; set task #1B, parameter #00 - draws fruit at bottom right of screen
    DB $1B ; $068D | reference: 00
    DB $00 ; $068E
    DB $AF ; $068F | reference: xor     a		; A := #00
    DB $32,$13,$4E ; $0690 | reference: ld      (#4e13),a	; current board level = 0
    DB $3A,$6F,$4E ; $0693 | reference: ld      a,(#4e6f)	; load number of lives to start
    DB $32,$14,$4E ; $0696 | reference: ld      (#4e14),a	; set number of lives
    DB $32,$15,$4E ; $0699 | reference: ld      (#4e15),a	; set number of lives displayed
    DB $EF ; $069C | reference: rst     #28		; set task #1A, parameter #00 - draws remaining lives at bottom of screen
    DB $1A ; $069D | reference: 00
    DB $00 ; $069E
    DB $F7 ; $069F | reference: rst     #30		; set timed task to increment main routine 2, subroutine # (#4E03)
    DB $57 ; $06A0 | reference: 01 00				; task data: timer=#57, task=01, parameter=0.
    DB $01,$00 ; $06A1
    DB $21 ; $06A3 | reference: 03 4E	ld	hl,#4E03	; load HL with main routine 2, subroutine #
    DB $03,$4E ; $06A4
    DB $34 ; $06A6 | reference: inc     (hl)		; increase
    DB $C9 ; $06A7 | reference: ret     		; return
    DB $21,$15,$4E ; $06A8 | reference: ld      hl,#4e15	; load HL with lives displayed on screen loc
    DB $35 ; $06AB | reference: dec     (hl)		; decrement
    DB $CD,$6A,$2B ; $06AC | reference: call    #2b6a		; draw remaining lives at bottom of screen
    DB $AF ; $06AF | reference: xor     a		; A := #00
    DB $32,$03,$4E ; $06B0 | reference: ld      (#4e03),a	; clear main routine 2, subroutine #
    DB $32,$02,$4E ; $06B3 | reference: ld      (#4e02),a	; clear main routine 1, subroutine #
    DB $32,$04,$4E ; $06B6 | reference: ld      (#4e04),a	; clear level state subroutine #
    DB $21,$00,$4E ; $06B9 | reference: ld      hl,#4e00	; load HL with game mode address
    DB $34 ; $06BC | reference: inc     (hl)		; inc game mode.  game mode is now 3 = game is just now starting
    DB $C9 ; $06BD | reference: ret     		; return
    DB $3A,$04,$4E,$E7,$79,$08,$99,$08,$0C,$00,$CD,$08,$0D,$09,$0C,$00 ; $06BE
    DB $40,$09,$0C,$00,$72,$09,$88,$09,$0C,$00,$D2,$09,$D8,$09,$0C,$00 ; $06CE
    DB $E8,$09,$0C,$00,$FE,$09,$0C,$00,$02,$0A,$0C,$00,$04,$0A,$0C,$00 ; $06DE
    DB $06,$0A,$0C,$00,$08,$0A,$0C,$00,$0A,$0A,$0C,$00,$0C,$0A,$0C,$00 ; $06EE
    DB $0E,$0A,$0C,$00,$2C,$0A,$0C,$00,$7C,$0A,$A0,$0A,$0C,$00,$A3,$0A ; $06FE
    DB $78 ; $070E | reference: ld      a,b		; load A with parameter from task
    DB $A7 ; $070F | reference: and     a		; == #00 ?
    DB $20,$04 ; $0710 | reference: jr      nz,#0716        ; no, skip ahead
    DB $2A,$0A,$4E ; $0712 | reference: ld      hl,(#4e0a)	; else load HL with difficulty setting pointer.  EG #0068
    DB $7E ; $0715 | reference: ld      a,(hl)		; load A with difficulty, EG #00
    DB $DD,$21,$96,$07 ; $0716 | reference: ld      ix,#0796	; load IX with difficulty table start
    DB $47 ; $071A | reference: ld      b,a
    DB $87 ; $071B | reference: add     a,a
    DB $87 ; $071C | reference: add     a,a
    DB $80 ; $071D | reference: add     a,b
    DB $80 ; $071E | reference: add     a,b		; A is now 6 times what it was
    DB $5F ; $071F | reference: ld      e,a
    DB $16,$00 ; $0720 | reference: ld      d,#00
    DB $DD,$19 ; $0722 | reference: add     ix,de		; adjust IX based on current difficulty
    DB $DD,$7E,$00 ; $0724 | reference: ld      a,(ix+#00)	; load A with first value from table
    DB $87 ; $0727 | reference: add     a,a
    DB $47 ; $0728 | reference: ld      b,a
    DB $87 ; $0729 | reference: add     a,a
    DB $87 ; $072A | reference: add     a,a
    DB $4F ; $072B | reference: ld      c,a
    DB $87 ; $072C | reference: add     a,a
    DB $87 ; $072D | reference: add     a,a
    DB $81 ; $072E | reference: add     a,c
    DB $80 ; $072F | reference: add     a,b
    DB $5F ; $0730 | reference: ld      e,a
    DB $16,$00 ; $0731 | reference: ld      d,#00
    DB $21,$0F,$33 ; $0733 | reference: ld      hl,#330f	; load HL with start of data table - speeds of ghosts and pacman
    DB $19 ; $0736 | reference: add     hl,de		; add offset computed above
    DB $CD,$14,$08 ; $0737 | reference: call    #0814		; copy data into #4d46 through #4d94
    DB $DD,$7E,$01 ; $073A | reference: ld      a,(ix+#01)	; load A with second value from table
    DB $32,$B0,$4D ; $073D | reference: ld      (#4db0),a	; store.  appears to be unused
    DB $DD,$7E,$02 ; $0740 | reference: ld      a,(ix+#02)	; load A with third value from table
    DB $47 ; $0743 | reference: ld      b,a		; copy to B
    DB $87 ; $0744 | reference: add     a,a		; A := A*2
    DB $80 ; $0745 | reference: add     a,b		; A is now 3 times value in table
    DB $5F ; $0746 | reference: ld      e,a		; store in E
    DB $16,$00 ; $0747 | reference: ld      d,#00		; D := #00
    DB $21,$43,$08 ; $0749 | reference: ld      hl,#0843	; load HL with hard/easy data table check
    DB $19 ; $074C | reference: add     hl,de		; add offset computed above
    DB $CD,$3A,$08 ; $074D | reference: call    #083a		; copy difficulty info to #4DB8 to #4DBA
    DB $DD,$7E,$03 ; $0750 | reference: ld      a,(ix+#03)	; load A with fourth value from table
    DB $87 ; $0753 | reference: add     a,a		; A := A * 2
    DB $5F ; $0754 | reference: ld      e,a		; copy to E
    DB $16,$00 ; $0755 | reference: ld      d,#00		; D := #00
    DB $FD,$21,$4F,$08 ; $0757 | reference: ld      iy,#084f	; load IY with data table start
    DB $FD,$19 ; $075B | reference: add     iy,de		; add offset
    DB $FD,$6E,$00 ; $075D | reference: ld      l,(iy+#00)	;
    DB $FD,$66,$01 ; $0760 | reference: ld      h,(iy+#01)	; load HL with table data
    DB $22,$BB,$4D ; $0763 | reference: ld      (#4dbb),hl	; store into remainder of pills when first diff. flag is set
    DB $DD,$7E,$04 ; $0766 | reference: ld      a,(ix+#04)	; load A with fifth value from table
    DB $87 ; $0769 | reference: add     a,a		; A := A * 2
    DB $5F ; $076A | reference: ld      e,a		; store into E
    DB $16,$00 ; $076B | reference: ld      d,#00		; clear D
    DB $FD,$21,$61,$08 ; $076D | reference: ld      iy,#0861	; load IY with start of table that controls time that ghosts stay blue
    DB $FD,$19 ; $0771 | reference: add     iy,de		; add offset
    DB $FD,$6E,$00 ; $0773 | reference: ld      l,(iy+#00)	;
    DB $FD,$66,$01 ; $0776 | reference: ld      h,(iy+#01)	; load HL with data from table
    DB $22,$BD,$4D ; $0779 | reference: ld      (#4dbd),hl	; store into time the ghosts stay blue when pacman eats a power pill
    DB $DD,$7E,$05 ; $077C | reference: ld      a,(ix+#05)	; load A with sixth value from table
    DB $87 ; $077F | reference: add     a,a		; A := A * 2
    DB $5F ; $0780 | reference: ld      e,a		; copy to E
    DB $16,$00 ; $0781 | reference: ld      d,#00		; clear D
    DB $FD,$21,$73,$08 ; $0783 | reference: ld      iy,#0873	; load IY with start of difficulty table - number of units before ghosts leaves home
    DB $FD,$19 ; $0787 | reference: add     iy,de		; add offset
    DB $FD,$6E,$00 ; $0789 | reference: ld      l,(iy+#00)
    DB $FD,$66,$01 ; $078C | reference: ld      h,(iy+#01)	; load HL with data from table
    DB $22,$95,$4D ; $078F | reference: ld      (#4d95),hl	; store
    CALL $22FD ; $0792: native rolling history, then board-stat meters; difficulty is loaded.
    DB $C9 ; $0795 | reference: ret			; return (to # 238D ?)
    DB $03 ; $0796 | reference: 01 01 00 02 00
    DB $01,$01,$00,$02,$00 ; $0797
    DB $04 ; $079C | reference: 01 02 01 03 00
    DB $01,$02,$01,$03,$00 ; $079D
    DB $04 ; $07A2 | reference: 01 03 02 04 01
    DB $01,$03,$02,$04,$01 ; $07A3
    DB $04 ; $07A8 | reference: 02 03 02 05 01
    DB $02,$03,$02,$05,$01 ; $07A9
    DB $05 ; $07AE | reference: 00 03 02 06 02
    DB $00,$03,$02,$06,$02 ; $07AF
    DB $05 ; $07B4 | reference: 01 03 03 03 02
    DB $01,$03,$03,$03,$02 ; $07B5
    DB $05 ; $07BA | reference: 02 03 03 06 02
    DB $02,$03,$03,$06,$02 ; $07BB
    DB $05 ; $07C0 | reference: 02 03 03 06 02
    DB $02,$03,$03,$06,$02 ; $07C1
    DB $05 ; $07C6 | reference: 00 03 04 07 02
    DB $00,$03,$04,$07,$02 ; $07C7
    DB $05 ; $07CC | reference: 01 03 04 03 02
    DB $01,$03,$04,$03,$02 ; $07CD
    DB $05 ; $07D2 | reference: 02 03 04 06 02
    DB $02,$03,$04,$06,$02 ; $07D3
    DB $05 ; $07D8 | reference: 02 03 05 07 02
    DB $02,$03,$05,$07,$02 ; $07D9
    DB $05 ; $07DE | reference: 00 03 05 07 02
    DB $00,$03,$05,$07,$02 ; $07DF
    DB $05 ; $07E4 | reference: 02 03 05 05 02
    DB $02,$03,$05,$05,$02 ; $07E5
    DB $05 ; $07EA | reference: 01 03 06 07 02
    DB $01,$03,$06,$07,$02 ; $07EB
    DB $05 ; $07F0 | reference: 02 03 06 07 02
    DB $02,$03,$06,$07,$02 ; $07F1
    DB $05 ; $07F6 | reference: 02 03 06 08 02
    DB $02,$03,$06,$08,$02 ; $07F7
    DB $05 ; $07FC | reference: 02 03 06 07 02
    DB $02,$03,$06,$07,$02 ; $07FD
    DB $05 ; $0802 | reference: 02 03 07 08 02
    DB $02,$03,$07,$08,$02 ; $0803
    DB $05 ; $0808 | reference: 02 03 07 08 02
    DB $02,$03,$07,$08,$02 ; $0809
    DB $06 ; $080E | reference: 02 03 07 08 02
    DB $02,$03,$07,$08,$02 ; $080F
    DB $11,$46,$4D ; $0814 | reference: ld      de,#4d46	; set destination
    DB $01,$1C,$00 ; $0817 | reference: ld      bc,#001c	; set counter
    DB $ED,$B0 ; $081A | reference: ldir    		; copy
    DB $01,$0C,$00 ; $081C | reference: ld      bc,#000c	; set counter
    DB $A7 ; $081F | reference: and     a		; clear carry flag
    DB $ED,$42 ; $0820 | reference: sbc     hl,bc		; subtract from source
    DB $ED,$B0 ; $0822 | reference: ldir    		; copy
    DB $01,$0C,$00 ; $0824 | reference: ld      bc,#000c	; set counter
    DB $A7 ; $0827 | reference: and     a		; clear carry flag
    DB $ED,$42 ; $0828 | reference: sbc     hl,bc		; subtract from source
    DB $ED,$B0 ; $082A | reference: ldir    		; copy
    DB $01,$0C,$00 ; $082C | reference: ld      bc,#000c	; set counter
    DB $A7 ; $082F | reference: and     a		; clear carry flag
    DB $ED,$42 ; $0830 | reference: sbc     hl,bc		; subtract source
    DB $ED,$B0 ; $0832 | reference: ldir    		; copy
    DB $01,$0E,$00 ; $0834 | reference: ld      bc,#000e	; set counter
    LDIR ; $0837: native difficulty table, including initial five-second deadline.
    RET ; $0839: recurring rearm now belongs to the timed-event path, not loading.
    DB $11,$B8,$4D ; $083A | reference: ld      de,#4db8	; load destination with #4DB8
    DB $01,$03,$00 ; $083D | reference: ld      bc,#0003	; set bytes to copy at 3
    DB $ED,$B0 ; $0840 | reference: ldir    		; copy
    DB $C9 ; $0842 | reference: ret     		; return
    DB $14 ; $0843 | reference: 1e 46   00 1e 3c   00 00 32   00 00 00
    DB $1E,$46,$00,$1E,$3C,$00,$00,$32,$00,$00,$00 ; $0844
    DB $14 ; $084F | reference: 0a
    DB $0A ; $0850
    DB $1E ; $0851 | reference: 0f
    DB $0F ; $0852
    DB $28 ; $0853 | reference: 14
    DB $14 ; $0854
    DB $32 ; $0855 | reference: 19
    DB $19 ; $0856
    DB $3C ; $0857 | reference: 1e
    DB $1E ; $0858
    DB $50 ; $0859 | reference: 28
    DB $28 ; $085A
    DB $64 ; $085B | reference: 32
    DB $32 ; $085C
    DB $78 ; $085D | reference: 3c
    DB $3C ; $085E
    DB $8C ; $085F | reference: 46
    DB $46 ; $0860
    DB $C0 ; $0861 | reference: 03				; 03c0 (960) 8 seconds (not used)
    DB $03 ; $0862
    DB $48 ; $0863 | reference: 03				; 0348 (840) 7 seconds (not used)
    DB $03 ; $0864
    DB $D0 ; $0865 | reference: 02				; 02d0 (720) 6 seconds
    DB $02 ; $0866
    DB $58 ; $0867 | reference: 02				; 0258 (600) 5 seconds
    DB $02 ; $0868
    DB $E0 ; $0869 | reference: 01				; 01e0 (480) 4 seconds
    DB $01 ; $086A
    DB $68 ; $086B | reference: 01				; 0168 (360) 3 seconds
    DB $01 ; $086C
    DB $F0 ; $086D | reference: 00				; 00f0 (240) 2 seconds
    DB $00 ; $086E
    DB $78 ; $086F | reference: 00				; 0078 (120) 1 second
    DB $00 ; $0870
    DB $01 ; $0871 | reference: 00				; 0001 (1)   0 seconds
    DB $00 ; $0872
    DB $F0 ; $0873 | reference: 00				; 00f0 (240) 2 seconds
    DB $00 ; $0874
    DB $F0 ; $0875 | reference: 00				; 00f0 (240) 2 seconds
    DB $00 ; $0876
    DB $B4 ; $0877 | reference: 00				; 00b4 (180) 1.5 seconds
    DB $00 ; $0878
    DB $21,$09,$4E ; $0879 | reference: ld      hl,#4e09	; load HL with player # address
    DB $AF ; $087C | reference: xor     a		; A := #00
    DB $06,$0B ; $087D | reference: ld      b,#0b		; set counter to #0B
    DB $CF ; $087F | reference: rst     #8		; clear memories from #4E09 through #4E09 + #0B
    DB $CD,$C9,$24 ; $0880 | reference: call    #24c9		; set up pills and power pills in RAM
    DB $2A,$73,$4E ; $0883 | reference: ld      hl,(#4e73)	; load HL with difficulty
    DB $22,$0A,$4E ; $0886 | reference: ld      (#4e0a),hl	; store difficulty
    DB $21,$0A,$4E ; $0889 | reference: ld      hl,#4e0a	; load source with difficulty
    DB $11,$38,$4E ; $088C | reference: ld      de,#4e38	; load destination with difficulty
    DB $01,$2E,$00 ; $088F | reference: ld      bc,#002e	; set byte counter at #2E
    DB $ED,$B0 ; $0892 | reference: ldir    		; copy
    DB $21,$04,$4E ; $0894 | reference: ld      hl,#4e04	; load HL with main subroutine number
    DB $34 ; $0897 | reference: inc     (hl)		; increment
    DB $C9 ; $0898 | reference: ret     		; return
    DB $3A,$00,$4E ; $0899 | reference: ld      a,(#4e00)	; load A with game mode
    DB $3D ; $089C | reference: dec     a		; are we in the demo mode ?
    DB $20,$06 ; $089D | reference: jr      nz,#08a5        ; no, skip ahead
    DB $3E,$09 ; $089F | reference: ld      a,#09		; yes, load A with #09
    DB $32,$04,$4E ; $08A1 | reference: ld      (#4e04),a	; store in main subroutine
    DB $C9 ; $08A4 | reference: ret    			; return
    DB $EF ; $08A5 | reference: rst     #28		; insert task #11 - clears memories from #4D00 through #4DFF
    DB $11 ; $08A6 | reference: 00
    DB $00 ; $08A7
    DB $EF ; $08A8 | reference: rst     #28		; insert task #1C, parameter #83 - displays or clears text
    DB $1C ; $08A9 | reference: 83
    DB $83 ; $08AA
    DB $EF ; $08AB | reference: rst     #28		; insert task #04 - resets a bunch of memories and
    DB $04 ; $08AC | reference: 00
    DB $00 ; $08AD
    DB $EF ; $08AE | reference: rst     #28		; insert task #05 - resets ghost home counter
    DB $05 ; $08AF | reference: 00
    DB $00 ; $08B0
    DB $EF ; $08B1 | reference: rst     #28		; insert task #10 - sets up difficulty
    DB $10 ; $08B2 | reference: 00
    DB $00 ; $08B3
    DB $EF ; $08B4 | reference: rst     #28		; insert task #1A - draws remaining lives at bottom of screen
    DB $1A ; $08B5 | reference: 00
    DB $00 ; $08B6
    DB $F7 ; $08B7 | reference: rst     #30		; set timed task to increase the main subroutine number (#4E04)
    DB $54 ; $08B8 | reference: 00 00				; task timer=#54, task=0, param=0
    DB $00,$00 ; $08B9
    DB $F7 ; $08BB | reference: rst     #30		; set timed task to clear the "READY!" message
    DB $54 ; $08BC | reference: 06 00				; task timer=#54, task=6, param=0
    DB $06,$00 ; $08BD
    DB $3A,$72,$4E ; $08BF | reference: ld      a,(#4e72)	; load A with cocktail or upright
    DB $47 ; $08C2 | reference: ld      b,a		; copy to B
    DB $3A,$09,$4E ; $08C3 | reference: ld      a,(#4e09)	; load A with current player #
    DB $A0 ; $08C6 | reference: and     b		; is this game cockatil mode and player # 2 ? If so , this value becomes 1
    DB $32,$03,$50 ; $08C7 | reference: ld      (#5003),a	; store into flip screen register
    DB $C3,$94,$08 ; $08CA | reference: jp      #0894		; loop back to increment level complete register and return
    DB $3A,$00,$50 ; $08CD | reference: ld      a,(#5000)	; load A with IN0
    DB $CB,$67 ; $08D0 | reference: bit     4,a		; is rack test on?
    DB $C2,$DE,$08 ; $08D2 | reference: jp      nz,#08de	; no, skip ahead
    DB $21,$04,$4E ; $08D5 | reference: ld      hl,#4e04	; else rack switch on, so advance.  load HL with game state
    DB $36,$0E ; $08D8 | reference: ld      (hl),#0e	; store value of #0E.  this signals end of level
    DB $EF ; $08DA | reference: rst     #28		; insert task #13 with parameter #00 - clears the sprites
    DB $13 ; $08DB | reference: 00
    DB $00 ; $08DC
    DB $C9 ; $08DD | reference: ret   			; return
    DB $3A,$0E,$4E ; $08DE | reference: ld      a,(#4e0e)	; load A with number of pellets eaten
    DB $FE,$F4,$20 ; $08E1
    DB $06 ; $08E4
    DB $21,$04,$4E ; $08E5 | reference: ld      hl,#4e04	; load HL with game state
    DB $36,$0C ; $08E8 | reference: ld      (hl),#0c	; store value of #0C, signals end of level
    DB $C9 ; $08EA | reference: ret     		; return
    DB $CD,$17,$10 ; $08EB | reference: call    #1017		; another core game loop that does many things
    DB $CD,$17,$10 ; $08EE | reference: call    #1017		; another core game loop that does many things
    DB $CD,$DD,$13 ; $08F1 | reference: call    #13dd		; check for release of ghosts from ghost house
    DB $CD,$42,$0C ; $08F4 | reference: call    #0c42		; adjust movement of ghosts if moving out of ghost house
    DB $CD,$23,$0E ; $08F7 | reference: call    #0e23		; change animation of ghosts every 8th frame
    DB $CD,$36,$0E ; $08FA | reference: call    #0e36		; periodically reverse ghost direction based on difficulty (only when energizer not active)
    DB $CD,$C3,$0A ; $08FD | reference: call    #0ac3		; handle ghost flashing and colors when power pills are eaten
    DB $CD,$D6,$0B ; $0900 | reference: call    #0bd6		; color dead ghosts the correct colors
    DB $CD,$0D,$0C ; $0903 | reference: call    #0c0d		; handle power pill (dot) flashes
    DB $CD,$6C,$0E ; $0906 | reference: call    #0e6c		; change the background sound based on # of pills eaten
    DB $CD,$AD,$0E,$C9 ; $0909
    DB $3E,$01 ; $090D | reference: ld      a,#01		; A := #01
    DB $32,$12,$4E ; $090F | reference: ld      (#4e12),a	; store into player dead flag
    DB $CD,$87,$24 ; $0912 | reference: call    #2487		; save pellet info to memory
    DB $21,$04,$4E ; $0915 | reference: ld      hl,#4e04	; load HL with main subroutine number
    DB $34 ; $0918 | reference: inc     (hl)		; increase it
    DB $3A,$14,$4E ; $0919 | reference: ld      a,(#4e14)	; load A with number of lives left
    DB $A7 ; $091C | reference: and     a		; == #00 ?
    DB $20,$1F ; $091D | reference: jr      nz,#093e        ; no, skip ahead
    DB $3A,$70,$4E ; $091F | reference: ld      a,(#4e70)	; else game over.  load A with number of players (0=1 player, 1=2 players)
    DB $A7 ; $0922 | reference: and     a		; is this a one player game?
    DB $28,$19 ; $0923 | reference: jr      z,#093e         ; yes, skip ahead
    DB $3A,$42,$4E ; $0925 | reference: ld      a,(#4e42)	; else load A with game state
    DB $A7 ; $0928 | reference: and     a		; is this the demo mode ?
    DB $28,$13 ; $0929 | reference: jr      z,#093e         ; yes, skip ahead
    DB $3A,$09,$4E ; $092B | reference: ld      a,(#4e09)	; else load A with current player number:  0=P1, 1=P2
    DB $C6,$03 ; $092E | reference: add     a,#03		; add #03, result is either #03 or #04
    DB $4F ; $0930 | reference: ld      c,a		; store into C for call below
    DB $06,$1C ; $0931 | reference: ld      b,#1c		; load B with #1C for task call below
    DB $CD,$42,$00 ; $0933 | reference: call    #0042		; insert task to draw to screen either "PLAYER ONE" or "PLAYER TWO"
    DB $EF ; $0936 | reference: rst     #28		; insert task to draw "GAME OVER"
    DB $1C ; $0937 | reference: 05
    DB $05 ; $0938
    DB $F7 ; $0939 | reference: rst     #30		; set timed task to increase the main subroutine number (#4E04)
    DB $54 ; $093A | reference: 00 00				; task timer=#54, task=0, param=0
    DB $00,$00 ; $093B
    DB $C9 ; $093D | reference: ret     		; return
    DB $34 ; $093E | reference: inc     (hl)		; increase game state
    DB $C9 ; $093F | reference: ret     		; return
    DB $3A,$70,$4E ; $0940 | reference: ld      a,(#4e70)	; load A with number of players
    DB $A7 ; $0943 | reference: and     a		; == #00 ?
    DB $28,$06 ; $0944 | reference: jr      z,#094c         ; yes, skip ahead if 1 player
    DB $3A,$42,$4E ; $0946 | reference: ld      a,(#4e42)	; else load A with game state
    DB $A7 ; $0949 | reference: and     a		; is a game being played ?
    DB $20,$15 ; $094A | reference: jr      nz,#0961        ; yes, skip ahead and switch from player 1 to player 2 or vice versa
    DB $3A,$14,$4E ; $094C | reference: ld      a,(#4e14)	; else load A with number of lives left
    DB $A7 ; $094F | reference: and     a		; are there any lives left ?
    DB $20,$1A ; $0950 | reference: jr      nz,#096c        ; yes, jump ahead
    DB $CD,$A1,$2B ; $0952 | reference: call    #2ba1		; else draw # credits or free play on bottom of screen
    DB $EF ; $0955 | reference: rst     #28		; insert task #1C , parameter #05 .  Draws text on screen "GAME OVER"
    DB $1C ; $0956 | reference: 05				; task data
    DB $05 ; $0957
    DB $F7 ; $0958 | reference: rst     #30		; set timed task to increase main subroutine number (#4E04)
    DB $54 ; $0959 | reference: 00 00    			; task timer=#54, task=0, param=0
    DB $00,$00 ; $095A
    DB $21,$04,$4E ; $095C | reference: ld      hl,#4e04	; Load HL with level state subroutine #
    DB $34 ; $095F | reference: inc     (hl)		; increment
    DB $C9 ; $0960 | reference: ret     		; return
    DB $CD,$A6,$0A ; $0961 | reference: call    #0aa6		; transposes data from #4e0a through #4e37 into #4e38 through #4e66
    DB $3A,$09,$4E ; $0964 | reference: ld      a,(#4e09)	; load A with current player number:  0=P1, 1=P2
    DB $EE,$01 ; $0967 | reference: xor     #01		; flip bit 0
    DB $32,$09,$4E ; $0969 | reference: ld      (#4e09),a	; store result.  toggles between player 1 and 2
    DB $3E,$09 ; $096C | reference: ld      a,#09		; A := #09
    DB $32,$04,$4E ; $096E | reference: ld      (#4e04),a	; store into level state subroutine #
    DB $C9 ; $0971 | reference: ret     		; return
    DB $AF ; $0972 | reference: xor     a		; A := #00
    DB $32,$02,$4E ; $0973 | reference: ld      (#4e02),a	; clear main routine 1, subroutine #
    DB $32,$04,$4E ; $0976 | reference: ld      (#4e04),a	; clear level state subroutine #
    DB $32,$70,$4E ; $0979 | reference: ld      (#4e70),a	; clear number of players
    DB $32,$09,$4E ; $097C | reference: ld      (#4e09),a	; clear current player number
    DB $32,$03,$50 ; $097F | reference: ld      (#5003),a	; clear flip screen register
    DB $3E,$01 ; $0982 | reference: ld      a,#01		; A := #01
    DB $32,$00,$4E ; $0984 | reference: ld      (#4e00),a	; set game mode to demo
    DB $C9 ; $0987 | reference: ret     		; return (to #057F)
    DB $EF ; $0988 | reference: rst     #28		; set task #00, parameter = #01. - clears the maze
    DB $00 ; $0989 | reference: 01
    DB $01 ; $098A
    DB $EF ; $098B | reference: rst     #28		; set task #01, parameter = #01. - colors the maze
    DB $01 ; $098C | reference: 01
    DB $01 ; $098D
    DB $EF ; $098E | reference: rst     #28		; set task #02, parameter = #00. - draws the maze
    DB $02 ; $098F | reference: 00
    DB $00 ; $0990
    DB $EF ; $0991 | reference: rst     #28		; set task #11, parameter = #00. - clears memories from #4D00 through #4DFF
    DB $11 ; $0992 | reference: 00
    DB $00 ; $0993
    DB $EF ; $0994 | reference: rst     #28		; set task #13, parameter = #00. - clears the sprites
    DB $13 ; $0995 | reference: 00
    DB $00 ; $0996
    DB $EF ; $0997 | reference: rst     #28		; set task #03, parameter = #00. - draws the pellets
    DB $03 ; $0998 | reference: 00
    DB $00 ; $0999
    DB $EF ; $099A | reference: rst     #28		; set task #04, parameter = #00. - resets a bunch of memories
    DB $04 ; $099B | reference: 00
    DB $00 ; $099C
    DB $EF ; $099D | reference: rst     #28		; set task #05, parameter = #00. - resets ghost home counter
    DB $05 ; $099E | reference: 00
    DB $00 ; $099F
    DB $EF ; $09A0 | reference: rst     #28		; set task #10, parameter = #00. - sets up difficulty
    DB $10 ; $09A1 | reference: 00
    DB $00 ; $09A2
    DB $EF ; $09A3 | reference: rst     #28		; set task #1A, parameter = #00. - draws remaining lives at bottom of screen
    DB $1A ; $09A4 | reference: 00
    DB $00 ; $09A5
    DB $EF ; $09A6 | reference: rst     #28		; set task #1C, parameter = #06. Draws text on screen "READY!" and clears the intermission indicator
    DB $1C ; $09A7 | reference: 06
    DB $06,$3A,$00,$4E ; $09A8
    DB $FE,$03 ; $09AC | reference: cp      #03		; is someone playing ?
    DB $28,$06 ; $09AE | reference: jr      z,#09b6         ; Yes, skip ahead
    DB $EF ; $09B0 | reference: rst     #28		; set task #1C, parameter = #05.  Draws text on screeen "GAME OVER"
    DB $1C ; $09B1 | reference: 05
    DB $05 ; $09B2
    DB $EF ; $09B3 | reference: rst     #28		; set task #1D - write # of credits on screen
    DB $1D ; $09B4 | reference: 00
    DB $00 ; $09B5
    DB $F7 ; $09B6 | reference: rst     #30		; set timed task to increase main subroutine number (#4E04)
    DB $54 ; $09B7 | reference: 00 00				; taks timer = #54, task = 00, parameter = 00
    DB $00,$00 ; $09B8
    DB $3A,$00,$4E ; $09BA | reference: ld      a,(#4e00)	; load A with game sate
    DB $3D ; $09BD | reference: dec     a		; is this the demo mode ?
    DB $28,$04 ; $09BE | reference: jr      z,#09c4         ; yes, skip next step
    DB $F7 ; $09C0 | reference: rst     #30		; set timed task to clear the "READY!" text from the screen
    DB $54 ; $09C1 | reference: 06 00				; timer = #54, task = 6, parameter = 00
    DB $06,$00 ; $09C2
    DB $3A,$72,$4E ; $09C4 | reference: ld      a,(#4e72)	; load A with cocktail mode (0=no, 1=yes)
    DB $47 ; $09C7 | reference: ld      b,a		; copy to B
    DB $3A,$09,$4E ; $09C8 | reference: ld      a,(#4e09)	; load A with current player #
    DB $A0 ; $09CB | reference: and     b		; mix together
    DB $32,$03,$50 ; $09CC | reference: ld      (#5003),a	; flip screens if player 2 in cocktail mode, else screen is set upright
    DB $C3,$94,$08 ; $09CF | reference: jp      #0894		; increase main routine # and return from sub
    DB $3E,$03 ; $09D2 | reference: ld      a,#03		; A := #03
    DB $32,$04,$4E ; $09D4 | reference: ld      (#4e04),a	; store into main routine #.  signals the maze part of game is on
    DB $C9 ; $09D7 | reference: ret     		; return
    DB $F7 ; $09D8 | reference: rst     #30		; set timed task to increase main subroutine number (#4E04)
    DB $54 ; $09D9 | reference: 00 00    			; timer = #54, task = #00, parameter = #00
    DB $00,$00,$21,$04,$4E,$34,$AF,$32,$AC,$4E,$32,$BC,$4E,$C9 ; $09DA
    DB $0E,$02 ; $09E8 | reference: ld      c,#02		; C := #02
    DB $06,$01 ; $09EA | reference: ld      b,#01		; B := #01
    DB $CD,$42,$00 ; $09EC | reference: call    #0042		; set task #01 with parameter #02, or task #01 with parameter #00
    DB $F7 ; $09EF | reference: rst     #30		; set timed task to increase main subroutine number (#4E04)
    DB $42 ; $09F0 | reference: 00 00				; timer = #42, task = #00, parameter = #00
    DB $00,$00 ; $09F1
    DB $21,$00,$00 ; $09F3 | reference: ld      hl,#0000	; clear HL
    DB $CD,$7E,$26 ; $09F6 | reference: call    #267e		; clears all ghosts from screen
    DB $21,$04,$4E ; $09F9 | reference: ld      hl,#4e04	; load HL with game subroutine #
    DB $34 ; $09FC | reference: inc     (hl)		; increase
    DB $C9 ; $09FD | reference: ret     		; return
    DB $0E,$00 ; $09FE | reference: ld      c,#00		; set code to flash screen
    DB $18,$E8 ; $0A00 | reference: jr      #09ea           ; flash screen
    DB $18,$E4 ; $0A02 | reference: jr      #09e8           ; flash screen
    DB $18,$F8 ; $0A04 | reference: jr      #09fe           ; flash screen
    DB $18,$E0 ; $0A06 | reference: jr      #09e8           ; flash screen
    DB $18,$F4 ; $0A08 | reference: jr      #09fe           ; flash screen
    DB $18,$DC ; $0A0A | reference: jr      #09e8           ; flash screen
    DB $18,$F0 ; $0A0C | reference: jr      #09fe           ; flash screen
    DB $EF ; $0A0E | reference: rst     #28		; insert task #00, parameter #01 - clears the maze
    DB $00 ; $0A0F | reference: 01
    DB $01 ; $0A10
    DB $EF ; $0A11 | reference: rst     #28		; insert task #06, parameter #00 - clears the color RAM
    DB $06 ; $0A12 | reference: 00
    DB $00 ; $0A13
    DB $EF ; $0A14 | reference: rst     #28		; insert task #11, parameter #00 - clears memories from #4D00 through #4DFF
    DB $11 ; $0A15 | reference: 00
    DB $00 ; $0A16
    DB $EF ; $0A17 | reference: rst     #28		; insert task #13, parameter #00 - clears the sprites
    DB $13 ; $0A18 | reference: 00
    DB $00 ; $0A19
    DB $EF ; $0A1A | reference: rst     #28		; insert task #04, parameter #01 - resets a bunch of memories
    DB $04 ; $0A1B | reference: 01
    DB $01 ; $0A1C
    DB $EF ; $0A1D | reference: rst     #28		; insert task #05, parameter #01 - resets ghost home counter
    DB $05 ; $0A1E | reference: 01
    DB $01 ; $0A1F
    DB $EF ; $0A20 | reference: rst     #28		; insert task #10, parameter #13 - sets up difficulty
    DB $10 ; $0A21 | reference: 13
    DB $13 ; $0A22
    DB $F7 ; $0A23 | reference: rst     #30		; set timed task to increase main subroutine number (#4E04)
    DB $43 ; $0A24 | reference: 00 00     			; task timer = #43, task #00, parameter #00
    DB $00,$00 ; $0A25
    DB $21,$04,$4E ; $0A27 | reference: ld      hl,#4e04	; load HL with main subroutine number
    DB $34 ; $0A2A | reference: inc     (hl)		; increase subroutine number
    DB $C9 ; $0A2B | reference: ret     		; return
    DB $AF,$32,$AC,$4E,$32,$BC,$4E,$3E,$02,$32,$CC,$4E,$32,$DC,$4E ; $0A2C
    DB $3A,$13,$4E ; $0A3B | reference: ld      a,(#4e13)	; load A with current board level
    DB $FE,$14 ; $0A3E | reference: cp      #14		; > #14 ?
    DB $38,$02 ; $0A40 | reference: jr      c,#0a44         ; no, skip next step
    DB $3E,$14 ; $0A42 | reference: ld      a,#14		; else load A with #14
    DB $E7 ; $0A44 | reference: rst     #20		; jump based on A
    DB $6F ; $0A45 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A46
    DB $08 ; $0A47 | reference: 21				; #2108 ; cut scene 1
    DB $21 ; $0A48
    DB $6F ; $0A49 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A4A
    DB $6F ; $0A4B | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A4C
    DB $9E ; $0A4D | reference: 21				; #219E ; cut scene 2
    DB $21 ; $0A4E
    DB $6F ; $0A4F | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A50
    DB $6F ; $0A51 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A52
    DB $6F ; $0A53 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A54
    DB $97 ; $0A55 | reference: 22				; #2297 ; cut scene 3
    DB $22 ; $0A56
    DB $6F ; $0A57 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A58
    DB $6F ; $0A59 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A5A
    DB $6F ; $0A5B | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A5C
    DB $97 ; $0A5D | reference: 22				; #2297 ; cut scene 3
    DB $22 ; $0A5E
    DB $6F ; $0A5F | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A60
    DB $6F ; $0A61 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A62
    DB $6F ; $0A63 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A64
    DB $97 ; $0A65 | reference: 22				; #2297 ; cut scene 3
    DB $22 ; $0A66
    DB $6F ; $0A67 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A68
    DB $6F ; $0A69 | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A6A
    DB $6F ; $0A6B | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A6C
    DB $6F ; $0A6D | reference: 0a				; #0A6F ; increment level state and stop sound
    DB $0A ; $0A6E
    DB $21,$04,$4E ; $0A6F | reference: ld      hl,#4e04	; load HL with level state subroutine #
    DB $34 ; $0A72 | reference: inc     (hl)
    DB $34 ; $0A73 | reference: inc     (hl)		; increase twice
    DB $AF ; $0A74 | reference: xor     a		; A := #00
    DB $32,$CC,$4E ; $0A75 | reference: ld      (#4ecc),a	; clear sound
    DB $32,$DC,$4E ; $0A78 | reference: ld      (#4edc),a	; clear sound
    DB $C9 ; $0A7B | reference: ret     		; return
    DB $AF ; $0A7C | reference: xor     a		; A := #00
    DB $32,$CC,$4E ; $0A7D | reference: ld      (#4ecc),a	; clear sound
    DB $32,$DC,$4E ; $0A80 | reference: ld      (#4edc),a	; clear sound
    DB $06,$07 ; $0A83 | reference: ld      b,#07		; B := #07
    DB $21,$0C,$4E ; $0A85 | reference: ld      hl,#4e0c	; load HL with start address to clear
    DB $CF ; $0A88 | reference: rst     #8		; clear #4e0c through #4e0c+7.  these flags are reset at beginning of each level
    DB $CD,$C9,$24 ; $0A89 | reference: call    #24c9		; set addresses #4E16 through #4E39 with #FF and #14 (pill map???)
    DB $21,$04,$4E ; $0A8C | reference: ld      hl,#4e04	; load HL with subroutine #
    DB $34 ; $0A8F | reference: inc     (hl)		; increase
    DB $21,$13,$4E ; $0A90 | reference: ld      hl,#4e13	; load HL with current board level
    DB $34 ; $0A93 | reference: inc     (hl)		; increment board level
    DB $2A,$0A,$4E ; $0A94 | reference: ld      hl,(#4e0a)	; load HL with pointer to current difficulty settings (#0068 for easy, #007D for hard)
    DB $7E ; $0A97 | reference: ld      a,(hl)		; load A with the result
    DB $FE,$14 ; $0A98 | reference: cp      #14		; == #14 (is this already the highest difficulty?)
    DB $C8 ; $0A9A | reference: ret     z		; yes, return
    DB $23 ; $0A9B | reference: inc     hl		; else increase difficulty
    DB $22,$0A,$4E ; $0A9C | reference: ld      (#4e0a),hl	; store result
    DB $C9 ; $0A9F | reference: ret     		; return
    DB $C3,$88,$09 ; $0AA0 | reference: jp      #0988		;
    DB $C3,$D2,$09 ; $0AA3 | reference: jp      #09d2		;
    DB $06,$2E ; $0AA6 | reference: ld      b,#2e		; For B = 1 to #2E
    DB $DD,$21,$0A,$4E ; $0AA8 | reference: ld      ix,#4e0a	; load IX with group 1 start address
    DB $FD,$21,$38,$4E ; $0AAC | reference: ld      iy,#4e38	; load IY with group 2 start address
    DB $DD,$56,$00 ; $0AB0 | reference: ld      d,(ix+#00)	; load D with data from group 1
    DB $FD,$5E,$00 ; $0AB3 | reference: ld      e,(iy+#00)	; load E with data from group 2
    DB $FD,$72,$00 ; $0AB6 | reference: ld      (iy+#00),d	; store D into group 2
    DB $DD,$73,$00 ; $0AB9 | reference: ld      (ix+#00),e	; store E into group 1
    DB $DD,$23 ; $0ABC | reference: inc     ix		; next address
    DB $FD,$23 ; $0ABE | reference: inc     iy		; next address
    DB $10,$EE ; $0AC0 | reference: djnz    #0ab0           ; next B
    DB $C9 ; $0AC2 | reference: ret     		; return
    DB $3A,$A4,$4D ; $0AC3 | reference: ld      a,(#4da4)	; load A with # of ghost killed but no collision for yet [0..4]
    DB $A7 ; $0AC6 | reference: and     a		; is there a collision ?
    DB $C0 ; $0AC7 | reference: ret     nz		; yes, return
    DB $DD,$21,$00,$4C ; $0AC8 | reference: ld      ix,#4c00	; else load IX with start of sprites address
    DB $FD,$21,$C8,$4D ; $0ACC | reference: ld      iy,#4dc8	; load IY with (counter used to change ghost colors under big pill effects?)
    DB $11,$00,$01 ; $0AD0 | reference: ld      de,#0100	; load DE with offset value of #0100.  [used at #0AE7]
    DB $FD,$BE,$00 ; $0AD3 | reference: cp      (iy+#00)	; compare.  is it time to flash?
    DB $C2,$D2,$0B ; $0AD6 | reference: jp      nz,#0bd2	; no, decrement (IY) and return
    DB $FD,$36,$00,$0E ; $0AD9 | reference: ld      (iy+#00),#0e	; else reset counter to #0E
    DB $3A,$A6,$4D ; $0ADD | reference: ld      a,(#4da6)	; load A with power pill effect (1=active, 0=no effect)
    DB $A7 ; $0AE0 | reference: and     a		; is a power pill still active ?
    DB $28,$1B ; $0AE1 | reference: jr      z,#0afe         ; no, skip ahead
    DB $2A,$CB,$4D ; $0AE3 | reference: ld      hl,(#4dcb)	; yes, load HL with counter while ghosts are blue
    DB $A7 ; $0AE6 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $0AE7 | reference: sbc     hl,de		; subtract offset of #0100.  has this counter gone under?
    DB $30,$13 ; $0AE9 | reference: jr      nc,#0afe        ; no, skip ahead
    DB $21,$AC,$4E,$CB,$FE,$3E,$09,$DD,$BE,$0B,$20,$04,$CB,$BE,$3E,$09 ; $0AEB
    DB $32,$0B,$4C ; $0AFB | reference: ld      (#4c0b),a	; set pacman color to yellow
    DB $3A,$A7,$4D ; $0AFE | reference: ld      a,(#4da7)	; load A with red ghost blue flag (0=not blue)
    DB $A7 ; $0B01 | reference: and     a		; is red ghost blue (edible) ?
    DB $28,$1D ; $0B02 | reference: jr      z,#0b21         ; no, skip ahead and set red ghost to red
    DB $2A,$CB,$4D ; $0B04 | reference: ld      hl,(#4dcb)	; else load HL with counter while ghosts are blue
    DB $A7 ; $0B07 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $0B08 | reference: sbc     hl,de		; subtract offset (#0100).  has this counter gone under?
    DB $30,$27 ; $0B0A | reference: jr      nc,#0b33        ; no, jump ahead and check next ghost
    DB $3E,$11 ; $0B0C | reference: ld      a,#11		; yes, A := #11
    DB $DD,$BE,$03 ; $0B0E | reference: cp      (ix+#03)	; compare with red ghost color. is red ghost blue ?
    DB $28,$07 ; $0B11 | reference: jr      z,#0b1a         ; yes, skip ahead and change his color to white
    DB $DD,$36,$03,$11 ; $0B13 | reference: ld      (ix+#03),#11	; no, set red ghost to blue color
    DB $C3,$33,$0B ; $0B17 | reference: jp      #0b33		; skip ahead and check next ghost
    DB $DD,$36,$03,$12 ; $0B1A | reference: ld      (ix+#03),#12	; set red ghost color to white
    DB $C3,$33,$0B ; $0B1E | reference: jp      #0b33		; skip ahead and check next ghost
    DB $3E,$01 ; $0B21 | reference: ld      a,#01		; A := #01
    DB $DD,$BE,$03 ; $0B23 | reference: cp      (ix+#03)	; compare with red ghost color.  is the red ghost red?
    DB $28,$07 ; $0B26 | reference: jr      z,#0b2f         ; yes, then jump ahead
    DB $DD,$36,$03,$01 ; $0B28 | reference: ld      (ix+#03),#01	; set red ghost back to red
    DB $C3,$33,$0B ; $0B2C | reference: jp      #0b33		; skip ahead
    DB $DD,$36,$03,$01 ; $0B2F | reference: ld      (ix+#03),#01	; set red ghost back to red
    DB $3A,$A8,$4D ; $0B33 | reference: ld      a,(#4da8)	; load A with pink ghost blue flag
    DB $A7 ; $0B36 | reference: and     a		; is pink ghost blue (edible) ?
    DB $28,$1D ; $0B37 | reference: jr      z,#0b56         ; no, skip ahead and set pink ghost to pink
    DB $2A,$CB,$4D ; $0B39 | reference: ld      hl,(#4dcb)	; else load HL with counter while ghosts are blue
    DB $A7 ; $0B3C | reference: and     a		; clear carry flag
    DB $ED,$52 ; $0B3D | reference: sbc     hl,de		; subtract offset (#0100).  has this counter gone under?
    DB $30,$27 ; $0B3F | reference: jr      nc,#0b68        ; no, jump ahead and check next ghost
    DB $3E,$11 ; $0B41 | reference: ld      a,#11		; A := #11
    DB $DD,$BE,$05 ; $0B43 | reference: cp      (ix+#05)	; compare with pink ghost color.  is the pink ghost blue?
    DB $28,$07 ; $0B46 | reference: jr      z,#0b4f         ; yes, jump ahead and change his color to white
    DB $DD,$36,$05,$11 ; $0B48 | reference: ld      (ix+#05),#11	; no, set pink ghost back to blue
    DB $C3,$68,$0B ; $0B4C | reference: jp      #0b68		; skip ahead
    DB $DD,$36,$05,$12 ; $0B4F | reference: ld      (ix+#05),#12	; set pink ghost color to white
    DB $C3,$68,$0B ; $0B53 | reference: jp      #0b68		; skip ahead
    DB $3E,$03 ; $0B56 | reference: ld      a,#03		; A := #03
    DB $DD,$BE,$05 ; $0B58 | reference: cp      (ix+#05)	; is the pink ghost pink ?
    DB $28,$07 ; $0B5B | reference: jr      z,#0b64         ; yes, skip ahead
    DB $DD,$36,$05,$03 ; $0B5D | reference: ld      (ix+#05),#03	; set pink ghost to pink
    DB $C3,$68,$0B ; $0B61 | reference: jp      #0b68		; jump ahead
    DB $DD,$36,$05,$03 ; $0B64 | reference: ld      (ix+#05),#03	; set pink ghost to pink
    DB $3A,$A9,$4D ; $0B68 | reference: ld      a,(#4da9)	; load A with blue ghost (inky) blue flag
    DB $A7 ; $0B6B | reference: and     a		; is inky blue (edible) ?
    DB $28,$1D ; $0B6C | reference: jr      z,#0b8b         ; no, skip ahead
    DB $2A,$CB,$4D ; $0B6E | reference: ld      hl,(#4dcb)	; else load HL with counter while ghosts are blue
    DB $A7 ; $0B71 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $0B72 | reference: sbc     hl,de		; subtract offset (#0100).  has this counter gone under?
    DB $30,$27 ; $0B74 | reference: jr      nc,#0b9d        ; no, jump ahead and check next ghost
    DB $3E,$11 ; $0B76 | reference: ld      a,#11		; A := #11
    DB $DD,$BE,$07 ; $0B78 | reference: cp      (ix+#07)	; is inky blue (edible) ?
    DB $28,$07 ; $0B7B | reference: jr      z,#0b84         ; yes, jump ahead and change his color to white
    DB $DD,$36,$07,$11 ; $0B7D | reference: ld      (ix+#07),#11	; no, set inky to blue color
    DB $C3,$9D,$0B ; $0B81 | reference: jp      #0b9d		; skip ahead
    DB $DD,$36,$07,$12 ; $0B84 | reference: ld      (ix+#07),#12	; set inky to white color
    DB $C3,$9D,$0B ; $0B88 | reference: jp      #0b9d		; skip ahead
    DB $3E,$05 ; $0B8B | reference: ld      a,#05		; A := #05
    DB $DD,$BE,$07 ; $0B8D | reference: cp      (ix+#07)	; is inky his regular color ?
    DB $28,$07 ; $0B90 | reference: jr      z,#0b99         ; yes, skip ahead
    DB $DD,$36,$07,$05 ; $0B92 | reference: ld      (ix+#07),#05	; set inky to his regular color
    DB $C3,$9D,$0B ; $0B96 | reference: jp      #0b9d		; skip ahead
    DB $DD,$36,$07,$05 ; $0B99 | reference: ld      (ix+#07),#05	; set inky to his regular color
    DB $3A,$AA,$4D ; $0B9D | reference: ld      a,(#4daa)	; load A with orange ghost blue flag
    DB $A7 ; $0BA0 | reference: and     a		; is orange ghost blue (edible) ?
    DB $28,$1D ; $0BA1 | reference: jr      z,#0bc0         ; no, skip ahead
    DB $2A,$CB,$4D ; $0BA3 | reference: ld      hl,(#4dcb)	; else load HL with counter while ghosts are blue
    DB $A7 ; $0BA6 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $0BA7 | reference: sbc     hl,de		; subtract offset (#0100).  has this counter gone under?
    DB $30,$27 ; $0BA9 | reference: jr      nc,#0bd2        ; no, jump ahead
    DB $3E,$11 ; $0BAB | reference: ld      a,#11		; A := #11
    DB $DD,$BE,$09 ; $0BAD | reference: cp      (ix+#09)	; is orange ghost blue (edible) ?
    DB $28,$07 ; $0BB0 | reference: jr      z,#0bb9         ; yes, skip ahead and change to white
    DB $DD,$36,$09,$11 ; $0BB2 | reference: ld      (ix+#09),#11	; no, set orange ghost color to blue
    DB $C3,$D2,$0B ; $0BB6 | reference: jp      #0bd2		; skip ahead
    DB $DD,$36,$09,$12 ; $0BB9 | reference: ld      (ix+#09),#12	; set orange ghost color to white
    DB $C3,$D2,$0B ; $0BBD | reference: jp      #0bd2		; skip ahead
    DB $3E,$07 ; $0BC0 | reference: ld      a,#07		; A := #07
    DB $DD,$BE,$09 ; $0BC2 | reference: cp      (ix+#09)	; is orange ghost orange ?
    DB $28,$07 ; $0BC5 | reference: jr      z,#0bce         ; yes, skip ahead
    DB $DD,$36,$09,$07 ; $0BC7 | reference: ld      (ix+#09),#07	; set orange ghost to orange
    DB $C3,$D2,$0B ; $0BCB | reference: jp      #0bd2		; skip ahead
    DB $DD,$36,$09,$07 ; $0BCE | reference: ld      (ix+#09),#07	; set orange ghost to orange
    DB $FD,$35,$00 ; $0BD2 | reference: dec     (iy+#00)	; decrease the flash counter
    DB $C9 ; $0BD5 | reference: ret     		; return
    DB $06,$19 ; $0BD6 | reference: ld      b,#19		; B := #19 - floating death eyes (good band name!)
    DB $3A,$02,$4E ; $0BD8 | reference: ld      a,(#4e02)	; load A with main routine 1, subroutine #
    DB $FE,$22 ; $0BDB | reference: cp      #22		; == #22 ? is code is used in pac-man only, not ms. pac.  its checking for the routine where pacman heads towards the energizer followed by 4 ghosts
    DB $C2,$E2,$0B ; $0BDD | reference: jp      nz,#0be2	; no, skip next step
    DB $06,$00 ; $0BE0 | reference: ld      b,#00		; B := #00.  code used to clear ghosts after they get eaten in the pac-man attract
    DB $DD,$21,$00,$4C ; $0BE2 | reference: ld      ix,#4c00	; load IX with start of offset for ghost sprites and colors
    DB $3A,$AC,$4D ; $0BE6 | reference: ld      a,(#4dac)	; load A with red ghost state
    DB $A7 ; $0BE9 | reference: and     a		; is red ghost alive ?
    DB $CA,$F0,$0B ; $0BEA | reference: jp      z,#0bf0		; yes, skip next step. only set color if not alive
    DB $DD,$70,$03 ; $0BED | reference: ld      (ix+#03),b	; store B into red ghost color entry
    DB $3A,$AD,$4D ; $0BF0 | reference: ld      a,(#4dad)	; load A wtih pink ghost state
    DB $A7 ; $0BF3 | reference: and     a		; is pink ghost alive ?
    DB $CA,$FA,$0B ; $0BF4 | reference: jp      z,#0bfa		; yes, skip next step
    DB $DD,$70,$05 ; $0BF7 | reference: ld      (ix+#05),b	; store B into pink ghost color entry
    DB $3A,$AE,$4D ; $0BFA | reference: ld      a,(#4dae)	; load A with blue ghost (inky) state
    DB $A7 ; $0BFD | reference: and     a		; is inky alive ?
    DB $CA,$04,$0C ; $0BFE | reference: jp      z,#0c04		; yes, skip next step
    DB $DD,$70,$07 ; $0C01 | reference: ld      (ix+#07),b	; store B into blue ghost (inky) color entry
    DB $3A,$AF,$4D ; $0C04 | reference: ld      a,(#4daf)	; load A with orange ghost state
    DB $A7 ; $0C07 | reference: and     a		; is orange ghost alive ?
    DB $C8 ; $0C08 | reference: ret     z		; yes, return
    DB $DD,$70,$09 ; $0C09 | reference: ld      (ix+#09),b	; store B into orange ghost color entry
    DB $C9 ; $0C0C | reference: ret   			; return
    DB $21,$CF,$4D ; $0C0D | reference: ld      hl,#4dcf	; load HL with power pill counter
    DB $34 ; $0C10 | reference: inc     (hl)		; increment
    DB $3E,$0A ; $0C11 | reference: ld      a,#0a		; A := #0A
    DB $BE ; $0C13 | reference: cp      (hl)		; is it time to flash the power pellets ?
    DB $C0 ; $0C14 | reference: ret     nz		; no, return
    DB $36,$00 ; $0C15 | reference: ld      (hl),#00	; else we will flash the pellets.  reset counter to #00
    DB $3A,$04,$4E ; $0C17 | reference: ld      a,(#4e04)	; load A with game state indicator.  this is #03 when game or demo is in play
    DB $FE,$03 ; $0C1A | reference: cp      #03		; == #03 ?  Is a game being played ?
    DB $20,$15 ; $0C1C | reference: jr      nz,#0c33        ; no, skip ahead and flash the pellets in the demo screen where pac is chased by 4 ghosts and then eats a power pill and eats them all
    DB $21,$64,$44 ; $0C1E | reference: ld      hl,#4464	; else load HL with first power pellet address (legacy from pac-man.  new routine loads new value)
    DB $3E,$10,$BE ; $0C21
    DB $20,$02 ; $0C24 | reference: jr      nz,#0c28        ; no, skip ahead
    DB $3E,$00 ; $0C26 | reference: ld      a,#00		; yes, change code to empty graphic
    DB $77 ; $0C28 | reference: ld      (hl),a		; flash power pellet
    DB $32,$78,$44 ; $0C29 | reference: ld      (#4478),a	; flash power pellet
    DB $32,$84,$47 ; $0C2C | reference: ld      (#4784),a	; flash power pellet
    DB $32,$98,$47 ; $0C2F | reference: ld      (#4798),a	; flash power pellet
    DB $C9 ; $0C32 | reference: ret     		; return
    DB $21,$32,$47 ; $0C33 | reference: ld      hl,#4732	; load HL with screen color address (?)
    DB $3E,$10 ; $0C36 | reference: ld      a,#10		; A := #10
    DB $BE ; $0C38 | reference: cp      (hl)		; is the screen color in this address == #10 ?
    DB $20,$02 ; $0C39 | reference: jr      nz,#0c3d        ; no, skip next step
    DB $3E,$00 ; $0C3B | reference: ld      a,#00		; A := #00
    DB $77 ; $0C3D | reference: ld      (hl),a		; store #10 or #00 into this color location to flash the power pill in the demo
    DB $32,$78,$46 ; $0C3E | reference: ld      (#4678),a	; store into #4678 to flash the other power pill
    DB $C9 ; $0C41 | reference: ret     		; return (to #0906)
    DB $3A,$A4,$4D ; $0C42 | reference: ld      a,(#4da4)	; load A with # of ghost killed but no collision for yet [0..4]
    DB $A7 ; $0C45 | reference: and     a		; == #00 ?
    DB $C0 ; $0C46 | reference: ret     nz		; return if no collision
    DB $3A,$94,$4D ; $0C47 | reference: ld      a,(#4d94)	; else load A with counter related to ghost movement inside home
    DB $07 ; $0C4A | reference: rlca    		; rotate left
    DB $32,$94,$4D ; $0C4B | reference: ld      (#4d94),a	; store result
    DB $D0 ; $0C4E | reference: ret     nc		; return if no carry
    DB $3A,$A0,$4D ; $0C4F | reference: ld      a,(#4da0)	; else load A with red ghost substate
    DB $A7 ; $0C52 | reference: and     a		; is red ghost out of the ghost house ?
    DB $C2,$90,$0C ; $0C53 | reference: jp      nz,#0c90	; yes, skip ahead and check next ghost
    DB $DD,$21,$05,$33 ; $0C56 | reference: ld      ix,#3305	; no, load IX with address for offsets to move up
    DB $FD,$21,$00,$4D ; $0C5A | reference: ld      iy,#4d00	; load IY with red ghost position
    DB $CD,$00,$20 ; $0C5E | reference: call    #2000		; load HL with IY + IX = new position by moving up
    DB $22,$00,$4D ; $0C61 | reference: ld      (#4d00),hl	; store into red ghost position
    DB $3E,$03 ; $0C64 | reference: ld      a,#03		; A := #03
    DB $32,$28,$4D ; $0C66 | reference: ld      (#4d28),a	; set previous red ghost orientation as moving up
    DB $32,$2C,$4D ; $0C69 | reference: ld      (#4d2c),a	; set red ghost orientation as moving up
    DB $3A,$00,$4D ; $0C6C | reference: ld      a,(#4d00)	; load A with red ghost Y position
    DB $FE,$64 ; $0C6F | reference: cp      #64		; is the red ghost out of the ghost house ?
    DB $C2,$90,$0C ; $0C71 | reference: jp      nz,#0c90	; no, skip ahead and check next ghost
    DB $21,$2C,$2E ; $0C74 | reference: ld      hl,#2e2c	; yes, HL := #2E, 2C
    DB $22,$0A,$4D ; $0C77 | reference: ld      (#4d0a),hl	; store into red ghost position
    DB $21,$00,$01 ; $0C7A | reference: ld      hl,#0100	; HL := #01 00 (code for moving to left)
    DB $22,$14,$4D ; $0C7D | reference: ld      (#4d14),hl	; store into red ghost tile changes
    DB $22,$1E,$4D ; $0C80 | reference: ld      (#4d1e),hl	; store into red ghost tile changes
    DB $3E,$02 ; $0C83 | reference: ld      a,#02		; A := #02
    DB $32,$28,$4D ; $0C85 | reference: ld      (#4d28),a	; set previous red ghost orientation as moving left
    DB $32,$2C,$4D ; $0C88 | reference: ld      (#4d2c),a	; set red ghost orientation as moving left
    DB $3E,$01 ; $0C8B | reference: ld      a,#01		; A := #01
    DB $32,$A0,$4D ; $0C8D | reference: ld      (#4da0),a	; set red ghost indicator to outside the ghost house
    DB $3A,$A1,$4D ; $0C90 | reference: ld      a,(#4da1)	; load A with pink ghost substate
    DB $FE,$01 ; $0C93 | reference: cp      #01		; is pink ghost out of the ghost house ?
    DB $CA,$FB,$0C ; $0C95 | reference: jp      z,#0cfb		; yes, skip ahead and check next ghost
    DB $FE,$00 ; $0C98 | reference: cp      #00		; is pink ghost waiting to leave the ghost house?
    DB $C2,$C1,$0C ; $0C9A | reference: jp      nz,#0cc1	; no, skip ahead
    DB $3A,$02,$4D ; $0C9D | reference: ld      a,(#4d02)	; yes, load A with pink ghost Y position
    DB $FE,$78 ; $0CA0 | reference: cp      #78		; is pink ghost at the upper limit of the ghost house?
    DB $CC,$2E,$1F ; $0CA2 | reference: call    z,#1f2e		; yes, reverse direction of pink ghost
    DB $FE,$80 ; $0CA5 | reference: cp      #80		; is pink ghost at bottom of the ghost house?
    DB $CC,$2E,$1F ; $0CA7 | reference: call    z,#1f2e		; yes, reverse direction of pink ghost
    DB $3A,$2D,$4D ; $0CAA | reference: ld      a,(#4d2d)	; load A with pink ghost orientation
    DB $32,$29,$4D ; $0CAD | reference: ld      (#4d29),a	; store into previous pink ghost orienation
    DB $DD,$21,$20,$4D ; $0CB0 | reference: ld      ix,#4d20	; load IX with pink ghost tile changes
    DB $FD,$21,$02,$4D ; $0CB4 | reference: ld      iy,#4d02	; load IY with pink ghost position
    DB $CD,$00,$20 ; $0CB8 | reference: call    #2000		; load HL with IX + IY = new pink ghost position
    DB $22,$02,$4D ; $0CBB | reference: ld      (#4d02),hl	; store into pink ghost position
    DB $C3,$FB,$0C ; $0CBE | reference: jp      #0cfb		; skip ahead and check next ghost
    DB $DD,$21,$05,$33 ; $0CC1 | reference: ld      ix,#3305	; load IX with address for offsets to move up
    DB $FD,$21,$02,$4D ; $0CC5 | reference: ld      iy,#4d02	; load IY with pink ghost position
    DB $CD,$00,$20 ; $0CC9 | reference: call    #2000		; load HL with IY + IX = new pink ghost position
    DB $22,$02,$4D ; $0CCC | reference: ld      (#4d02),hl	; store result into pink ghost position
    DB $3E,$03 ; $0CCF | reference: ld      a,#03		; A := #03
    DB $32,$2D,$4D ; $0CD1 | reference: ld      (#4d2d),a	; set previous pink ghost orientation as moving up
    DB $32,$29,$4D ; $0CD4 | reference: ld      (#4d29),a	; set pink ghost orientation as moving up
    DB $3A,$02,$4D ; $0CD7 | reference: ld      a,(#4d02)	; load A with pink ghost Y position
    DB $FE,$64 ; $0CDA | reference: cp      #64		; is pink ghost out of the ghost house ?
    DB $C2,$FB,$0C ; $0CDC | reference: jp      nz,#0cfb	; no, skip ahead and check next ghost
    DB $21,$2C,$2E ; $0CDF | reference: ld      hl,#2e2c	; HL := 2E, 2C
    DB $22,$0C,$4D ; $0CE2 | reference: ld      (#4d0c),hl	; store into pink ghost position
    DB $21,$00,$01 ; $0CE5 | reference: ld      hl,#0100	; HL := #01 00 (code for moving left)
    DB $22,$16,$4D ; $0CE8 | reference: ld      (#4d16),hl	; store into pink ghost tile changes
    DB $22,$20,$4D ; $0CEB | reference: ld      (#4d20),hl	; store into pink ghost tile changes
    DB $3E,$02 ; $0CEE | reference: ld      a,#02		; A := #02
    DB $32,$29,$4D ; $0CF0 | reference: ld      (#4d29),a	; set previous pink ghost orientation as moving left
    DB $32,$2D,$4D ; $0CF3 | reference: ld      (#4d2d),a	; set pink ghost orientation as moving left
    DB $3E,$01 ; $0CF6 | reference: ld      a,#01		; A := #01
    DB $32,$A1,$4D ; $0CF8 | reference: ld      (#4da1),a	; set pink ghost indicator to outside the ghost house
    DB $3A,$A2,$4D ; $0CFB | reference: ld      a,(#4da2)	; load A with blue ghost (inky) substate
    DB $FE,$01 ; $0CFE | reference: cp      #01		; is inky out of the ghost house ?
    DB $CA,$93,$0D ; $0D00 | reference: jp      z,#0d93		; yes, skip ahead and check next ghost
    DB $FE,$00 ; $0D03 | reference: cp      #00		; is inky waiting to leave the ghost house ?
    DB $C2,$2C,$0D ; $0D05 | reference: jp      nz,#0d2c	; no, skip ahead
    DB $3A,$04,$4D ; $0D08 | reference: ld      a,(#4d04)	; load A with inky Y position
    DB $FE,$78 ; $0D0B | reference: cp      #78		; is inky at the upper limit of ghost house ?
    DB $CC,$55,$1F ; $0D0D | reference: call    z,#1f55		; yes, reverse direction of inky
    DB $FE,$80 ; $0D10 | reference: cp      #80		; is inky at the bottom of the ghost house ?
    DB $CC,$55,$1F ; $0D12 | reference: call    z,#1f55		; yes, reverse direction of inky
    DB $3A,$2E,$4D ; $0D15 | reference: ld      a,(#4d2e)	; load A with inky orientation
    DB $32,$2A,$4D ; $0D18 | reference: ld      (#4d2a),a	; store into previous inky orientation
    DB $DD,$21,$22,$4D ; $0D1B | reference: ld      ix,#4d22	; load IX with inky tile changes
    DB $FD,$21,$04,$4D ; $0D1F | reference: ld      iy,#4d04	; load IY with inky position
    DB $CD,$00,$20 ; $0D23 | reference: call    #2000		; load HL with IX + IY = new inky position
    DB $22,$04,$4D ; $0D26 | reference: ld      (#4d04),hl	; store into inky position
    DB $C3,$93,$0D ; $0D29 | reference: jp      #0d93		; skip ahead and check next ghost
    DB $3A,$A2,$4D ; $0D2C | reference: ld      a,(#4da2)	; load A with inky substate
    DB $FE,$03 ; $0D2F | reference: cp      #03		; is inky moving to his right, on his way out of the ghost house?
    DB $C2,$59,$0D ; $0D31 | reference: jp      nz,#0d59	; no, skip ahead
    DB $DD,$21,$FF,$32 ; $0D34 | reference: ld      ix,#32ff	; yes, load IX with tile movement for moving right
    DB $FD,$21,$04,$4D ; $0D38 | reference: ld      iy,#4d04	; load IY with inky position
    DB $CD,$00,$20 ; $0D3C | reference: call    #2000		; load HL with IX + IY = new inky position
    DB $22,$04,$4D ; $0D3F | reference: ld      (#4d04),hl	; store new position for inky
    DB $AF ; $0D42 | reference: xor     a		; A := #00
    DB $32,$2A,$4D ; $0D43 | reference: ld      (#4d2a),a	; set previous inky orientation as moving right
    DB $32,$2E,$4D ; $0D46 | reference: ld      (#4d2e),a	; set inky orientation as moving right
    DB $3A,$05,$4D ; $0D49 | reference: ld      a,(#4d05)	; load A with inky X position
    DB $FE,$80 ; $0D4C | reference: cp      #80		; is inky exactly under the ghost house door ?
    DB $C2,$93,$0D ; $0D4E | reference: jp      nz,#0d93	; no, skip ahead and check next ghost
    DB $3E,$02 ; $0D51 | reference: ld      a,#02		; yes, A := #02
    DB $32,$A2,$4D ; $0D53 | reference: ld      (#4da2),a	; store into inky substate to indicate moving up and out of ghost house
    DB $C3,$93,$0D ; $0D56 | reference: jp      #0d93		; skip ahead and check next ghost
    DB $DD,$21,$05,$33 ; $0D59 | reference: ld      ix,#3305	; load IX with address for offsets to move up
    DB $FD,$21,$04,$4D ; $0D5D | reference: ld      iy,#4d04	; load IY with inky position
    DB $CD,$00,$20 ; $0D61 | reference: call    #2000		; load HL with IX + IY = new inky position
    DB $22,$04,$4D ; $0D64 | reference: ld      (#4d04),hl	; store into inky position
    DB $3E,$03 ; $0D67 | reference: ld      a,#03		; A := #03
    DB $32,$2A,$4D ; $0D69 | reference: ld      (#4d2a),a	; set previous inky orientation as moving up
    DB $32,$2E,$4D ; $0D6C | reference: ld      (#4d2e),a	; set inky orientation as moving up
    DB $3A,$04,$4D ; $0D6F | reference: ld      a,(#4d04)	; load A with inky's Y position
    DB $FE,$64 ; $0D72 | reference: cp      #64		; is inky out of the ghost house ?
    DB $C2,$93,$0D ; $0D74 | reference: jp      nz,#0d93	; no, skip ahead and check next ghost
    DB $21,$2C,$2E ; $0D77 | reference: ld      hl,#2e2c	; load HL with 2E, 2C
    DB $22,$0E,$4D ; $0D7A | reference: ld      (#4d0e),hl	; store into inky tile position
    DB $21,$00,$01 ; $0D7D | reference: ld      hl,#0100	; load HL with code for moving left
    DB $22,$18,$4D ; $0D80 | reference: ld      (#4d18),hl	; store into inky tile changes
    DB $22,$22,$4D ; $0D83 | reference: ld      (#4d22),hl	; store into inky tile changes
    DB $3E,$02 ; $0D86 | reference: ld      a,#02		; A := #02
    DB $32,$2A,$4D ; $0D88 | reference: ld      (#4d2a),a	; set previous inky orientation as moving left
    DB $32,$2E,$4D ; $0D8B | reference: ld      (#4d2e),a	; set inky orientation as moving left
    DB $3E,$01 ; $0D8E | reference: ld      a,#01		; A := #01
    DB $32,$A2,$4D ; $0D90 | reference: ld      (#4da2),a	; set inky ghost indicator to outside the ghost house
    DB $3A,$A3,$4D ; $0D93 | reference: ld      a,(#4da3)	; load A with orange ghost substate
    DB $FE,$01 ; $0D96 | reference: cp      #01		; is orange ghost out of the ghost house ?
    DB $C8 ; $0D98 | reference: ret     z		; yes, return
    DB $FE,$00 ; $0D99 | reference: cp      #00		; is orange ghost waiting to leave the ghost house ?
    DB $C2,$C0,$0D ; $0D9B | reference: jp      nz,#0dc0	; no, skip ahead
    DB $3A,$06,$4D ; $0D9E | reference: ld      a,(#4d06)	; yes, load A with orange ghost Y position
    DB $FE,$78 ; $0DA1 | reference: cp      #78		; is orange ghost at upper limit of ghost house ?
    DB $CC,$7C,$1F ; $0DA3 | reference: call    z,#1f7c		; yes, reverse orange ghost direction
    DB $FE,$80 ; $0DA6 | reference: cp      #80		; is orange ghost at bottom of ghost house ?
    DB $CC,$7C,$1F ; $0DA8 | reference: call    z,#1f7c		; yes, reverse orange ghost direction
    DB $3A,$2F,$4D ; $0DAB | reference: ld      a,(#4d2f)	; load A with orange ghost orientation
    DB $32,$2B,$4D ; $0DAE | reference: ld      (#4d2b),a	; store into previous orange ghost orientation
    DB $DD,$21,$24,$4D ; $0DB1 | reference: ld      ix,#4d24	; load IX with orange ghost tile changes
    DB $FD,$21,$06,$4D ; $0DB5 | reference: ld      iy,#4d06	; load IY with orange ghost position
    DB $CD,$00,$20 ; $0DB9 | reference: call    #2000		; load HL with IX + IY = new orange ghost position
    DB $22,$06,$4D ; $0DBC | reference: ld      (#4d06),hl	; store into orange ghost position
    DB $C9 ; $0DBF | reference: ret     		; return
    DB $3A,$A3,$4D ; $0DC0 | reference: ld      a,(#4da3)	; load A with orange ghost substate
    DB $FE,$03 ; $0DC3 | reference: cp      #03		; is orange ghost moving to his left, on his way out of the ghost house ?
    DB $C2,$EA,$0D ; $0DC5 | reference: jp      nz,#0dea	; no, skip ahead
    DB $DD,$21,$03,$33 ; $0DC8 | reference: ld      ix,#3303	; load IX with address for offsets to move left
    DB $FD,$21,$06,$4D ; $0DCC | reference: ld      iy,#4d06	; load IY with orange ghost position
    DB $CD,$00,$20 ; $0DD0 | reference: call    #2000		; load HL with IX + IY = new orange ghost position
    DB $22,$06,$4D ; $0DD3 | reference: ld      (#4d06),hl	; store new orange ghost position
    DB $3E,$02 ; $0DD6 | reference: ld      a,#02		; A := #02
    DB $32,$2B,$4D ; $0DD8 | reference: ld      (#4d2b),a	; set previous orange ghost orientation as moving left
    DB $32,$2F,$4D ; $0DDB | reference: ld      (#4d2f),a	; set orange ghost orientation as moving left
    DB $3A,$07,$4D ; $0DDE | reference: ld      a,(#4d07)	; load A with orange ghost X position
    DB $FE,$80 ; $0DE1 | reference: cp      #80		; is orange ghost exactly under the ghost house door ?
    DB $C0 ; $0DE3 | reference: ret     nz		; no, return
    DB $3E,$02 ; $0DE4 | reference: ld      a,#02		; yes, A := #02
    DB $32,$A3,$4D ; $0DE6 | reference: ld      (#4da3),a	; store into orange ghost substate to indicate moving up and out of ghost house
    DB $C9 ; $0DE9 | reference: ret			; return
    DB $DD,$21,$05,$33 ; $0DEA | reference: ld      ix,#3305	; load IX with address for offsets to move up
    DB $FD,$21,$06,$4D ; $0DEE | reference: ld      iy,#4d06	; load IY with orange ghost position
    DB $CD,$00,$20 ; $0DF2 | reference: call    #2000		; load HL with IX + IY = new orange ghost position
    DB $22,$06,$4D ; $0DF5 | reference: ld      (#4d06),hl	; store into orange ghost position
    DB $3E,$03 ; $0DF8 | reference: ld      a,#03		; A := #03
    DB $32,$2B,$4D ; $0DFA | reference: ld      (#4d2b),a	; set previous orange ghost orientation as moving up
    DB $32,$2F,$4D ; $0DFD | reference: ld      (#4d2f),a	; set orange ghost orientation as moving up
    DB $3A,$06,$4D ; $0E00 | reference: ld      a,(#4d06)	; load A with orange ghost Y position
    DB $FE,$64 ; $0E03 | reference: cp      #64		; is orange ghost out of the ghost house ?
    DB $C0 ; $0E05 | reference: ret     nz		; no, return
    DB $21,$2C,$2E ; $0E06 | reference: ld      hl,#2e2c	; load HL with 2E, 2C
    DB $22,$10,$4D ; $0E09 | reference: ld      (#4d10),hl	; store into orange ghost tile position
    DB $21,$00,$01 ; $0E0C | reference: ld      hl,#0100	; load HL with code for moving left
    DB $22,$1A,$4D ; $0E0F | reference: ld      (#4d1a),hl	; store into oragne ghost tile changes
    DB $22,$24,$4D ; $0E12 | reference: ld      (#4d24),hl	; store into orange ghost tile changes
    DB $3E,$02 ; $0E15 | reference: ld      a,#02		; A := #02
    DB $32,$2B,$4D ; $0E17 | reference: ld      (#4d2b),a	; set previous orange ghost orientation as moving left
    DB $32,$2F,$4D ; $0E1A | reference: ld      (#4d2f),a	; set orange ghost orientation as moving left
    DB $3E,$01 ; $0E1D | reference: ld      a,#01		; A := #01
    DB $32,$A3,$4D ; $0E1F | reference: ld      (#4da3),a	; set orange ghost indicator to outside the ghost house
    DB $C9 ; $0E22 | reference: ret     		; return
    DB $21,$C4,$4D ; $0E23 | reference: ld      hl,#4dc4	; load HL with counter
    DB $34 ; $0E26 | reference: inc     (hl)		; increment
    DB $3E,$08 ; $0E27 | reference: ld      a,#08		; A := #08
    DB $BE ; $0E29 | reference: cp      (hl)		; is the counter == #08 ?
    DB $C0 ; $0E2A | reference: ret     nz		; no, return
    DB $36,$00 ; $0E2B | reference: ld      (hl),#00	; else clear counter
    DB $3A,$C0,$4D ; $0E2D | reference: ld      a,(#4dc0)	; load A with address used for ghost animations
    DB $EE,$01 ; $0E30 | reference: xor     #01		; flip bit 0
    DB $32,$C0,$4D ; $0E32 | reference: ld      (#4dc0),a	; store result
    DB $C9 ; $0E35 | reference: ret     		; return
    DB $3A,$A6,$4D ; $0E36 | reference: ld      a,(#4da6)	; load A with power pill effect (1=active, 0=no effect)
    DB $A7 ; $0E39 | reference: and     a		; is a power pill active ?
    DB $C0 ; $0E3A | reference: ret     nz		; yes, return, we never reverse dir. when power pill is on
    DB $3A,$C1,$4D ; $0E3B | reference: ld      a,(#4dc1)	; no, load A with ghost orientation index
    DB $FE,$07 ; $0E3E | reference: cp      #07		; == #07 ?
    DB $C8 ; $0E40 | reference: ret     z		; yes, return, we never reverse dir. more than 7 times (pac-man only)
    DB $87 ; $0E41 | reference: add     a,a		; Double the index, this is used below for offset in the table
    DB $2A,$C2,$4D ; $0E42 | reference: ld      hl,(#4dc2)	; load HL with counter for ghost reversals
    DB $23 ; $0E45 | reference: inc     hl		; increment
    DB $22,$C2,$4D ; $0E46 | reference: ld      (#4dc2),hl	; store result
    DB $5F ; $0E49 | reference: ld      e,a		; E := A
    DB $16,$00 ; $0E4A | reference: ld      d,#00		; D := #00
    DB $DD,$21,$86,$4D ; $0E4C | reference: ld      ix,#4d86	; load IX with start of difficulty table
    DB $DD,$19 ; $0E50 | reference: add     ix,de		; add offset based on which reversal this is
    DB $DD,$5E,$00 ; $0E52 | reference: ld      e,(ix+#00)	;
    DB $DD,$56,$01 ; $0E55 | reference: ld      d,(ix+#01)	; load DE with result from table.  for first reverse this is #01A4
    DB $A7 ; $0E58 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $0E59 | reference: sbc     hl,de		; subtract.  are they equal ? = time to reverse direction of ghosts
    DB $C0 ; $0E5B | reference: ret     nz		; if not, return
    DB $CB ; $0E5C
    DB $3F ; $0E5D
    DB $3C ; $0E5E | reference: inc     a		; increment
    DB $32,$C1,$4D ; $0E5F | reference: ld      (#4dc1),a	; store into orientation index
    JP $2130 ; $0E62: after a timed match, rearm later-board interval then publish flags.
    DB $22,$B1,$4D ; $0E65 | reference: ld      (#4db1),hl
    DB $22,$B3,$4D ; $0E68 | reference: ld      (#4db3),hl	; load #01 ghost orientations - reverses ghosts direction
    DB $C9 ; $0E6B | reference: ret     		; return
    DB $3A,$A5,$4D ; $0E6C | reference: ld      a,(#4da5)	; load A with pacman dead animation state (0 if not dead)
    DB $A7 ; $0E6F | reference: and     a		; is pacman dead ?
    DB $28,$05 ; $0E70 | reference: jr      z,#0e77         ; no, skip ahead
    DB $AF ; $0E72 | reference: xor     a		; else A := #00
    DB $32,$AC,$4E ; $0E73 | reference: ld      (#4eac),a	; clear sound channel 2
    DB $C9 ; $0E76 | reference: ret     		; return
    DB $21,$AC,$4E,$06,$E0,$3A,$0E,$4E,$FE,$E4,$38,$06,$78,$A6,$CB,$E7 ; $0E77
    DB $77,$C9 ; $0E87
    DB $FE,$D4 ; $0E89 | reference: cp      #d4		; is the number of pills eaten in this level > #D4 ?
    DB $38,$06 ; $0E8B | reference: jr      c,#0e93         ; no, skip ahead
    DB $78 ; $0E8D | reference: ld      a,b		; else load A with bitmask
    DB $A6 ; $0E8E | reference: and     (hl)		; turn off bits 0 through 4 on sound channel
    DB $CB,$DF ; $0E8F | reference: set     3,a		; turn on bit 3
    DB $77 ; $0E91 | reference: ld      (hl),a		; play sound
    DB $C9 ; $0E92 | reference: ret     		; return
    DB $FE,$B4 ; $0E93 | reference: cp      #b4		; is the number of pills eaten in this level > #B4 ?
    DB $38,$06 ; $0E95 | reference: jr      c,#0e9d         ; no, skip ahead
    DB $78 ; $0E97 | reference: ld      a,b		; else load A with bitmask
    DB $A6 ; $0E98 | reference: and     (hl)		; turn off bits 0 through 4 on sound channel
    DB $CB,$D7 ; $0E99 | reference: set     2,a		; turn on bit 2
    DB $77 ; $0E9B | reference: ld      (hl),a		; play sound
    DB $C9 ; $0E9C | reference: ret     		; return
    DB $FE,$74 ; $0E9D | reference: cp      #74		; is the number of pills eaten in this level > #74 ?
    DB $38,$06 ; $0E9F | reference: jr      c,#0ea7         ; no, skip ahead
    DB $78 ; $0EA1 | reference: ld      a,b		; load A with bitmask
    DB $A6 ; $0EA2 | reference: and     (hl)		; turn off bits 0 through 4 on sound channel
    DB $CB,$CF ; $0EA3 | reference: set     1,a		; turn on bit 1
    DB $77 ; $0EA5 | reference: ld      (hl),a		; play sound
    DB $C9 ; $0EA6 | reference: ret     		; return
    DB $78 ; $0EA7 | reference: ld      a,b		; else load A with bitmask
    DB $A6 ; $0EA8 | reference: and     (hl)		; turn off bits 0 through 4 on sound channel
    DB $CB,$C7 ; $0EA9 | reference: set     0,a		; turn on bit 0
    DB $77 ; $0EAB | reference: ld      (hl),a		; play sound
    DB $C9 ; $0EAC | reference: ret     		; return
    DB $3A,$A5,$4D ; $0EAD
    DB $A7 ; $0EB0 | reference: and     a		; is pac man dead ?
    DB $C0 ; $0EB1 | reference: ret     nz		; yes, return
    DB $3A,$D4,$4D ; $0EB2 | reference: ld      a,(#4dd4)	; load A with entry to fruit points (0 if no fruit)
    DB $A7 ; $0EB5 | reference: and     a		; is a fruit already onscreen?
    DB $C0 ; $0EB6 | reference: ret     nz		; yes, return
    DB $3A,$0E,$4E ; $0EB7 | reference: ld      a,(#4e0e)	; load A with # of pills eaten this level
    DB $FE,$46 ; $0EBA | reference: cp      #46		; == #46 ?
    DB $28,$0E ; $0EBC | reference: jr      z,#0ecc         ; yes, skip ahead to check for launch of first fruit
    DB $FE,$AA ; $0EBE | reference: cp      #aa		; == #AA ?
    DB $C0 ; $0EC0 | reference: ret     nz		; no, return
    DB $3A,$0D,$4E ; $0EC1 | reference: ld      a,(#4e0d)	; load A with second fruit flag (1 if fruit has appeared)
    DB $A7 ; $0EC4 | reference: and     a		; has the second fruit already appeared ?
    DB $C0 ; $0EC5 | reference: ret     nz		; yes, return
    DB $21,$0D,$4E ; $0EC6 | reference: ld      hl,#4e0d	; else load HL with second fruit flag
    DB $34 ; $0EC9 | reference: inc     (hl)		; set the flag
    DB $18,$09 ; $0ECA | reference: jr      #0ed5           ; skip ahead to release fruit
    DB $3A,$0C,$4E ; $0ECC | reference: ld      a,(#4e0c)	; load A with first fruit flag (1 if fruit has appeared)
    DB $A7 ; $0ECF | reference: and     a		; has the first fruit already appeared ?
    DB $C0 ; $0ED0 | reference: ret     nz		; yes, return
    DB $21,$0C,$4E ; $0ED1 | reference: ld      hl,#4e0c	; else load HL with first fruit flag
    DB $34 ; $0ED4 | reference: inc     (hl)		; set the flag
    DB $21,$94,$80 ; $0ED5 | reference: ld      hl,#8094	; load H with #80, L with #94
    DB $22,$D2,$4D ; $0ED8 | reference: ld      (#4dd2),hl	; store #80 into #4dd2, #94 into #4dd3.  sets fruit position to #80,#94 onscreen
    DB $21,$FD,$0E ; $0EDB | reference: ld      hl,#0efd	; load HL with start of fruit data table below
    DB $3A,$13,$4E ; $0EDE | reference: ld      a,(#4e13)	; load A with board level
    DB $FE,$14 ; $0EE1 | reference: cp      #14		; > #14 ? (20 decimal)
    DB $38,$02 ; $0EE3 | reference: jr      c,#0ee7         ; yes, skip ahead
    DB $3E,$14 ; $0EE5 | reference: ld      a,#14		; else load A with #14
    DB $47 ; $0EE7 | reference: ld      b,a		; copy to B
    DB $87 ; $0EE8 | reference: add     a,a		; A := A*2
    DB $80 ; $0EE9 | reference: add     a,b		; A := A + B.  A now has 3 times the board level
    DB $D7 ; $0EEA | reference: rst     #10		; A: = (HL + A), HL := HL + A
    DB $32,$0C,$4C ; $0EEB | reference: ld      (#4c0c),a	; Store fruit shape code
    DB $23 ; $0EEE | reference: inc     hl		; next address for color
    DB $7E ; $0EEF | reference: ld      a,(hl)		; load A with fruit color
    DB $32,$0D,$4C ; $0EF0 | reference: ld      (#4c0d),a	; Store fruit color code
    DB $23 ; $0EF3 | reference: inc     hl		; next address for point value
    DB $7E ; $0EF4 | reference: ld      a,(hl)		; Load A with point value
    DB $32,$D4,$4D ; $0EF5 | reference: ld      (#4dd4),a	; Store fruit point value
    DB $F7 ; $0EF8 | reference: rst     #30		; set timed task to clear the fruit sprite.
    DB $8A ; $0EF9 | reference: 04 00				; timer=8a, task=4, param=0.  clears fruit after timer runs out (10 seconds)
    DB $04,$00 ; $0EFA
    DB $C9 ; $0EFC | reference: ret  			; return
    DB $00 ; $0EFD | reference: 14 06				; cherry
    DB $14,$06 ; $0EFE
    DB $01 ; $0F00 | reference: 0F 07 				; strawberry
    DB $0F,$07 ; $0F01
    DB $02 ; $0F03 | reference: 15 08				; 1st peach
    DB $15,$08 ; $0F04
    DB $02 ; $0F06 | reference: 15 08				; 2nd peach
    DB $15,$08 ; $0F07
    DB $04 ; $0F09 | reference: 14 09				; 1st apple
    DB $14,$09 ; $0F0A
    DB $04 ; $0F0C | reference: 14 09				; 2nd apple
    DB $14,$09 ; $0F0D
    DB $05 ; $0F0F | reference: 17 0A				; 1st grape
    DB $17,$0A ; $0F10
    DB $05 ; $0F12 | reference: 17 0A				; 2nd grape
    DB $17,$0A ; $0F13
    DB $06 ; $0F15 | reference: 09 0B				; 1st galaxian
    DB $09,$0B ; $0F16
    DB $06 ; $0F18 | reference: 09 0B				; 2nd galaxian
    DB $09,$0B ; $0F19
    DB $03 ; $0F1B | reference: 16 0C				; 1st bell
    DB $16,$0C ; $0F1C
    DB $03 ; $0F1E | reference: 16 0C				; 2nd bell
    DB $16,$0C ; $0F1F
    DB $07 ; $0F21 | reference: 16 0D				; 1st key
    DB $16,$0D ; $0F22
    DB $07 ; $0F24 | reference: 16 0D				; 2nd key
    DB $16,$0D ; $0F25
    DB $07 ; $0F27 | reference: 16 0D				; 3rd key
    DB $16,$0D ; $0F28
    DB $07 ; $0F2A | reference: 16 0D				; 4th key
    DB $16,$0D ; $0F2B
    DB $07 ; $0F2D | reference: 16 0D				; 5th key
    DB $16,$0D ; $0F2E
    DB $07 ; $0F30 | reference: 16 0D				; 6th key
    DB $16,$0D ; $0F31
    DB $07 ; $0F33 | reference: 16 0D				; 7th key
    DB $16,$0D ; $0F34
    DB $07 ; $0F36 | reference: 16 0D				; 8th key
    DB $16,$0D ; $0F37
    DB $07 ; $0F39 | reference: 16 0D				; 9th key
    DB $16,$0D ; $0F3A
    ASSERT $ == $0F3C
; Fixed ABI for mirrored-chip helpers and independent chip assembly.
    JP ROTATION_PHASE          ; 0F3C: A=0/1, preserves BC/DE/HL.
    JP MAP_PLAYFIELD_ADDRESS    ; 0F3F: transform HL, preserve AF/BC/DE.
    JP READ_PLAYFIELD           ; 0F42: A=(mapped HL), logical HL retained.
    JP WRITE_PLAYFIELD          ; 0F45: (mapped HL)=A, logical HL retained.
    JP WRITE_MAZE_WALL          ; 0F48: also rotate the wall glyph; preserve AF.
    JP READ_P1_DIRECTION        ; 0F4B: keep port selection separate from phase.
    JP READ_P2_DIRECTION        ; 0F4E.
ROTATION_PHASE:
    LD A,($4E00)
    CP $03
    JR NZ,ROTATION_NORMAL
    LD A,($4F00)                ; original intermission indicator, not new RAM.
    OR A
    JR NZ,ROTATION_NORMAL
    LD A,($4E13)                ; current player's zero-based overall board.
    SUB $1D                    ; board 30 starts loop three, the first rotated cycle.
    JR C,ROTATION_NORMAL
    RRCA
    RRCA
    RRCA
    RRCA
    AND $01
    XOR $01                    ; first cycle inverted, then toggle every sixteen.
    RET
ROTATION_NORMAL:
    XOR A
    RET
MAP_PLAYFIELD_ADDRESS:
    PUSH AF
    CALL ROTATION_PHASE
    JR Z,ADDRESS_UNCHANGED
    LD A,L
    AND $1F                    ; row zero is the original blank top margin.
    JR Z,ADDRESS_UNCHANGED
    LD A,H
    AND $FB                    ; same transform for video 40xx and color 44xx.
    CP $40
    JR C,ADDRESS_UNCHANGED
    CP $44
    JR NC,ADDRESS_UNCHANGED
    LD A,H
    AND $03
    JR NZ,ADDRESS_CHECK_LAST
    LD A,L
    CP $40                     ; exclude bottom HUD: 4000-403F / 4400-443F.
    JR C,ADDRESS_UNCHANGED
ADDRESS_CHECK_LAST:
    LD A,H
    AND $03
    CP $03
    JR NZ,ADDRESS_ROTATE
    LD A,L
    CP $C0                     ; exclude top HUD: 43C0-43FF / 47C0-47FF.
    JR NC,ADDRESS_UNCHANGED
ADDRESS_ROTATE:
    LD A,L
    CPL
    LD L,A
    LD A,H
    XOR $03                    ; reverse 28 columns.
    LD H,A
    INC L                      ; rotate rows 1..31 about the original maze center.
ADDRESS_UNCHANGED:
    POP AF
    RET
READ_PLAYFIELD:
    PUSH HL
    CALL MAP_PLAYFIELD_ADDRESS
    LD A,(HL)
    POP HL
    RET
WRITE_PLAYFIELD:
    PUSH HL
    CALL MAP_PLAYFIELD_ADDRESS
    LD (HL),A
    POP HL
    RET
WRITE_MAZE_WALL:
    PUSH AF
    PUSH BC
    PUSH HL
    LD B,A
    CALL ROTATION_PHASE
    JR Z,WALL_NORMAL
    CALL MAP_PLAYFIELD_ADDRESS
    LD A,B
    CP $C0
    JR C,WALL_STORE
    SUB $C0
    PUSH HL
    LD HL,$2FBA                ; source-built 64-entry rotated wall glyph LUT.
    RST $10
    POP HL
    JR WALL_STORE
WALL_NORMAL:
    LD A,B
WALL_STORE:
    LD (HL),A
    POP HL
    POP BC
    POP AF
    RET
READ_P1_DIRECTION:
    LD A,($5000)
    JR REMAP_DIRECTION
READ_P2_DIRECTION:
    LD A,($5040)
REMAP_DIRECTION:
    PUSH BC
    LD B,A
    CALL ROTATION_PHASE
    LD A,B
    JR Z,DIRECTION_DONE
    LD C,$00
    RRCA
    RL C
    RRCA
    RL C
    RRCA
    RL C
    RRCA
    RL C
    LD A,B
    AND $F0                    ; coin/start/service bits are unchanged.
    OR C                       ; U,L,R,D low nibble reversed for 180 degrees.
DIRECTION_DONE:
    POP BC
    RET
    ASSERT $ <= $0FFE
    DS $0FFE-$,$00
    DB CHECKSUM_EVEN,CHECKSUM_ODD
    ASSERT $ == $1000
