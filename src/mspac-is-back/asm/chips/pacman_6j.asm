; Stock Ms. Pac-Man physical chip: pacman.6j
; Raw loader origin $3000; 4096 bytes. Z80; SjASMPlus.
; U5/U6/U7 are scrambled storage, not direct CPU addresses.
; Initial reconstruction: byte declarations with verified reference hints.
; Hints are present only where the flat reference bytes match this region.
; No claim is made that the complete game has been analyzed.
    ORG $3000
CHIP_PACMAN_6J_START:
STARTUP_ROM_CHECKSUM:
    LD HL,$0000                ; $3000: first base-ROM block, even byte lane.
CHECKSUM_BLOCK:
    LD BC,$1000                ; $3003: 16 pages; clear C accumulator.
CHECKSUM_PAGE:
    LD ($50C0),A               ; $3006: service watchdog once per page.
CHECKSUM_BYTE:
    LD A,C                     ; $3009
    ADD A,(HL)
    LD C,A
    LD A,L
    ADD A,$02                  ; alternate byte positions, preserving lane parity.
    LD L,A
    CP $02
    JP NC,CHECKSUM_BYTE
    INC H
    DJNZ CHECKSUM_PAGE
    LD A,C
    AND A
    JR NZ,$3031                ; $301A: stock checksum failure; NEVER bypass.
    LD ($5007),A               ; clear coin counter output.
    LD A,H
    CP $30                     ; stop after the three base blocks, through 2FFF.
    JP NZ,CHECKSUM_BLOCK
    LD H,$00
    INC L                      ; repeat odd lane, then finish at L=02.
    LD A,L
    CP $02
    JP C,CHECKSUM_BLOCK
    JP $3042                   ; $302E: continue with RAM tests.
CHECKSUM_FAILURE:
    DB $25 ; $3031 | reference: dec     h		; decrease H
    DB $7C ; $3032 | reference: ld      a,h		; store into A
    DB $E6,$F0 ; $3033 | reference: and     #f0		; mask bits
    DB $32,$07,$50 ; $3035 | reference: ld      (#5007),a	; clear Coin counter
    DB $0F ; $3038 | reference: rrca
    DB $0F ; $3039 | reference: rrca
    DB $0F ; $303A | reference: rrca
    DB $0F ; $303B | reference: rrca			; rotate right 4 times
    DB $5F ; $303C | reference: ld      e,a		; load E with failed ROM number
    DB $06,$00 ; $303D | reference: ld      b,#00		; load B with code for error
    DB $C3,$BD,$30 ; $303F | reference: jp      #30bd		; skip ahead
    DB $31,$54,$31 ; $3042 | reference: ld      sp,#3154	; set stack pointer to ram test data table
    DB $06,$FF ; $3045 | reference: ld      b,#ff		; B := #FF
    DB $E1 ; $3047 | reference: pop     hl		; load HL with table data = starting address to test
    DB $D1 ; $3048 | reference: pop     de		; load DE with table data.  D = loop counter (always #04) , E = mask (either #0F or #F0)
    DB $48 ; $3049 | reference: ld      c,b		; C := #FF
    DB $32,$C0,$50 ; $304A | reference: ld      (#50c0),a	; kick the dog
    DB $79 ; $304D | reference: ld      a,c		; A := C
    DB $A3 ; $304E | reference: and     e		; mask bits with E
    DB $77 ; $304F | reference: ld      (hl),a		; store into memory
    DB $C6,$33 ; $3050 | reference: add     a,#33		; add #33
    DB $4F ; $3052 | reference: ld      c,a		; store into C
    DB $2C ; $3053 | reference: inc     l		; next memory
    DB $7D ; $3054 | reference: ld      a,l		; A : = L
    DB $E6,$0F ; $3055 | reference: and     #0f		; mask bits.  are we done ?
    DB $C2,$4D,$30 ; $3057 | reference: jp      nz,#304d	; no, loop again
    DB $79 ; $305A | reference: ld      a,c		; yes, A := C
    DB $87 ; $305B | reference: add     a,a		; A := A * 2
    DB $87 ; $305C | reference: add     a,a		; A := A * 2
    DB $81 ; $305D | reference: add     a,c		; A := A + C
    DB $C6,$31 ; $305E | reference: add     a,#31		; A := A + #31
    DB $4F ; $3060 | reference: ld      c,a		; C := A
    DB $7D ; $3061 | reference: ld      a,l		; A := L
    DB $A7 ; $3062 | reference: and     a		; are we done ?
    DB $C2,$4D,$30 ; $3063 | reference: jp      nz,#304d	; no, loop again
    DB $24 ; $3066 | reference: inc     h		; yes, next high byte
    DB $15 ; $3067 | reference: dec     d		; decrement counter.  are we done ?
    DB $C2,$4A,$30 ; $3068 | reference: jp      nz,#304a	; no, loop again
    DB $3B ; $306B | reference: dec     sp
    DB $3B ; $306C | reference: dec     sp
    DB $3B ; $306D | reference: dec     sp
    DB $3B ; $306E | reference: dec     sp		; yes, set stack pointer back to beginning
    DB $E1 ; $306F | reference: pop     hl		; load HL with table data
    DB $D1 ; $3070 | reference: pop     de		; load DE with table data
    DB $48 ; $3071 | reference: ld      c,b		; C := B
    DB $32,$C0,$50 ; $3072 | reference: ld      (#50c0),a	; kick the dog
    DB $79 ; $3075 | reference: ld      a,c		; A := C
    DB $A3 ; $3076 | reference: and     e		; mask bits with E
    DB $4F ; $3077 | reference: ld      c,a		; C := A
    DB $7E ; $3078 | reference: ld      a,(hl)		; load A with memory value
    DB $A3 ; $3079 | reference: and     e		; mask bits with E
    DB $B9 ; $307A | reference: cp      c		; are they the same ?
    DB $C2,$B5,$30 ; $307B | reference: jp      nz,#30b5	; no, RAM test failed, jump ahead for bad RAM
    DB $C6,$33 ; $307E | reference: add     a,#33		; yes, A := A + #33
    DB $4F ; $3080 | reference: ld      c,a		; C := A
    DB $2C ; $3081 | reference: inc     l		; next address
    DB $7D ; $3082 | reference: ld      a,l		; A := L
    DB $E6,$0F ; $3083 | reference: and     #0f		; mask bits, are we done ?
    DB $C2,$75,$30 ; $3085 | reference: jp      nz,#3075	; no, loop again
    DB $79 ; $3088 | reference: ld      a,c		; yes, A := C
    DB $87 ; $3089 | reference: add     a,a		; A := A * 2
    DB $87 ; $308A | reference: add     a,a		; A := A * 2
    DB $81 ; $308B | reference: add     a,c		; A := A + C
    DB $C6,$31 ; $308C | reference: add     a,#31		; A := A + #31
    DB $4F ; $308E | reference: ld      c,a		; C := A
    DB $7D ; $308F | reference: ld      a,l		; A := L
    DB $A7 ; $3090 | reference: and     a		; are we done ?
    DB $C2,$75,$30 ; $3091 | reference: jp      nz,#3075	; no, loop again
    DB $24 ; $3094 | reference: inc     h		; yes, next high byte
    DB $15 ; $3095 | reference: dec     d		; decrement counter.  are we done ?
    DB $C2,$72,$30 ; $3096 | reference: jp      nz,#3072	; no, loop again
    DB $3B ; $3099 | reference: dec     sp
    DB $3B ; $309A | reference: dec     sp
    DB $3B ; $309B | reference: dec     sp
    DB $3B ; $309C | reference: dec     sp		; yes, set stack pointer back to beginning
    DB $78 ; $309D | reference: ld      a,b		; A := B
    DB $D6,$10 ; $309E | reference: sub     #10		; A := A - #10
    DB $47 ; $30A0 | reference: ld      b,a		; B := A
    DB $10,$A4 ; $30A1 | reference: djnz    #3047           ; loop until done
    DB $F1 ; $30A3 | reference: pop     af		; load AF with table data = address
    DB $D1 ; $30A4 | reference: pop     de		; load DE with loop counter and mask
    DB $FE,$44 ; $30A5 | reference: cp      #44		; was this the last group of addresses ?
    DB $C2,$45,$30 ; $30A7 | reference: jp      nz,#3045	; no, loop again
    DB $7B ; $30AA | reference: ld      a,e		; yes, A := E
    DB $EE,$F0 ; $30AB | reference: xor     #f0		; was this the very last group with mask #F0 ?
    DB $C2,$45,$30 ; $30AD | reference: jp      nz,#3045	; no, loop again
    DB $06,$01 ; $30B0 | reference: ld      b,#01		; load B with code for no errors
    DB $C3,$BD,$30 ; $30B2 | reference: jp      #30bd		; jump ahead
    DB $7B ; $30B5 | reference: ld      a,e		; A := E
    DB $E6,$01 ; $30B6 | reference: and     #01		; mask bits
    DB $EE,$01 ; $30B8 | reference: xor     #01		; flip bit 0
    DB $5F ; $30BA | reference: ld      e,a		; E := A
    DB $06,$00 ; $30BB | reference: ld      b,#00		; load B with code for error
    DB $31,$C0,$4F ; $30BD | reference: ld      sp,#4fc0	; set stack pointer
    DB $D9 ; $30C0 | reference: exx     		; swap register pairs
    DB $21,$00,$4C ; $30C1 | reference: ld      hl,#4c00	; load HL with start of program RAM
    DB $06,$04 ; $30C4 | reference: ld      b,#04		; For B = 1 to 4
    DB $32,$C0,$50 ; $30C6 | reference: ld      (#50c0),a	; kick the dog
    DB $36,$00 ; $30C9 | reference: ld      (hl),#00	; clear RAM
    DB $2C ; $30CB | reference: inc     l		; next address.  are we done?
    DB $20,$FB ; $30CC | reference: jr      nz,#30c9        ; no, loop again
    DB $24 ; $30CE | reference: inc     h		; next high byte
    DB $10,$F5 ; $30CF | reference: djnz    #30c6           ; next B
    DB $21,$00,$40 ; $30D1 | reference: ld      hl,#4000	; load HL with start of video RAM
    DB $06,$04 ; $30D4 | reference: ld      b,#04		; For B = 1 to 4
    DB $32,$C0,$50 ; $30D6 | reference: ld      (#50c0),a	; kick the dog
    DB $3E,$40 ; $30D9 | reference: ld      a,#40		; A := #40 = clear character
    DB $77 ; $30DB | reference: ld      (hl),a		; clear the RAM
    DB $2C ; $30DC | reference: inc     l		; next address
    DB $20,$FC ; $30DD | reference: jr      nz,#30db        ; loop until zero
    DB $24 ; $30DF | reference: inc     h		; next high byte
    DB $10,$F4 ; $30E0 | reference: djnz    #30d6           ; Next B
    DB $06,$04 ; $30E2 | reference: ld      b,#04		; For B = 1 to 4
    DB $32,$C0,$50 ; $30E4 | reference: ld      (#50c0),a	; kick the dog
    DB $3E,$0F ; $30E7 | reference: ld      a,#0f		; A := #0F
    DB $77 ; $30E9 | reference: ld      (hl),a		; store
    DB $2C ; $30EA | reference: inc     l		; next address
    DB $20,$FC ; $30EB | reference: jr      nz,#30e9        ; loop until zero
    DB $24 ; $30ED | reference: inc     h		; next high byte
    DB $10,$F4 ; $30EE | reference: djnz    #30e4           ; next B
    DB $D9 ; $30F0 | reference: exx     		; reswap register pairs
    DB $10,$08 ; $30F1 | reference: djnz    #30fb           ; Decrease B.  was there an error?  Yes, jump ahead
    DB $06,$23 ; $30F3 | reference: ld      b,#23		; else load B with code for "MEMORY OK"
    DB $CD,$5E,$2C ; $30F5 | reference: call    #2c5e		; print to screen
    DB $C3,$74,$31 ; $30F8 | reference: jp      #3174		; jump ahead to test mode
    DB $7B ; $30FB | reference: ld      a,e		; load A with bad rom #
    DB $C6,$30 ; $30FC | reference: add     a,#30		; add offset for ascii code
    DB $32,$84,$41 ; $30FE | reference: ld      (#4184),a	; write to screen
    DB $C5 ; $3101 | reference: push    bc		; save BC
    DB $E5 ; $3102 | reference: push    hl		; save HL
    DB $06,$24 ; $3103 | reference: ld      b,#24		; load B with code for "BAD R M"
    DB $CD,$5E,$2C ; $3105 | reference: call    #2c5e		; print to screen
    DB $E1 ; $3108 | reference: pop     hl		; restore HL
    DB $7C ; $3109 | reference: ld      a,h		; A := H
    DB $FE,$40 ; $310A | reference: cp      #40		; <= #40 ?
    DB $2A,$6C,$31 ; $310C | reference: ld      hl,(#316c)	; load HL with #4F (code for "O"), #40 (code for " ")
    DB $38,$11 ; $310F | reference: jr      c,#3122         ; yes, jump ahead to display
    DB $FE,$4C ; $3111 | reference: cp      #4c		; <= #4C ?
    DB $2A,$6E,$31 ; $3113 | reference: ld      hl,(#316e)	; load HL with #41 (code for "A"), #57 (code for "W")
    DB $30,$0A ; $3116 | reference: jr      nc,#3122        ; yes, jump ahead to display
    DB $FE,$44 ; $3118 | reference: cp      #44		; <= #44 ?
    DB $2A,$70,$31 ; $311A | reference: ld      hl,(#3170)	; load HL with #41 (code for "A"), #56 (code for "V")
    DB $38,$03 ; $311D | reference: jr      c,#3122         ; yes, jump ahed to display
    DB $2A,$72,$31 ; $311F | reference: ld      hl,(#3172)	; else load HL with #41 (code for "A"), #43 (code for "C")
    DB $7D ; $3122 | reference: ld      a,l		; A := L
    DB $32,$04,$42 ; $3123 | reference: ld      (#4204),a	; display to screen
    DB $7C ; $3126 | reference: ld      a,h		; A := H
    DB $32,$64,$42 ; $3127 | reference: ld      (#4264),a	; display to screen
    DB $3A,$00,$50 ; $312A | reference: ld      a,(#5000)	; load A with IN0
    DB $47 ; $312D | reference: ld      b,a		; store into B
    DB $3A,$40,$50 ; $312E | reference: ld      a,(#5040)	; load A with IN1
    DB $B0 ; $3131 | reference: or      b		; mix with IN0
    DB $E6,$01 ; $3132 | reference: and     #01		; check for bit 0 .  are both joysticks being pushed up?
    DB $20,$11 ; $3134 | reference: jr      nz,#3147        ; no, skip ahead
    DB $C1 ; $3136 | reference: pop     bc		; yes, restore BC
    DB $79 ; $3137 | reference: ld      a,c		; A := C
    DB $E6,$0F ; $3138 | reference: and     #0f		; mask bits
    DB $47 ; $313A | reference: ld      b,a		; B := A
    DB $79 ; $313B | reference: ld      a,c		; A := C
    DB $E6,$F0 ; $313C | reference: and     #f0		; mask bits
    DB $0F ; $313E | reference: rrca
    DB $0F ; $313F | reference: rrca
    DB $0F ; $3140 | reference: rrca
    DB $0F ; $3141 | reference: rrca			; rotate right 4 times
    DB $4F ; $3142 | reference: ld      c,a		; C := A
    DB $ED,$43,$85,$41 ; $3143 | reference: ld      (#4185),bc	; display to screen
    DB $32,$C0,$50 ; $3147 | reference: ld      (#50c0),a	; kick the dog
    DB $3A,$40,$50 ; $314A | reference: ld      a,(#5040)	; load A with IN1
    DB $E6,$10 ; $314D | reference: and     #10		; is service mode switch on?
    DB $28,$F6 ; $314F | reference: jr      z,#3147         ; no, loop forever
    DB $C3,$0B,$23 ; $3151 | reference: jp      #230b		; yes, jump back to program
    DB $00 ; $3154 | reference: 4c 0f 04			; #4C00, mask = #0F, counter = 4, work ram low nibble
    DB $4C,$0F,$04 ; $3155
    DB $00 ; $3158 | reference: 4c f0 04			; #4C00, mask = #F0, counter = 4, work ram high nibble
    DB $4C,$F0,$04 ; $3159
    DB $00 ; $315C | reference: 40 0f 04			; #4000, mask = #0F, counter = 4, video ram low nibble
    DB $40,$0F,$04 ; $315D
    DB $00 ; $3160 | reference: 40 f0 04			; #4000, mask = #F0, counter = 4, video ram high nibble
    DB $40,$F0,$04 ; $3161
    DB $00 ; $3164 | reference: 44 0f 04			; #4400, mask = #0F, counter = 4, color ram low nibble
    DB $44,$0F,$04 ; $3165
    DB $00 ; $3168 | reference: 44 f0 04			; #4400, mask = #F0, counter = 4, color ram high nibble
    DB $44,$F0,$04 ; $3169
    DB $4F ; $316C | reference: 40				; "O", " "
    DB $40 ; $316D
    DB $41 ; $316E | reference: 57				; "A", "W"
    DB $57 ; $316F
    DB $41 ; $3170 | reference: 56				; "A", "V"
    DB $56 ; $3171
    DB $41 ; $3172 | reference: 43				; "A", "C"
    DB $43 ; $3173
    DB $21,$06,$50 ; $3174 | reference: ld      hl,#5006	; load HL with coin lockout (not used?)
    DB $3E,$01 ; $3177 | reference: ld      a,#01		; A := #01
    DB $77 ; $3179 | reference: ld      (hl),a		; enable coin lockout, players start lamps, flip screen, sound, and interrupt enable
    DB $2D ; $317A | reference: dec     l		; decrease
    DB $20,$FC ; $317B | reference: jr      nz,#3179        ; loop until zero
    DB $AF ; $317D | reference: xor     a		; A := #00
    DB $32,$03,$50 ; $317E | reference: ld      (#5003),a	; unflip screen
    DB $D6,$04 ; $3181 | reference: sub     #04		; A := #FC
    DB $D3,$00 ; $3183
    DB $31,$C0,$4F ; $3185 | reference: ld      sp,#4fc0	; set stack pointer at #4FC0
    DB $32,$C0,$50 ; $3188 | reference: ld      (#50c0),a	; kick the dog
    DB $AF ; $318B | reference: xor     a		; A := #00
    DB $32,$00,$4E ; $318C | reference: ld      (#4e00),a	; set main routine number to initialize
    DB $3C ; $318F | reference: inc     a		; A : = #01
    DB $32,$01,$4E ; $3190 | reference: ld      (#4e01),a	; set main routine 0, subroutine # to 1
    DB $32,$00,$50 ; $3193 | reference: ld      (#5000),a	; enable hardware interrupts
    DB $FB ; $3196 | reference: ei     		 	; enable software interrupts
    DB $3A,$00,$50 ; $3197 | reference: ld      a,(#5000)	; load A with IN0
    DB $2F ; $319A | reference: cpl     		; invert
    DB $47 ; $319B | reference: ld      b,a		; copy to B
    DB $E6,$E0 ; $319C | reference: and     #e0		; check all coin/credit inputs
    DB $28,$05 ; $319E | reference: jr      z,#31a5         ; if no credits, skip to next test
    DB $3E,$02 ; $31A0 | reference: ld      a,#02		; set credit sound
    DB $32,$9C,$4E ; $31A2 | reference: ld      (#4e9c),a	; play sound
    DB $3A,$40,$50 ; $31A5 | reference: ld      a,(#5040)	; load A with IN1
    DB $2F ; $31A8 | reference: cpl     		; invert
    DB $4F ; $31A9 | reference: ld      c,a		; copy to C
    DB $E6,$60 ; $31AA | reference: and     #60		; check p1/p2 start
    DB $28,$05 ; $31AC | reference: jr      z,#31b3         ; if start buttons not pressed, skip to next test
    DB $3E,$01 ; $31AE | reference: ld      a,#01		; set sound to extra base
    DB $32,$9C,$4E ; $31B0 | reference: ld      (#4e9c),a	; play sound
    DB $78 ; $31B3 | reference: ld      a,b		; load A with IN0 inverted
    DB $B1 ; $31B4 | reference: or      c		; or with IN1 inverted
    DB $E6,$01 ; $31B5 | reference: and     #01		; check up on either IN0 or IN1
    DB $28,$05 ; $31B7 | reference: jr      z,#31be         ; if not, skip ahead to next test
    DB $3E,$08 ; $31B9 | reference: ld      a,#08		; set sound to ghost eat
    DB $32,$BC,$4E ; $31BB | reference: ld      (#4ebc),a	; play sound
    DB $78 ; $31BE | reference: ld      a,b		; load A with IN0 inverted
    DB $B1 ; $31BF | reference: or      c		; or with IN1 inverted
    DB $E6,$02 ; $31C0 | reference: and     #02		; check left on either IN0 or IN1
    DB $28,$05 ; $31C2 | reference: jr      z,#31c9         ; if not, skip to next test
    DB $3E,$04 ; $31C4 | reference: ld      a,#04		; set sound to fruit eat
    DB $32,$BC,$4E ; $31C6 | reference: ld      (#4ebc),a	; play sound
    DB $78 ; $31C9 | reference: ld      a,b		; load A with IN0 inverted
    DB $B1 ; $31CA | reference: or      c		; or with IN1 inverted
    DB $E6,$04 ; $31CB | reference: and     #04		; check right on either In0 or In1
    DB $28,$05 ; $31CD | reference: jr      z,#31d4         ; if not, skip to next test
    DB $3E,$10 ; $31CF | reference: ld      a,#10		; set sound to death
    DB $32,$BC,$4E ; $31D1 | reference: ld      (#4ebc),a	; play sound
    DB $78 ; $31D4 | reference: ld      a,b		; load A with IN0 inverted
    DB $B1 ; $31D5 | reference: or      c		; or with IN1 inverted
    DB $E6,$08 ; $31D6 | reference: and     #08		; check down on either IN0 or IN1
    DB $28,$05 ; $31D8 | reference: jr      z,#31df         ; if not, skip to next test
    DB $3E,$20 ; $31DA | reference: ld      a,#20		; set sound to fruit bouncing sound
    DB $32,$BC,$4E ; $31DC | reference: ld      (#4ebc),a	; play sound
    DB $3A,$80,$50 ; $31DF | reference: ld      a,(#5080)	; load A with DSW1 (dip switches)
    DB $E6,$03 ; $31E2 | reference: and     #03		; mask bits to only look at coins/credits information
    DB $C6,$25 ; $31E4 | reference: add     a,#25		; add #25
    DB $47 ; $31E6 | reference: ld      b,a		; copy to B
    DB $CD,$5E,$2C ; $31E7 | reference: call    #2c5e		; print "FREE PLAY" or "1 COIN 1 CREDIT" etc, based on what the DIP settings are
    DB $3A,$80,$50 ; $31EA | reference: ld      a,(#5080)	; load A with DSW1 (dip switches)
    DB $0F ; $31ED | reference: rrca
    DB $0F ; $31EE | reference: rrca
    DB $0F ; $31EF | reference: rrca
    DB $0F ; $31F0 | reference: rrca			; roll right 4 times
    DB $E6,$03 ; $31F1 | reference: and     #03		; mask bits, now reads the settings for points needed for bonus life
    DB $FE,$03 ; $31F3 | reference: cp      #03		; == #03 (no bonus life) ?
    DB $20,$08 ; $31F5 | reference: jr      nz,#31ff        ; no, skip ahead
    DB $06,$2A ; $31F7 | reference: ld      b,#2a		; load B with code for "BONUS NONE"
    DB $CD,$5E,$2C ; $31F9 | reference: call    #2c5e		; print
    DB $C3,$1C,$32 ; $31FC | reference: jp      #321c		; skip ahead for next test
    DB $07 ; $31FF | reference: rlca			; rotate left
    DB $5F ; $3200 | reference: ld      e,a		; copy to E
    DB $D5 ; $3201 | reference: push    de		; save to stack
    DB $06,$2B ; $3202 | reference: ld      b,#2b		; load B with code for "BONUS"
    DB $CD,$5E,$2C ; $3204 | reference: call    #2c5e		; print
    DB $06,$2E ; $3207 | reference: ld      b,#2e		; load B with code for "000"
    DB $CD,$5E,$2C ; $3209 | reference: call    #2c5e		; print
    DB $D1 ; $320C | reference: pop     de		; restore original value
    DB $16,$00 ; $320D | reference: ld      d,#00		; D := #00
    DB $21,$F9,$32 ; $320F | reference: ld      hl,#32f9	; load HL with bonus table start
    DB $19 ; $3212 | reference: add     hl,de		; add offset
    DB $7E ; $3213 | reference: ld      a,(hl)		; load A with first byte from bonus table
    DB $32,$2A,$42 ; $3214 | reference: ld      (#422a),a	; write to screen
    DB $23 ; $3217 | reference: inc     hl		; next table value
    DB $7E ; $3218 | reference: ld      a,(hl)		; load A with second byte from bonus table
    DB $32,$4A,$42 ; $3219 | reference: ld      (#424a),a	; write to screen
    DB $3A,$80,$50 ; $321C | reference: ld      a,(#5080)	; load A with DSW1 (dip switches)
    DB $0F ; $321F | reference: rrca
    DB $0F ; $3220 | reference: rrca			; roll right twice
    DB $E6,$03 ; $3221 | reference: and     #03		; mask bits.  now shows # of lives per game settings
    DB $C6,$31 ; $3223 | reference: add     a,#31		; add offset to compute which text to display
    DB $FE,$34 ; $3225 | reference: cp      #34		; == #34 (setting for 5 lives per game) ?
    DB $20,$01 ; $3227 | reference: jr      nz,#322a        ; no, skip next step
    DB $3C ; $3229 | reference: inc     a		; A := A + 1 (A := #35)
    DB $32,$0C,$42 ; $322A
    DB $06,$29 ; $322D | reference: ld      b,#29		; load B with code for "MS PAC-MEN"
    DB $CD,$5E,$2C ; $322F | reference: call    #2c5e		; print
    DB $3A,$40,$50 ; $3232 | reference: ld      a,(#5040)	; load A with IN1 (bit 7 has the DIP setting for upright/cocktail)
    DB $07 ; $3235 | reference: rlca			; rotate left. moves bit 7 into bit 0
    DB $E6,$01 ; $3236 | reference: and     #01		; mask bits.  is this set for upright or cocktail?
    DB $C6,$2C ; $3238 | reference: add     a,#2c		; add #2C to adjust for "TABLE" or "UPRIGHT" message
    DB $47 ; $323A | reference: ld      b,a		; set message
    DB $CD,$5E,$2C ; $323B | reference: call    #2c5e		; print
    DB $3A,$40,$50 ; $323E | reference: ld      a,(#5040)	; check in1
    DB $E6,$10 ; $3241 | reference: and     #10		; mask bits.  is the service mode switch still on ?
    DB $CA,$88,$31 ; $3243 | reference: jp      z,#3188		; yes, loop again
    DB $AF ; $3246 | reference: xor     a		; no, A := #00
    DB $32,$00,$50 ; $3247 | reference: ld      (#5000),a	; disable hardware interrupts
    DB $F3 ; $324A | reference: di      		; disable software interrupts
    DB $21,$07,$50 ; $324B | reference: ld      hl,#5007	; load HL with coin counter hardware address
    DB $AF ; $324E | reference: xor     a		; A := #00
    DB $77 ; $324F | reference: ld      (hl),a		; store, disable coin lockout, players start lamps, flip screen, sound, and interrupts
    DB $2D ; $3250 | reference: dec     l		; decrease address
    DB $20,$FC ; $3251 | reference: jr      nz,#324f        ; loop until zero
    DB $31,$E2,$3A ; $3253 | reference: ld      sp,#3ae2	; set stack pointer at #3AE2
    DB $06,$03 ; $3256 | reference: ld      b,#03		; B := #03
    DB $D9 ; $3258 | reference: exx			; exchange register pairs BC, DE, and HL with alternates
    DB $E1 ; $3259 | reference: pop     hl		; load HL with table data - 3 screen region grid data for self test.  first value is #4002
    DB $D1 ; $325A | reference: pop     de		; load DE with table data (EG. #3E01)
    DB $32,$C0,$50 ; $325B | reference: ld      (#50c0),a	; kick the dog
    DB $C1 ; $325E | reference: pop     bc		; load BC with next value from table.   (EG #103D)
    DB $3E,$3C ; $325F | reference: ld      a,#3c		; A := #3C (graphic for upper right)
    DB $77 ; $3261 | reference: ld      (hl),a		; write to screen
    DB $23 ; $3262 | reference: inc     hl		; next screen address
    DB $72 ; $3263 | reference: ld      (hl),d		; write to screen (#3E = graphic for lower right)
    DB $23 ; $3264 | reference: inc     hl		; next screen address
    DB $10,$F8 ; $3265 | reference: djnz    #325f           ; loop until done
    DB $3B ; $3267 | reference: dec     sp
    DB $3B ; $3268 | reference: dec     sp		; next table data
    DB $C1 ; $3269 | reference: pop     bc		; load BC with next value from table
    DB $71 ; $326A | reference: ld      (hl),c		; write upper left graphic to screen
    DB $23 ; $326B | reference: inc     hl		; next screen address
    DB $3E,$3F ; $326C | reference: ld      a,#3f		; load A with lower left graphic
    DB $77 ; $326E | reference: ld      (hl),a		; write to screen
    DB $23 ; $326F | reference: inc     hl		; next address
    DB $10,$F8 ; $3270 | reference: djnz    #326a           ; loop until done
    DB $3B ; $3272 | reference: dec     sp
    DB $3B ; $3273 | reference: dec     sp		; next table address
    DB $1D ; $3274 | reference: dec     e		; decrease E, are we done ?
    DB $C2,$5B,$32 ; $3275 | reference: jp      nz,#325b	; no, loop again
    DB $F1 ; $3278 | reference: pop     af		; restore AF
    DB $D9 ; $3279 | reference: exx			; exchange register pairs BC, DE, and HL with alternates
    DB $10,$DC ; $327A | reference: djnz    #3258           ; loop until done
    DB $31,$C0,$4F ; $327C | reference: ld      sp,#4fc0	; set stack pointer to #4FC0
    DB $06,$08 ; $327F | reference: ld      b,#08		; For B = 1 to 8
    DB $CD,$ED,$32 ; $3281 | reference: call    #32ed		; call the delay routine
    DB $10,$FB ; $3284 | reference: djnz    #3281           ; Next B
    DB $32,$C0,$50 ; $3286 | reference: ld      (#50c0),a	; kick the dog
    DB $3A,$40,$50 ; $3289 | reference: ld      a,(#5040)	; load A with IN1
    DB $E6,$10 ; $328C | reference: and     #10		; is the service switch off?
    DB $28,$F6 ; $328E | reference: jr      z,#3286         ; no, loop until test switch is off
    DB $3A,$40,$50 ; $3290 | reference: ld      a,(#5040)	; load A with IN1
    DB $E6,$60 ; $3293 | reference: and     #60		; apply bitmask 0110 0000.  are player 1 and 2 buttons being pressed ?
    DB $C2,$4B,$23 ; $3295 | reference: jp      nz,#234b	; no, jump to main program start
    DB $06,$08 ; $3298 | reference: ld      b,#08		; For B = 1 to 8
    DB $CD,$ED,$32 ; $329A | reference: call    #32ed		; call the delay routine
    DB $10,$FB ; $329D | reference: djnz    #329a           ; Next B
    DB $3A,$40,$50 ; $329F | reference: ld      a,(#5040)	; load A with IN1
    DB $E6,$10 ; $32A2 | reference: and     #10		; is the service mode switch set ?
    DB $C2,$4B,$23 ; $32A4 | reference: jp      nz,#234b	; no, jump to main program start
    DB $1E,$01 ; $32A7 | reference: ld      e,#01		; yes, load E with #01, used for checking direction below
    DB $06,$04 ; $32A9 | reference: ld      b,#04		; for B = 1 to 4
    DB $32,$C0,$50 ; $32AB | reference: ld      (#50c0),a	; kick the dog
    DB $CD,$ED,$32 ; $32AE | reference: call    #32ed		; call the delay routine
    DB $3A,$00,$50 ; $32B1 | reference: ld      a,(#5000)	; load A with IN0 (joystick)
    DB $A3 ; $32B4 | reference: and     e		; pushing on joystick in proper direction?
    DB $20,$F4 ; $32B5 | reference: jr      nz,#32ab        ; no, jump back
    DB $CD,$ED,$32 ; $32B7 | reference: call    #32ed		; yes, call the delay routine
    DB $32,$C0,$50 ; $32BA | reference: ld      (#50c0),a	; kick the dog
    DB $3A,$00,$50 ; $32BD | reference: ld      a,(#5000)	; load A with IN0 (joystick)
    DB $EE,$FF ; $32C0 | reference: xor     #ff		; joystick has no direction ?
    DB $20,$F3 ; $32C2 | reference: jr      nz,#32b7        ; no, loop again
    DB $10,$E5 ; $32C4 | reference: djnz    #32ab           ; Next B
    DB $CB,$03 ; $32C6 | reference: rlc     e		; rotate left E with carry E becomes 2, 4, 8, and finally 16 (#10 hex)
    DB $7B ; $32C8 | reference: ld      a,e		; load into A
    DB $FE,$10 ; $32C9 | reference: cp      #10		; result >= #10 ?
    DB $DA,$A9,$32 ; $32CB | reference: jp      c,#32a9		; no, loop and try again
    DB $21,$00,$40 ; $32CE | reference: ld      hl,#4000	; load HL with start of video RAM
    DB $06,$04 ; $32D1 | reference: ld      b,#04		; set counter to run 4 times
    DB $3E,$40 ; $32D3 | reference: ld      a,#40		; A := #40 (clear character)
    DB $77 ; $32D5 | reference: ld      (hl),a		; clear the video ram location
    DB $2C ; $32D6 | reference: inc     l		; next location
    DB $20,$FC ; $32D7 | reference: jr      nz,#32d5        ; loop until L is zero
    DB $24 ; $32D9 | reference: inc     h		; next H
    DB $10,$F7 ; $32DA | reference: djnz    #32d3           ; next B
    DB $CD,$F4,$3A ; $32DC | reference: call    #3af4		; draw the easter egg to the screen
    DB $32,$C0,$50 ; $32DF | reference: ld      (#50c0),a	; kick the dog
    DB $3A,$40,$50 ; $32E2 | reference: ld      a,(#5040)	; load A with IN1
    DB $E6,$10 ; $32E5 | reference: and     #10		; is the service switch on?
    DB $CA,$DF,$32 ; $32E7 | reference: jp      z,#32df		; yes, loop
    DB $C3,$4B,$23 ; $32EA | reference: jp      #234b		; no, jump to main program
    DB $32,$C0,$50 ; $32ED | reference: ld      (#50c0),a	; kick the dog
    DB $21,$00,$28 ; $32F0 | reference: ld      hl,#2800
    DB $2B ; $32F3 | reference: dec     hl
    DB $7C ; $32F4 | reference: ld      a,h
    DB $B5 ; $32F5 | reference: or      l
    DB $20,$FB ; $32F6 | reference: jr      nz,#32f3        ; (-5)
    DB $C9 ; $32F8 | reference: ret
    DB $30 ; $32F9 | reference: 31				; "10" for 10,000 pts
    DB $31 ; $32FA
    DB $35 ; $32FB | reference: 31				; "15" for 15,000 pts
    DB $31 ; $32FC
    DB $30 ; $32FD | reference: 32				; "20" for 20,000 pts
    DB $32 ; $32FE
    DB $00 ; $32FF | reference: ff				; move right
    DB $FF ; $3300
    DB $01 ; $3301 | reference: 00				; move down
    DB $00 ; $3302
    DB $00 ; $3303 | reference: 01				; move left
    DB $01 ; $3304
    DB $FF ; $3305 | reference: 00				; move up
    DB $00 ; $3306
    DB $00 ; $3307 | reference: ff				; move right
    DB $FF ; $3308
    DB $01 ; $3309 | reference: 00				; move down
    DB $00 ; $330A
    DB $00 ; $330B | reference: 01				; move left
    DB $01 ; $330C
    DB $FF ; $330D | reference: 00				; move up
    DB $00 ; $330E
    ASSERT $ == $330F
; Physical6J-only movement-table copy: active low330F data comes from U7.
; Read-only baseline audit: zero reads over40418 board/all-scene frames,
;66679 fruit frames and3271 service frames. Preserve U7, startup and vectors.
ACT6_INIT EQU $+$8000
    LD A,$80                  ; introduction owns retired scene RAM, no award yet.
    LD ($4FCE),A
    LD C,$0C
    CALL $361F                ; initialize native six-channel Chase clapper, skip song.
    LD HL,$3890               ; reviewed THE END text, native title position.
    CALL $94DE
    LD A,6
    LD ($42AC),A              ; native clapper's ACT numeral.
    LD A,$16
    LD ($46AC),A
    RET
ACT6_INTRO EQU $+$8000
    LD HL,($4F0C)             ; common lower-right clapper script857C.
    LD A,L
    CP $8B                    ; native F7 erases the title; keep THE END visible.
    JR NZ,ACT6_INTRO_TICK-$8000
    INC HL
    LD ($4F0C),HL
ACT6_INTRO_TICK EQU $+$8000
    CP $94
    JP Z,ACT6_TABLEAU
    CP $93                    ; all native clapper parts have now hidden themselves.
    JP Z,ACT6_CLEAR
    JP $34A3                  ; run all six original channels once, no reinitialize.
ACT6_TABLEAU EQU $+$8000
    CALL $2675
    LD A,$54
    LD ($4FCE),A
    LD HL,1280
    LD ($4F02),HL
    LD A,2
    CALL $21FA                ; start normal-paced Chase with the celebration.
    LD HL,$97E3
    LD DE,$4F50
    LD BC,12
    LDIR
    LD HL,$B626
    LD DE,$4D00
    LD C,10
    LDIR
    CALL $B69F
    LD HL,$3818
    JP $94DE
ACT6_CELEBRATE EQU $+$8000
    LD A,($4F02)
    AND $3F
    CP $20
    JR C,ACT6_HEIGHT-$8000
    XOR $3F                   ; symmetric0..31..0 repeated jump,64 native frames.
ACT6_HEIGHT EQU $+$8000
    LD B,A
    LD A,176
    SUB B
    LD ($4D08),A
    LD ($4DD2),A
    LD A,B
    RRCA
    RRCA
    RRCA
    AND 3
    LD ($4F04),A              ; tile children follow the same arc in8px steps.
    LD HL,$42D2               ; Junior's private five-row column,y160..199.
    LD DE,$1C1B
    LD C,$16
    CALL $389C
    LD A,($4F04)
    LD HL,$42B2
    LD DE,$1E1D
    LD C,9
    CALL $389C
 ; Baby alone: rise upright32 frames, spin at the top64, descend upright32.
 ; Adding20 aligns phase127 (ground/start of ascent) with the first frame
 ; after the twenty native bonus awards; no new RAM or shared clock changes.
    LD A,($4F02)
    ADD A,20
    AND $7F
    LD E,$27                  ; upright throughout ascent and descent.
    CP 32
    JR C,ACT6_BABY_MOVE-$8000
    CP 96
    JR C,ACT6_BABY_SPIN-$8000
    CPL                       ; phase127..96 -> ascending height0..3 rows.
ACT6_BABY_MOVE EQU $+$8000
    RRCA
    RRCA
    RRCA
    AND 3                     ; phase31..0 -> descending height3..0 rows.
    JR ACT6_BABY_DRAW-$8000
ACT6_BABY_SPIN EQU $+$8000
    RRCA
    RRCA
    RRCA
    AND 3
    LD HL,$38B4
    RST $10
    LD E,A                    ; eight quarter-turns at8 frames each: two spins.
    LD A,3                    ; fixed24px height until both spins finish upright.
ACT6_BABY_DRAW EQU $+$8000
    LD D,$40
    LD HL,$4252
    LD C,$18                  ; stock cyan/pink/yellow, shared with ActV Galaga.
    CALL $389C
ACT6_SCORE EQU $+$8000
    LD A,($4E09)
    OR A
    DB $11,$FD,$43 ; HSS generated physical pacman.6j+3DE; high-scores.asm.
    JR Z,ACT6_SCORE_COPY-$8000
    DB $1E,$EA ; HSS generated physical pacman.6j+3E3; high-scores.asm.
ACT6_SCORE_COPY EQU $+$8000
    DB $21,$7A,$42 ; HSS generated physical pacman.6j+3E5; high-scores.asm.
    DB $06,$08 ; HSS generated physical pacman.6j+3E8; high-scores.asm.
ACT6_SCORE_DIGIT EQU $+$8000
    LD A,(DE)
    CALL $B7BD
    DEC DE
    DJNZ ACT6_SCORE_DIGIT-$8000
    RET
ACT6_CLEAR EQU $+$8000
    INC HL
    LD ($4F0C),HL              ;8594 is a private one-frame cleared-screen marker.
    JP $2400                  ; split screen clear/setup to stay below a60Hz IRQ.
    ASSERT $ <= $3400
    DB $2B,$0E,$3C,$C3,$DC,$B8,$00 ; HSS generated physical pacman.6j+3F9; high-scores.asm.
    ASSERT $ == $3400
; Physical6J high mirror only. Enabled low3400..36A4 stays native U7.
; Original diagnostic text pointers36A5 and all startup/sound data stay exact.
; Canonical Ghidra and12300-frame baseline boot/attract/game/service audit
; found no reads of this block as B400..B6A4 or disabled low3400..36A4.
HELP_ANIMATE EQU $+$8000
    LD A,($4F07)
    OR A
    RET Z
    LD A,($4F06)
    INC A
    LD ($4F06),A
    AND $10
    LD A,$20
    JR Z,HELP_EYES_STORE
    LD A,$39                   ; existing source-built closed-eyes ghost sprite.
HELP_EYES_STORE:
    LD ($4C02),A               ; shadow only; no ghost AI/timer/direction state.
    RET
    ASSERT $ == $3418
ACT6_RETIRE EQU $+$8000
    JP $38BC                  ; finale-only clear/hide/redraw; returns A=0 for lives.
    DB $3E,$3B,$C9,$00,$00 ; HSS generated physical pacman.6j+41B; high-scores.asm.
    ASSERT $ == $3420
    DS $3420-$,$00
HELP_VISUAL EQU $+$8000
    OR A
    RET Z
    DEC A
    JR Z,HELP_SPEED_METER
    DEC A
    JR Z,HELP_ENERGY_METER
    DEC A
    JR Z,HELP_EYE_EXAMPLE
    DEC A
    JR Z,HELP_FRUIT_STRIP
; Four marked fruits in a2x2 grid; preserve each native palette.
    LD IX,HELP_RISKS
    LD B,4
    CALL HELP_ICON_TABLE
    LD A,$09
    LD ($473A),A               ; stock red/yellow; six question pixels are yellow.
    RET
HELP_SPEED_METER:
    LD HL,$436B                ; tile x16,y104; artwork shifted3px to align visible edges.
    LD DE,HELP_SPEED_GLYPHS
    JR HELP_METER
HELP_ENERGY_METER:
    LD HL,$436E                ; x16,y128. Gameplay8/16 energy bar.
    LD DE,HELP_ENERGY_GLYPHS
HELP_METER:
    LD B,3
HELP_METER_CELL:
    LD A,(DE)
    LD (HL),A
    INC DE
    LD A,(DE)
    SET 2,H
    LD (HL),A
    RES 2,H
    INC DE
    PUSH DE
    LD DE,-32
    ADD HL,DE
    POP DE
    DJNZ HELP_METER_CELL
    RET
HELP_EYE_EXAMPLE:
    LD HL,$D798                ; x16,y160, using original actor coordinate mapping.
    LD ($4D00),HL
    LD A,1
    LD ($4C03),A
    LD ($4F07),A
    RET
HELP_FRUIT_STRIP:
    LD IX,HELP_FRUITS
    LD B,8
    CALL HELP_ICON_TABLE
    LD IX,HELP_SCORES
    LD B,8
HELP_SCORE_ITEM:
    PUSH BC
    LD L,(IX+0)
    LD H,(IX+1)
    LD A,(IX+2)
    LD (HL),A                  ; top right
    PUSH HL
    LD DE,32
    ADD HL,DE
    LD A,(IX+3)
    LD (HL),A                  ; top left
    INC HL
    LD A,(IX+5)
    LD (HL),A                  ; bottom left
    POP HL
    INC HL
    LD A,(IX+4)
    LD (HL),A                  ; bottom right
    DEC HL
    SET 2,H
    LD A,1
    CALL $2B80
    LD DE,6
    ADD IX,DE
    POP BC
    DJNZ HELP_SCORE_ITEM
    RET
HELP_ICON_TABLE EQU $+$8000
HELP_ICON_TABLE_LOOP:
    PUSH BC
    LD L,(IX+0)
    LD H,(IX+1)
    LD A,(IX+2)
    LD C,(IX+3)
    CALL HELP_ICON
    LD DE,4
    ADD IX,DE
    POP BC
    DJNZ HELP_ICON_TABLE_LOOP
    RET
HELP_ICON EQU $+$8000
    PUSH BC
    CALL $80F0
; Wrapped HUD order differs from the regular playfield. Swap middle quadrants.
    PUSH HL
    INC HL
    LD A,(HL)
    LD DE,31
    ADD HL,DE
    LD D,(HL)
    LD (HL),A
    POP HL
    INC HL
    LD (HL),D
    DEC HL
    SET 2,H
    POP BC
    LD A,C
    CALL $2B80
    RES 2,H
    RET
HELP_SPEED_GLYPHS EQU $+$8000
    DB $74,$01,$75,$01,$76,$01
HELP_ENERGY_GLYPHS EQU $+$8000
    DB $24,$05,$15,$05,$15,$19
HELP_FRUITS EQU $+$8000
    DW $4344
    DB $90,$14
    DW $42E4
    DB $94,$0F
    DW $4284
    DB $98,$15
    DW $4224
    DB $9C,$07
    DW $41C4
    DB $A0,$14
    DW $4164
    DB $A4,$17
    DW $4104
    DB $A8,$16
    DW $40A4
    DB $78,$09
HELP_RISKS EQU $+$8000
    DW $4377                   ; fruit explanation lowered16px, retaining its2x2 spacing.
    DB $7C,$14
    DW $4317
    DB $7D,$17
    DW $437A
    DB $7E,$16
    DW $431A
    DB $7F,$09
HELP_SCORES EQU $+$8000
    DW $4347
    DB $60,$61,$62,$63
    DW $42E7
    DB $60,$64,$62,$63
    DW $4287
    DB $60,$65,$62,$63
    DW $4227
    DB $60,$66,$62,$63
    DW $41C7
    DB $67,$68,$69,$6A
    DW $4167
    DB $6B,$6C,$6D,$70
    DW $4107
    DB $6B,$71,$6D,$70
    DW $40A7
    DB $6B,$72,$73,$70
    ASSERT $ <= $3580
    ASSERT $ <= $354E
    DS $354E-$,$00
; Retain B54E's formatter ABI and its original bounded-subtraction algorithm.
; The body now uses HIGH BB08's audited inactive physical6J history copy;
; enabled low3B08 is independent U7. This frees help text space without five
; extra per-clear binary divisions. No score/timer/RAM contract changes.
BONUS_DECIMAL EQU $+$8000
    JP BONUS_DECIMAL_BODY
BONUS_DIVISORS EQU $+$8000
    DW 10000,1000,100,10,1
    DS $355E-$,$00
    ASSERT $ == $355E
; Draw-only native2C62 records: tag,offset,text,2F,uniform color. The sheet
; clears as a whole; unused per-record erase tails are omitted. Native2C62
; returns HL at the high-bit color byte, so the controller advances once.
    DB $04
    DW $02A2
    DB "FRUIT@POINTS",$2F,$87
    DB $01
    DW $02CB
    DB "GHOST@SPEED",$2F,$8F
    DB $02
    DW $02CE
    DB "ENERGIZER@STRENGTH",$2F,$8F
    DB $03
    DW $02D2
    DB "GHOSTS@FACE@BLINKING",$2F,$8F
    DB $00
    DW $02D4
    DB "ABOUT@TO@TURN@AROUND",$2F,$8F
    DB $05
    DW $02D8                   ; y208: leave room after the two eye-warning lines.
    DB "GETTING@ENERGIZERS",$2F,$8F
    DB $00
    DW $02DA                   ; y224.
    DB "DECREASES@BONUS",$2F,$8F
    DB $00
    DW $02DD                   ; y248: time-bonus block lowered one tile row.
    DB "TIME@BONUS@FOR",$2F,$87
    DB $00
    DW $037E                   ; y256, ending above the native credit/HUD area.
    DB "COMPLETING@LEVELS@FAST",$2F,$8F
    DB $FF
    ASSERT $ <= $3626
    DB $4E,$4F,$00,$00 ; HSS generated physical pacman.6j+622; high-scores.asm.
    ASSERT $ == $3626
ACT6_ACTOR_POSITIONS EQU $+$8000
    DB 104,184,104,152,104,120,104,88,176,120
    ASSERT $ == $3630
    DS $3630-$,$00
; Enabled text-table33 at370B selects this physical6J high-mirror record.
; The native ten-cell3D95 record cannot fit MS. PAC-MAN with its space.
; Keep its original yellow89, x80/y128 and draw/clear terminators intact.
STARRING_MS_PAC_MAN EQU $+$8000
    DW $026E
    DB "MS%@PAC;MAN",$2F,$89,$2F,$80 ; native25='.',40=space,3B='-'.
    ASSERT $ == $3641
; High mirror only, within the earlier auditedB400..B6A4 allocation.
HUD_CENTER_SPEED_CAP EQU $+$8000
    INC L                      ; shared speed renderer left400E; cap is400F.
    LD A,(HL)
    CP $2B                     ; centered2px partial already has a five-column cap.
    JR Z,HUD_SPEED_CAP_DONE
    LD A,$11
    CALL $21F7                 ; preserve the last bar cell's selected palette.
HUD_SPEED_CAP_DONE:
    JP $228A
    DS $3650-$,$00
HUD_CENTER_CELL EQU $+$8000
    PUSH AF
    PUSH BC
    PUSH DE
    LD C,A                     ; original glyph; B retains the input palette.
    LD B,E
    LD DE,HUD_CENTER_MAP
HUD_CENTER_LOOKUP:
    LD A,(DE)
    CP $FF
    JR Z,HUD_CENTER_FALLBACK    ; bounded seven-entry map, no RAM or I/O.
    CP C
    JR Z,HUD_CENTER_FOUND
    INC DE
    INC DE
    INC DE
    JR HUD_CENTER_LOOKUP
HUD_CENTER_FALLBACK:
    POP DE
    POP BC
    POP AF
HUD_NATIVE_FONT_CELL EQU $+$8000
    LD (HL),A                  ; direct font writer; stage avoids the seven-glyph lookup.
    SET 2,H
    LD (HL),E
    RES 2,H
    DEC L
    RET
HUD_CENTER_FOUND:
    INC DE
    LD A,(DE)
    LD (HL),A                  ; upper tile: blank4 rows, original first4 rows.
    SET 2,H
    LD (HL),B
    RES 2,H
    INC DE
    LD A,(DE)
    SET 5,L                    ; lower wrapped HUD row, offset+20.
    LD (HL),A                  ; original last4 rows, blank4 rows.
    SET 2,H
    LD (HL),B
    RES 2,H
    RES 5,L
    POP DE
    POP BC
    POP AF
    DEC L                      ; preserve AF/BC/DE and original horizontal advance.
    RET
HUD_CENTER_MAP EQU $+$8000
    DB $15,$28,$8C,$1F,$29,$8D,$24,$2A,$8E,$2F,$2B,$AC
    DB $77,$2C,$AD,$8F,$2D,$AE,$11,$2E,$AF,$FF
    ASSERT $ <= $36A5
    ASSERT $ == $369F
ACT6_PACMAN_POSITION EQU $+$8000
    LD HL,$60B0                ; sixth native slot; Ms.Pac-Man uses the fifth.
    JP $367B                   ; native LD(4DD2),HL/RET, no new I/O or sprite slot.
    ASSERT $ == $36A5
    DS $36A5-$,$00
    ASSERT $ == $36A5
    DB $13,$37 ; $36A5 | reference: ; #3713	; 00        HIGH SCORE
    DB $23,$37 ; $36A7 | reference: ; #3723	; 01        CREDIT
    DB $32,$37 ; $36A9 | reference: ; #3732	; 02        FREE PLAY
    DB $41,$37 ; $36AB | reference: ; #3741	; 03        PLAYER ONE
    DB $5A,$37 ; $36AD | reference: ; #375A	; 04        PLAYER TWO
    DB $6A,$37 ; $36AF | reference: ; #376A	; 05        GAME  OVER
    DB $7A,$37 ; $36B1 | reference: ; #377A	; 06        READY!
    DB $86,$37 ; $36B3 | reference: ; #3786	; 07        PUSH START BUTTON
    DB $9D,$37 ; $36B5 | reference: ; #379D	; 08        1 PLAYER ONLY
    DB $B1,$37 ; $36B7 | reference: ; #37B1	; 09        1 OR 2 PLAYERS
    DB $00,$3D ; $36B9
    DB $21,$3D ; $36BB
    DB $FD,$37 ; $36BD | reference: ; #37FD	; 0c        "MS PAC-MAN"
    DB $67,$3D ; $36BF | reference: ; #3D67	; 0d        BLINKY
    DB $E3,$3D ; $36C1 | reference: ; #3DE3	; 0e        WITH
    DB $86,$3D ; $36C3 | reference: ; #3d86	; 0f        PINKY
    DB $02,$3E ; $36C5 | reference: ; #3E02	; 10        STARRING
    DB $4C,$38 ; $36C7 | reference: ; #384C	; 11        . 10 Pts (pac-man only)
    DB $5A,$38 ; $36C9 | reference: ; #385A	; 12        o 50 Pts (pac-man only)
    DB $3C,$3D ; $36CB | reference: ; #3D3C	; 13        (C) MIDWAY MFG CO
    DB $57,$3D ; $36CD | reference: ; #3D57	; 14        MAD DOG
    DB $D3,$3D ; $36CF | reference: ; #3DD3	; 15        JUNIOR
    DB $76,$3D ; $36D1 | reference: ; #3D76	; 16        KILLER
    DB $F2,$3D ; $36D3 | reference: ; #3DF2	; 17        THE CHASE
    DB $01,$00 ; $36D5 | reference: ; #0001	; 18 	    - unused -
    DB $02,$00 ; $36D7 | reference: ; #0002	; 19	    - unused -
    DB $03,$00 ; $36D9 | reference: ; #0003	; 1a	    - unused -
    DB $BC,$38 ; $36DB | reference: ; #38BC	; 1b        100
    DB $C4,$38 ; $36DD | reference: ; #38C4	; 1c        SUPER PAC-MAN
    DB $CE,$38 ; $36DF | reference: ; #38CE	; 1d        MAN
    DB $D8,$38 ; $36E1 | reference: ; #38D8	; 1e        AN
    DB $E2,$38 ; $36E3 | reference: ; #38E2	; 1f        - ? -
    DB $EC,$38 ; $36E5 | reference: ; #3820	; 20        - ? -
    DB $F6,$38 ; $36E7 | reference: ; #38F6	; 21        - ? -
    DB $00,$39 ; $36E9 | reference: ; #3900	; 22        - ? -
    DB $0A,$39 ; $36EB | reference: ; #390A	; 23        MEMORY  OK
    DB $1A,$39 ; $36ED | reference: ; #391A	; 24        BAD    R M
    DB $6F,$39 ; $36EF | reference: ; #396F	; 25        FREE  PLAY
    DB $2A,$39 ; $36F1 | reference: ; #392A	; 26        1 COIN  1 CREDIT
    DB $58,$39 ; $36F3 | reference: ; #3958	; 27        1 COIN  2 CREDITS
    DB $41,$39 ; $36F5 | reference: ; #3941	; 28        2 COINS 1 CREDIT
    DB $4F ; $36F7
    DB $3E,$86,$39 ; $36F8
    DB $97,$39 ; $36FB | reference: ; #3997	; 2b        BONUS
    DB $B0,$39 ; $36FD | reference: ; #39B0	; 2c        TABLE
    DB $BD,$39 ; $36FF | reference: ; #39BD	; 2d        UPRIGHT
    DB $CA,$39 ; $3701 | reference: ; #39CA	; 2e        000		for test screen
    DB $A5,$3D ; $3703 | reference: ; #3DA5	; 2f        INKY
    DB $21,$3E ; $3705 | reference: ; #3E21	; 30        "        "
    DB $C4,$3D ; $3707
    DB $40,$3E ; $3709 | reference: ; #3E40	; 32        THEY MEET
    DB $95,$3D ; $370B | reference: ; #3D95	; 33        MS. PAC-MAN  (For "Starring" bit)
    DB $11,$3E ; $370D | reference: ; #3E11	; 34        MS. PAC-MEN	 (service mode screen)
    DB $B4,$3D ; $370F | reference: ; #3DB4	; 35        1980,1981
    DB $30,$3E ; $3711 | reference: ; #3E30	; 36        ACT III
    ASSERT $ == $3713
; Physical6J HIGH mirror B713-B7CA only; low enabled3713 remains native U7.
; Duplicated original text here had zero physical reads in recorded boot,
; attract,93-board/all-cutscene,fruit and service audits. Preserve36A5-3712.
; Native IRQ0192 calls06BE once/frame, BEFORE active updates08CD/08EB.
; RAM4FC3/4 and4FC5/6 are independent P1/P2 frame counts;4FC7 latches a
; natural clear;4FC8-CC formatting scratch,4FCD owns original Pac-Man effects.
; All are above the downward-growing4FC0 stack; no extra emulated memory.
    JP BONUS_TICK_BODY+$8000    ; B713 fixed cross-chip ABI.
    JP BONUS_CLEAR_BODY+$8000   ; B716
    JP BONUS_LATCH_BODY+$8000   ; B719
BONUS_TICK_BODY:
    PUSH AF
    PUSH HL
    LD A,($4E00)
    CP 3
    JR NZ,BONUS_TICK_DONE
    LD A,($4E04)
    CP 3
    JR NZ,BONUS_TICK_DONE
    LD HL,$4DA4
    LD A,(HL)
    INC HL
    OR (HL)                    ; ghost-eating pause OR death: neither counts.
    JR NZ,BONUS_TICK_DONE
    CALL $BEA6
    LD A,(HL)
    INC HL
    AND (HL)
    INC A
    JR Z,BONUS_TICK_DONE        ; saturate65535 frames; never wrap into a bonus.
    DEC HL
    INC (HL)
    JR NZ,BONUS_TICK_DONE
    INC HL
    INC (HL)
BONUS_TICK_DONE:
    POP HL
    POP AF
    LD A,($4E04)               ; exact original06BE instruction/flag contract.
    RET
BONUS_LATCH_BODY:
    LD HL,$4E04                ; original08E5 contract; next store selects0C.
    LD A,($4E00)
    CP 3
    RET NZ                     ; demo completion must never enable scoring/cues.
    LD ($4FC7),A               ; nonzero natural-clear ownership, real game only.
    RET
BONUS_CLEAR_BODY:
    LD HL,$4FC7
    LD A,(HL)
    OR A
    JP Z,$0042                 ; original task01/02 OR01/00, including black entry09EA.
    PUSH BC                    ; never change the caller's flash parameter.
    LD (HL),0                  ; retire ownership BEFORE score/sound calls.
    CALL $BEA6
    LD E,(HL)
    INC HL
    LD D,(HL)
    PUSH DE                    ; frozen frames for the elapsed-time readout.
    CALL $B8BB                 ; rounded award points (multiples of10).
    LD A,H
    OR L
    LD A,2                     ; original Pac-Man dot sweep, repeated THREE times by BB8D.
    JR NZ,BONUS_CUE_SELECTED
    LD A,$10                   ; zero points: original Pac-Man death effect.
BONUS_CUE_SELECTED:
    LD ($4FCD),A               ; keep selected cue until sound startup below.
    CALL BONUS_DECIMAL
    LD E,2
    CALL $051F
; The7500 maximum fits four native BCD digits. Reuse the obsolete10000
; fallback's14 bytes for a shared final-scene gate; leave award/continuation fixed.
    LD HL,$4FC9
    CALL BONUS_PACK_PAIR+$8000
    LD D,A
    CALL BONUS_PACK_PAIR+$8000
    LD E,A
    JR BONUS_AWARD             ; this island is not part of the clearing award.
ACT6_FINAL_GATE EQU $+$8000
    LD A,($4E13)
    CP 53
    JP NZ,$0A6F                ; every other late board keeps the native no-scene tail.
    JP $B30F                   ; board54: natural clear OR rack skip, like earlier acts.
    DB 0                       ; retain BONUS_AWARD and every downstream address.
BONUS_AWARD:
    CALL $2A65                 ; native points/life award AND its priority extra-life jingle.
    POP HL
    LD C,60
    CALL BONUS_DIVIDE
    CALL BONUS_DECIMAL
    LD E,0
    CALL $051F
    CALL $B8FF                 ; extra-life bit0 wins; otherwise return our Pac-Man cue.
    LD ($4EBC),A               ; original tables selected only for this owned cue.
    POP BC
    JP $0042                   ; same queue path after a natural first-flash award.
BONUS_PACK_PAIR:
    LD A,(HL)
    RLCA
    RLCA
    RLCA
    RLCA
    INC HL
    OR (HL)
    INC HL
    RET
    ASSERT $ <= $37BD
    DS $37BD-$,$00
BONUS_DRAW_CELL EQU $+$8000
    LD (HL),A
    SET 2,H
    LD (HL),$0F
    RES 2,H
    PUSH DE
    LD DE,-32
    ADD HL,DE
    POP DE
    RET
    ASSERT $ <= $37CB
    DS $37CB-$,$00
; BEGIN GENERATED HYBRID 37CB
HYBRID_PAIR_TABLE EQU $BD00
HYBRID_DOT_VALUES EQU $87F8
HYBRID_MIRROR_TABLE EQU $BD7E
; Shared helpers execute ONLY through physical6J HIGH B7CB..B909.
; Enabled low37CB is separate U7 text. Native diagnostic390A remains intact.
; Fixed six-entry ABI; constants for packed data come from the source generator.
HYBRID_STAGE EQU $+$8000
    JP HYBRID_STAGE_BODY+$8000
HYBRID_GEOMETRY EQU $+$8000
    JP HYBRID_GEOMETRY_BODY+$8000
HYBRID_WALL EQU $+$8000
    JP HYBRID_WALL_BODY+$8000
HYBRID_DOT EQU $+$8000
    JP HYBRID_DOT_BODY+$8000
HYBRID_MIRROR EQU $+$8000
    JP HYBRID_MIRROR_BODY+$8000
HYBRID_BEGIN_BOARD EQU $+$8000
    JP HYBRID_BEGIN_BOARD_BODY+$8000
; Board byte remains authoritative; modulo18 changes only presentation.
HYBRID_STAGE_BODY:
    LD A,($4E13)
; Bounded binary reduction: at most four subtractions even on board256.
; Sprite/collision callers use this frequently; avoid a level-dependent loop.
    CP 144
    JR C,HYBRID_STAGE_72
    SUB 144
HYBRID_STAGE_72:
    CP 72
    JR C,HYBRID_STAGE_36
    SUB 72
HYBRID_STAGE_36:
    CP 36
    JR C,HYBRID_STAGE_18
    SUB 36
HYBRID_STAGE_18:
    CP 18
    RET C
    SUB 18
    RET
; Nine upright stages, then the same nine rotated: Ms1/2/3/4,Pac,mix1/2/3/4.
; Geometry IDs retain their existing data order: Ms0..3,mix4..7,Pac8.
; Preserve BC/DE/HL for selector94BD and all sprite/collision callers.
HYBRID_GEOMETRY_BODY:
    CALL HYBRID_STAGE
    CP 9
    JR C,HYBRID_GEOMETRY_HALF
    SUB 9
HYBRID_GEOMETRY_HALF:
    CP 4
    RET C                      ; native Ms. mazes0..3.
    JR Z,HYBRID_CLASSIC         ; fifth presentation uses classic geometry8.
    DEC A                      ; presentations5..8 become mixtures4..7.
    RET
HYBRID_CLASSIC:
    LD A,8
    RET
; Compressed wall tokens41..7F expand through a63-pair ROM dictionary.
; Maximum dictionary depth THREE: bounded stack; no decompression RAM.
; BC is the outer stream, HL logical tile; preserve BC across recursive pairs.
HYBRID_WALL_BODY:
    CP $41
    JR C,HYBRID_WALL_SKIP
    CP $80
    JR NC,HYBRID_WALL_TILE
    PUSH BC
    PUSH HL
    SUB $41
    ADD A,A
    LD HL,HYBRID_PAIR_TABLE
    RST $10
    LD C,A
    INC HL
    LD B,(HL)
    POP HL
    PUSH BC
    CALL HYBRID_WALL
    POP AF                     ; second token was saved in B, now A.
    CALL HYBRID_WALL
    POP BC
    RET
HYBRID_WALL_SKIP:
    LD E,A
    LD D,0
    ADD HL,DE
    DEC HL
    RET
HYBRID_WALL_TILE:
    INC HL
    CALL $0F48
    PUSH AF
    PUSH HL
    LD DE,$83E0
    LD A,L
    AND $1F
    ADD A,A
    LD H,0
    LD L,A
    ADD HL,DE
    POP DE
    AND A
    SBC HL,DE
    POP AF
    CALL HYBRID_MIRROR
    CALL $0F48
    EX DE,HL
    RET
HYBRID_MIRROR_BODY:
    PUSH HL
    SUB $C0
    LD HL,HYBRID_MIRROR_TABLE
    RST $10
    POP HL
    RET
; IY is aBIT pointer: ((CPU address-8000)*8)+phase. Packed dot streams
; remain entirely within U6; reconstitute8000+IY/8. Consume exactly240
; offsets in the existing30-byte bitmap loops, including trailing zeroes.
; Return E=offset, preserve AF/BC/HL and D; no persistent RAM allocation.
HYBRID_DOT_BODY:
    PUSH AF
    PUSH BC
    PUSH HL
    PUSH DE
    LD B,3
    CALL HYBRID_BIT_WINDOW+$8000
    RLCA
    RLCA
    RLCA
    AND 7
    CP 7
    JR Z,HYBRID_DOT_LITERAL
    LD HL,HYBRID_DOT_VALUES
    RST $10
    JR HYBRID_DOT_DONE
HYBRID_DOT_LITERAL:
    LD B,8
    CALL HYBRID_BIT_WINDOW+$8000
HYBRID_DOT_DONE:
    POP DE
    LD E,A
    POP HL
    POP BC
    POP AF
    RET
; Return eight bits at the current bit cursor; advance by B(3 or8).
; One sentinel byte per stream makes the two-byte read valid at its tail.
HYBRID_BIT_WINDOW:
    PUSH IY
    POP HL
    LD A,L
    AND 7
    LD C,A
    SRL H
    RR L
    SRL H
    RR L
    SRL H
    RR L
    SET 7,H
    LD D,(HL)
    INC HL
    LD E,(HL)
HYBRID_BITS_ADVANCE:
    INC IY
    DJNZ HYBRID_BITS_ADVANCE
    LD A,C
    OR A
    JR Z,HYBRID_BITS_READY
HYBRID_BITS_SHIFT:
    SLA E
    RL D
    DEC C
    JR NZ,HYBRID_BITS_SHIFT
HYBRID_BITS_READY:
    LD A,D
    RET

; 0988 queues maze clear/color/walls/dots BEFORE actor reset253D.
; Retire the completed scene before ANY queued drawing: otherwise board6/14/18
; draws an upright maze under stale4F00=1, then rotates actors after253D.
; Preserve the original first RST28/task00,param01 and every caller register.
HYBRID_BEGIN_BOARD_BODY:
    PUSH AF
    LD A,($4E00)
    CP 3
    JR NZ,HYBRID_BEGIN_ENQUEUE
    LD A,($4E04)
    CP $23                     ; entry state;0988 increments to24 after enqueue.
    JR NZ,HYBRID_BEGIN_ENQUEUE
    XOR A
    LD ($4F00),A
HYBRID_BEGIN_ENQUEUE:
    JP BOARD_CLEAR_CREDIT+$8000 ; blank the credit digit before any saved-maze redraw.
    ASSERT $ <= $38BB
    DS $38BB-$,$00
; END GENERATED HYBRID 37CB
; DE elapsed frames. Whole-second100-point steps:
; points=100*max(75-floor(DE/60),0). Uses the displayed whole seconds.
; Divide remaining frames upward by60, equivalent to flooring elapsed time.
; No table interpolation, score-scale change, or floating-point arithmetic.
BONUS_CALCULATE EQU $+$8000
    LD HL,4500
    OR A
    SBC HL,DE
    JR NC,BONUS_POSITIVE
    LD HL,0
    RET
BONUS_POSITIVE:
    LD DE,59                   ; ceil(remaining/60): partial seconds cost nothing.
    ADD HL,DE
    LD C,60
    CALL BONUS_DIVIDE
    LD D,H
    LD E,L
    ADD HL,HL                  ;2x
    ADD HL,DE                  ;3x
    ADD HL,HL                  ;6x
    ADD HL,HL                  ;12x
    ADD HL,HL                  ;24x
    ADD HL,DE                  ;25x
    ADD HL,HL                  ;50x
    ADD HL,HL                  ;100x: every award ends in00.
    RET
    ASSERT $ <= $38DC
    DS $38DC-$,0               ; preserve the shared elapsed-time divide ABI.
; Unsigned16/8: HL quotient, A remainder. C<=60, so remainder doubling
; cannot overflow A. Exactly16 iterations on every call; B/flags clobbered.
BONUS_DIVIDE EQU $+$8000
    LD B,16
    XOR A
BONUS_DIVIDE_BIT:
    ADD HL,HL
    RLA
    CP C
    JR C,BONUS_DIVIDE_NEXT
    SUB C
    INC L
BONUS_DIVIDE_NEXT:
    DJNZ BONUS_DIVIDE_BIT
    RET
    ASSERT $ == $38E9
;2D2E calls here for the channel3 table only. Preserve ordinary Ms. Pac-Man
; gameplay effects. Original Pac-Man definitions remain in physical6J BB80;
; use those only until our one-shot cue's request mask has drained naturally.
BONUS_SOUND_TABLE EQU $+$8000
    LD HL,$3B80
    LD A,($4FCD)
    OR A
    RET Z
    LD A,($4EBC)
    OR A
    JR Z,BONUS_SOUND_FINISHED
    LD HL,$BB80
    RET
BONUS_SOUND_FINISHED:
    LD ($4FCD),A
    RET
    ASSERT $ == $38FF
; Called only when publishing a clearing cue, after native scoring. Keep
; channel1's extra-life request and give it priority: return0 instead of a
; competing dot/death request. Otherwise return the selected Pac-Man mask.
; A suppressed cue's owner is retired by the next B8E9 selector tick.
BONUS_CUE_PRIORITY EQU $+$8000
    LD A,($4E9C)
    AND 1
    DEC A
    RET Z
    LD A,($4FCD)
    RET
    ASSERT $ <= $390A
    DS $390A-$,$00
    DB $04,$03,$4D,$45,$4D,$4F,$52,$59,$40
    DB $40,$4F,$4B,$2F,$8F,$2F,$80,$04,$03,$42,$41,$44,$40,$40,$40,$40 ; $3913
    DB $52,$40,$4D,$2F,$8F,$2F,$80 ; preserve physical3923-3929 failure text.
    ASSERT $ == $392A
; HIGH B92A-B9D1 only: read-audited unused physical6J diagnostic-text copies.
; LOW392A is independent U7 and stays exact. Preserve390A-3929 failure text.
; RAM4FCF=count10..0,4FD0=60Hz divider,4FD1=previous start bits, above stack.
CONTINUE_INIT:
    CALL $2675
    CALL $2400
    CALL $0500                ; show credits in place of the gameplay HUD.
    LD A,($4E09)
    ADD A,3
    LD B,A
    CALL $2C5E
    LD B,5
    CALL $2C5E
    DB $CD,$00,$17 ; HSS generated physical pacman.6j+941; high-scores.asm.
    LD A,($5040)
    AND $60
    LD ($4FD1),A
    LD HL,$3C0A
    LD ($4FCF),HL
    LD A,10
    DB $C3,$4F,$BA ; HSS generated physical pacman.6j+954; high-scores.asm.
CONTINUE_TICK:
    LD A,($4FD0)
    OR A
    JP Z,CONTINUE_INIT+$8000   ; one-time screen work gets its own video frame.
    CALL $2BA1                ; credit display follows accepted coins.
    LD A,($4FCF)
    DB $CD,$4F,$BA ; HSS generated physical pacman.6j+964; high-scores.asm.
    LD A,($5040)
    AND $60
    LD B,A
    LD HL,$4FD1
    CPL
    AND (HL)
    LD (HL),B
    LD C,A
    LD A,($4E09)
    OR A
    LD A,C
    JR Z,CONTINUE_P1
    RRCA
CONTINUE_P1:
    AND $20
    JR Z,CONTINUE_CLOCK
    DB $CD,$4F,$3E ; HSS generated physical pacman.6j+980; high-scores.asm.
    OR A
    JR Z,CONTINUE_ACCEPT
    LD A,($4E6E)
    OR A
    JR Z,CONTINUE_CLOCK
    ADD A,$99
    DAA
    LD ($4E6E),A
CONTINUE_ACCEPT:
    XOR A
    CALL CONTINUE_RESET_SCORE+$8000
    LD A,($4E6F)
    LD ($4E14),A
    DEC A
    LD ($4E15),A
    LD A,9
    LD ($4E04),A
    RET
CONTINUE_CLOCK:
    LD HL,$4FD0
    DEC (HL)
    RET NZ
    LD (HL),60
    DEC HL
    DEC (HL)
    RET NZ
    JP $092B
    ASSERT $ <= $39B3
    DB $59,$45,$53,$00 ; HSS generated physical pacman.6j+9B3; high-scores.asm.
CONTINUE_RESET_SCORE:
; Accepted matching Start only. Keep the opponent, high score and per-player
; extra-life flag (fourth byte) intact. Native2B0B selects4E80 or4E84.
    DB $32,$CF,$4F ; HSS generated physical pacman.6j+9B7; high-scores.asm.
    DB $CD,$40,$BB ; HSS generated physical pacman.6j+9BA; high-scores.asm.
    DB $CD ; HSS generated physical pacman.6j+9BD; high-scores.asm.
    DB $0B ; HSS generated physical pacman.6j+9BE; high-scores.asm.
    DB $2B ; HSS generated physical pacman.6j+9BF; high-scores.asm.
    DB $AF ; HSS generated physical pacman.6j+9C0; high-scores.asm.
    DB $06 ; HSS generated physical pacman.6j+9C1; high-scores.asm.
    DB $04 ; HSS generated physical pacman.6j+9C2; high-scores.asm.
    DB $CF ; HSS generated physical pacman.6j+9C3; high-scores.asm.
    DB $C3,$EC,$2A ; HSS generated physical pacman.6j+9C4; high-scores.asm.
BOARD_CLEAR_CREDIT:
; Native2BC9 puts the credit ones digit at4033, in the gap left of lives.
; Neither the saved-maze clear nor gameplay meters overwrite that cell.
; Called by HYBRID_BEGIN_ENQUEUE for accepts AND timeout/player handoffs.
; Keep every caller register and the original task00/01 queue operation.
    LD A,$40
    LD ($4033),A
    POP AF                    ; restore HYBRID_BEGIN_BOARD_BODY's saved AF.
    RST $28
    DB $00,$01
    RET
    ASSERT $ <= $39D2
    DS $39D2-$,0
; BEGIN GENERATED HYBRID 39D2
    DB $7C,$67,$D4,$47,$54,$4A,$77,$54,$FC,$67,$6A,$D4,$71,$4B,$54,$4A
    DB $77,$54,$7D,$4B,$50,$E7,$D2,$48,$78,$44,$48,$E7,$6A,$48,$63,$4B
    DB $41,$15,$5A,$C0,$C0,$4E,$4B,$56,$51,$63,$50,$50,$5A,$C0,$C0,$4E
    DB $4B,$62,$72,$6D,$45,$68,$57,$5F,$09,$45,$65,$69,$7E,$51,$79,$45
    DB $56,$5B,$56,$55,$64,$FB,$58,$7A,$4D,$62,$59,$4D,$6D,$5F,$05,$5A
    DB $E4,$0B,$53,$53,$4B,$50,$7A,$50,$74,$75,$66,$66,$4B,$45,$7B,$45
    DB $5E,$4D,$6E,$45,$4B,$7F,$45,$F0,$4A,$71,$65,$4B,$56,$E8,$5B,$CE
    DB $60,$6F,$6F,$DC,$00,$02,$40,$55,$7F,$55,$15,$50,$05
; END GENERATED HYBRID 39D2
    ASSERT $ == $3A4F
; HIGH BA4F-BAE1 only: audited retired physical6J pellet-data copy. The live
; Easter egg uses independent U7 LOW3A4F. Preserve stack table3AE2-3AF3 and
; renderer3AF4-3B07. Both helpers avoid all decoder traps.
CONTINUE_SCREEN:
    DB $CD,$44,$2C,$21,$36,$42,$CD,$76,$3D,$1E,$0F,$01,$44,$3A,$3A,$6E,$4E,$B7,$28,$0C,$3A,$D0,$4F,$FE,$1F,$9F,$E6 ; HSS generated physical pacman.6j+A4F; high-scores.asm.
CONTINUE_DIGITS:
    DB $0F,$5F,$01,$9C,$3D,$21,$59,$41,$C3,$DC,$BB,$57,$2C,$7E,$CE,$00,$27,$77,$2D,$EB,$29,$C9 ; HSS generated physical pacman.6j+A6A; high-scores.asm.
CONTINUE_COIN:
    LD A,($4E00)
    CP 3
    JR NZ,CONTINUE_COIN_DONE
    LD A,($4E04)
    CP 5
    JR NZ,CONTINUE_COIN_DONE
    LD A,($4FCF)
    OR A
    JR Z,CONTINUE_COIN_DONE
    PUSH HL
    LD HL,$3C0A
    LD ($4FCF),HL
    POP HL
CONTINUE_COIN_DONE:
    LD A,($4E6B)
    RET
    ASSERT $ == $3AA0
    DB $3A,$00,$4E,$FE,$03,$C2,$40,$09,$3A,$D2,$4F,$B7,$C2,$E7,$37,$3A,$14,$4E,$B7,$C2,$40,$09,$CD,$B0,$BB,$DA,$40,$09,$C3,$B0,$BC,$3A,$09,$4E,$21,$72,$4E,$A6,$21,$00,$50,$C8,$2E,$40,$C9 ; HSS generated physical pacman.6j+AA0; high-scores.asm.
    ASSERT $ == $3ACD
; Called at0401 after native CREDIT/FREE PLAY drawing. Paid games return
; the original credit count. Free play returns zero until an active-low
; Start bit is pressed, keeping the enabled0413 Ms.Pac-Man attract dispatch.
; Reuse only previously empty HIGH6J padding; independent LOW U7 Easter-egg
; bytes remain intact. No new RAM, input latch, coin conversion or sound tick.
FREEPLAY_ATTRACT_GATE EQU $+$8000
    LD A,($4E6B)
    OR A
    JR NZ,FREEPLAY_PAID_CREDITS
    LD A,($5040)
    AND $60
    XOR $60
    RET Z
    JP $BC70
FREEPLAY_PAID_CREDITS:
    LD A,($4E6E)
    RET
    ASSERT $ <= $3AE2
    DS $3AE2-$,0
    DB $02 ; $3AE2 | reference: 40				; #4002
    DB $40 ; $3AE3
    DB $01 ; $3AE4 | reference: 3E				; #3E01
    DB $3E ; $3AE5
    DB $3D ; $3AE6 | reference: 10				; #103D
    DB $10 ; $3AE7
    DB $40 ; $3AE8 | reference: 40				; #4040
    DB $40 ; $3AE9
    DB $0E ; $3AEA | reference: 3D				; #3D0E
    DB $3D ; $3AEB
    DB $3E ; $3AEC | reference: 10				; #103E
    DB $10,$C2,$43 ; $3AED
    DB $01 ; $3AF0 | reference: 3E				; #3E01
    DB $3E ; $3AF1
    DB $3D ; $3AF2 | reference: 10				; #103D
    DB $10 ; $3AF3
    DB $21,$A2,$40 ; $3AF4 | reference: ld      hl,#40a2	; load HL with video ram start position
    DB $11,$4F,$3A ; $3AF7 | reference: ld      de,#3a4f	; load DE with pellet data start
    DB $36,$14 ; $3AFA | reference: ld      (hl),#14	; set the screen to pellet (#14)
    DB $1A ; $3AFC | reference: ld      a,(de)		; load A with table data
    DB $A7 ; $3AFD | reference: and     a		; are we done ?
    DB $C8 ; $3AFE | reference: ret     z		; yes, return
    DB $13 ; $3AFF | reference: inc     de		; else increase table pointer
    DB $85 ; $3B00 | reference: add     a,l		; add the value to screen position
    DB $6F ; $3B01 | reference: ld      l,a		; store result.  is the carry flag set ?
    DB $D2,$FA,$3A ; $3B02 | reference: jp      nc,#3afa	; no, loop again
    DB $24 ; $3B05 | reference: inc     h		; yes, increase H
    DB $18,$F2 ; $3B06 | reference: jr      #3afa           ; and loop again
    ASSERT $ == $3B08
; Unused physical6J history data only: enabled2BF4->8793->8033 bypasses it,
; and enabled low3B08 comes from U7. Earlier source-built read audits observed
; zero physical reads in37070 board/scene,66973 fruit,3271 service and74359
; control frames. Preserve the live Easter-egg routine through3B07 and all
; native sound definitions from3B30. The existing formatter's body is exact
; apart from its divisor-table address; at most ten subtracts per digit.
BONUS_DECIMAL_BODY EQU $+$8000
    PUSH IX
    LD IX,$4FC8
    LD DE,BONUS_DIVISORS
    LD B,5
BONUS_DECIMAL_PLACE:
    PUSH BC
    LD A,(DE)
    LD C,A
    INC DE
    LD A,(DE)
    LD B,A
    INC DE
    LD A,$FF
BONUS_DECIMAL_SUBTRACT:
    INC A
    OR A
    SBC HL,BC
    JR NC,BONUS_DECIMAL_SUBTRACT
    ADD HL,BC
    LD (IX+0),A
    INC IX
    POP BC
    DJNZ BONUS_DECIMAL_PLACE
    POP IX
    RET
    ASSERT $ <= $3B30
    DS $3B30-$,$00
    DB $CD ; HSS generated physical pacman.6j+B30; high-scores.asm.
    DB $A3,$39,$CD,$47,$BB,$AF,$32 ; HSS generated physical pacman.6j+B31; high-scores.asm.
    DB $D2 ; HSS generated physical pacman.6j+B38; high-scores.asm.
    DB $4F,$CD,$18,$B4,$C3,$40,$09 ; HSS generated physical pacman.6j+B39; high-scores.asm.
    DB $CD,$B0,$BB,$D8,$3E,$40,$CF,$AF ; HSS generated physical pacman.6j+B40; high-scores.asm.
    DB $32,$26,$4B,$21,$44,$4C,$E5,$11 ; HSS generated physical pacman.6j+B48; high-scores.asm.
    DB $00,$4B,$01,$23,$00,$ED,$B0,$E1 ; HSS generated physical pacman.6j+B50; high-scores.asm.
    DB $CD,$34,$3D,$32,$23,$4B,$21,$48 ; HSS generated physical pacman.6j+B58; high-scores.asm.
    DB $51,$22,$25,$4B,$C9,$3A,$D4,$4F ; HSS generated physical pacman.6j+B60; high-scores.asm.
    DB $B9 ; HSS generated physical pacman.6j+B68; high-scores.asm.
    DB $20,$0A,$3A,$D6,$4F,$E6,$10 ; HSS generated physical pacman.6j+B69; high-scores.asm.
    DB $20,$03,$3E,$40,$C9,$0A,$B7,$CA ; HSS generated physical pacman.6j+B70; high-scores.asm.
    DB $1B ; HSS generated physical pacman.6j+B78; high-scores.asm.
    DB $B4,$FE,$5B,$C0,$3E,$85,$C9 ; HSS generated physical pacman.6j+B79; high-scores.asm.
    DB $42,$18,$FD,$06,$00,$01,$0C,$00 ; $3B80
; HIGH BB88 is selected only for the owned clearing cue. Preserve the original
; Pac-Man dot waveform/frequency/sweep/volume; repeat count1->3 at BB8D gives
; three complete six-tick chomps. Enabled low3B88 remains native U7 gameplay.
    DB $42,$04,$03,$06,$00,$03,$0C,$00 ; $3B88
    DB $3A ; HSS generated physical pacman.6j+B90; high-scores.asm.
    DB $01,$4F,$3C,$CA,$C9,$3E,$3C ; HSS generated physical pacman.6j+B91; high-scores.asm.
    DB $CA,$B8,$16,$C3,$79,$04,$00,$00 ; HSS generated physical pacman.6j+B98; high-scores.asm.
    DB $41,$20,$FF,$86,$FE,$1C,$0F,$FF ; $3BA0
    DB $70,$00,$01,$0C,$00,$01,$08,$00 ; $3BA8
    DB $DD ; HSS generated physical pacman.6j+BB0; high-scores.asm.
    DB $21,$44,$4C,$0E,$05,$CD,$0B ; HSS generated physical pacman.6j+BB1; high-scores.asm.
    DB $2B ; HSS generated physical pacman.6j+BB8; high-scores.asm.
    DB $EB,$13,$13,$13,$DD,$E5,$E1,$23,$23,$23,$06,$04,$1A,$BE,$20 ; HSS generated physical pacman.6j+BB9; high-scores.asm.
    DB $04 ; HSS generated physical pacman.6j+BC8; high-scores.asm.
    DB $1B ; HSS generated physical pacman.6j+BC9; high-scores.asm.
    DB $2B ; HSS generated physical pacman.6j+BCA; high-scores.asm.
    DB $10 ; HSS generated physical pacman.6j+BCB; high-scores.asm.
    DB $F8 ; HSS generated physical pacman.6j+BCC; high-scores.asm.
    DB $38 ; HSS generated physical pacman.6j+BCD; high-scores.asm.
    DB $03 ; HSS generated physical pacman.6j+BCE; high-scores.asm.
    DB $C2 ; HSS generated physical pacman.6j+BCF; high-scores.asm.
    DB $90 ; HSS generated physical pacman.6j+BD0; high-scores.asm.
    DB $16 ; HSS generated physical pacman.6j+BD1; high-scores.asm.
    DB $11 ; HSS generated physical pacman.6j+BD2; high-scores.asm.
    DB $07 ; HSS generated physical pacman.6j+BD3; high-scores.asm.
    DB $00 ; HSS generated physical pacman.6j+BD4; high-scores.asm.
    DB $DD,$19,$0D,$20,$DC,$37,$C9,$0A,$03,$B7,$C8,$FE,$31,$20,$05 ; HSS generated physical pacman.6j+BD5; high-scores.asm.
    DB $3A ; HSS generated physical pacman.6j+BE4; high-scores.asm.
    DB $09,$4E,$C6,$31,$CD,$EE,$BB,$18,$EE,$77,$CB,$D4,$73,$CB ; HSS generated physical pacman.6j+BE5; high-scores.asm.
    DB $94 ; HSS generated physical pacman.6j+BF3; high-scores.asm.
    DB $C3,$C4,$B7,$CD,$5E,$2C,$11,$8B,$4E,$C3,$A7,$2A ; HSS generated physical pacman.6j+BF4; high-scores.asm.
    ASSERT $ == $3C00
; HIGH BC00 only. Physical6J3C00..3C4F is legacy Pac-Man music; enabled low
; 3C00 comes independently from U7. Native2CC1/2D44 uses LOW3BC8/CC/D0 song
; pointers, whose streams stay low; the clearing cue selects HIGH BB80
; effects only, never music. Four preceding read audits observed zero raw
; physical reads here (37070/66973/3271/74359 frames). Preserve sound stream
; terminators3CDE/DF and all active low U7 music. No decoder traps in BC00.
; BC00 selects recurring random delays; BC05 installs a fixed opening420 ticks.
; Both preserve native registers/flags and touch no new RAM. BC50 starts
; pursuit at240 ticks; the renderer warns from324 until reversal at420.
RANDOM_REVERSAL_PICK EQU $+$8000
    PUSH AF
    LD A,1
    JR RANDOM_REVERSAL_COMMON
RANDOM_REVERSAL_INITIAL EQU $+$8000
    ASSERT RANDOM_REVERSAL_INITIAL == $BC05
    PUSH AF
    XOR A
RANDOM_REVERSAL_COMMON:
    PUSH BC
    LD B,A ; 0=opening,1=recurring; saved BC restored on every exit
    PUSH DE
    PUSH HL
    LD A,($4E00)
    CP $03
    JR NZ,RANDOM_REVERSAL_PICK_DONE
    LD HL,420 ; pursuit at240, blinking at324, reversal at420 (96-tick warning)
    DJNZ RANDOM_REVERSAL_PICK_STORE ; opening B=0->FF; recurring B=1->0
    LD A,($4E13) ; zero-based OVERALL board, independent of maze cycle
    LD HL,1620 ; boards1-5:27..34 seconds
    CP 5
    JR C,RANDOM_REVERSAL_PICK_DRAW
    LD HL,1140 ; boards6-9:19..26 seconds
    CP 9
    JR C,RANDOM_REVERSAL_PICK_DRAW
    LD HL,720 ; boards10-18:12..19 seconds
    CP 18
    JR C,RANDOM_REVERSAL_PICK_DRAW
    LD HL,300 ; boards19+:5..12 seconds
RANDOM_REVERSAL_PICK_DRAW:
    LD A,R
    AND 7 ; eight whole-second choices without modulo bias
    LD DE,60
    ; LD DE preserves the zero flag from AND7.
    JR Z,RANDOM_REVERSAL_PICK_STORE
    LD B,A
RANDOM_REVERSAL_PICK_ADD:
    ADD HL,DE
    DJNZ RANDOM_REVERSAL_PICK_ADD
RANDOM_REVERSAL_PICK_STORE:
    LD ($4D86),HL ; identical initial slots let pursuit start without a reversal
    LD ($4D88),HL ; phase1's next deadline; no effect on phase/chase AI
    LD HL,0
    LD ($4DC2),HL ; private countdown rebased after each event; no wrap hazard
RANDOM_REVERSAL_PICK_DONE:
    POP HL
    POP DE
    POP BC
    POP AF
    RET
    ASSERT $ <= $3C50
    DS $3C50-$,0
; Extend the same HIGH-only inactive music allocation through BC7F. All live
; Ms. Pac-Man music uses enabled LOW U7, including3C50..7F. No decode traps.
; 08FA->0E36 calls this in the unpaused counter store at0E46, before the
; warning renderer. Preserve A/flags and every other register. Both opening
; deadlines are420, so selecting phase1 at240 starts native2730/276C/...
; chase AI without reversing or rerolling. Later events leave phase1 alone.
GHOST_PURSUIT_COUNTER EQU $+$8000
    ASSERT GHOST_PURSUIT_COUNTER == $BC50
    LD ($4DC2),HL ; displaced0E46 store
    PUSH AF
    LD A,H
    OR A
    JR NZ,GHOST_PURSUIT_DONE
    LD A,L
    CP 240
    JR NZ,GHOST_PURSUIT_DONE
    LD A,($4E00)
    CP 3
    JR NZ,GHOST_PURSUIT_DONE ; attract/service retain native AI
    LD A,($4DC1)
    OR A
    JR NZ,GHOST_PURSUIT_DONE
    INC A
    LD ($4DC1),A
GHOST_PURSUIT_DONE:
    POP AF
    RET
    ASSERT $ == $3C70
; Free-play Start: discard only0401's return, so0404 cannot dispatch attract
; again after changing modes. Native062C chooses P2 before P1 and0664 advances
; credit-state1->2/requests intro music without spending free-play credits.
; Hide old demo actors as native05F3 would. Native0407 clears4E04/4E02 and
; enters mode2; state2/0674 performs the unchanged full new-game setup,
; score reset, maze, lives and READY. Never enter05F3's waiting-credit page.
FREEPLAY_START EQU $+$8000
    POP HL
    LD HL,$4E03
    LD (HL),1
    CALL $2675
    CALL $062C
    JP $0407
    ASSERT $ <= $3C80
    DS $3C80-$,0
    DB $32,$C0,$50,$AF,$32,$D2,$4F,$2A ; HSS generated physical pacman.6j+C80; high-scores.asm.
    DB $25 ; HSS generated physical pacman.6j+C88; high-scores.asm.
    DB $4B,$11,$48,$51,$ED,$52,$C0,$21,$00,$4B,$CD,$34 ; HSS generated physical pacman.6j+C89; high-scores.asm.
    DB $3D ; HSS generated physical pacman.6j+C95; high-scores.asm.
    DB $7E,$B9,$C0,$21,$00,$4B,$11,$44,$4C,$01,$23,$00,$ED,$B0 ; HSS generated physical pacman.6j+C96; high-scores.asm.
    DB $21,$44,$4C,$11,$88,$4E,$01,$04,$00,$ED,$B0,$C9,$22,$D4,$4F,$3E ; HSS generated physical pacman.6j+CA4; high-scores.asm.
    DB $41,$CF,$21,$01,$03,$22,$D2,$4F,$21,$10,$0E,$22,$D6,$4F,$3A,$40 ; HSS generated physical pacman.6j+CB4; high-scores.asm.
    DB $50,$32,$DC,$4F,$AF,$32,$D8,$4F,$CD,$75,$26,$CD,$CD,$16,$21,$21 ; HSS generated physical pacman.6j+CC4; high-scores.asm.
    DB $3A,$CD,$62,$2C,$21,$E0,$16,$C3,$62,$2C ; HSS generated physical pacman.6j+CD4; high-scores.asm.
    ASSERT $ == $3CDE
; Raw sound-table pointers3BD0/3BD2 target3CDE/3CDF: KEEP BOTH zero
; terminators intact. They are live empty sound streams, not free padding.
    DB $00,$00
    ASSERT $ == $3CE0
; Canonical3CE0..3CFF is32 trailing zeros after those stream terminators and
; before text record3D00. No native pointer targets this interior padding.
; Execute ONLY through unpatched physical6J HIGH mirror BCE0; enabled low
; 3CE0 belongs to U7 music and remains untouched. No decoder trap here.
; Called once at8784 before new fruit coordinates878E.19B8 clears4DD4 but
; leaves its score sprite at4DD2;19C4 schedules timer54/task05.100B->3678
; blindly erases4DD2 later, destroying a replacement fruit or its new popup.
; Retire all old05 timers at the replacement's release, keeping every other
; timer/id/parameter exact. No new RAM, queue format or per-frame work.
; Native IRQ008D calls timers018F BEFORE mode/game update0192; the latter
; reaches0909->0EAD->86EE->8784. Both paths are serialized under the existing
; DI until native EI01D9, so expiry cannot interrupt this scan. No new DI/EI.
; Add at most977 T-states to a RELEASE IRQ, with no work on other frames.
; Native87CD still chooses the route after return with HL87F8. Preserve
; AF/BC/DE for the replaced LD HL,87F8 instruction's original register contract.
RETIRE_OLD_FRUIT_POPUPS EQU $+$8000
    PUSH AF
    PUSH BC
    LD HL,$4CBF                ; final timer triple's parameter.
    LD B,$10
FRUIT_POPUP_TIMER_SLOT:
    DEC L                      ; id at4CBE,4CBB,...,4C91.
    LD A,(HL)
    DEC L                      ; timer at4CBD,4CBA,...,4C90.
    CP $05
    JR NZ,FRUIT_POPUP_TIMER_NEXT
    LD (HL),$00                ; retire only obsolete points-clear task05.
FRUIT_POPUP_TIMER_NEXT:
    DEC L                      ; previous triple's parameter; bounded to4C8F.
    DJNZ FRUIT_POPUP_TIMER_SLOT
    POP BC
    POP AF
    LD HL,$87F8                ; replaced8784 LD HL,87F8.
    RET
    ASSERT $ == $3CF9
; Previously audited zero-read padding, adjacent to the fruit helper but
; beyond both live silent-stream terminators3CDE/3CDF. HIGH mirror data only.
ACT6_AWARD EQU $+$8000
    LD DE,$5000
    JP $2A65                   ; native score, high score and extra-life processing.
    DS $3D00-$,$00
; BEGIN GENERATED HYBRID 3D00
    DB $DE,$E4,$E8,$E8,$FC,$DA,$D2,$D2,$41,$02,$EA,$02,$43,$02,$EB,$02
    DB $E9,$E9,$FC,$FC,$DC,$47,$E6,$42,$E7,$48,$E4,$02,$44,$44,$E6,$46
    DB $42,$46,$E7,$49,$41,$05,$DC,$4A,$E8,$46,$45,$4C,$E9,$48,$49,$48
    DB $F5,$4E,$DE,$C0,$F4,$4E,$D3,$D3,$DE,$F3,$54,$47,$DC,$43,$4A,$47
    DB $DE,$F2,$4D,$52,$4C,$55,$DC,$FC,$53,$45,$45,$50,$D0,$4F,$45,$52
    DB $41,$08,$44,$D2,$4D,$50,$61,$51,$5D,$58,$45,$4D,$4C,$5B,$D8,$4F
    DB $43,$05,$E9,$59,$EC,$5C,$73,$D3,$EE,$02,$4C,$51,$FC,$47,$E7,$4F
    DB $E6,$55,$5A,$4E,$E7,$57,$40,$FC,$43,$08,$64,$FA,$41,$06,$C1,$C0
    DB $C3,$C2,$C5,$C4,$C7,$C6,$C8,$C9,$CA,$CB,$CD,$CC,$CF,$CE,$D1,$D0
    DB $D3,$D2,$D5,$D4,$D7,$D6,$D9,$D8,$DB,$DA,$DD,$DC,$DF,$DE,$E1,$E0
    DB $E3,$E2,$E5,$E4,$E7,$E6,$E9,$E8,$EB,$EA,$ED,$EC,$EF,$EE,$F1,$F0
    DB $F3,$F2,$F5,$F4,$F7,$F6,$F9,$F8,$FB,$FA,$FD,$FC,$FF,$FE,$00,$00
; END GENERATED HYBRID 3D00
; Source-owned BDC0-BE4E helpers. The generator is bounded below BDC0;
; its final live object ends BDBC. Execute ONLY the HIGH6J mirror, avoiding
; U7's enabled low music/text bytes. No new hardware access or decode traps.
    ASSERT $ == $3DC0
BOARD_GHOST_FRACTION EQU $+$8000
; Called by97D0, A=overall zero-based board. Return BC denominator/DE bonus.
; A33% boost means133/100 * stock-board1 population15, never compound the
; native17/19 populations.16-bit phase retains exact59/340 and19/380 ratios.
    LD BC,100
    LD DE,33
    OR A
    RET Z
    LD BC,340
    LD DE,59
    CP 4
    RET C
    LD BC,380
    LD DE,19
    CP 5
    RET C
    LD BC,38
    LD DE,7
    CP 18
    RET C
    LD DE,10 ; +60%: (15*1.60/19)-1 =10/38.
    CP 36
    RET C
    LD BC,38
    LD DE,13 ; +70%: (15*1.70/19)-1 =13/38.
    RET
    ASSERT $ <= $3DF0
    DS $3DF0-$,0
BOARD_ENERGIZER_DURATION EQU $+$8000
;070E->0779: override only full4DBD after native difficulty lookup. All other
; difficulty fields, IY/IX, AF and board/player state remain intact, including
; service and hard-DIP selection. Native sentinel1 means reverse-only: literal
; zero would underflow the active countdown and give unintended long blue time.
    PUSH AF
    PUSH DE
    LD A,($4E13)
    LD HL,1
    CP 27                      ; zero-based27 is board28: reverse-only from here.
    JR NC,BOARD_ENERGIZER_STORE
    LD DE,120                  ; one game second: two native ticks per frame.
    LD L,E                     ; H is already zero; boards19-27 get one second.
    CP 18
    JR NC,BOARD_ENERGIZER_STORE
    ADD HL,DE
    CP 9
    JR NC,BOARD_ENERGIZER_STORE
    ADD HL,DE
    CP 5
    JR NC,BOARD_ENERGIZER_STORE
    ADD HL,DE
    CP 3
    JR NC,BOARD_ENERGIZER_STORE
    ADD HL,DE
    OR A
    JR NZ,BOARD_ENERGIZER_STORE
    ADD HL,DE
BOARD_ENERGIZER_STORE:
    LD ($4DBD),HL
    POP DE
    POP AF
    RET
    ASSERT $ <= $3E24
    ASSERT $ == $3E1E
ACT6_ZERO_LIVES EQU $+$8000
    LD ($4E14),A
    JP $BE49
    ASSERT $ == $3E24
    DS $3E24-$,0
BOARD_SPEED_HUD EQU $+$8000
; User-approved approximate meter steps:8/13/18/21 for+33/+50/+60/+70%.
; Cached constants reuse the existing glyphs;70% is full. No new art or RAM.
    LD A,($4E13)
    LD C,8 ; +33%, low tier
    CP 5
    JR C,BOARD_SPEED_HUD_READY
    LD C,13 ; +50%
    CP 18
    JR C,BOARD_SPEED_HUD_READY
    LD C,18 ; +60%
    CP 36
    JR C,BOARD_SPEED_HUD_READY
    LD C,21 ; +70%, full
BOARD_SPEED_HUD_READY:
    JP $2110
    ASSERT $ <= $3E40
    DS $3E40-$,0
BOARD_RISK_ICON_LOOKUP EQU $+$8000
    AND $03
    PUSH HL
    LD HL,$81EC                ; native quartet basesA0/A4/A8/78.
    JP $80BB                   ; existing RST10/pop/native-quartet continuation.
    ASSERT $ <= $3E4F
    ASSERT $ == $3E49
ACT6_ZERO_DISPLAY_LIVES EQU $+$8000
    LD ($4E15),A
    JP $0456
    ASSERT $ == $3E4F
    DS $3E4F-$,0
; HIGH BE4F-BE5B only: obsolete physical6J Pac-Man text, after the preceding
; JP and before helper ABI BE5C. Read-audited in the source-built baseline.
; Enabled LOW3E4F is independent U7 diagnostic code and is NOT changed.
    ASSERT $ == $3E4F
; BEGIN GENERATED HYBRID 3E4F
    DB $00,$50,$FD,$55,$F5,$D5,$57,$55,$7F,$55,$D5,$0F,$00
; END GENERATED HYBRID 3E4F
    ASSERT $ == $3E5C
; Source-built 6J mirror at BE5C. Raw 3E5C-3FF9 was unused zero padding.
; No ORG/DISP or hidden binary patching: callable symbols explicitly add 8000.
    JP ROTATED_WALLS           ; BE5C
    JP ROTATED_DOTS_DRAW       ; BE5F
    JP ROTATED_DOTS_SAVE       ; BE62
    JP POWER_DRAW              ; BE65
    JP POWER_SAVE              ; BE68
    JP FLASH_FIRST             ; BE6B
    JP FLASH_REFERENCE         ; BE6E
    JP FLASH_REMAINING         ; BE71
    JP GHOST_HOUSE_DOOR_COLOR   ; BE74
    JP CONVERT_MAP_POSITION    ; BE77
    JP FINALIZE_SPRITES         ; BE7A: positions rotate; artwork stays upright.
    JP CABINET_ART_ORIENTATION  ; BE7D: no playfield flip in death/award graphics.
    JP PLAYER_SCREEN_FACING     ; BE80: logical direction -> visible direction.
    JP GHOST_SCREEN_FRAME       ; BE83: original ghost frame, upright body.
    JP READY_PLACEMENT         ; BE86: upright READY above the rotated house.
    JP PLAYER_ANIMATION_X      ; BE89: retain mouth phase while facing opposite.
    JP PLAYER_ANIMATION_Y      ; BE8C.
ROTATED_WALLS EQU $+$8000
    CALL $946A                 ; BC=compressed maze wall stream, HL=4000.
WALL_STREAM_LOOP:
    LD A,(BC)
    INC BC
    OR A
    RET Z
    CALL $B7D1                 ; bounded shared-dictionary expansion; HL advances.
    JR WALL_STREAM_LOOP
    ASSERT $ <= $3EBE
    ASSERT $ <= $3E9B
    DS $3E9B-$,$00
BONUS_NEW_GAME EQU $+$8000
    XOR A
    LD HL,$4FC3
    DB $06,$19 ; HSS generated physical pacman.6j+E9F; high-scores.asm.
    RST $08                    ; clear timers/latch/format/sound ownership; keep cadence.
    RST $28
    DB $00,$00                 ; original0674 full-screen clear.
    RET
    ASSERT $ == $3EA6
BONUS_PLAYER_TIMER EQU $+$8000
    LD A,($4E09)
    ADD A,A
    ADD A,$C3
    LD L,A
    LD H,$4F
    RET
    ASSERT $ == $3EB0
BONUS_NEXT_BOARD EQU $+$8000
    CALL BONUS_PLAYER_TIMER
    LD (HL),0
    INC HL
    LD (HL),0
    LD HL,$4E13                ; original0A90; caller increments overall board.
    RET
    DS $3EBE-$,$00              ; retain the fixed downstream helper addresses.
ROTATED_DOTS_DRAW EQU $+$8000
    LD HL,$9499
    CALL $94BD
    PUSH BC
    POP IY
    LD IX,$4E16
    LD HL,$4000
    LD D,$00
    LD B,$1E
DOT_DRAW_ROW:
    LD C,$08
    LD A,(IX+$00)
DOT_DRAW_BIT:
    CALL $B7D4                 ; saved-dot stream: next exact offset, AF retained.
    ADD HL,DE
    RLCA
    JR NC,DOT_DRAW_SKIP
    PUSH AF
    LD A,$10
    CALL $0F45
    POP AF
DOT_DRAW_SKIP:
    DEC C
    JR NZ,DOT_DRAW_BIT
    INC IX
    DJNZ DOT_DRAW_ROW
    JP $94EC                   ; modified original energizer writer.
    DS $3EF1-$,$00
ROTATED_DOTS_SAVE EQU $+$8000
    LD HL,$9499
    CALL $94BD
    PUSH BC
    POP IY
    LD IX,$4E16
    LD HL,$4000
    LD D,$00
    LD B,$1E
DOT_SAVE_ROW:
    LD C,$08
DOT_SAVE_BIT:
    CALL $B7D4                 ; saved-dot stream: next exact offset, AF retained.
    ADD HL,DE
    CALL $0F42
    CP $10
    SCF
    JR Z,DOT_SAVE_SET
    CCF
DOT_SAVE_SET:
    RL (IX+$00)
    DEC C
    JR NZ,DOT_SAVE_BIT
    INC IX
    DJNZ DOT_SAVE_ROW
    JP $9504                   ; modified original energizer reader.
    DS $3F24-$,$00
POWER_DRAW EQU $+$8000
    LD A,(DE)
    PUSH HL
    LD H,B
    LD L,C
    CALL $0F45
    POP HL
    INC DE
    RET
POWER_SAVE EQU $+$8000
    PUSH HL
    LD H,B
    LD L,C
    CALL $0F42
    POP HL
    LD (DE),A
    INC DE
    RET
FLASH_FIRST EQU $+$8000
    EX DE,HL
    SET 2,H
    JP $0F3F
FLASH_REFERENCE EQU $+$8000
    PUSH HL
    LD HL,$447E
    CALL $0F42
    POP HL
    RET
FLASH_REMAINING EQU $+$8000
    SET 2,D
    PUSH HL
    EX DE,HL
    CALL $0F45
    EX DE,HL
    POP HL
    RET
GHOST_HOUSE_DOOR_COLOR EQU $+$8000
    PUSH HL
    LD A,$18
    LD HL,$45ED
    CALL $0F45
    LD HL,$460D
    CALL $0F45
    POP HL
    RET
CONVERT_MAP_POSITION EQU $+$8000
    CALL $202D                 ; original logical tile-to-video conversion.
    JP $0F3F                   ; same geometry for collision, dot and ghost AI.
; Coordinate presentation rotates about the 31-row maze center, not the
; surrounding 32-row RAM rectangle. The original cabinet transform remains.
FINALIZE_SPRITES EQU $+$8000
    CALL $0F3C
    JR Z,ART_ORIENTATION
    LD C,$08
    LD A,B                     ; effective coordinate orientation from 141F/1490.
    OR A
    JR Z,SPRITE_SHIFT_READY
    LD C,$F8
SPRITE_SHIFT_READY:
    LD HL,$4C13
    LD B,$06
SPRITE_SHIFT_LOOP:
    LD A,(HL)
    ADD A,C
    LD (HL),A
    INC HL
    INC HL
    DJNZ SPRITE_SHIFT_LOOP
ART_ORIENTATION:
    LD A,($4E72)
    LD B,A
    LD A,($4E09)
    AND B
    LD B,A                     ; art uses cabinet orientation only.
    LD A,($4DA5)               ; replaced first instruction at 14FE.
    JP $1501
CABINET_ART_ORIENTATION EQU $+$8000
    PUSH BC
    LD A,($4E72)
    LD B,A
    LD A,($4E09)
    AND B
    POP BC
    RET
PLAYER_SCREEN_FACING EQU $+$8000
    LD A,($4D30)
SCREEN_DIRECTION EQU $+$8000
    PUSH AF
    CALL $0F3C
    JR Z,DIRECTION_NORMAL
    POP AF
    XOR $02                    ; opposite facing, without rotating the body.
    RET
DIRECTION_NORMAL:
    POP AF
    RET
GHOST_SCREEN_FRAME EQU $+$8000
    CALL SCREEN_DIRECTION
    ADD A,A                    ; replaced original three frame-encoding instructions.
    ADD A,D
    ADD A,C
    RET
; READY uses the open corridor above the rotated house, rather than the
; stock row that intersects it. Both B=06 show and B=86 clear select the same
; string/address. No snapshot RAM and no maze/collision writes are needed.
READY_PLACEMENT EQU $+$8000
    JP $21A8                   ; second Act III title gate, then original READY logic.
READY_PLACEMENT_KIND EQU $+$8000
    ASSERT READY_PLACEMENT_KIND == $BFB4
    CP $06
    JR NZ,TEXT_NORMAL
    CALL $0F3C
    JR Z,TEXT_NORMAL
    LD HL,ROTATED_READY_TEXT
    JP $2C62                   ; original renderer, after pointer-table lookup.
TEXT_NORMAL:
    LD HL,$36A5                ; original first instruction at 2C5E.
    JP $2C61
ROTATED_READY_TEXT EQU $+$8000
    DW $024E                   ; original column, mirrored READY row above house (Y=128).
    DB "READY[",$2F,$89,$2F,$90
; Opposite-facing stock animation routines use opposite subpixel phases.
; Reflect bits 1-2 before their AND 07 / SRL index, without changing position
; RAM. This maps closed/half/wide mouth frames to equal openings in the new
; direction; in particular the initial left-facing half-open frame stays half.
PLAYER_ANIMATION_X EQU $+$8000
    LD A,($4D09)
    JR PLAYER_ANIMATION_PHASE
PLAYER_ANIMATION_Y EQU $+$8000
    LD A,($4D08)
PLAYER_ANIMATION_PHASE:
    PUSH AF
    CALL $0F3C
    JR Z,PLAYER_ANIMATION_NORMAL
    POP AF
    XOR $06
    RET
PLAYER_ANIMATION_NORMAL:
    POP AF
    RET
    ASSERT $ <= $3FFA
    DS $3FE9-$,0
; Execute through fixed unpatched mirror BFE9-BFF9, never low3FF0 trap.
HUD_ENERGIZER_UNITS EQU $+$8000
    LD HL,($4DBD)
    LD C,0
    LD DE,30 ;720 full board1 units /24 track pixels
HUD_ENERGIZER_COUNT:
    OR A
    SBC HL,DE
    JR C,HUD_ENERGIZER_COUNT_DONE
    INC C
    JR HUD_ENERGIZER_COUNT
HUD_ENERGIZER_COUNT_DONE:
    RET
    ASSERT $ == $3FFA
    DB $00,$30,$8D,$00,$75 ; $3FFA
    DB $73 ; $3FFF
    ASSERT $ == $4000
