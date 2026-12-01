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
    DB $55,$2A,$55,$2A,$55,$55,$55,$55,$55,$2A,$55,$2A,$52,$4A,$A5,$94 ; $330F
    DB $25,$25,$25,$25,$22,$22,$22,$22,$01,$01,$01,$01,$58,$02,$08,$07 ; $331F
    DB $60,$09,$10,$0E,$68,$10,$70,$17,$14,$19 ; $332F
    DB $52,$4A,$A5,$94,$AA,$2A,$55,$55,$55,$2A,$55,$2A,$52,$4A,$A5,$94 ; $3339
    DB $92,$24,$25,$49,$48,$24,$22,$91,$01,$01,$01,$01,$00,$00,$00,$00 ; $3349
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; $3359
    DB $55,$2A,$55,$2A,$55,$55,$55,$55,$AA,$2A,$55,$55,$55,$2A,$55,$2A ; $3363
    DB $52,$4A,$A5,$94,$48,$24,$22,$91,$21,$44,$44,$08,$58,$02,$34,$08 ; $3373
    DB $D8,$09,$B4,$0F,$58,$11,$08,$16,$34,$17 ; $3383
    DB $55 ; $338D | reference: 55 55 55	;; #338d - 3390 = Pacman normal speed for Board 1 = this will increase exactly every other time
    DB $55,$55,$55 ; $338E
    DB $D5 ; $3391 | reference: 6a d5 6a	;; #3391 - 3394 = Pacman Blue speed for Board 1 = 11010101011010101101010101101010 = 18/32 =  56.25%
    DB $6A,$D5,$6A ; $3392
    DB $AA ; $3395 | reference: 6a 55 d5	;; #3395 - 3398 = 2nd alternate speed for red ghost = 10101010011010100101010111010101 = 17/32 = 53.125%
    DB $6A,$55,$D5 ; $3396
    DB $55 ; $3399 | reference: 55 55 55	;; #3399 - 339c = 1st alt. speed for red ghost = 50% speed
    DB $55,$55,$55 ; $339A
    DB $AA ; $339D | reference: 2a 55 55	;; #339d - 33a0 = Ghost normal speed for board 1 = 10101010001010100101010101010101 = 15/32 = 46.875%
    DB $2A,$55,$55 ; $339E
    DB $92 ; $33A1 | reference: 24 92 24	;; #33a1 - 33a4 = Ghost blue speed for board 1 = 10010010001001001001001000100100 = 10/32 = 31.25%
    DB $24,$92,$24 ; $33A2
    DB $22 ; $33A5 | reference: 22 22 22	;; #33a5 - 33a8 = Ghost tunnel speed for board 1 = 1/4 OR 25% speed
    DB $22,$22,$22 ; $33A6
    DB $A4 ; $33A9 | reference: 01		; timer for first reversal #01A4 (start at scatter, 7 seconds until first chase) [1 second = #3C (60 decimal) units]
    DB $01 ; $33AA
    DB $54 ; $33AB | reference: 06 f8 07	; 2nd & 3rd reversals at #0654 and #07F8 (20 seconds of chase, 7 seconds of scatter)
    DB $06,$F8,$07 ; $33AC
    DB $A8 ; $33AF | reference: 0c d4 0d	; 4th & 5th reversals at #0CA8 and #0DD4 (20 seconds of chase, 5 seconds of scatter)
    DB $0C,$D4,$0D ; $33B0
    DB $84 ; $33B3 | reference: 12 b0 13	; 6th & 7th reversals at #1284 and #13B0 (20 seconds of chase, 5 seconds of scatter)
    DB $12,$B0,$13 ; $33B4
    DB $D5 ; $33B7 | reference: 6a d5 6a	; Pacman normal speed = 56.25%
    DB $6A,$D5,$6A ; $33B8
    DB $D6 ; $33BB | reference: 5a ad b5	; Pacman blue speed = 11010110010110101010110110110101 = 19/32 = 59.375%
    DB $5A,$AD,$B5 ; $33BC
    DB $D6 ; $33BF | reference: 5a ad b5	; 2nd alt. speed for red ghost = 59.375%
    DB $5A,$AD,$B5 ; $33C0
    DB $D5 ; $33C3 | reference: 6a d5 6a 	; alt. speed for red ghost = 56.25%
    DB $6A,$D5,$6A ; $33C4
    DB $AA ; $33C7 | reference: 6a 55 d5	; Ghost reg speed = 17/32 = 53.125%
    DB $6A,$55,$D5 ; $33C8
    DB $92 ; $33CB | reference: 24 25 49 	; Ghost blue speed = 10010010001001000010010101001001 = 11/32 = 34.375%
    DB $24,$25,$49 ; $33CC
    DB $48 ; $33CF | reference: 24 22 91 	; ghost tunnel speed = 1001000001001000010001010010001 = 9/32 = 28.125%
    DB $24,$22,$91,$A4,$01,$54,$06,$F8,$07,$A8,$0C,$D4,$0D,$FE,$FF,$FF ; $33D0
    DB $FF,$6D,$6D,$6D,$6D,$6D,$6D,$6D,$6D,$B6,$6D,$6D,$DB,$6D,$6D,$6D ; $33E0
    DB $6D,$D6,$5A,$AD,$B5,$25,$25,$25,$25,$92,$24,$92,$24,$2C,$01,$DC ; $33F0
    DB $05,$08,$07,$B8,$0B,$E4,$0C,$FE,$FF,$FF,$FF,$D5,$6A,$D5,$6A,$D5 ; $3400
    DB $6A,$D5,$6A,$B6,$6D,$6D,$DB,$6D,$6D,$6D,$6D,$D6,$5A,$AD,$B5,$48 ; $3410
    DB $24,$22,$91,$92,$24,$92,$24,$2C,$01,$DC,$05,$08,$07,$B8,$0B,$E4 ; $3420
    DB $0C,$FE,$FF,$FF,$FF ; $3430
    DB $40,$FC,$D0 ; $3435
    DB $D2,$D2 ; $3438
    DB $D2,$D2,$D2 ; $343A
    DB $D2 ; $343D
    DB $D2,$D2 ; $343E
    DB $D4,$FC ; $3440
    DB $FC,$FC,$DA ; $3442
    DB $02,$DC ; $3445
    DB $FC,$FC,$FC ; $3447
    DB $D0,$D2 ; $344A
    DB $D2,$D2,$D2 ; $344C
    DB $D6,$D8,$D2 ; $344F
    DB $D2,$D2 ; $3452
    DB $D2,$D4,$FC ; $3454
    DB $DA ; $3457
    DB $09,$DC ; $3458
    DB $FC,$FC ; $345A
    DB $FC,$DA,$02 ; $345C
    DB $DC,$FC ; $345F
    DB $FC,$FC,$DA ; $3461
    DB $05,$DE ; $3464
    DB $E4,$05,$DC ; $3466
    DB $FC,$DA,$02 ; $3469
    DB $E6,$E8 ; $346C
    DB $EA,$02,$E6 ; $346E
    DB $EA ; $3471
    DB $02,$DC ; $3472
    DB $FC,$FC ; $3474
    DB $FC,$DA,$02 ; $3476
    DB $DC,$FC ; $3479
    DB $FC,$FC,$DA ; $347B
    DB $02,$E6 ; $347E
    DB $EA,$02,$E7 ; $3480
    DB $EB,$02 ; $3483
    DB $E6,$EA,$02 ; $3485
    DB $DC,$FC ; $3488
    DB $DA,$02,$DE ; $348A
    DB $FC,$E4 ; $348D
    DB $02,$DE,$E4 ; $348F
    DB $02,$DC ; $3492
    DB $FC,$FC,$FC ; $3494
    DB $DA,$02 ; $3497
    DB $DC,$FC,$FC ; $3499
    DB $FC,$DA,$02 ; $349C
    DB $DE ; $349F
    DB $E4,$05,$DE ; $34A0
    DB $E4,$02 ; $34A3
    DB $DC,$FC,$DA,$02 ; $34A5
    DB $DE,$FC,$E4 ; $34A9
    DB $02,$DE,$E4 ; $34AC
    DB $02 ; $34AF
    DB $DC,$FC ; $34B0
    DB $FC,$FC,$DA ; $34B2
    DB $02,$DC ; $34B5
    DB $FC,$FC,$FC ; $34B7
    DB $DA,$02 ; $34BA
    DB $DE,$F2,$E8 ; $34BC
    DB $E8,$EA ; $34BF
    DB $02,$DE,$E4 ; $34C1
    DB $02,$DC ; $34C4
    DB $FC,$DA,$02 ; $34C6
    DB $E7,$E9 ; $34C9
    DB $EB,$02,$E7 ; $34CB
    DB $EB,$02 ; $34CE
    DB $E7,$D2,$D2 ; $34D0
    DB $D2,$EB ; $34D3
    DB $02,$E7,$D2 ; $34D5
    DB $D2,$D2 ; $34D8
    DB $EB,$02,$E7 ; $34DA
    DB $E9 ; $34DD
    DB $E9 ; $34DE
    DB $E9,$EB ; $34DF
    DB $02 ; $34E1
    DB $DE ; $34E2
    DB $E4,$02,$DC ; $34E3
    DB $FC ; $34E6
    DB $DA ; $34E7
    DB $1B ; $34E8
    DB $DE,$E4,$02 ; $34E9
    DB $DC ; $34EC
    DB $FC,$DA,$02 ; $34ED
    DB $E6 ; $34F0
    DB $E8 ; $34F1
    DB $F8 ; $34F2
    DB $02 ; $34F3
    DB $F6 ; $34F4
    DB $E8 ; $34F5
    DB $E8,$E8 ; $34F6
    DB $E8 ; $34F8
    DB $E8 ; $34F9
    DB $E8,$F8,$02 ; $34FA
    DB $F6 ; $34FD
    DB $E8 ; $34FE
    DB $E8 ; $34FF
    DB $E8,$EA,$02 ; $3500
    DB $E6 ; $3503
    DB $F8 ; $3504
    DB $02,$F6,$E8 ; $3505
    DB $E8 ; $3508
    DB $F4 ; $3509
    DB $E4 ; $350A
    DB $02 ; $350B
    DB $DC ; $350C
    DB $FC,$DA,$02 ; $350D
    DB $DE ; $3510
    DB $FC ; $3511
    DB $E4 ; $3512
    DB $02 ; $3513
    DB $F7 ; $3514
    DB $E9,$E9,$F5 ; $3515
    DB $F3 ; $3518
    DB $E9 ; $3519
    DB $E9,$F9 ; $351A
    DB $02 ; $351C
    DB $F7,$E9 ; $351D
    DB $E9,$E9,$EB ; $351F
    DB $02,$DE ; $3522
    DB $E4,$02 ; $3524
    DB $F7 ; $3526
    DB $E9 ; $3527
    DB $E9 ; $3528
    DB $F5 ; $3529
    DB $E4,$02 ; $352A
    DB $DC ; $352C
    DB $FC ; $352D
    DB $DA ; $352E
    DB $02,$DE,$FC ; $352F
    DB $E4 ; $3532
    DB $05 ; $3533
    DB $DE ; $3534
    DB $E4 ; $3535
    DB $0B ; $3536
    DB $DE,$E4,$05 ; $3537
    DB $DE ; $353A
    DB $E4,$02,$DC ; $353B
    DB $FC ; $353E
    DB $DA,$02 ; $353F
    DB $DE,$FC ; $3541
    DB $E4 ; $3543
    DB $02 ; $3544
    DB $E6 ; $3545
    DB $EA,$02,$DE ; $3546
    DB $E4 ; $3549
    DB $02 ; $354A
    DB $EC ; $354B
    DB $D3 ; $354C
    DB $D3,$D3,$EE ; $354D
    DB $02,$E6 ; $3550
    DB $EA,$02 ; $3552
    DB $DE,$E4 ; $3554
    DB $02 ; $3556
    DB $E6,$EA ; $3557
    DB $02,$DE ; $3559
    DB $E4,$02 ; $355B
    DB $DC,$FC ; $355D
    DB $DA ; $355F
    DB $02,$E7,$E9 ; $3560
    DB $EB,$02 ; $3563
    DB $DE ; $3565
    DB $E4,$02 ; $3566
    DB $E7,$EB ; $3568
    DB $02 ; $356A
    DB $DC ; $356B
    DB $FC,$FC,$FC ; $356C
    DB $DA ; $356F
    DB $02 ; $3570
    DB $DE ; $3571
    DB $E4 ; $3572
    DB $02 ; $3573
    DB $E7 ; $3574
    DB $EB,$02 ; $3575
    DB $DE ; $3577
    DB $E4,$02,$E7 ; $3578
    DB $EB ; $357B
    DB $02 ; $357C
    DB $DC,$FC ; $357D
    DB $DA ; $357F
    DB $06,$DE,$E4 ; $3580
    DB $05 ; $3583
    DB $F0 ; $3584
    DB $FC ; $3585
    DB $FC ; $3586
    DB $FC ; $3587
    DB $DA,$02 ; $3588
    DB $DE ; $358A
    DB $E4 ; $358B
    DB $05 ; $358C
    DB $DE ; $358D
    DB $E4 ; $358E
    DB $05 ; $358F
    DB $DC ; $3590
    DB $FC ; $3591
    DB $FA,$E8,$E8 ; $3592
    DB $E8,$EA ; $3595
    DB $02 ; $3597
    DB $DE ; $3598
    DB $F2,$E8,$E8 ; $3599
    DB $EA ; $359C
    DB $02 ; $359D
    DB $CE ; $359E
    DB $FC,$FC,$FC ; $359F
    DB $DA,$02 ; $35A2
    DB $DE,$F2,$E8 ; $35A4
    DB $E8 ; $35A7
    DB $EA ; $35A8
    DB $02 ; $35A9
    DB $DE ; $35AA
    DB $F2,$E8,$E8 ; $35AB
    DB $EA,$02 ; $35AE
    DB $DC,$00 ; $35B0
    DB $00,$00 ; $35B2
    DB $00,$62,$01 ; $35B4
    DB $02,$01,$01 ; $35B7
    DB $01 ; $35BA
    DB $01,$0C,$01 ; $35BB
    DB $01,$04,$01 ; $35BE
    DB $01,$01 ; $35C1
    DB $04,$04 ; $35C3
    DB $03,$0C ; $35C5
    DB $03 ; $35C7
    DB $03,$03,$04 ; $35C8
    DB $04,$03,$0C ; $35CB
    DB $03 ; $35CE
    DB $01 ; $35CF
    DB $01,$01 ; $35D0
    DB $03,$04,$04 ; $35D2
    DB $03 ; $35D5
    DB $0C ; $35D6
    DB $06 ; $35D7
    DB $03 ; $35D8
    DB $04 ; $35D9
    DB $04 ; $35DA
    DB $03 ; $35DB
    DB $0C ; $35DC
    DB $06 ; $35DD
    DB $03 ; $35DE
    DB $04 ; $35DF
    DB $01,$01,$01 ; $35E0
    DB $01,$01 ; $35E3
    DB $01,$01,$01 ; $35E5
    DB $01 ; $35E8
    DB $01,$01,$01 ; $35E9
    DB $01 ; $35EC
    DB $01,$01,$01 ; $35ED
    DB $01,$01,$01 ; $35F0
    DB $01 ; $35F3
    DB $01 ; $35F4
    DB $01 ; $35F5
    DB $01,$01 ; $35F6
    DB $01,$03,$04 ; $35F8
    DB $04,$0F ; $35FB
    DB $03,$06 ; $35FD
    DB $04,$04,$0F ; $35FF
    DB $03,$06,$04 ; $3602
    DB $04,$01 ; $3605
    DB $01 ; $3607
    DB $01 ; $3608
    DB $0C,$03,$01 ; $3609
    DB $01,$01,$03 ; $360C
    DB $04,$04 ; $360F
    DB $03,$0C,$03 ; $3611
    DB $03 ; $3614
    DB $03,$04 ; $3615
    DB $04,$03 ; $3617
    DB $0C,$03,$03 ; $3619
    DB $03,$04,$01 ; $361C
    DB $01,$01,$01 ; $361F
    DB $03,$0C ; $3622
    DB $01 ; $3624
    DB $01,$01,$03 ; $3625
    DB $01,$01,$01 ; $3628
    DB $08,$18 ; $362B
    DB $08,$18 ; $362D
    DB $04,$01,$01 ; $362F
    DB $01,$01,$03 ; $3632
    DB $0C,$01,$01 ; $3635
    DB $01,$03 ; $3638
    DB $01,$01,$01 ; $363A
    DB $04,$04 ; $363D
    DB $03 ; $363F
    DB $0C ; $3640
    DB $03 ; $3641
    DB $03,$03 ; $3642
    DB $04,$04 ; $3644
    DB $03,$0C,$03 ; $3646
    DB $03 ; $3649
    DB $03,$04,$04 ; $364A
    DB $01,$01,$01,$0C,$03,$01,$01,$01,$03,$04,$04,$0F,$03,$06,$04,$04 ; $364D
    DB $0F,$03,$06,$04,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; $365D
    DB $01,$01 ; $366D
    DB $01,$01 ; $366F
    DB $01,$01,$01 ; $3671
    DB $01,$01 ; $3674
    DB $01 ; $3676
    DB $01 ; $3677
    DB $01,$01,$03 ; $3678
    DB $04,$04,$03 ; $367B
    DB $0C ; $367E
    DB $06,$03,$04 ; $367F
    DB $04,$03 ; $3682
    DB $0C,$06 ; $3684
    DB $03,$04 ; $3686
    DB $04 ; $3688
    DB $03,$0C ; $3689
    DB $03 ; $368B
    DB $01,$01 ; $368C
    DB $01,$03 ; $368E
    DB $04,$04 ; $3690
    DB $03,$0C,$03 ; $3692
    DB $03 ; $3695
    DB $03 ; $3696 | reference: 04 01 02 01 01 01 01 0c 01
    DB $04,$01,$02,$01,$01,$01,$01,$0C,$01 ; $3697
    DB $01 ; $36A0 | reference: 04 01 01 01
    DB $04,$01,$01,$01 ; $36A1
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
    DB $D4,$83,$48,$49,$47,$48,$40,$53,$43,$4F,$52,$45,$2F,$8F,$2F,$80 ; $3713
    DB $3B,$80,$43,$52,$45,$44,$49,$54,$40,$40,$40,$2F,$8F,$2F,$80,$3B ; $3723
    DB $80,$46,$52,$45,$45,$40,$50,$4C,$41,$59,$2F,$8F,$2F,$80,$8C,$02 ; $3733
    DB $50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$45,$2F,$85,$2F,$10,$10,$1A ; $3743
    DB $1A,$1A,$1A,$1A,$1A,$10,$10,$8C,$02,$50,$4C,$41,$59,$45,$52,$40 ; $3753
    DB $54,$57,$4F,$2F,$85,$2F,$80,$92,$02,$47,$41,$4D,$45,$40,$40,$4F ; $3763
    DB $56,$45,$52,$2F,$81,$2F,$80,$52,$02,$52,$45,$41,$44,$59,$5B,$2F ; $3773
    DB $89,$2F,$90,$EE,$02,$50,$55,$53,$48,$40,$53,$54,$41,$52,$54,$40 ; $3783
    DB $42,$55,$54,$54,$4F,$4E,$2F,$87,$2F,$80,$B2,$02,$31,$40,$50,$4C ; $3793
    DB $41,$59,$45,$52,$40,$4F,$4E,$4C,$59,$40,$2F,$85,$2F,$80,$B2,$02 ; $37A3
    DB $31,$40,$4F,$52,$40,$32,$40,$50,$4C,$41,$59,$45,$52,$53,$2F,$85 ; $37B3
    DB $00,$2F,$00,$80,$00,$96,$03,$42,$4F,$4E,$55,$53,$40,$50,$55,$43 ; $37C3
    DB $4B,$4D,$41,$4E,$40,$46,$4F,$52,$40,$40,$40,$30,$30,$30,$40,$5D ; $37D3
    DB $5E,$5F,$2F,$8E,$2F,$80,$BA,$02,$5C,$40,$28,$29,$2A,$2B,$2C,$2D ; $37E3
    DB $2E,$40,$31,$39,$38,$30,$2F,$83,$2F,$80,$C3,$02,$43,$48,$41,$52 ; $37F3
    DB $41,$43,$54,$45,$52,$40,$3A,$40,$4E,$49,$43,$4B,$4E,$41,$4D,$45 ; $3803
    DB $2F,$8F,$2F,$80,$65,$01,$26,$41,$4B,$41,$42,$45,$49,$26,$2F,$81 ; $3813
    DB $2F,$80,$45,$01,$26,$4D,$41,$43,$4B,$59,$26,$2F,$81,$2F,$80,$48 ; $3823
    DB $01,$26,$50,$49,$4E,$4B,$59,$26,$2F,$83,$2F,$80,$48,$01,$26,$4D ; $3833
    DB $49,$43,$4B,$59,$26,$2F,$83,$2F,$80,$76,$02,$10,$40,$31,$30,$40 ; $3843
    DB $5D,$5E,$5F,$2F,$9F,$2F,$80,$78,$02,$14,$40,$35,$30,$40,$5D,$5E ; $3853
    DB $5F,$2F,$9F,$2F,$80,$5D,$02,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$83 ; $3863
    DB $2F,$80,$C5,$02,$40,$4F,$49,$4B,$41,$4B,$45,$3B,$3B,$3B,$3B,$2F ; $3873
    DB $81,$2F,$80,$C5,$02,$40,$55,$52,$43,$48,$49,$4E,$3B,$3B,$3B,$3B ; $3883
    DB $3B,$2F,$81,$2F,$80,$C8,$02,$40,$4D,$41,$43,$48,$49,$42,$55,$53 ; $3893
    DB $45,$3B,$3B,$2F,$83,$2F,$80,$C8,$02,$40,$52,$4F,$4D,$50,$3B,$3B ; $38A3
    DB $3B,$3B,$3B,$3B,$3B,$2F,$83,$2F,$80,$12,$02,$81,$85,$2F,$83,$2F ; $38B3
    DB $90,$32,$02,$40,$82,$85,$40,$2F,$83,$2F,$90,$32,$02,$40,$83,$85 ; $38C3
    DB $40,$2F,$83,$2F,$90,$32,$02,$40,$84,$85,$40,$2F,$83,$2F,$90,$32 ; $38D3
    DB $02,$40,$86,$8D,$8E,$2F,$83,$2F,$90,$32,$02,$87,$88,$8D,$8E,$2F ; $38E3
    DB $83,$2F,$90,$32,$02,$89,$8A,$8D,$8E,$2F,$83,$2F,$90,$32,$02,$8B ; $38F3
    DB $8C,$8D,$8E,$2F,$83,$2F,$90,$04,$03,$4D,$45,$4D,$4F,$52,$59,$40 ; $3903
    DB $40,$4F,$4B,$2F,$8F,$2F,$80,$04,$03,$42,$41,$44,$40,$40,$40,$40 ; $3913
    DB $52,$40,$4D,$2F,$8F,$2F,$80,$08,$03,$31,$40,$43,$4F,$49,$4E,$40 ; $3923
    DB $40,$31,$40,$43,$52,$45,$44,$49,$54,$40,$2F,$8F,$2F,$80,$08,$03 ; $3933
    DB $32,$40,$43,$4F,$49,$4E,$53,$40,$31,$40,$43,$52,$45,$44,$49,$54 ; $3943
    DB $40,$2F,$8F,$2F,$80,$08,$03,$31,$40,$43,$4F,$49,$4E,$40,$40,$32 ; $3953
    DB $40,$43,$52,$45,$44,$49,$54,$53,$2F,$8F,$2F,$80,$08,$03,$46,$52 ; $3963
    DB $45,$45,$40,$40,$50,$4C,$41,$59,$40,$40,$40,$40,$40,$40,$40,$2F ; $3973
    DB $8F,$2F,$80,$0A,$03,$42,$4F,$4E,$55,$53,$40,$40,$4E,$4F,$4E,$45 ; $3983
    DB $2F,$8F,$2F,$80,$0A,$03,$42,$4F,$4E,$55,$53,$40,$2F,$8F,$2F,$80 ; $3993
    DB $0C,$03,$50,$55,$43,$4B,$4D,$41,$4E,$2F,$8F,$2F,$80,$0E,$03,$54 ; $39A3
    DB $41,$42,$4C,$45,$40,$40,$2F,$8F,$2F,$80,$0E,$03,$55,$50,$52,$49 ; $39B3
    DB $47,$48,$54,$2F,$8F,$2F,$80,$0A,$02,$30,$30,$30,$2F,$8F,$2F,$80 ; $39C3
    DB $6B,$01,$26,$41,$4F,$53,$55,$4B,$45,$26,$2F,$85,$2F,$80,$4B,$01 ; $39D3
    DB $26,$4D,$55,$43,$4B,$59,$26,$2F,$85,$2F,$80,$6E,$01,$26,$47,$55 ; $39E3
    DB $5A,$55,$54,$41,$26,$2F,$87,$2F,$80,$4E,$01,$26,$4D,$4F,$43,$4B ; $39F3
    DB $59,$26,$2F,$87,$2F,$80,$CB,$02,$40,$4B,$49,$4D,$41,$47,$55,$52 ; $3A03
    DB $45,$3B,$3B,$2F,$85,$2F,$80,$CB,$02,$40,$53,$54,$59,$4C,$49,$53 ; $3A13
    DB $54,$3B,$3B,$3B,$3B,$2F,$85,$2F,$80,$CE,$02,$40,$4F,$54,$4F,$42 ; $3A23
    DB $4F,$4B,$45,$3B,$3B,$3B,$2F,$87,$2F,$80,$CE,$02,$40,$43,$52,$59 ; $3A33
    DB $42,$41,$42,$59,$3B,$3B,$3B,$3B,$2F,$87,$2F,$80,$01,$01,$03,$01 ; $3A43
    DB $01,$01,$03,$02,$02,$02,$01,$01,$01,$01,$02,$04,$04,$04,$06,$02 ; $3A53
    DB $02,$02,$02,$04,$02,$04,$04,$04,$06,$02,$02,$02,$02,$01,$01,$01 ; $3A63
    DB $01,$02,$04,$04,$04,$06,$02,$02,$02,$02,$06,$04,$05,$01,$01,$03 ; $3A73
    DB $01,$01,$01,$04,$01,$01,$01,$03,$01,$01,$04,$01,$01,$01,$6C,$05 ; $3A83
    DB $01,$01,$01,$18,$04,$04,$18,$05,$01,$01,$01,$17,$02,$03,$04,$16 ; $3A93
    DB $04,$03,$01,$01,$01,$76,$01,$01,$01,$01,$03,$01,$01,$01,$02,$04 ; $3AA3
    DB $02,$04,$0E,$02,$04,$02,$04,$02,$04,$0B,$01,$01,$01,$02,$04,$02 ; $3AB3
    DB $01,$01,$01,$01,$02,$02,$02,$0E,$02,$04,$02,$04,$02,$01,$02,$01 ; $3AC3
    DB $0A,$01,$01,$01,$01,$03,$01,$01,$01,$03,$01,$01,$03,$04,$00 ; $3AD3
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
    DB $90,$14,$94,$0F,$98,$15,$98,$15,$A0,$14,$A0,$14,$A4,$17,$A4,$17 ; $3B08
    DB $A8,$09,$A8,$09,$9C,$16,$9C,$16,$AC,$16,$AC,$16,$AC,$16,$AC,$16 ; $3B18
    DB $AC,$16,$AC,$16,$AC,$16,$AC,$16 ; $3B28
    DB $73 ; $3B30 | reference: 20 00 0c 00 0a 1f 00  		; extra life sound
    DB $20,$00,$0C,$00,$0A,$1F,$00 ; $3B31
    DB $72 ; $3B38 | reference: 20 fb 87 00 02 0f 00		; credit sound
    DB $20,$FB,$87,$00,$02,$0F,$00 ; $3B39
    DB $36,$20,$04,$8C,$00,$00,$06,$00 ; $3B40
    DB $36,$28,$05,$8B,$00,$00,$06,$00 ; $3B48
    DB $36,$30,$06,$8A,$00,$00,$06,$00 ; $3B50
    DB $36,$3C,$07,$89,$00,$00,$06,$00 ; $3B58
    DB $36,$48,$08,$88,$00,$00,$06,$00 ; $3B60
    DB $24 ; $3B68 | reference: 00 06 08 02 00 0a 00		; engergizer eaten
    DB $00,$06,$08,$00,$00,$0A,$00 ; $3B69
    DB $40,$70,$FA,$10,$00,$00,$0A,$00 ; $3B70
    DB $70 ; $3B78 | reference: 04 00 00 00 00 08 00		; unused ???
    DB $04,$00,$00,$00,$00,$08,$00 ; $3B79
    DB $42,$18,$FD,$06,$00,$01,$0C,$00 ; $3B80
    DB $42,$04,$03,$06,$00,$01,$0C,$00 ; $3B88
    DB $56 ; $3B90 | reference: 0c ff 8c 00 02 08 00		; fruit eating sound
    DB $0C,$FF,$8C,$00,$02,$0F,$00 ; $3B91
    DB $05,$00,$02,$20,$00,$01,$0C,$00 ; $3B98
    DB $41,$20,$FF,$86,$FE,$1C,$0F,$FF ; $3BA0
    DB $70,$00,$01,$0C,$00,$01,$08,$00 ; $3BA8
    DB $01 ; $3BB0 | reference: 02 04 08 10 20 40 80
    DB $02,$04,$08,$10,$20,$40,$80 ; $3BB1
    DB $00 ; $3BB8 | reference: 57 5C 61 67 6D 74 7B  82 8A 92 9A A3 AD B8 C3
    DB $57,$5C,$61,$67,$6D,$74,$7B,$82,$8A,$92,$9A,$A3,$AD,$B8,$C3 ; $3BB9
    DB $D4 ; $3BC8 | reference: 3B				; #3BD4
    DB $3B ; $3BC9
    DB $F3 ; $3BCA | reference: 3B				; #3BF3
    DB $3B ; $3BCB
    DB $58 ; $3BCC | reference: 3C 				; #3C58
    DB $3C ; $3BCD
    DB $95 ; $3BCE | reference: 3C				; #3C95
    DB $3C ; $3BCF
    DB $DE ; $3BD0 | reference: 3C 				; #3CDE	; data is #00, no sounds on this channel
    DB $3C ; $3BD1
    DB $DF ; $3BD2 | reference: 3C				; #3CDF	; data is #00, no sounds on this channel
    DB $3C ; $3BD3
    DB $F1 ; $3BD4 | reference: 02 F2 03 F3 0F F4 01 82 70 69 82 70 69 83 70
    DB $02,$F2,$03,$F3,$0F,$F4,$01,$82,$70,$69,$82,$70,$69,$83,$70 ; $3BD5
    DB $6A ; $3BE4 | reference: 83 70 6A 82 70 69 82 70 69 89 8B 8D 8E FF
    DB $83,$70,$6A,$82,$70,$69,$82,$70,$69,$89,$8B,$8D,$8E,$FF ; $3BE5
    DB $F1 ; $3BF3 | reference: 02 F2 03 F3 0F F4 01 67 50 30 47 30 67 50 30
    DB $02,$F2,$03,$F3,$0F,$F4,$01,$67,$50,$30,$47,$30,$67,$50,$30 ; $3BF4
    DB $47 ; $3C03 | reference: 30 67 50 30 47 30 4B 10 4C 10 4D 10 4E 10 67
    DB $30,$67,$50,$30,$47,$30,$4B,$10,$4C,$10,$4D,$10,$4E,$10,$67 ; $3C04
    DB $50 ; $3C13 | reference: 30 47 30 67 50 30 47 30 67 50 30 47 30 4B 10
    DB $30,$47,$30,$67,$50,$30,$47,$30,$67,$50,$30,$47,$30,$4B,$10 ; $3C14
    DB $4C ; $3C23 | reference: 10 4D 10 4E 10 67 50 30 47 30 67 50 30 47 30
    DB $10,$4D,$10,$4E,$10,$67,$50,$30,$47,$30,$67,$50,$30,$47,$30 ; $3C24
    DB $67 ; $3C33 | reference: 50 30 47 30 4B 10 4C 10 4D 10 4E 10 77 20 4E
    DB $50,$30,$47,$30,$4B,$10,$4C,$10,$4D,$10,$4E,$10,$77,$20,$4E ; $3C34
    DB $10 ; $3C43 | reference: 4D 10 4C 10 4A 10 47 10 46 10 65 30 66 30 67
    DB $4D,$10,$4C,$10,$4A,$10,$47,$10,$46,$10,$65,$30,$66,$30,$67 ; $3C44
    DB $40 ; $3C53 | reference: 70 F0 FB 3B
    DB $70,$F0,$FB,$3B ; $3C54
    DB $F1 ; $3C58 | reference: 00 F2 02 F3 0F F4 00 42 50 4E 50 49 50 46 50
    DB $00,$F2,$02,$F3,$0F,$F4,$00,$42,$50,$4E,$50,$49,$50,$46,$50 ; $3C59
    DB $4E ; $3C68 | reference: 49 70 66 70 43 50 4F 50 4A 50 47 50 4F 4A 70
    DB $49,$70,$66,$70,$43,$50,$4F,$50,$4A,$50,$47,$50,$4F,$4A,$70 ; $3C69
    DB $67 ; $3C78 | reference: 70 42 50 4E 50 49 50 46 50 4E 49 70 66 70 45
    DB $70,$42,$50,$4E,$50,$49,$50,$46,$50,$4E,$49,$70,$66,$70,$45 ; $3C79
    DB $46 ; $3C88 | reference: 47 50 47 48 49 50 49 4A 4B 50 6E FF
    DB $47,$50,$47,$48,$49,$50,$49,$4A,$4B,$50,$6E,$FF ; $3C89
    DB $F1 ; $3C95 | reference: 01 F2 01 F3 0F F4 00 26 67 26 67 26 67 23 44
    DB $01,$F2,$01,$F3,$0F,$F4,$00,$26,$67,$26,$67,$26,$67,$23 ; $3C96
    DB $44,$42,$47,$30,$67,$2A,$8B,$70,$26,$67,$26,$67,$26,$67,$23,$44 ; $3CA4
    DB $42,$47,$30,$67,$23,$84,$70,$26,$67,$26,$67,$26,$67,$23,$44,$42 ; $3CB4
    DB $47,$30,$67,$29,$6A,$2B,$6C,$30,$2C,$6D,$40,$2B,$6C,$29,$6A,$67 ; $3CC4
    DB $20,$29,$6A,$40,$26,$87,$70,$F0,$9D,$3C,$00,$00,$00,$00,$00,$00 ; $3CD4
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; $3CE4
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$96,$03,$42,$4F ; $3CF4
    DB $4E,$55,$53,$40,$50,$41,$43,$3B,$4D,$41,$4E,$40,$46,$4F,$52,$40 ; $3D04
    DB $40,$40,$30,$30,$30,$40,$5D,$5E,$5F,$2F,$8E,$2F,$80,$3A,$03,$5C ; $3D14
    DB $40,$31,$39,$38,$30,$40,$4D,$49,$44,$57,$41,$59,$40,$4D,$46,$47 ; $3D24
    DB $25,$43,$4F,$25,$2F,$83,$2F,$80,$3D,$03,$5C,$40,$31,$39,$38,$30 ; $3D34
    DB $40,$4D,$49,$44,$57,$41,$59,$40,$4D,$46,$47,$25,$43,$4F,$25,$2F ; $3D44
    DB $83,$2F,$80,$C5,$02,$3B,$53,$48,$41,$44,$4F,$57,$40,$40,$40,$2F ; $3D54
    DB $81,$2F,$80,$65,$01,$26,$42,$4C,$49,$4E,$4B,$59,$26,$40,$2F,$81 ; $3D64
    DB $2F,$80,$C8,$02,$3B,$53,$50,$45,$45,$44,$59,$40,$40,$40,$2F,$83 ; $3D74
    DB $2F,$80,$68,$01,$26,$50,$49,$4E,$4B,$59,$26,$40,$40,$2F,$83,$2F ; $3D84
    DB $80,$CB,$02,$3B,$42,$41,$53,$48,$46,$55,$4C,$40,$40,$2F,$85,$2F ; $3D94
    DB $80,$6B,$01,$26,$49,$4E,$4B,$59,$26,$40,$40,$40,$2F,$85,$2F,$80 ; $3DA4
    DB $CE,$02,$3B,$50,$4F,$4B,$45,$59,$40,$40,$40,$40,$2F,$87,$2F,$80 ; $3DB4
    DB $6E,$01,$26,$43,$4C,$59,$44,$45,$26,$40,$40,$2F,$87,$2F,$80,$C5 ; $3DC4
    DB $02,$3B,$41,$41,$41,$41,$41,$41,$41,$41,$3B,$2F,$81,$2F,$80,$65 ; $3DD4
    DB $01,$26,$42,$42,$42,$42,$42,$42,$42,$26,$2F,$81,$2F,$80,$C8,$02 ; $3DE4
    DB $3B,$43,$43,$43,$43,$43,$43,$43,$43,$3B,$2F,$83,$2F,$80,$68,$01 ; $3DF4
    DB $26,$44,$44,$44,$44,$44,$44,$44,$26,$2F,$83,$2F,$80,$CB,$02,$3B ; $3E04
    DB $45,$45,$45,$45,$45,$45,$45,$45,$3B,$2F,$85,$2F,$80,$6B,$01,$26 ; $3E14
    DB $46,$46,$46,$46,$46,$46,$46,$26,$2F,$85,$2F,$80,$CE,$02,$3B,$47 ; $3E24
    DB $47,$47,$47,$47,$47,$47,$47,$3B,$2F,$87,$2F,$80,$6E,$01,$26,$48 ; $3E34
    DB $48,$48,$48,$48,$48,$48,$26,$2F,$87,$2F,$80,$0C,$03,$50,$41,$43 ; $3E44
    DB $3B,$4D,$41,$4E,$2F,$8F,$2F,$80 ; $3E54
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
    CALL $946A                 ; BC=maze wall stream, HL=4000.
WALL_STREAM_LOOP:
    LD A,(BC)
    AND A
    RET Z
    JP M,WALL_STREAM_TILE+$8000
    LD E,A
    LD D,$00
    ADD HL,DE
    DEC HL
    INC BC
    LD A,(BC)
WALL_STREAM_TILE:
    INC HL
    CALL $0F48                 ; rotated address + exact rotated wall glyph.
    PUSH AF
    PUSH HL
    LD DE,$83E0
    LD A,L
    AND $1F
    ADD A,A
    LD H,$00
    LD L,A
    ADD HL,DE
    POP DE
    AND A
    SBC HL,DE
    POP AF
    XOR $01
    CALL $0F48
    EX DE,HL
    INC BC
    JR WALL_STREAM_LOOP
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
    LD E,(IY+$00)
    ADD HL,DE
    RLCA
    JR NC,DOT_DRAW_SKIP
    PUSH AF
    LD A,$10
    CALL $0F45
    POP AF
DOT_DRAW_SKIP:
    INC IY
    DEC C
    JR NZ,DOT_DRAW_BIT
    INC IX
    DJNZ DOT_DRAW_ROW
    JP $94EC                   ; modified original energizer writer.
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
    LD E,(IY+$00)
    ADD HL,DE
    CALL $0F42
    CP $10
    SCF
    JR Z,DOT_SAVE_SET
    CCF
DOT_SAVE_SET:
    RL (IX+$00)
    INC IY
    DEC C
    JR NZ,DOT_SAVE_BIT
    INC IX
    DJNZ DOT_SAVE_ROW
    JP $9504                   ; modified original energizer reader.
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
    LD DE,45 ;720 full board1 units /16 track pixels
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
