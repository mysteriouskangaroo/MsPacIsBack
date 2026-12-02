; Stock Ms. Pac-Man physical chip: pacman.6h
; Raw loader origin $2000; 4096 bytes. Z80; SjASMPlus.
; U5/U6/U7 are scrambled storage, not direct CPU addresses.
; Initial reconstruction: byte declarations with verified reference hints.
; Hints are present only where the flat reference bytes match this region.
; No claim is made that the complete game has been analyzed.
    ORG $2000
CHIP_PACMAN_6H_START:
    DB $FD,$7E,$00 ; $2000 | reference: ld      a,(iy+#00)	; load A with IY value (Y position)
    DB $DD,$86,$00 ; $2003 | reference: add     a,(ix+#00)	; add with destination Y value
    DB $6F ; $2006 | reference: ld      l,a		; store result into L
    DB $FD,$7E,$01 ; $2007 | reference: ld      a,(iy+#01)	; load A with IY value (X position)
    DB $DD,$86,$01 ; $200A | reference: add     a,(ix+#01)	; add with destination X value
    DB $67 ; $200D | reference: ld      h,a		; store result into H
    DB $C9 ; $200E | reference: ret     		; return
    DB $CD,$00,$20 ; $200F | reference: call    #2000		; HL := (IX) + (IY)
    DB $CD,$65,$00 ; $2012 | reference: call    #0065		; convert to screen position
    DB $7E ; $2015 | reference: ld      a,(hl)		; load A with the value in this screen position
    DB $A7 ; $2016 | reference: and     a		; clear flags
    DB $C9 ; $2017 | reference: ret     		; return
    DB $7D ; $2018 | reference: ld      a,l		; load A with X position
    DB $CB,$3F ; $2019 | reference: srl     a
    DB $CB,$3F ; $201B | reference: srl     a
    DB $CB,$3F ; $201D | reference: srl     a		; shift right 3 times
    DB $C6,$20 ; $201F | reference: add     a,#20		; add offset
    DB $6F ; $2021 | reference: ld      l,a		; store into L
    DB $7C ; $2022 | reference: ld      a,h		; load A with Y position
    DB $CB,$3F ; $2023 | reference: srl     a
    DB $CB,$3F ; $2025 | reference: srl     a
    DB $CB,$3F ; $2027 | reference: srl     a		; shift right 3 times
    DB $C6,$1E ; $2029 | reference: add     a,#1e		; add offset
    DB $67 ; $202B | reference: ld      h,a		; store into H.  HL now has screen location
    DB $C9 ; $202C | reference: ret     		; return
    DB $F5,$C5,$7D,$D6,$20,$6F,$7C,$D6,$20,$67,$06,$00,$CB,$24,$CB,$24 ; $202D
    DB $CB,$24,$CB,$24,$CB,$10,$CB,$24,$CB,$10,$4C,$26,$00,$09,$01,$40 ; $203D
    DB $40,$09,$C1,$F1,$C9 ; $204D
    DB $CD,$65,$00 ; $2052 | reference: call    #0065		; convert Y,X position to screen position
    DB $11,$00,$04 ; $2055 | reference: ld      de,#0400	; load DE with color grid offset
    DB $19 ; $2058 | reference: add     hl,de		; add offset.  HL now has color screen position
    DB $C9 ; $2059 | reference: ret     		; return
    DB $CD,$52,$20 ; $205A | reference: call    #2052		; convert ghost Y,X position in HL to a color screen location
    DB $7E ; $205D | reference: ld      a,(hl)		; load A with the color of the ghost's location
    DB $FE,$1B ; $205E | reference: cp      #1b		; == #1b ? (code for no change of direction, eg above the ghost home in pac-man)
    DB $20,$04,$3E ; $2060
    DB $01 ; $2063
    DB $02 ; $2064 | reference: ld      (bc),a		; store into ghost tunnel slowdown flag (pac-man only)
    DB $C9 ; $2065 | reference: ret     		; return (pac-man only)
    DB $AF ; $2066 | reference: xor     a		; A := #00
    DB $02 ; $2067 | reference: ld      (bc),a		; store into ghost tunnel slowdown flag
    DB $C9 ; $2068 | reference: ret     		; return
    DB $3A,$A1,$4D ; $2069 | reference: ld      a,(#4da1)	; load A with pink ghost substate
    DB $A7 ; $206C | reference: and     a		; is the pink ghost at home ?
    DB $C0 ; $206D | reference: ret     nz		; no, return
    DB $3A,$12,$4E ; $206E | reference: ld      a,(#4e12)	; load A with flag that is 1 after dying in a level, reset to 0 if ghosts have left home
    DB $A7 ; $2071 | reference: and     a		; is this flag set ?
    DB $CA,$7E,$20 ; $2072 | reference: jp      z,#207e		; no, skip ahead
    DB $3A,$9F,$4D ; $2075 | reference: ld      a,(#4d9f)	; yes, load A with eaten pills counter after pacman has died in a level
    DB $FE,$07 ; $2078 | reference: cp      #07		; == #07 ?
    DB $C0 ; $207A | reference: ret     nz		; no, return
    DB $C3,$86,$20 ; $207B | reference: jp      #2086		; yes, jump ahead and release pink ghost
    DB $21,$B8,$4D ; $207E | reference: ld      hl,#4db8	; load HL with address of pink ghost counter to go out of home pill limit
    DB $3A,$0F,$4E ; $2081 | reference: ld      a,(#4e0f)	; load A with counter incremented if orange, blue and pink ghosts are home and pacman is eating pills.
    DB $BE ; $2084 | reference: cp      (hl)		; has the counter been exceeded?
    DB $D8 ; $2085 | reference: ret     c		; no, return
    DB $3E,$02 ; $2086 | reference: ld      a,#02		; A := #02
    DB $32,$A1,$4D ; $2088 | reference: ld      (#4da1),a	; store into pink ghost substate to indicate he is leaving the ghost house
    DB $C9 ; $208B | reference: ret     		; return
    DB $3A,$A2,$4D ; $208C | reference: ld      a,(#4da2)	; load A with blue ghost (inky) substate
    DB $A7 ; $208F | reference: and     a		; is inky at home ?
    DB $C0 ; $2090 | reference: ret     nz		; no, return
    DB $3A,$12,$4E ; $2091 | reference: ld      a,(#4e12)	; yes, load A with flag that is 1 after dying in a level, reset to 0 if ghosts have left home
    DB $A7 ; $2094 | reference: and     a		; is this flag set ?
    DB $CA,$A1,$20 ; $2095 | reference: jp      z,#20a1		; no, skip ahead
    DB $3A,$9F,$4D ; $2098 | reference: ld      a,(#4d9f)	; yes, load A with eaten pills counter after pacman has died in a level
    DB $FE,$11 ; $209B | reference: cp      #11		; == #11 ?
    DB $C0 ; $209D | reference: ret     nz		; no, return
    DB $C3,$A9,$20 ; $209E | reference: jp      #20a9		; yes, skip ahead and release inky
    DB $21,$B9,$4D ; $20A1 | reference: ld      hl,#4db9	; load HL with address of inky counter to go out of home pill limit
    DB $3A,$10,$4E ; $20A4 | reference: ld      a,(#4e10)	; load A with counter incremented if blue ghost and orange ghost is home and pacman is eating pills.
    DB $BE ; $20A7 | reference: cp      (hl)		; has the counter been exceeded ?
    DB $D8 ; $20A8 | reference: ret     c		; no, return
    DB $3E,$03 ; $20A9 | reference: ld      a,#03		; A := #03
    DB $32,$A2,$4D ; $20AB | reference: ld      (#4da2),a	; store in inky's ghost state
    DB $C9 ; $20AE | reference: ret     		; return
    DB $3A,$A3,$4D ; $20AF | reference: ld      a,(#4da3)	; load A with orange ghost substate
    DB $A7 ; $20B2 | reference: and     a		; is orange ghost at home ?
    DB $C0 ; $20B3 | reference: ret     nz		; no, return
    DB $3A,$12,$4E ; $20B4 | reference: ld      a,(#4e12)	; yes, load A with flag that is 1 after dying in a level, reset to 0 if ghosts have left home
    DB $A7 ; $20B7 | reference: and     a		; is this flag set ?
    DB $CA,$C9,$20 ; $20B8 | reference: jp      z,#20c9		; no, skip ahead
    DB $3A,$9F,$4D ; $20BB | reference: ld      a,(#4d9f)	; yes, load A with eaten pills counter after pacman has died in a level
    DB $FE,$20 ; $20BE | reference: cp      #20		; == #20 ?
    DB $C0 ; $20C0 | reference: ret     nz		; no, return
    DB $AF ; $20C1 | reference: xor     a		; yes, A := #00
    DB $32,$12,$4E ; $20C2 | reference: ld      (#4e12),a	; clear flag that is 1 after dying in a level, reset to 0 if ghosts have left home
    DB $32,$9F,$4D ; $20C5 | reference: ld      (#4d9f),a	; clear eaten pills counter after pacman has died in a level
    DB $C9 ; $20C8 | reference: ret     		; return
    DB $21,$BA,$4D ; $20C9 | reference: ld      hl,#4dba	; load HL with address of orange ghost to go out of home pill limit
    DB $3A,$11,$4E ; $20CC | reference: ld      a,(#4e11)	; load A with counter incremented if orange ghost is home alone and pacman is eating pills
    DB $BE ; $20CF | reference: cp      (hl)		; has the counter been exceeded ?
    DB $D8 ; $20D0 | reference: ret     c		; no, return
    DB $3E,$03 ; $20D1 | reference: ld      a,#03		; A := #03
    DB $32,$A3,$4D ; $20D3 | reference: ld      (#4da3),a	; store into orange ghost state
    DB $C9 ; $20D6 | reference: ret     		; return
    DB $3A,$A3,$4D ; $20D7 | reference: ld      a,(#4da3)	; load A with orange ghost state
    DB $A7 ; $20DA | reference: and     a		; is the ghost living in the ghost house?
    DB $C8 ; $20DB | reference: ret     z		; yes, return
    DB $21,$0E,$4E ; $20DC | reference: ld      hl,#4e0e	; load HL with number of pellets eaten address
    DB $3A,$B6,$4D ; $20DF | reference: ld      a,(#4db6)	; load A with first difficulty flag
    DB $A7 ; $20E2 | reference: and     a		; has flag been set ?
    DB $C2,$F4,$20 ; $20E3 | reference: jp      nz,#20f4	; yes, skip ahead
    DB $3E,$F4 ; $20E6 | reference: ld      a,#f4		; no, A := #F4
    DB $96 ; $20E8 | reference: sub     (hl)		; subract number of pellets eaten
    DB $47 ; $20E9 | reference: ld      b,a		; load B with the result
    DB $3A,$BB,$4D ; $20EA | reference: ld      a,(#4dbb)	; load A with remainder of pills when first diff. flag is set
    DB $90 ; $20ED | reference: sub     b		; subtract the result found above.  is it time to set the flag ?
    DB $D8 ; $20EE | reference: ret     c		; no, return
    DB $3E,$01 ; $20EF | reference: ld      a,#01		; A := #01
    DB $32,$B6,$4D ; $20F1 | reference: ld      (#4db6),a	; set 1st difficulty flag so red ghost goes for pacman
    DB $3A,$B7,$4D ; $20F4 | reference: ld      a,(#4db7)	; load A with 2nd difficulty flag
    DB $A7 ; $20F7 | reference: and     a		; 2nd difficulty flag set yet ?
    DB $C0 ; $20F8 | reference: ret     nz		; no, return
    DB $3E,$F4 ; $20F9 | reference: ld      a,#f4		; else A := #F4
    DB $96 ; $20FB | reference: sub     (hl)		; subtract number of pellets eaten
    DB $47 ; $20FC | reference: ld      b,a		; save result into B
    DB $3A,$BC,$4D ; $20FD | reference: ld      a,(#4dbc)	; load A with remainder of pills when second diff. flag is set
    DB $90 ; $2100 | reference: sub     b		; subract result computed above.  is it time to set the 2nd difficulty flag?
    DB $D8 ; $2101 | reference: ret     c		; no, return
    DB $3E,$01 ; $2102 | reference: ld      a,#01		; yes, A := #01
    DB $32,$B7,$4D ; $2104 | reference: ld      (#4db7),a	; set 2nd difficulty flag
    DB $C9 ; $2107 | reference: ret     		; return
    DB $3A,$06,$4E,$E7,$1A,$21,$40,$21,$4B,$21,$0C,$00,$70,$21,$7B,$21 ; $2108
    DB $86,$21,$3A,$3A,$4D,$D6,$21 ; $2118
    DB $20,$0F ; $211F | reference: jr      nz,#2130
    DB $3C ; $2121 | reference: inc     a
    DB $32,$A0,$4D ; $2122 | reference: ld      (#4da0),a
    DB $32,$B7,$4D ; $2125 | reference: ld      (#4db7),a
    DB $CD,$06,$05 ; $2128 | reference: call    #0506
    DB $21,$06,$4E ; $212B | reference: ld      hl,#4e06	; load HL with state in first cutscene
    DB $34 ; $212E | reference: inc     (hl)		; increase
    DB $C9 ; $212F | reference: ret     		; return
    DB $CD,$06,$18 ; $2130 | reference: call    #1806
    DB $CD,$06,$18 ; $2133 | reference: call    #1806
    DB $CD,$36,$1B ; $2136 | reference: call    #1b36
    DB $CD,$36,$1B ; $2139 | reference: call    #1b36
    DB $CD,$23,$0E ; $213C | reference: call    #0e23		; change animation of ghosts every 8th frame
    DB $C9 ; $213F | reference: ret
    DB $3A,$3A,$4D ; $2140 | reference: ld      a,(#4d3a)
    DB $D6,$1E ; $2143 | reference: sub     #1e
    DB $C2,$30,$21 ; $2145 | reference: jp      nz,#2130
    DB $C3,$2B,$21 ; $2148 | reference: jp      #212b
    DB $3A,$32,$4D ; $214B | reference: ld      a,(#4d32)
    DB $D6,$1E ; $214E | reference: sub     #1e
    DB $C2,$36,$21 ; $2150 | reference: jp      nz,#2136
    DB $CD,$70,$1A ; $2153 | reference: call    #1a70
    DB $AF,$32,$AC,$4E,$32,$BC,$4E ; $2156
    DB $CD,$A5,$05 ; $215D | reference: call    #05a5
    DB $22,$1C,$4D ; $2160 | reference: ld      (#4d1c),hl
    DB $3A,$3C,$4D ; $2163 | reference: ld      a,(#4d3c)
    DB $32,$30,$4D ; $2166 | reference: ld      (#4d30),a
    DB $F7 ; $2169 | reference: rst     #30		; set timed task to to increase state in 1st cutscene (#4E06)
    DB $45 ; $216A | reference: 07 00				; task timer=#45, task=7, param=0
    DB $07,$00 ; $216B
    DB $C3,$2B,$21 ; $216D | reference: jp      #212b
    DB $3A,$32,$4D ; $2170 | reference: ld      a,(#4d32)
    DB $D6,$2F ; $2173 | reference: sub     #2f
    DB $C2,$36,$21 ; $2175 | reference: jp      nz,#2136
    DB $C3,$2B,$21 ; $2178 | reference: jp      #212b
    DB $3A,$32,$4D ; $217B | reference: ld      a,(#4d32)
    DB $D6,$3D ; $217E | reference: sub     #3d
    DB $C2,$30,$21 ; $2180 | reference: jp      nz,#2130
    DB $C3,$2B,$21 ; $2183 | reference: jp      #212b
    DB $CD,$06,$18 ; $2186 | reference: call    #1806
    DB $CD,$06,$18 ; $2189 | reference: call    #1806
    DB $3A,$3A,$4D ; $218C | reference: ld      a,(#4d3a)
    DB $D6,$3D ; $218F | reference: sub     #3d
    DB $C0 ; $2191 | reference: ret     nz
    DB $32,$06,$4E ; $2192 | reference: ld      (#4e06),a
    DB $F7 ; $2195 | reference: rst     #30		; set timed task to increase main subroutine number (#4E04)
    DB $45 ; $2196 | reference: 00 00				; task timer = #45, task = 0, parameter = 0
    DB $00,$00 ; $2197
    DB $21,$04,$4E ; $2199 | reference: ld      hl,#4e04
    DB $34 ; $219C | reference: inc     (hl)		; increase main subroutine number
    DB $C9 ; $219D | reference: ret     		; return
; Canonical Ms. Pac-Man trace: enabled U5 overlay supplies JP $344F at $21A1,
; replacing this Pac-Man-only dispatcher. The old table/body $21A8-$2296 is
; unreachable through the Ms. Pac-Man entry; preserve this canonical reference.
; The shared completion helper $2195 remains live (interpreter $35E9).
    DB $3A,$07,$4E ; $219E | reference: ld      a,(#4e07)	; load A with 2nd cutscene subroutine number
    DB $FD,$21,$D2 ; $21A1
    DB $41 ; $21A4 | reference: ; junk
    DB $E7,$C2,$21,$0C,$00,$E1,$21,$F5,$21,$0C,$22,$1E,$22,$44,$22,$5D ; $21A5
    DB $22,$0C,$00,$6A,$22,$0C,$00,$86,$22,$0C,$00,$8D,$22,$3E,$01,$32 ; $21B5
    DB $D2,$45 ; $21C5
    DB $32,$D3,$45 ; $21C7 | reference: ld      (#45d3),a
    DB $32,$F2,$45 ; $21CA | reference: ld      (#45f2),a
    DB $32,$F3,$45 ; $21CD | reference: ld      (#45f3),a
    DB $CD,$06,$05 ; $21D0 | reference: call    #0506
    DB $FD,$36,$00,$60 ; $21D3 | reference: ld      (iy+#00),#60
    DB $FD,$36,$01,$61 ; $21D7 | reference: ld      (iy+#01),#61
    DB $F7 ; $21DB | reference: rst     #30		; set timed task to increase state in 2nd cutscene (#4E07)
    DB $43 ; $21DC | reference: 08 00				; task timer = #43, task = 8, parameter = 0
    DB $08,$00 ; $21DD
    DB $18,$0F ; $21DF | reference: jr      #21f0           ; skip ahead
    DB $3A,$3A,$4D ; $21E1 | reference: ld      a,(#4d3a)
    DB $D6,$2C ; $21E4 | reference: sub     #2c
    DB $C2,$30,$21 ; $21E6 | reference: jp      nz,#2130
    DB $3C ; $21E9 | reference: inc     a
    DB $32,$A0,$4D ; $21EA | reference: ld      (#4da0),a
    DB $32,$B7,$4D ; $21ED | reference: ld      (#4db7),a
    DB $21,$07,$4E ; $21F0 | reference: ld      hl,#4e07	; load HL with state in second cutscene
    DB $34 ; $21F3 | reference: inc     (hl)		; increase
    DB $C9 ; $21F4 | reference: ret     		; return
    DB $3A,$01,$4D ; $21F5 | reference: ld      a,(#4d01)
    DB $FE,$77 ; $21F8 | reference: cp      #77
    DB $28,$05 ; $21FA | reference: jr      z,#2201         ; (5)
    DB $FE,$78 ; $21FC | reference: cp      #78
    DB $C2,$30,$21 ; $21FE | reference: jp      nz,#2130
    DB $21,$84,$20 ; $2201 | reference: ld      hl,#2084
    DB $22,$4E,$4D ; $2204 | reference: ld      (#4d4e),hl
    DB $22,$50,$4D ; $2207 | reference: ld      (#4d50),hl
    DB $18,$E4 ; $220A | reference: jr      #21f0           ; (-28)
    DB $3A,$01,$4D ; $220C | reference: ld      a,(#4d01)
    DB $D6,$78 ; $220F | reference: sub     #78
    DB $C2,$37,$22 ; $2211 | reference: jp      nz,#2237
    DB $FD,$36,$00,$62 ; $2214 | reference: ld      (iy+#00),#62
    DB $FD,$36,$01,$63 ; $2218 | reference: ld      (iy+#01),#63
    DB $18,$D2 ; $221C | reference: jr      #21f0           ; (-46)
    DB $3A,$01,$4D ; $221E | reference: ld      a,(#4d01)
    DB $D6,$7B ; $2221 | reference: sub     #7b
    DB $20,$12 ; $2223 | reference: jr      nz,#2237        ; (18)
    DB $FD,$36,$00,$64 ; $2225 | reference: ld      (iy+#00),#64
    DB $FD,$36,$01,$65 ; $2229 | reference: ld      (iy+#01),#65
    DB $FD,$36,$20,$66 ; $222D | reference: ld      (iy+#20),#66
    DB $FD,$36,$21,$67 ; $2231 | reference: ld      (iy+#21),#67
    DB $18,$B9 ; $2235 | reference: jr      #21f0           ; (-71)
    DB $CD,$06,$18 ; $2237 | reference: call    #1806
    DB $CD,$06,$18 ; $223A | reference: call    #1806
    DB $CD,$36,$1B ; $223D | reference: call    #1b36
    DB $CD,$23,$0E ; $2240 | reference: call    #0e23		; change animation of ghosts every 8th frame
    DB $C9 ; $2243 | reference: ret
    DB $3A,$01,$4D ; $2244 | reference: ld      a,(#4d01)
    DB $D6,$7E ; $2247 | reference: sub     #7e
    DB $20,$EC ; $2249 | reference: jr      nz,#2237        ; (-20)
    DB $FD,$36,$00,$68 ; $224B | reference: ld      (iy+#00),#68
    DB $FD,$36,$01,$69 ; $224F | reference: ld      (iy+#01),#69
    DB $FD,$36,$20,$6A ; $2253 | reference: ld      (iy+#20),#6a
    DB $FD,$36,$21,$6B ; $2257 | reference: ld      (iy+#21),#6b
    DB $18,$93 ; $225B | reference: jr      #21f0           ; (-109)
    DB $3A,$01,$4D ; $225D | reference: ld      a,(#4d01)
    DB $D6,$80 ; $2260 | reference: sub     #80
    DB $20,$D3 ; $2262 | reference: jr      nz,#2237        ; (-45)
    DB $F7 ; $2264 | reference: rst     #30		; set timed task to increase state in 2nd cutscene (#4E07)
    DB $4F ; $2265 | reference: 08 00				; task timer = #4F, task = 8, parameter = 0
    DB $08,$00 ; $2266
    DB $18,$86 ; $2268 | reference: jr      #21f0           ; jump back
    DB $21,$01,$4D ; $226A | reference: ld      hl,#4d01
    DB $34 ; $226D | reference: inc     (hl)
    DB $34 ; $226E | reference: inc     (hl)
    DB $FD,$36,$00,$6C ; $226F | reference: ld      (iy+#00),#6c
    DB $FD,$36,$01,$6D ; $2273 | reference: ld      (iy+#01),#6d
    DB $FD,$36,$20,$40 ; $2277 | reference: ld      (iy+#20),#40
    DB $FD,$36,$21,$40 ; $227B | reference: ld      (iy+#21),#40
    DB $F7 ; $227F | reference: rst     #30		; set timed task to increase state in 2nd cutscene (#4E07)
    DB $4A ; $2280 | reference: 08 00				; task timer = #4A, task = 8, parameter = 0
    DB $08,$00 ; $2281
    DB $C3,$F0,$21 ; $2283 | reference: jp      #21f0		; jump back
    DB $F7 ; $2286 | reference: rst     #30		; set timed task to increase state in 2nd cutscene (#4E07)
    DB $54 ; $2287 | reference: 08 00				; task timer = #54, task = 8, parameter = 0
    DB $08,$00 ; $2288
    DB $C3,$F0,$21 ; $228A | reference: jp      #21f0		; jump back
    DB $AF ; $228D | reference: xor     a		; A := #00
    DB $32,$07,$4E ; $228E | reference: ld      (#4e07),a	; store into cutscene subroutine number
    DB $21,$04,$4E ; $2291 | reference: ld      hl,#4e04	; load HL with main subroutine number
    DB $34 ; $2294 | reference: inc     (hl)
    DB $34 ; $2295 | reference: inc     (hl)		; add 2 to main subroutine number
    DB $C9 ; $2296 | reference: ret     		; return
    DB $3A,$08,$4E ; $2297 | reference: ld      a,(#4e08)	; load A with 3rd cutscene subroutine number (pac-man only)
    DB $E7,$A7,$22 ; $229A
    DB $BE ; $229D | reference: 22		; #22BE
    DB $22,$0C,$00 ; $229E
    DB $DD ; $22A1 | reference: 22		; #22DD
    DB $22 ; $22A2
    DB $F5 ; $22A3 | reference: 22		; #22F5
    DB $22 ; $22A4
    DB $FE ; $22A5 | reference: 22		; #22FE
    DB $22 ; $22A6
    DB $3A,$3A,$4D ; $22A7 | reference: ld	a,(#4d3a)
    DB $D6,$25 ; $22AA | reference: sub 	#25
    DB $C2,$30,$21 ; $22AC | reference: jp      nz,#2130
    DB $3C ; $22AF | reference: inc     a
    DB $32,$A0,$4D ; $22B0 | reference: ld      (#4da0),a
    DB $32,$B7,$4D ; $22B3 | reference: ld      (#4db7),a
    DB $CD,$06,$05 ; $22B6 | reference: call    #0506
    DB $21,$08,$4E ; $22B9 | reference: ld      hl,#4e08	; load HL with state in third cutscene
    DB $34 ; $22BC | reference: inc     (hl)		; increase
    DB $C9 ; $22BD | reference: ret     		; return
    DB $3A,$01,$4D ; $22BE | reference: ld      a,(#4d01)
    DB $FE,$FF ; $22C1 | reference: cp      #ff
    DB $28,$05 ; $22C3 | reference: jr      z,#22ca         ; (5)
    DB $FE,$FE ; $22C5 | reference: cp      #fe
    DB $C2,$30,$21 ; $22C7 | reference: jp      nz,#2130
    DB $3C ; $22CA | reference: inc     a
    DB $3C ; $22CB | reference: inc     a
    DB $32,$01,$4D ; $22CC | reference: ld      (#4d01),a
    DB $3E,$01 ; $22CF | reference: ld      a,#01
    DB $32,$B1,$4D ; $22D1 | reference: ld      (#4db1),a
    DB $CD,$FE,$1E ; $22D4 | reference: call    #1efe
    DB $F7 ; $22D7 | reference: rst     #30		; set timed task to increase state in 3rd cutscene (#4E08)
    DB $4A ; $22D8 | reference: 09 00				; task timer = #4A, task = 9, parameter = 0
    DB $09,$00 ; $22D9
    DB $18,$DC ; $22DB | reference: jr      #22b9           ; jump back and return
    DB $3A,$32,$4D ; $22DD | reference: ld      a,(#4d32)
    DB $D6,$2D ; $22E0 | reference: sub     #2d
    DB $28,$D5 ; $22E2 | reference: jr      z,#22b9         ; (-43)
    DB $3A,$00,$4D ; $22E4 | reference: ld      a,(#4d00)
    DB $32,$D2,$4D ; $22E7 | reference: ld      (#4dd2),a
    DB $3A,$01,$4D ; $22EA | reference: ld      a,(#4d01)
    DB $D6,$08 ; $22ED | reference: sub     #08
    DB $32,$D3,$4D ; $22EF | reference: ld      (#4dd3),a
    DB $C3,$30,$21 ; $22F2 | reference: jp      #2130
    DB $3A,$32,$4D ; $22F5 | reference: ld      a,(#4d32)
    DB $D6,$1E ; $22F8 | reference: sub     #1e
    DB $28,$BD ; $22FA | reference: jr      z,#22b9         ; (-67)
    DB $18,$E6 ; $22FC | reference: jr      #22e4           ; (-26)
    DB $AF ; $22FE | reference: xor     a		; A := #00
    DB $32,$08,$4E ; $22FF | reference: ld      (#4e08),a	; clear state in third cutscene
    DB $F7 ; $2302 | reference: rst     #30		; set timed task to increase main subroutine number (#4E04)
    DB $45 ; $2303 | reference: 00 00				; task timer = #45, task = #00, parameter = #00
    DB $00,$00 ; $2304
    DB $21,$04,$4E ; $2306 | reference: ld      hl,#4e04	; load HL with level state subroutine #
    DB $34 ; $2309 | reference: inc     (hl)		; increment
    DB $C9 ; $230A | reference: ret     		; return
    DB $21,$00,$50 ; $230B | reference: ld      hl,#5000	; load HL with starting memory address
    DB $06,$08 ; $230E | reference: ld      b,#08		; For B = 1 to 8
    DB $AF ; $2310 | reference: xor     a		; A := #00
    DB $77 ; $2311 | reference: ld      (hl),a		; clear memory
    DB $2C ; $2312 | reference: inc     l		; next memory
    DB $10,$FC ; $2313 | reference: djnz    #2311           ; next B
    DB $21,$00,$40 ; $2315 | reference: ld      hl,#4000	; load HL with start of Video RAM
    DB $06,$04 ; $2318 | reference: ld      b,#04		; For B = 1 to 4
    DB $32,$C0,$50 ; $231A | reference: ld      (#50c0),a	; kick the dog
    DB $32,$07,$50 ; $231D | reference: ld      (#5007),a	; kick coin counter?
    DB $3E,$40 ; $2320 | reference: ld      a,#40		; A := #40 (clear character)
    DB $77 ; $2322 | reference: ld      (hl),a		; clear screen memory
    DB $2C ; $2323 | reference: inc     l		; next address (low byte)
    DB $20,$FC ; $2324 | reference: jr      nz,#2322        ; loop #FF times
    DB $24 ; $2326 | reference: inc     h		; next address (high byte)
    DB $10,$F1 ; $2327 | reference: djnz    #231a           ; Next B
    DB $06,$04 ; $2329 | reference: ld      b,#04		; For B = 1 to 4
    DB $32,$C0,$50 ; $232B | reference: ld      (#50c0),a	; kick the dog
    DB $AF ; $232E | reference: xor     a		; A := #00
    DB $32,$07,$50 ; $232F | reference: ld      (#5007),a	; kick coin counter?
    DB $3E,$0F ; $2332 | reference: ld      a,#0f		; A := #0F
    DB $77 ; $2334 | reference: ld      (hl),a		; set color
    DB $2C ; $2335 | reference: inc     l		; next address (low byte)
    DB $20,$FC ; $2336 | reference: jr      nz,#2334        ; loop #FF times
    DB $24 ; $2338 | reference: inc     h		; next high address
    DB $10,$F0 ; $2339 | reference: djnz    #232b           ; Next B
    DB $ED,$5E ; $233B
    DB $3E ; $233D
    DB $FA ; $233E
    DB $D3 ; $233F
    DB $00 ; $2340 | reference: nop
    DB $AF ; $2341 | reference: xor     a		; A := #00
    DB $32,$07,$50 ; $2342 | reference: ld      (#5007),a	; clear coin counter
    DB $3C ; $2345 | reference: inc     a		; A := #01    (a++)
    DB $32,$00,$50 ; $2346 | reference: ld      (#5000),a	; Enable interrupts (pcb)
    DB $FB ; $2349 | reference: ei			; Enable interrupts (cpu)
    DB $76 ; $234A | reference: halt			; WAIT for interrupt then jump 0x0038
    DB $32,$C0,$50 ; $234B | reference: ld      (#50c0),a	; kick dog
    DB $31,$C0,$4F ; $234E | reference: ld      sp,#4fc0	; set stack pointer
    DB $AF ; $2351 | reference: xor     a		; A := #00
    DB $21,$00,$50 ; $2352 | reference: ld      hl,#5000	; load HL with starting address #5000
    DB $01,$08,$08 ; $2355 | reference: ld      bc,#0808	; load counters with #08 and #08
    DB $CF ; $2358 | reference: rst     #8		; clear #5000 through #5007
    DB $21,$00,$4C ; $2359 | reference: ld      hl,#4c00	; load HL with start of RAM
    DB $06,$BE ; $235C | reference: ld      b,#be		; load counter with #BE
    DB $CF ; $235E | reference: rst     #8		; clear #4000 through #40BD
    DB $CF ; $235F | reference: rst     #8		; clear #40BE through #41BD
    DB $CF ; $2360 | reference: rst     #8		; clear #41BE through #42BD
    DB $CF ; $2361 | reference: rst     #8		; clear #42BE through #43BD
    DB $21,$40,$50 ; $2362 | reference: ld      hl,#5040	; load HL with start of sound output
    DB $06,$40 ; $2365 | reference: ld      b,#40		; set counter at #40
    DB $CF ; $2367 | reference: rst     #8		; clear #5040 through #5079
    DB $32,$C0,$50 ; $2368 | reference: ld      (#50c0),a	; kick dog
    DB $CD,$0D,$24 ; $236B | reference: call    #240d		; clear color ram
    DB $32,$C0,$50 ; $236E | reference: ld      (#50c0),a	; kick dog
    DB $06,$00 ; $2371 | reference: ld      b,#00		; set parameter to clear entire screen
    DB $CD,$ED,$23 ; $2373 | reference: call    #23ed		; clear entire screen
    DB $32,$C0,$50 ; $2376 | reference: ld      (#50c0),a	; kick dog
    DB $21,$C0,$4C ; $2379 | reference: ld      hl,#4cc0	; HL := #4CC0
    DB $22,$80,$4C ; $237C | reference: ld      (#4c80),hl	; store into  pointer to the end of the tasks list
    DB $22,$82,$4C ; $237F | reference: ld      (#4c82),hl	; store into  pointer to the beginning of the tasks list
    DB $3E,$FF ; $2382 | reference: ld      a,#ff		; set data to #FF
    DB $06,$40 ; $2384 | reference: ld      b,#40		; set counter to #40
    DB $CF ; $2386 | reference: rst     #8		; store data into #4CC0 through #4CFF = clears task list
    DB $3E,$01 ; $2387 | reference: ld      a,#01		; A := #01
    DB $32,$00,$50 ; $2389 | reference: ld      (#5000),a 	; enable software interrupts
    DB $FB ; $238C
    DB $2A,$82,$4C ; $238D | reference: ld      hl,(#4c82)	; load HL with the pointer to beginning of tasks list
    DB $7E ; $2390 | reference: ld      a,(hl)		; load A with the task value
    DB $A7 ; $2391 | reference: and     a		; examine value
    DB $FA,$8D,$23 ; $2392 | reference: jp      m,#238d		; if sign negative (EG #FF), loop again; nothing to do
    DB $36,$FF ; $2395 | reference: ld      (hl),#ff	; else store #FF into task value
    DB $2C ; $2397 | reference: inc     l		; next task parameter
    DB $46 ; $2398 | reference: ld      b,(hl)		; load B with task parameter
    DB $36,$FF ; $2399 | reference: ld      (hl),#ff	; store #FF into task parameter value
    DB $2C ; $239B | reference: inc     l		; next task
    DB $20,$02 ; $239C | reference: jr      nz,#23a0        ; If HL has not reached #4C00 then skip next step
    DB $2E,$C0 ; $239E | reference: ld      l,#c0		; else load L with #C0 to make HL #4CC0
    DB $22,$82,$4C ; $23A0 | reference: ld      (#4c82),hl	; store result into the task pointer
    DB $21,$8D,$23,$E5,$E7,$ED,$23,$D7,$24,$19,$24,$48,$24,$3D,$25,$8B ; $23A3
    DB $26,$0D,$24,$98,$26,$30,$27,$6C,$27,$A9,$27,$F1,$27,$3B,$28,$65 ; $23B3
    DB $28,$8F,$28,$B9,$28,$0D,$00,$A2,$26,$C9,$24,$35,$2A,$D0,$26,$87 ; $23C3
    DB $24,$E8,$23,$E3,$28,$E0,$2A,$5A,$2A,$6A,$2B,$EA,$2B,$5E,$2C,$A1 ; $23D3
    DB $2B,$75,$26,$B2,$26,$21,$04,$4E,$34,$C9,$78,$E7,$F3,$23,$00,$24 ; $23E3
    DB $3E ; $23F3 | reference: 40	ld	a,#40		; A := #40 (clear character)
    DB $40 ; $23F4
    DB $01,$04,$00 ; $23F5 | reference: ld	bc,#0004	; set up counters
    DB $21,$00,$40 ; $23F8 | reference: ld      hl,#4000	; start of video ram
    DB $CF ; $23FB | reference: rst     #8		; clear the screen
    DB $0D ; $23FC | reference: dec     c		; loop done?
    DB $20,$FC ; $23FD | reference: jr      nz,#23fb        ; no, loop again
    DB $C9 ; $23FF | reference: ret     		; return
    DB $3E,$40 ; $2400 | reference: ld      a,#40		; A := #40 (clear character)
    DB $21,$40,$40 ; $2402 | reference: ld      hl,#4040	; load HL with start of maze area of screen
    DB $01,$04,$80 ; $2405 | reference: ld      bc,#8004	; set up counters
    DB $CF ; $2408 | reference: rst     #8		; clear screen memory
    DB $0D ; $2409 | reference: dec     c		; loop done ?
    DB $20,$FC ; $240A | reference: jr      nz,#2408        ; no, loop again
    DB $C9 ; $240C | reference: ret     		; yes, return
    DB $AF ; $240D | reference: xor     a		; A := #00
    DB $01,$04,$00 ; $240E | reference: ld      bc,#0004	; set up counters
    DB $21,$00,$44 ; $2411 | reference: ld      hl,#4400	; load hL with start of color ram
    DB $CF ; $2414 | reference: rst     #8		; clear color ram
    DB $0D ; $2415 | reference: dec     c		; loop done ?
    DB $20,$FC ; $2416 | reference: jr      nz,#2414        ; no, loop again
    DB $C9 ; $2418 | reference: ret    			; return
; Maze stream emits blank-looking wall/filler glyphFD in every layout.
; Blank graphics are not free slots: keepFD empty and preserve tile identity.
    DB $21,$00,$40 ; $2419 | reference: ld      hl,#4000	; load HL with start of video ram
    DB $01,$35,$34 ; $241C
    DB $0A ; $241F | reference: ld      a,(bc)		; get maze data
    DB $A7 ; $2420 | reference: and     a		; == #00 ?
    DB $C8 ; $2421 | reference: ret     z		; yes, the end of the level data, return
    DB $FA,$2C,$24 ; $2422 | reference: jp      m,#242c		; if it's < #80, data is an offset.  if not, jump ahead
    DB $5F ; $2425 | reference: ld      e,a		; else copy to E
    DB $16,$00 ; $2426 | reference: ld      d,#00		; D := #00
    DB $19 ; $2428 | reference: add     hl,de		; adjust VRAM pointer
    DB $2B ; $2429 | reference: dec     hl		; decrease to offset the upcoming increase
    DB $03 ; $242A | reference: inc     bc		; point to next data
    DB $0A ; $242B | reference: ld      a,(bc)		; load next data from table
    DB $23 ; $242C | reference: inc     hl		; screen location
    DB $77 ; $242D | reference: ld      (hl),a		; store maze data to screen
    DB $F5 ; $242E | reference: push    af		; save AF
    DB $E5 ; $242F | reference: push    hl		; save HL
    DB $11,$E0,$83 ; $2430 | reference: ld      de,#83e0	; load DE with mirror position offset
    DB $7D ; $2433 | reference: ld      a,l		; load A with L
    DB $E6,$1F ; $2434 | reference: and     #1f		; mask bits
    DB $87 ; $2436 | reference: add     a,a		; A := A * 2
    DB $26,$00 ; $2437 | reference: ld      h,#00		; H := #00
    DB $6F ; $2439 | reference: ld      l,a		; load L with A
    DB $19 ; $243A | reference: add     hl,de		; add offset to HL
    DB $D1 ; $243B | reference: pop     de		; restore HL into DE
    DB $A7 ; $243C | reference: and     a		; clear carry flag
    DB $ED,$52 ; $243D | reference: sbc     hl,de		; subtract offset
    DB $F1 ; $243F | reference: pop     af		; restore AF
    DB $EE,$01 ; $2440 | reference: xor     #01		; flip bit 1 of maze data = calculate reflected maze tile
    DB $77 ; $2442 | reference: ld      (hl),a		; store reflected tile in position
    DB $EB ; $2443 | reference: ex      de,hl		; DE <-> HL
    DB $03 ; $2444 | reference: inc     bc		; next data
    DB $C3,$1F,$24 ; $2445 | reference: jp      #241f		; loop again
    DB $21,$00,$40 ; $2448 | reference: ld      hl,#4000	; load HL with start of video ram
    DB $DD,$21,$16 ; $244B
    DB $4E ; $244E | reference: ; junk
    DB $FD,$21,$B5,$35 ; $244F | reference: ld      iy,#35b5	; points to pill data (pac-man only)
    DB $16,$00 ; $2453 | reference: ld      d,#00		; D := #00
    DB $06,$1E ; $2455 | reference: ld      b,#1e		; load B with total # of pill entries
    DB $0E,$08 ; $2457 | reference: ld      c,#08		; C := #08
    DB $DD,$7E,$00 ; $2459 | reference: ld      a,(ix+#00)	; load A with pill entry
    DB $FD,$5E,$00 ; $245C | reference: ld      e,(iy+#00)	; load E with current offset
    DB $19 ; $245F | reference: add     hl,de		; adjust vram
    DB $07 ; $2460 | reference: rlca    		; rotate left.  was there a bit at bit 7 ?
    DB $30,$02 ; $2461 | reference: jr      nc,#2465        ; skip pill if no
    DB $36,$10 ; $2463 | reference: ld      (hl),#10	; else draw pill onscreen
    DB $FD,$23 ; $2465 | reference: inc     iy		; next table data
    DB $0D ; $2467 | reference: dec     c		; decrease counter
    DB $20,$F2 ; $2468 | reference: jr      nz,#245c        ; loop again if not zero
    DB $DD,$23 ; $246A | reference: inc     ix		; go to next pill entry
    DB $05 ; $246C | reference: dec     b		; decrease counter
    DB $20,$E8 ; $246D | reference: jr      nz,#2457        ; loop again if not zero
    DB $21,$34,$4E ; $246F | reference: ld      hl,#4e34	; load HL with power pills data entries address
    DB $11,$64,$40 ; $2472
    DB $ED,$A0 ; $2475 | reference: ldi
    DB $11,$78,$40 ; $2477 | reference: ld      de,#4078	; power pellet address (lower right)
    DB $ED,$A0 ; $247A | reference: ldi
    DB $11,$84,$43 ; $247C | reference: ld      de,#4384	; power pellet address (upper left)
    DB $ED,$A0 ; $247F | reference: ldi
    DB $11,$98,$43 ; $2481 | reference: ld      de,#4398	; power pellet address (lower left)
    DB $ED,$A0 ; $2484 | reference: ldi
    DB $C9 ; $2486 | reference: ret			; return
    DB $21,$00,$40 ; $2487 | reference: ld      hl,#4000	; load HL with start of video ram
    DB $DD,$21,$16 ; $248A
    DB $4E ; $248D | reference: ; junk
    DB $FD,$21,$B5,$35 ; $248E | reference: ld      iy,#35b5	; load IY with start of pill data table (pac-man only)
    DB $16,$00 ; $2492 | reference: ld      d,#00		; D := #00
    DB $06,$1E ; $2494 | reference: ld      b,#1e		; B := #1E (used for loop counter)
    DB $0E,$08 ; $2496 | reference: ld      c,#08		; C := #08 (used for loop counter)
    DB $FD,$5E,$00 ; $2498 | reference: ld      e,(iy+#00)	; load E with pellet data
    DB $19 ; $249B | reference: add     hl,de		; add to video ram counter
    DB $7E ; $249C | reference: ld      a,(hl)		; load A with the value that is already there
    DB $FE,$10 ; $249D | reference: cp      #10		; == #10 ?  (is there a dot on the screen ?)
    DB $37 ; $249F | reference: scf     		; set carry flag
    DB $28,$01 ; $24A0 | reference: jr      z,#24a3         ; if equal then skip next step
    DB $3F ; $24A2 | reference: ccf     		; invert the carry flag
    DB $DD,$CB,$00,$16 ; $24A3 | reference: rl      (ix+#00)	; rotate left.  sets or clears the bit used for this code
    DB $FD,$23 ; $24A7 | reference: inc     iy		; next pellet
    DB $0D ; $24A9 | reference: dec     c		; decrease counter.   is this loop done ?
    DB $20,$EC ; $24AA | reference: jr      nz,#2498        ; no, loop again
    DB $DD,$23 ; $24AC | reference: inc     ix		; next coded address
    DB $05 ; $24AE | reference: dec     b		; decrease counter.  is this loop done?
    DB $20,$E5 ; $24AF | reference: jr      nz,#2496        ; no, loop again
    DB $21,$64,$40 ; $24B1 | reference: ld      hl,#4064	; load HL with power pellet address
    DB $11,$34,$4E ; $24B4
    DB $ED,$A0 ; $24B7 | reference: ldi
    DB $21,$78,$40 ; $24B9 | reference: ld      hl,#4078	;  power pellet address
    DB $ED,$A0 ; $24BC | reference: ldi
    DB $21,$84,$43 ; $24BE | reference: ld      hl,#4384	;  power pellet address
    DB $ED,$A0 ; $24C1 | reference: ldi
    DB $21,$98,$43 ; $24C3 | reference: ld      hl,#4398	;  power pellet address
    DB $ED,$A0 ; $24C6 | reference: ldi
    DB $C9 ; $24C8 | reference: ret
    DB $21,$16,$4E ; $24C9 | reference: ld      hl,#4e16	; load HL with pill address start
    DB $3E,$FF ; $24CC | reference: ld      a,#ff		; A := #FF
    DB $06,$1E ; $24CE | reference: ld      b,#1e		; load counter with #1E addresses to fill
    DB $CF ; $24D0 | reference: rst     #8		; store #FF into #4E16 through #4E16 + #1E
    DB $3E,$14 ; $24D1 | reference: ld      a,#14		; A := #14
    DB $06,$04 ; $24D3 | reference: ld      b,#04		; load counter with #04
    DB $CF ; $24D5 | reference: rst     #8		; store #14 into next 4 addresses (power pills)
    DB $C9 ; $24D6 | reference: ret     		; return
    DB $58 ; $24D7 | reference: ld      e,b		; save task parameter to E, for use later at #24F3
    DB $78 ; $24D8 | reference: ld      a,b		; load A with task parameter
    DB $FE,$02 ; $24D9 | reference: cp      #02		; == # 02 ?
    DB $3E,$1F ; $24DB | reference: ld      a,#1f		; load A with #1F = white color for flashing at end of level
    DB $28,$02,$3E ; $24DD
    DB $10 ; $24E0 | reference: ; junk from pac-man
    DB $21,$40,$44 ; $24E1 | reference: ld	hl,#4440	; load HL with screen color RAM start addr.
    DB $01,$04,$80 ; $24E4 | reference: ld      bc,#8004	; load counters (#80 * #4 = #200 (or 512 decimal) screen locations)
    DB $CF ; $24E7 | reference: rst     #8		; color the screen
    DB $0D ; $24E8 | reference: dec     c		; decrease counter. are we done?
    DB $20,$FC ; $24E9 | reference: jr      nz,#24e7        ; no, loop again
    DB $3E,$0F ; $24EB | reference: ld      a,#0f		; else load A with white color
    DB $06,$40 ; $24ED | reference: ld      b,#40		; load counter with #40
    DB $21,$C0,$47 ; $24EF | reference: ld      hl,#47c0	; start address at top left of screen
    DB $CF ; $24F2 | reference: rst     #8		; color top bar white
    DB $7B ; $24F3 | reference: ld      a,e		; load A with E, this is the task parameter saved at #24D7
    DB $FE,$01 ; $24F4 | reference: cp      #01		; == #01 ?
    DB $C0 ; $24F6 | reference: ret     nz		; no, return
    DB $3E,$1A ; $24F7 | reference: ld      a,#1a		; else A := #1A.  this is the color code to prevent ghosts from changing directions above the ghost house and next to where pacman starts
    DB $11,$20,$00 ; $24F9
    DB $06,$06 ; $24FC | reference: ld      b,#06		; for B = 1 to 6
    DB $DD,$21,$A0,$45 ; $24FE | reference: ld      ix,#45a0	; load IX with start of color memory (near center right of screen)
    DB $DD,$77,$0C ; $2502 | reference: ld      (ix+#0c),a	; paint area above ghost house with color code to prevent changing directions
    DB $DD,$77,$18 ; $2505 | reference: ld      (ix+#18),a	; paint area above pacman start area with color code to prevent changing directions
    DB $DD,$19 ; $2508 | reference: add     ix,de		; add offset for next column
    DB $10,$F6 ; $250A | reference: djnz    #2502           ; loop until done
    DB $3E,$1B ; $250C | reference: ld      a,#1b		; load A with color code to slow down ghosts in tunnel
    DB $06,$05 ; $250E | reference: ld      b,#05		; for B = 1 to 5
    DB $DD,$21,$40,$44 ; $2510 | reference: ld      ix,#4440	; load IX with start of color memory
    DB $DD,$77,$0E ; $2514 | reference: ld      (ix+#0e),a	; paint tunnel with slowdown color
    DB $DD,$77,$0F ; $2517 | reference: ld      (ix+#0f),a	; paint tunnel with slowdown color
    DB $DD,$77,$10 ; $251A | reference: ld      (ix+#10),a	; paint tunnel with slowdown color
    DB $DD,$19 ; $251D | reference: add     ix,de		; add offset for next column
    DB $10,$F3 ; $251F | reference: djnz    #2514           ; loop until done
    DB $06,$05 ; $2521 | reference: ld      b,#05		; for B = 1 to 5
    DB $DD,$21,$20,$47 ; $2523 | reference: ld      ix,#4720	; load IX with start of color memory for left side of screen
    DB $DD,$77,$0E ; $2527 | reference: ld      (ix+#0e),a	; paint tunnel with slowdown color
    DB $DD,$77,$0F ; $252A | reference: ld      (ix+#0f),a	; paint tunnel with slowdown color
    DB $DD,$77,$10 ; $252D | reference: ld      (ix+#10),a	; paint tunnel with slowdown color
    DB $DD,$19 ; $2530 | reference: add     ix,de		; add offset for next column
    DB $10,$F3 ; $2532 | reference: djnz    #2527           ; loop until done
    DB $3E,$18 ; $2534 | reference: ld      a,#18		; A := #18 = code for pink color
    DB $32,$ED,$45 ; $2536 | reference: ld      (#45ed),a	; store into ghost house door (right side) color
    DB $32,$0D,$46 ; $2539 | reference: ld      (#460d),a	; store into ghost house door (left side) color
    DB $C9 ; $253C | reference: ret     		; return
    DB $DD,$21,$00,$4C ; $253D | reference: ld      ix,#4c00
    DB $DD,$36,$02,$20 ; $2541 | reference: ld      (ix+#02),#20	; set red ghost sprite
    DB $DD,$36,$04,$20 ; $2545 | reference: ld      (ix+#04),#20	; set pink ghost sprite
    DB $DD,$36,$06,$20 ; $2549 | reference: ld      (ix+#06),#20	; set inky sprite
    DB $DD,$36,$08,$20 ; $254D | reference: ld      (ix+#08),#20	; set orange ghost sprite
    DB $DD,$36,$0A,$2C ; $2551 | reference: ld      (ix+#0a),#2c	; set ms pac sprite
    DB $DD,$36,$0C,$3F ; $2555 | reference: ld      (ix+#0c),#3f	; set fruit sprite
    DB $DD,$36,$03,$01 ; $2559 | reference: ld      (ix+#03),#01	; set red ghost color
    DB $DD,$36,$05,$03 ; $255D | reference: ld      (ix+#05),#03	; set pink ghost color
    DB $DD,$36,$07,$05 ; $2561 | reference: ld      (ix+#07),#05	; set inky color
    DB $DD,$36,$09,$07 ; $2565 | reference: ld      (ix+#09),#07	; set orange ghost color
    DB $DD,$36,$0B,$09 ; $2569 | reference: ld      (ix+#0b),#09	; set ms pac color
    DB $DD,$36,$0D,$00 ; $256D | reference: ld      (ix+#0d),#00	; set fruit color
    DB $78 ; $2571 | reference: ld      a,b		; load task parameter
    DB $A7 ; $2572 | reference: and     a		; == #00 ?
    DB $C2,$0F,$26 ; $2573 | reference: jp      nz,#260f	; no, skip ahead
    DB $21,$64,$80 ; $2576 | reference: ld      hl,#8064
    DB $22,$00,$4D ; $2579 | reference: ld      (#4d00),hl	; set red ghost position
    DB $21,$7C,$80 ; $257C | reference: ld      hl,#807c
    DB $22,$02,$4D ; $257F | reference: ld      (#4d02),hl	; set pink ghost position
    DB $21,$7C,$90 ; $2582 | reference: ld      hl,#907c
    DB $22,$04,$4D ; $2585 | reference: ld      (#4d04),hl	; set inky position
    DB $21,$7C,$70 ; $2588 | reference: ld      hl,#707c
    DB $22,$06,$4D ; $258B | reference: ld      (#4d06),hl	; set orange ghost position
    DB $21,$C4,$80 ; $258E | reference: ld      hl,#80c4
    DB $22,$08,$4D ; $2591 | reference: ld      (#4d08),hl	; set ms pac position
    DB $21,$2C,$2E ; $2594 | reference: ld      hl,#2e2c
    DB $22,$0A,$4D ; $2597 | reference: ld      (#4d0a),hl	; set red ghost tile position
    DB $22,$31,$4D ; $259A | reference: ld      (#4d31),hl	; set red ghost tile position 2
    DB $21,$2F,$2E ; $259D | reference: ld      hl,#2e2f
    DB $22,$0C,$4D ; $25A0 | reference: ld      (#4d0c),hl	; set pink ghost tile position
    DB $22,$33,$4D ; $25A3 | reference: ld      (#4d33),hl	; set pink ghost tile position 2
    DB $21,$2F,$30 ; $25A6 | reference: ld      hl,#302f
    DB $22,$0E,$4D ; $25A9 | reference: ld      (#4d0e),hl	; set inky tile position
    DB $22,$35,$4D ; $25AC | reference: ld      (#4d35),hl	; set inky tile position 2
    DB $21,$2F,$2C ; $25AF | reference: ld      hl,#2c2f
    DB $22,$10,$4D ; $25B2 | reference: ld      (#4d10),hl	; set orange ghost tile position
    DB $22,$37,$4D ; $25B5 | reference: ld      (#4d37),hl	; set orange ghost tile position 2
    DB $21,$38,$2E ; $25B8 | reference: ld      hl,#2e38
    DB $22,$12,$4D ; $25BB | reference: ld      (#4d12),hl	; set pacman tile position
    DB $22,$39,$4D ; $25BE | reference: ld      (#4d39),hl	; set pacman tile position 2
    DB $21,$00,$01 ; $25C1 | reference: ld      hl,#0100
    DB $22,$14,$4D ; $25C4 | reference: ld      (#4d14),hl	; set red ghost tile changes
    DB $22,$1E,$4D ; $25C7 | reference: ld      (#4d1e),hl	; set red ghost tile changes 2
    DB $21,$01,$00 ; $25CA | reference: ld      hl,#0001
    DB $22,$16,$4D ; $25CD | reference: ld      (#4d16),hl	; set pink ghost tile changes
    DB $22,$20,$4D ; $25D0 | reference: ld      (#4d20),hl	; set pink ghost tile changes 2
    DB $21,$FF,$00 ; $25D3 | reference: ld      hl,#00ff
    DB $22,$18,$4D ; $25D6 | reference: ld      (#4d18),hl	; set inky tile changes
    DB $22,$22,$4D ; $25D9 | reference: ld      (#4d22),hl	; set inky tile changes 2
    DB $21,$FF,$00 ; $25DC | reference: ld      hl,#00ff
    DB $22,$1A,$4D ; $25DF | reference: ld      (#4d1a),hl	; set orange ghost tile changes
    DB $22,$24,$4D ; $25E2 | reference: ld      (#4d24),hl	; set orange ghost tile changes 2
    DB $21,$00,$01 ; $25E5 | reference: ld      hl,#0100
    DB $22,$1C,$4D ; $25E8 | reference: ld      (#4d1c),hl	; set pacman tile changes
    DB $22,$26,$4D ; $25EB | reference: ld      (#4d26),hl	; set pacman tile changes 2
    DB $21,$02,$01 ; $25EE | reference: ld      hl,#0102
    DB $22,$28,$4D ; $25F1 | reference: ld      (#4d28),hl	; set previous red and pink ghost orientation
    DB $22,$2C,$4D ; $25F4 | reference: ld      (#4d2c),hl	; set red and pink ghost orientation
    DB $21,$03,$03 ; $25F7 | reference: ld      hl,#0303
    DB $22,$2A,$4D ; $25FA | reference: ld      (#4d2a),hl	; set previous blue and orange ghost orientation
    DB $22,$2E,$4D ; $25FD | reference: ld      (#4d2e),hl	; set blue and orange ghost orientation
    DB $3E,$02 ; $2600 | reference: ld      a,#02
    DB $32,$30,$4D ; $2602 | reference: ld      (#4d30),a	; set pacman orientation
    DB $32,$3C,$4D ; $2605 | reference: ld      (#4d3c),a	; set wanted pacman orientation
    DB $21,$00,$00 ; $2608 | reference: ld      hl,#0000
    DB $22,$D2,$4D ; $260B | reference: ld      (#4dd2),hl	; set fruit position
    DB $C9 ; $260E | reference: ret     		; return
    DB $21,$94,$00 ; $260F | reference: ld      hl,#0094
    DB $22,$00,$4D ; $2612 | reference: ld      (#4d00),hl
    DB $22,$02,$4D ; $2615 | reference: ld      (#4d02),hl
    DB $22,$04,$4D ; $2618 | reference: ld      (#4d04),hl
    DB $22,$06,$4D ; $261B | reference: ld      (#4d06),hl
    DB $21,$32,$1E ; $261E | reference: ld      hl,#1e32
    DB $22,$0A,$4D ; $2621 | reference: ld      (#4d0a),hl
    DB $22,$0C,$4D ; $2624 | reference: ld      (#4d0c),hl
    DB $22,$0E,$4D ; $2627 | reference: ld      (#4d0e),hl
    DB $22,$10,$4D ; $262A | reference: ld      (#4d10),hl
    DB $22,$31,$4D ; $262D | reference: ld      (#4d31),hl
    DB $22,$33,$4D ; $2630 | reference: ld      (#4d33),hl
    DB $22,$35,$4D ; $2633 | reference: ld      (#4d35),hl
    DB $22,$37,$4D ; $2636 | reference: ld      (#4d37),hl
    DB $21,$00,$01 ; $2639 | reference: ld      hl,#0100
    DB $22,$14,$4D ; $263C | reference: ld      (#4d14),hl
    DB $22,$16,$4D ; $263F | reference: ld      (#4d16),hl
    DB $22,$18,$4D ; $2642 | reference: ld      (#4d18),hl
    DB $22,$1A,$4D ; $2645 | reference: ld      (#4d1a),hl
    DB $22,$1E,$4D ; $2648 | reference: ld      (#4d1e),hl
    DB $22,$20,$4D ; $264B | reference: ld      (#4d20),hl
    DB $22,$22,$4D ; $264E | reference: ld      (#4d22),hl
    DB $22,$24,$4D ; $2651 | reference: ld      (#4d24),hl
    DB $22,$1C,$4D ; $2654 | reference: ld      (#4d1c),hl
    DB $22,$26,$4D ; $2657 | reference: ld      (#4d26),hl
    DB $21,$28,$4D ; $265A | reference: ld      hl,#4d28
    DB $3E,$02 ; $265D | reference: ld      a,#02
    DB $06,$09 ; $265F | reference: ld      b,#09
    DB $CF ; $2661 | reference: rst     #8
    DB $32,$3C,$4D ; $2662 | reference: ld      (#4d3c),a
    DB $21,$94,$08 ; $2665 | reference: ld      hl,#0894
    DB $22,$08,$4D ; $2668 | reference: ld      (#4d08),hl
    DB $21,$32,$1F ; $266B | reference: ld      hl,#1f32
    DB $22,$12,$4D ; $266E | reference: ld      (#4d12),hl
    DB $22,$39,$4D ; $2671 | reference: ld      (#4d39),hl
    DB $C9 ; $2674 | reference: ret			; return
    DB $21,$00,$00 ; $2675 | reference: ld      hl,#0000	; HL := #0000
    DB $22,$D2,$4D ; $2678 | reference: ld      (#4dd2),hl	; clear fruit position
    DB $22,$08,$4D ; $267B | reference: ld      (#4d08),hl	; clear pacman position
    DB $22,$00,$4D ; $267E | reference: ld      (#4d00),hl	; clear red ghost
    DB $22,$02,$4D ; $2681 | reference: ld      (#4d02),hl	; clear pink ghost
    DB $22,$04,$4D ; $2684 | reference: ld      (#4d04),hl	; clear blue ghost (inky)
    DB $22,$06,$4D ; $2687 | reference: ld      (#4d06),hl	; clear orange ghost
    DB $C9 ; $268A | reference: ret     		; return
    DB $3E,$55 ; $268B | reference: ld      a,#55
    DB $32,$94,$4D ; $268D | reference: ld      (#4d94),a	; store #55 into counter related to ghost movement inside home
    DB $05 ; $2690 | reference: dec     b		; check parameter
    DB $C8 ; $2691 | reference: ret     z		; return if parameter == #00
    DB $3E,$01 ; $2692 | reference: ld      a,#01
    DB $32,$A0,$4D ; $2694 | reference: ld      (#4da0),a	; else store #01 into red ghost substate.  makes red ghost chase pac man.
    DB $C9 ; $2697 | reference: ret     		; return
    DB $3E,$01 ; $2698 | reference: ld      a,#01		; A := #01
    DB $32,$00,$4E ; $269A | reference: ld      (#4e00),a	; store into game mode, selects demo mode is starting
    DB $AF ; $269D | reference: xor     a		; A := #00
    DB $32,$01,$4E ; $269E
    DB $C9 ; $26A1 | reference: ret     		; return
    DB $AF ; $26A2 | reference: xor     a		; A := #00
    DB $11,$00,$4D ; $26A3 | reference: ld      de,#4d00	; load DE with starting address
    DB $21,$00,$4E ; $26A6 | reference: ld      hl,#4e00	; load HL with ending address
    DB $12 ; $26A9 | reference: ld      (de),a		; store #00 into memory location
    DB $13 ; $26AA | reference: inc     de		; next address
    DB $A7 ; $26AB | reference: and     a		; clear carry flag
    DB $ED,$52 ; $26AC | reference: sbc     hl,de		; subtract offset.  are we done ?
    DB $C2,$A6,$26 ; $26AE | reference: jp      nz,#26a6	; no, loop again
    DB $C9 ; $26B1 | reference: ret     		; return
    DB $DD,$21,$36,$41 ; $26B2 | reference: ld      ix,#4136	; load IX with screen position
    DB $3A,$71,$4E ; $26B6 | reference: ld      a,(#4e71)	; load A with points needed for bonus life (#10, #15, #20 or #FF)
    DB $E6,$0F ; $26B9 | reference: and     #0f		; mask out left digit bits
    DB $C6,$30 ; $26BB | reference: add     a,#30		; add #30, gives ascii code for this digit
    DB $DD,$77,$00 ; $26BD | reference: ld      (ix+#00),a	; write digit to screen
    DB $3A,$71,$4E ; $26C0 | reference: ld      a,(#4e71)	; load A with points needed for bonus life (#10, #15, #20 or #FF)
    DB $0F ; $26C3 | reference: rrca
    DB $0F ; $26C4 | reference: rrca
    DB $0F ; $26C5 | reference: rrca
    DB $0F ; $26C6 | reference: rrca    		; rotate right 4 times.  A now has the tens digit
    DB $E6,$0F ; $26C7 | reference: and     #0f		; mask out left digit bits
    DB $C8 ; $26C9 | reference: ret     z		; return if zero (when would this happen?)
    DB $C6,$30 ; $26CA | reference: add     a,#30		; add #30, gives ascii code for this digit
    DB $DD,$77,$20 ; $26CC | reference: ld      (ix+#20),a	; write digit to screen
    DB $C9 ; $26CF | reference: ret     		; return
    DB $3A,$80,$50 ; $26D0 | reference: ld      a,(#5080)	; load A with Dip Switch
    DB $47 ; $26D3 | reference: ld      b,a		; copy to B
    DB $E6,$03 ; $26D4 | reference: and     #03		; mask bits 0000 0011 - is free play set in the DIP ?
    DB $C2,$DE,$26 ; $26D6 | reference: jp      nz,#26de	; no, skip ahead
    DB $21,$6E,$4E ; $26D9 | reference: ld      hl,#4e6e	; yes, load HL with credit memory address
    DB $36,$FF ; $26DC | reference: ld      (hl),#ff	; store #FF to indicate free play
    DB $4F ; $26DE | reference: ld      c,a		; load C with result computed above
    DB $1F ; $26DF | reference: rra     		; roll right = moves bit 0 to the carry bit and carry flag to bit 7
    DB $CE,$00 ; $26E0 | reference: adc     a,#00		; A := #00 plus carry bit
    DB $32,$6B,$4E ; $26E2 | reference: ld      (#4e6b),a	; store into coins per credit
    DB $E6,$02 ; $26E5 | reference: and     #02		; mask bits 0000 0010
    DB $A9 ; $26E7 | reference: xor     c		; XOR with original result.  this will toggle bit 1 on or off
    DB $32,$6D,$4E ; $26E8 | reference: ld      (#4e6d),a	; store into number of credits per coin
    DB $78 ; $26EB | reference: ld      a,b		; load A with Dip Switch original value from #5080
    DB $0F ; $26EC | reference: rrca    		;
    DB $0F ; $26ED | reference: rrca    		; roll right twice
    DB $E6,$03 ; $26EE | reference: and     #03		; mask bits.  how many pacmen per game?
    DB $3C ; $26F0 | reference: inc     a		; increment
    DB $FE,$04 ; $26F1 | reference: cp      #04		; == #04 ?  (swtich set of 3 which gives 5 pacmen per game)
    DB $20,$01 ; $26F3 | reference: jr      nz,#26f6        ; no, skip next step
    DB $3C ; $26F5 | reference: inc     a		; increment
    DB $32,$6F,$4E ; $26F6 | reference: ld      (#4e6f),a	; store result into # of pacmen per game
    DB $78 ; $26F9 | reference: ld      a,b		; load A with Dip switch
    DB $0F ; $26FA | reference: rrca
    DB $0F ; $26FB | reference: rrca
    DB $0F ; $26FC | reference: rrca
    DB $0F ; $26FD | reference: rrca 			; roll right four times
    DB $E6,$03 ; $26FE | reference: and     #03		; mask bits - checks score for bonus packman
    DB $21,$28,$27 ; $2700 | reference: ld      hl,#2728	; load HL with start of table for this option
    DB $D7 ; $2703 | reference: rst     #10		; A := (HL + A).  loads A with table value based on dip switch setting
    DB $32,$71,$4E ; $2704 | reference: ld      (#4e71),a	; store result into extra life setting
    DB $78 ; $2707 | reference: ld      a,b		; load A with Dip Switch
    DB $07 ; $2708 | reference: rlca    		; rotate left with bit 7 moved to bit 0
    DB $2F ; $2709 | reference: cpl			; invert A (one's complement)
    DB $E6,$01 ; $270A | reference: and     #01		; mask bits
    DB $32,$75,$4E ; $270C | reference: ld      (#4e75),a	; store result into ghost names mode
    DB $78 ; $270F | reference: ld      a,b		; load A with Dip Switch
    DB $07 ; $2710 | reference: rlca
    DB $07 ; $2711 | reference: rlca    		; rotate left twice
    DB $2F ; $2712 | reference: cpl     		; invert A
    DB $E6,$01 ; $2713 | reference: and     #01		; mask bits
    DB $47 ; $2715 | reference: ld      b,a		; copy result to B
    DB $21,$2C,$27 ; $2716 | reference: ld      hl,#272c	; load HL with start address of difficulty table
    DB $DF ; $2719 | reference: rst     #18		; HL := HL + A
    DB $22,$73,$4E ; $271A | reference: ld      (#4e73),hl	; store into difficulty table lookup
    DB $3A,$40,$50 ; $271D | reference: ld      a,(#5040)	; load A with IN1
    DB $07 ; $2720 | reference: rlca    		; rotatle left
    DB $2F ; $2721 | reference: cpl     		; invert A
    DB $E6,$01 ; $2722 | reference: and     #01		; mask bits
    DB $32,$72,$4E ; $2724 | reference: ld      (#4e72),a	; store result into cocktail/upright setting
    DB $C9 ; $2727 | reference: ret     		; return
    DB $10 ; $2728 | reference: ; 10,000 points
    DB $15 ; $2729 | reference: ; 15,000 points
    DB $20 ; $272A | reference: ; 20,000 points
    DB $FF ; $272B | reference: ; code for no extra life
    DB $68 ; $272C | reference: 00				; normal at #0068
    DB $00 ; $272D
    DB $7D ; $272E | reference: 00				; hard at #007D
    DB $00 ; $272F
    DB $3A,$C1,$4D ; $2730 | reference: ld      a,(#4dc1)	; load A with movement indicator .  0= random movement , 1= normal movement
    DB $CB,$47 ; $2733 | reference: bit     0,a		; random movement ?
    DB $C2,$58,$27 ; $2735 | reference: jp      nz,#2758	; no, jump to get normal red movement
    DB $3A,$B6,$4D ; $2738 | reference: ld      a,(#4db6)	; yes, load A with red ghost mode 0=normal  1= faster ghost,most dots
    DB $A7 ; $273B | reference: and     a		; faster mode ?
    DB $20,$1A ; $273C | reference: jr      nz,#2758        ; yes, get norm red direction
    DB $3A,$04,$4E ; $273E | reference: ld      a,(#4e04)	; no, load A with game mode (3=ghost move, 2=ghost wait for start) (when is this 2 ???)
    DB $FE,$03 ; $2741 | reference: cp      #03		; is this normal game mode ?
    DB $20,$13 ; $2743 | reference: jr      nz,#2758        ; no, get normal red direction
    DB $2A,$0A,$4D ; $2745 | reference: ld      hl,(#4d0a)	; yes, load HL with red ghost location  YY XX
    DB $3A,$2C,$4D ; $2748 | reference: ld      a,(#4d2c)	; load A with red ghost direction
    DB $11,$1D,$22 ; $274B
    DB $CD,$66,$29 ; $274E | reference: call    #2966		; get dir. by finding shortest distance
    DB $22,$1E,$4D ; $2751 | reference: ld      (#4d1e),hl	; store red ghost movement offsets
    DB $32,$2C,$4D ; $2754 | reference: ld      (#4d2c),a	; store red ghost direction
    DB $C9 ; $2757 | reference: ret     		; return
    DB $2A,$0A,$4D ; $2758 | reference: ld      hl,(#4d0a)	; load HL with red ghost location  YY XX
    DB $ED,$5B,$39,$4D ; $275B | reference: ld      de,(#4d39)	; load DE with ms pac location YY XX
    DB $3A,$2C,$4D ; $275F | reference: ld      a,(#4d2c)	; load A with red ghost current direction
    DB $CD,$66,$29 ; $2762 | reference: call    #2966		; get best new dir. by finding shortest distance
    DB $22,$1E,$4D ; $2765 | reference: ld      (#4d1e),hl	; store red ghost tile changes
    DB $32,$2C,$4D ; $2768 | reference: ld      (#4d2c),a	; store red ghost direction
    DB $C9 ; $276B | reference: ret     		; return
    DB $3A,$C1,$4D ; $276C | reference: ld      a,(#4dc1)	; load A with movement indicator
    DB $CB,$47 ; $276F | reference: bit     0,a		; random movement ?
    DB $C2,$8E,$27 ; $2771 | reference: jp      nz,#278e	; no, skip ahead and do pink ghost AI
    DB $3A,$04,$4E ; $2774 | reference: ld      a,(#4e04)	; yes, load A with level cleared register
    DB $FE,$03 ; $2777 | reference: cp      #03		; == # 03 ? (why?  when game is played, this is always 3 ???)
    DB $20,$13 ; $2779 | reference: jr      nz,#278e        ; no, skip ahead and do pink ghost AI (never will take this route??)
    DB $2A,$0C,$4D ; $277B | reference: ld      hl,(#4d0c)	; else load HL with pink ghost position
    DB $3A,$2D,$4D ; $277E | reference: ld      a,(#4d2d)	; load A with pink ghost direction
    DB $11,$1D,$39 ; $2781
    DB $CD,$66,$29 ; $2784 | reference: call    #2966		; get new direction by finding shortest distance
    DB $22,$20,$4D ; $2787 | reference: ld      (#4d20),hl	; store new pink ghost Y and X tile changes
    DB $32,$2D,$4D ; $278A | reference: ld      (#4d2d),a	; store new pink ghost direction
    DB $C9 ; $278D | reference: ret     		; return
    DB $ED,$5B,$39,$4D ; $278E | reference: ld      de,(#4d39)	; load DE with pac man position
    DB $2A,$1C,$4D ; $2792 | reference: ld      hl,(#4d1c)	; load HL with pac man direction
    DB $29 ; $2795 | reference: add     hl,hl		; HL := HL * 2
    DB $29 ; $2796 | reference: add     hl,hl		; HL := HL * 2
    DB $19 ; $2797 | reference: add     hl,de		; add direction to position
    DB $EB ; $2798 | reference: ex      de,hl		; copy to DE
    DB $2A,$0C,$4D ; $2799 | reference: ld      hl,(#4d0c)	; load HL with pink ghost position
    DB $3A,$2D,$4D ; $279C | reference: ld      a,(#4d2d)	; load A with pink ghost direction
    DB $CD,$66,$29 ; $279F | reference: call    #2966		; compute best new directions
    DB $22,$20,$4D ; $27A2 | reference: ld      (#4d20),hl	; store new ping ghost Y and X tile changes
    DB $32,$2D,$4D ; $27A5 | reference: ld      (#4d2d),a	; store new pink ghost direction
    DB $C9 ; $27A8 | reference: ret     		; return
    DB $3A,$C1,$4D ; $27A9 | reference: ld      a,(#4dc1)	; load A with movement indicator
    DB $CB,$47 ; $27AC | reference: bit     0,a		; random movement ?
    DB $C2,$CB,$27 ; $27AE | reference: jp      nz,#27cb	; no ,skip ahead and do normal inky ghost AI
    DB $3A,$04,$4E ; $27B1 | reference: ld      a,(#4e04)	; yes, load A with level cleared register
    DB $FE,$03 ; $27B4 | reference: cp      #03		; == # 03 ?  (this always 3 during a game ... ?)
    DB $20,$13 ; $27B6 | reference: jr      nz,#27cb        ; jump if not 3 ahead to do normal AI
    DB $2A,$0E,$4D ; $27B8 | reference: ld      hl,(#4d0e)	; load HL with inky position
    DB $3A,$2E,$4D ; $27BB
    DB $11,$40,$20 ; $27BE | reference: ld      de,#2040	; load DE with lower right corner destination
    DB $CD,$66,$29 ; $27C1 | reference: call    #2966		; get best new direction
    DB $22,$22,$4D ; $27C4 | reference: ld      (#4d22),hl	; store new direction into inky's tile changes
    DB $32,$2E,$4D ; $27C7 | reference: ld      (#4d2e),a	; store inky's new direction
    DB $C9 ; $27CA | reference: ret     		; return
    DB $ED,$4B,$0A,$4D ; $27CB | reference: ld      bc,(#4d0a)	; load BC with red ghost position (X, Y)
    DB $ED,$5B,$39,$4D ; $27CF | reference: ld      de,(#4d39)	; load DE with pac man position
    DB $2A,$1C,$4D ; $27D3 | reference: ld      hl,(#4d1c)	; load HL with pacman direction
    DB $29 ; $27D6 | reference: add     hl,hl		; HL := HL * 2
    DB $19 ; $27D7 | reference: add     hl,de		; add result to pac position.  this now has the position 2 in front of pac
    DB $7D ; $27D8 | reference: ld      a,l		; load A with computed Y position
    DB $87 ; $27D9 | reference: add     a,a		; A := A * 2
    DB $91 ; $27DA | reference: sub     c		; subtract red ghost Y position
    DB $6F ; $27DB | reference: ld      l,a		; save result into L
    DB $7C ; $27DC | reference: ld      a,h		; load A with computed X position
    DB $87 ; $27DD | reference: add     a,a		; A := A * 2
    DB $90 ; $27DE | reference: sub     b		; subract red ghost X position
    DB $67 ; $27DF | reference: ld      h,a		; save result into H
    DB $EB ; $27E0 | reference: ex      de,hl		; save total result into DE
    DB $2A,$0E,$4D ; $27E1 | reference: ld      hl,(#4d0e)	; load HL with blue ghost (Inky) position
    DB $3A,$2E,$4D ; $27E4 | reference: ld      a,(#4d2e)	; load A with blue ghost (Inky) direction
    DB $CD,$66,$29 ; $27E7 | reference: call    #2966		; get best new direction
    DB $22,$22,$4D ; $27EA | reference: ld      (#4d22),hl	; Store blue ghost (inky) y tile changes
    DB $32,$2E,$4D ; $27ED | reference: ld      (#4d2e),a	; store new blue direction
    DB $C9 ; $27F0 | reference: ret   			; return
    DB $3A,$C1,$4D ; $27F1 | reference: ld      a,(#4dc1)	; load A with movement indicator
    DB $CB,$47 ; $27F4 | reference: bit     0,a		; random movement ?
    DB $C2,$13,$28 ; $27F6 | reference: jp      nz,#2813	; no, skip ahead and normal orange ghost AI
    DB $3A,$04,$4E ; $27F9 | reference: ld      a,(#4e04)	; load A with level cleared register
    DB $FE,$03 ; $27FC | reference: cp      #03		; == #03 ?  ( this is always 3 during game)
    DB $20,$13 ; $27FE | reference: jr      nz,#2813        ; jump if not 3 to normal orange ghost AI
    DB $2A,$10,$4D ; $2800 | reference: ld      hl,(#4d10)	; load HL with orange ghost position
    DB $3A,$2F,$4D ; $2803
    DB $11,$40,$3B ; $2806 | reference: ld      de,#3b40	; load DE with lower left corner destination
    DB $CD,$66,$29 ; $2809 | reference: call    #2966		; get best new direction
    DB $22,$24,$4D ; $280C | reference: ld      (#4d24),hl	; store new orange ghost direction tile changes
    DB $32,$2F,$4D ; $280F | reference: ld      (#4d2f),a	; store new orange ghost direction
    DB $C9 ; $2812 | reference: ret     		; return
    DB $DD,$21,$39,$4D ; $2813 | reference: ld      ix,#4d39	; load IX with pacman Y and X tile position
    DB $FD,$21,$10,$4D ; $2817 | reference: ld      iy,#4d10	; load IY with orange ghost tile future posiiton
    DB $CD,$EA,$29 ; $281B | reference: call    #29ea		; load HL with sum of square of X and Y distances
    DB $11,$40,$00 ; $281E | reference: ld      de,#0040	; load DE with offset. #40 is hex for 64 deciamal, which is 8 squared.
    DB $A7 ; $2821 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $2822 | reference: sbc     hl,de		; subtract offset from distance.   is orange ghost getting too close to pac-man?  (<8 units)
    DB $DA,$00,$28 ; $2824 | reference: jp      c,#2800		; yes, jump back and have ghost move toward lower left corner
    DB $2A,$10,$4D ; $2827 | reference: ld      hl,(#4d10)	; else load HL with orange ghost future position
    DB $ED,$5B,$39,$4D ; $282A | reference: ld      de,(#4d39)	; load DE with pac man position
    DB $3A,$2F,$4D ; $282E | reference: ld      a,(#4d2f)	; load A with orange ghost direction
    DB $CD,$66,$29 ; $2831 | reference: call    #2966		; get best new direction
    DB $22,$24,$4D ; $2834 | reference: ld      (#4d24),hl	; store orange ghost tile changes
    DB $32,$2F,$4D ; $2837 | reference: ld      (#4d2f),a	; store orange ghost direction
    DB $C9 ; $283A | reference: ret     		; return
    DB $3A,$AC,$4D ; $283B | reference: ld      a,(#4dac)	; load A with red ghost state
    DB $A7 ; $283E | reference: and     a		; is red ghost alive ?
    DB $CA,$55,$28 ; $283F | reference: jp      z,#2855		; yes, skip ahead and give random direction
    DB $11,$2C,$2E ; $2842 | reference: ld      de,#2e2c	; no, load DE with the destination 2E, 2C which is right above the ghost house
    DB $2A,$0A,$4D ; $2845 | reference: ld      hl,(#4d0a)	; load HL with red ghost tile positions
    DB $3A,$2C,$4D ; $2848 | reference: ld      a,(#4d2c)	; load A with red ghost direction
    DB $CD,$66,$29 ; $284B | reference: call    #2966		; get best new direction
    DB $22,$1E,$4D ; $284E | reference: ld      (#4d1e),hl	; store new direction tiles for red ghost
    DB $32,$2C,$4D ; $2851 | reference: ld      (#4d2c),a	; store new ghost direction
    DB $C9 ; $2854 | reference: ret     		; return
    DB $2A,$0A,$4D ; $2855 | reference: ld      hl,(#4d0a)	; load HL with red ghost tile positions
    DB $3A,$2C,$4D ; $2858 | reference: ld      a,(#4d2c)	; load A with red ghost direction
    DB $CD,$1E,$29 ; $285B | reference: call    #291e		; load A and HL with random direction and tile direction
    DB $22,$1E,$4D ; $285E | reference: ld      (#4d1e),hl	; store new direction tiles for red ghost
    DB $32,$2C,$4D ; $2861 | reference: ld      (#4d2c),a	; store new red ghost direction
    DB $C9 ; $2864 | reference: ret     		; return
    DB $3A,$AD,$4D ; $2865 | reference: ld      a,(#4dad)	; load A with pink ghost state
    DB $A7 ; $2868 | reference: and     a		; is pink ghost alive ?
    DB $CA,$7F,$28 ; $2869 | reference: jp      z,#287f		; yes, skip ahead and give random direction
    DB $11,$2C,$2E ; $286C | reference: ld      de,#2e2c	; no, load DE with the destination 2E, 2C which is right above the ghost house
    DB $2A,$0C,$4D ; $286F | reference: ld      hl,(#4d0c)	; load HL with pink ghost tile positions
    DB $3A,$2D,$4D ; $2872 | reference: ld      a,(#4d2d)	; load A with pink ghost direction
    DB $CD,$66,$29 ; $2875 | reference: call    #2966		; get best new direction
    DB $22,$20,$4D ; $2878 | reference: ld      (#4d20),hl	; store new direction tiles for pink ghost
    DB $32,$2D,$4D ; $287B | reference: ld      (#4d2d),a	; store new pink ghost direction
    DB $C9 ; $287E | reference: ret     		; return
    DB $2A,$0C,$4D ; $287F | reference: ld      hl,(#4d0c)	; load HL with pink ghost tile direction
    DB $3A,$2D,$4D ; $2882 | reference: ld      a,(#4d2d)	; load A with pink ghost orientation
    DB $CD,$1E,$29 ; $2885 | reference: call    #291e		; load A and HL with random direction and tile direction
    DB $22,$20,$4D ; $2888 | reference: ld      (#4d20),hl	; store new direction tiles for pink ghost
    DB $32,$2D,$4D ; $288B | reference: ld      (#4d2d),a	; store new pink ghost orientation
    DB $C9 ; $288E | reference: ret     		; return
    DB $3A,$AE,$4D ; $288F | reference: ld      a,(#4dae)	; load A with inky state
    DB $A7 ; $2892 | reference: and     a		; is inky alive ?
    DB $CA,$A9,$28 ; $2893 | reference: jp      z,#28a9		; yes, skip ahead and give random direction
    DB $11,$2C,$2E ; $2896 | reference: ld      de,#2e2c	; no, load DE with the destination 2E, 2C which is right above the ghost house
    DB $2A,$0E,$4D ; $2899 | reference: ld      hl,(#4d0e)	; load HL with inky tile positions
    DB $3A,$2E,$4D ; $289C | reference: ld      a,(#4d2e)	; load A with ink direction
    DB $CD,$66,$29 ; $289F | reference: call    #2966		; get best new direction
    DB $22,$22,$4D ; $28A2 | reference: ld      (#4d22),hl	; store new direction tiles for inky
    DB $32,$2E,$4D ; $28A5 | reference: ld      (#4d2e),a	; store new inky direction
    DB $C9 ; $28A8 | reference: ret     		; return
    DB $2A,$0E,$4D ; $28A9 | reference: ld      hl,(#4d0e)	; load HL with inky tile changes
    DB $3A,$2E,$4D ; $28AC | reference: ld      a,(#4d2e)	; load A with inky direction
    DB $CD,$1E,$29 ; $28AF | reference: call    #291e		; load A and HL with random direction and tile direction
    DB $22,$22,$4D ; $28B2 | reference: ld      (#4d22),hl	; store inky new tile directions
    DB $32,$2E,$4D ; $28B5 | reference: ld      (#4d2e),a	; store new inky direction
    DB $C9 ; $28B8 | reference: ret     		; return
    DB $3A,$AF,$4D ; $28B9 | reference: ld      a,(#4daf)	; load A with orange ghost state
    DB $A7 ; $28BC | reference: and     a		; is orange ghost alive ?
    DB $CA,$D3,$28 ; $28BD | reference: jp      z,#28d3		; yes, skip ahead and assign random direction
    DB $11,$2C,$2E ; $28C0 | reference: ld      de,#2e2c	; no, load DE with the destination 2E, 2C which is right above the ghost house
    DB $2A,$10,$4D ; $28C3 | reference: ld      hl,(#4d10)	; load HL with orange ghost tile directions
    DB $3A,$2F,$4D ; $28C6 | reference: ld      a,(#4d2f)	; load A with orange ghost direction
    DB $CD,$66,$29 ; $28C9 | reference: call    #2966		; get best new directions
    DB $22,$24,$4D ; $28CC | reference: ld      (#4d24),hl	; store new orange ghost tile directions
    DB $32,$2F,$4D ; $28CF | reference: ld      (#4d2f),a	; store new orange ghost direction
    DB $C9 ; $28D2 | reference: ret     		; return
    DB $2A,$10,$4D ; $28D3 | reference: ld      hl,(#4d10)	; load HL with orange ghost tile directions
    DB $3A,$2F,$4D ; $28D6 | reference: ld      a,(#4d2f)	; load A with orange ghost direction
    DB $CD,$1E,$29 ; $28D9 | reference: call    #291e		; load A and HL with random direction and tile direction
    DB $22,$24,$4D ; $28DC | reference: ld      (#4d24),hl	; store new orange ghost tile directions
    DB $32,$2F,$4D ; $28DF | reference: ld      (#4d2f),a	; store new orange ghost direction
    DB $C9 ; $28E2 | reference: ret     		; return
    DB $3A,$A7,$4D ; $28E3 | reference: ld      a,(#4da7)	; load A with red ghost blue flag (0=not blue)
    DB $A7 ; $28E6 | reference: and     a		; is red ghost blue (edible) ?
    DB $CA,$FE,$28 ; $28E7 | reference: jp      z,#28fe		; no, skip ahead
    DB $2A,$12,$4D ; $28EA | reference: ld      hl,(#4d12)	; yes, load HL with pacman tile pos (Y,X) in demo and cut scenes
    DB $ED,$5B,$0C,$4D ; $28ED | reference: ld      de,(#4d0c)	; load DE with pink ghost tile pos (Y,X)
    DB $3A,$3C,$4D ; $28F1 | reference: ld      a,(#4d3c)	; load A with wanted pacman orientation
    DB $CD,$66,$29 ; $28F4 | reference: call    #2966		; get best new direction
    DB $22,$26,$4D ; $28F7 | reference: ld      (#4d26),hl	; store into wanted pacman tile changes
    DB $32,$3C,$4D ; $28FA | reference: ld      (#4d3c),a	; store into wanted pacman orientation
    DB $C9 ; $28FD | reference: ret     		; return
    DB $2A,$39,$4D ; $28FE | reference: ld      hl,(#4d39)	; load HL with pacman (Y,X) tile positions
    DB $ED,$4B,$0C,$4D ; $2901 | reference: ld      bc,(#4d0c)	; load BC with pink ghost (Y,X) tile positions
    DB $7D ; $2905 | reference: ld      a,l		; load A with pacman X tile position
    DB $87 ; $2906 | reference: add     a,a		; A := A * 2
    DB $91 ; $2907 | reference: sub     c		; subtract pink ghost X tile position
    DB $6F ; $2908 | reference: ld      l,a		; store result into L
    DB $7C ; $2909 | reference: ld      a,h		; load A with pacman Y tile position
    DB $87 ; $290A | reference: add     a,a		; A := A * 2
    DB $90 ; $290B | reference: sub     b		; subtract pink ghost Y tile position
    DB $67 ; $290C | reference: ld      h,a		; store result into H
    DB $EB ; $290D | reference: ex      de,hl		; DE <-> HL.  The new destination is away from pink ghost
    DB $2A,$12,$4D ; $290E | reference: ld      hl,(#4d12)	; load HL with pacman tile positions
    DB $3A,$3C,$4D ; $2911 | reference: ld      a,(#4d3c)	; load A with wanted pacman orientation
    DB $CD,$66,$29 ; $2914 | reference: call    #2966		; get best new direction
    DB $22,$26,$4D ; $2917 | reference: ld      (#4d26),hl	; store new tile changes
    DB $32,$3C,$4D ; $291A | reference: ld      (#4d3c),a	; store new wanted pacman orientation
    DB $C9 ; $291D | reference: ret     		; return
    DB $22,$3E,$4D ; $291E | reference: ld      (#4d3e),hl	; store HL into current tile position
    DB $EE,$02 ; $2921 | reference: xor     #02		; reverse ghost direction
    DB $32,$3D,$4D ; $2923 | reference: ld      (#4d3d),a	; store into the opposite orientation
    DB $CD,$23,$2A ; $2926 | reference: call    #2a23		; load A with a pseudo random number
    DB $E6,$03 ; $2929 | reference: and     #03		; mask bits, now between 0 and 3
    DB $21,$3B,$4D ; $292B | reference: ld      hl,#4d3b	; load HL with best orientation found address
    DB $77 ; $292E | reference: ld      (hl),a		; store the random direction
    DB $87 ; $292F | reference: add     a,a		; A := A * 2
    DB $5F ; $2930 | reference: ld      e,a		; store into E
    DB $16,$00 ; $2931 | reference: ld      d,#00		; D := #00.  DE now has #000X where X is 2 * direction
    DB $DD,$21,$FF,$32 ; $2933 | reference: ld      ix,#32ff	; load IX with data - tile differences tables for movements
    DB $DD,$19 ; $2937 | reference: add     ix,de		; IX now has the tile difference address
    DB $FD,$21,$3E,$4D ; $2939 | reference: ld      iy,#4d3e	; load IY with current tile position
    DB $3A,$3D,$4D ; $293D | reference: ld      a,(#4d3d)	; load A with opposite direction
    DB $BE ; $2940 | reference: cp      (hl)		; is the random direction == opposite direction ?
    DB $CA,$57,$29 ; $2941 | reference: jp      z,#2957		; yes, skip ahead to choose a new direction
    DB $CD,$0F,$20 ; $2944 | reference: call    #200f		; no, load A with the character in the destination screen position
    DB $E6,$C0 ; $2947 | reference: and     #c0		; mask bits
    DB $D6,$C0 ; $2949 | reference: sub     #c0		; subtract. is there a wall in the way of this direction ?
    DB $28,$0A ; $294B | reference: jr      z,#2957		; yes, choose a new direction and try again
    DB $DD,$6E,$00 ; $294D | reference: ld      l,(ix+#00)	; no, load L with tile offset low byte
    DB $DD,$66,$01 ; $2950 | reference: ld      h,(ix+#01)	; load H with tile offset high byte
    DB $3A,$3B,$4D ; $2953 | reference: ld      a,(#4d3b)	; load A with new direction
    DB $C9 ; $2956 | reference: ret			; return
    DB $DD,$23 ; $2957 | reference: inc     ix		;
    DB $DD,$23 ; $2959 | reference: inc     ix		; next direction tile
    DB $21,$3B,$4D ; $295B | reference: ld      hl,#4d3b	; load HL with best orientation found address
    DB $7E ; $295E | reference: ld      a,(hl)		; load A with the random direction
    DB $3C ; $295F | reference: inc     a		; increase
    DB $E6,$03 ; $2960 | reference: and     #03		; mask bits to make between #00 and #03, in case #04 was reached it will revert to #00
    DB $77 ; $2962 | reference: ld      (hl),a		; store into new random direction
    DB $C3,$3D,$29 ; $2963 | reference: jp      #293d		; jump back
    DB $22,$3E,$4D ; $2966 | reference: ld      (#4d3e),hl	; store current position
    DB $ED,$53,$40,$4D ; $2969 | reference: ld      (#4d40),de	; store destination
    DB $32,$3B,$4D ; $296D | reference: ld      (#4d3b),a	; store direction
    DB $EE,$02 ; $2970 | reference: xor     #02		; flip bit 1 of the direction
    DB $32,$3D,$4D ; $2972 | reference: ld      (#4d3d),a	; store reversed direction, this will never be allowed
    DB $21,$FF,$FF ; $2975 | reference: ld      hl,#ffff	; HL := #FFFF
    DB $22,$44,$4D ; $2978 | reference: ld      (#4d44),hl	; store HL into minimum distance^2 found
    DB $DD,$21,$FF,$32 ; $297B | reference: ld      ix,#32ff	; load IX with start of table data - tile differences tables for movements
    DB $FD,$21,$3E,$4D ; $297F | reference: ld      iy,#4d3e	; load IY with current position
    DB $21,$C7,$4D ; $2983 | reference: ld      hl,#4dc7	; load HL with address of counter
    DB $36,$00 ; $2986 | reference: ld      (hl),#00	; clear counter
    DB $3A,$3D,$4D ; $2988 | reference: ld      a,(#4d3d)	; load A with reversed direction
    DB $BE ; $298B | reference: cp      (hl)		; == counter ?
    DB $CA,$C6,$29 ; $298C | reference: jp      z,#29c6		; yes, skip ahead and try next position
    DB $CD,$00,$20 ; $298F | reference: call    #2000		; no, HL := (IX) + (IY)
    DB $22,$42,$4D ; $2992 | reference: ld      (#4d42),hl	; store into temp position
    DB $CD,$65,$00 ; $2995 | reference: call    #0065		; convert to screen position
    DB $7E ; $2998 | reference: ld      a,(hl)		; load A with the character in the new position
    DB $E6,$C0 ; $2999 | reference: and     #c0		; mask bits
    DB $D6,$C0 ; $299B | reference: sub     #c0		; is there something blocking the way of this direction?
    DB $28,$27 ; $299D | reference: jr      z,#29c6         ; yes, skip ahead and try next position
    DB $DD,$E5 ; $299F | reference: push    ix		; no, save IX
    DB $FD,$E5 ; $29A1 | reference: push    iy		; save IY
    DB $DD,$21,$40,$4D ; $29A3 | reference: ld      ix,#4d40	; load IX with destination
    DB $FD,$21,$42,$4D ; $29A7 | reference: ld      iy,#4d42	; load IY with temp position
    DB $CD,$EA,$29 ; $29AB | reference: call    #29ea		; load HL with sum of the square of the X and Y distances between the 2 positions
    DB $FD,$E1 ; $29AE | reference: pop     iy		; restore IY
    DB $DD,$E1 ; $29B0 | reference: pop     ix		; restore IX
    DB $EB ; $29B2 | reference: ex      de,hl		; store result into DE
    DB $2A,$44,$4D ; $29B3 | reference: ld      hl,(#4d44)	; load HL with minimum distance^2 found
    DB $A7 ; $29B6 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $29B7 | reference: sbc     hl,de		; subtract.  Is this distance less than the minimum found so far ?
    DB $DA,$C6,$29 ; $29B9 | reference: jp      c,#29c6		; no, skip ahead and try next position
    DB $ED,$53,$44,$4D ; $29BC | reference: ld      (#4d44),de	; yes, store new minimum distance^2 found
    DB $3A,$C7,$4D ; $29C0 | reference: ld      a,(#4dc7)	; load A with counter
    DB $32,$3B,$4D ; $29C3 | reference: ld      (#4d3b),a	; store counter into direction
    DB $DD,$23 ; $29C6 | reference: inc     ix
    DB $DD,$23 ; $29C8 | reference: inc     ix		; next direction tile difference
    DB $21,$C7,$4D ; $29CA | reference: ld      hl,#4dc7	; load HL with counter
    DB $34 ; $29CD | reference: inc     (hl)		; increase counter
    DB $3E,$04 ; $29CE | reference: ld      a,#04		; A := #04
    DB $BE ; $29D0 | reference: cp      (hl)		; have we tried all 4 directions?
    DB $C2,$88,$29 ; $29D1 | reference: jp      nz,#2988	; no, loop again and try more
    DB $3A,$3B,$4D ; $29D4 | reference: ld      a,(#4d3b)	; yes, load A with best direction
    DB $87 ; $29D7 | reference: add     a,a		; A := A * 2
    DB $5F ; $29D8 | reference: ld      e,a		; store into E
    DB $16,$00 ; $29D9 | reference: ld      d,#00		; D := #00
    DB $DD,$21,$FF,$32 ; $29DB | reference: ld      ix,#32ff	; load IX with start of tile differences
    DB $DD,$19 ; $29DF | reference: add     ix,de		; add DE, now it has the tile difference for best direction
    DB $DD,$6E,$00 ; $29E1 | reference: ld      l,(ix+#00)	;
    DB $DD,$66,$01 ; $29E4 | reference: ld      h,(ix+#01)	; store tile difference for best direction into HL
    DB $CB,$3F ; $29E7 | reference: srl     a		; A := A / 2
    DB $C9 ; $29E9 | reference: ret     		; return
    DB $DD,$7E,$00 ; $29EA | reference: ld      a,(ix+#00)	; load A with pacman Y position
    DB $FD,$46,$00 ; $29ED | reference: ld      b,(iy+#00)	; load B with ghost Y position
    DB $90 ; $29F0 | reference: sub     b		; subtract.  is A > B ?
    DB $D2,$F9,$29 ; $29F1 | reference: jp      nc,#29f9	; yes, skip ahead
    DB $78 ; $29F4 | reference: ld      a,b		; else load A with B
    DB $DD,$46,$00 ; $29F5 | reference: ld      b,(ix+#00)	; load B with pacman position
    DB $90 ; $29F8 | reference: sub     b		; subtract from ghost position
    DB $CD,$12,$2A ; $29F9 | reference: call    #2a12		; result should always be a small number.  HL := A * A
    DB $E5 ; $29FC | reference: push    hl		; save HL
    DB $DD,$7E,$01 ; $29FD | reference: ld      a,(ix+#01)	; load A with pacman X position
    DB $FD,$46,$01 ; $2A00 | reference: ld      b,(iy+#01)	; load B with ghost X position
    DB $90 ; $2A03 | reference: sub     b		; subtract.  is A > B ?
    DB $D2,$0C,$2A ; $2A04 | reference: jp      nc,#2a0c	; yes, skip ahead
    DB $78 ; $2A07 | reference: ld      a,b		; else load A with B
    DB $DD,$46,$01 ; $2A08 | reference: ld      b,(ix+#01)	; load B with pacman X position
    DB $90 ; $2A0B | reference: sub     b		; subtract.
    DB $CD,$12,$2A ; $2A0C | reference: call    #2a12		; HL = A * A
    DB $C1 ; $2A0F | reference: pop     bc		; restore the result found based on Y position
    DB $09 ; $2A10 | reference: add     hl,bc		; add together into HL (no check for overflow ???)
    DB $C9 ; $2A11 | reference: ret     		; return
    DB $67 ; $2A12 | reference: ld      h,a		; H := A
    DB $5F ; $2A13 | reference: ld      e,a		; E := A
    DB $2E,$00 ; $2A14 | reference: ld      l,#00		; L := #00
    DB $55 ; $2A16 | reference: ld      d,l		; D := #00
    DB $0E,$08 ; $2A17 | reference: ld      c,#08		; C := #08 (loop counter)
    DB $29 ; $2A19 | reference: add     hl,hl		; HL := HL * 2
    DB $D2,$1E,$2A ; $2A1A | reference: jp      nc,#2a1e	; no carry, skip next step
    DB $19 ; $2A1D | reference: add     hl,de		; add result to DE
    DB $0D ; $2A1E | reference: dec     c		; decrease counter
    DB $C2,$19,$2A ; $2A1F | reference: jp      nz,#2a19	; loop if not done, 8 times
    DB $C9 ; $2A22 | reference: ret     		; return
    DB $2A,$C9,$4D ; $2A23 | reference: ld      hl,(#4dc9)
    DB $54 ; $2A26 | reference: ld      d,h
    DB $5D ; $2A27 | reference: ld      e,l
    DB $29 ; $2A28 | reference: add     hl,hl
    DB $29 ; $2A29 | reference: add     hl,hl
    DB $19 ; $2A2A | reference: add     hl,de
    DB $23 ; $2A2B | reference: inc     hl
    DB $7C ; $2A2C | reference: ld      a,h
    DB $E6,$1F ; $2A2D | reference: and     #1f
    DB $67 ; $2A2F | reference: ld      h,a
    DB $7E ; $2A30 | reference: ld      a,(hl)
    DB $22,$C9,$4D ; $2A31 | reference: ld      (#4dc9),hl
    DB $C9 ; $2A34 | reference: ret
    DB $11,$40,$40 ; $2A35 | reference: ld      de,#4040
    DB $21,$C0,$43 ; $2A38 | reference: ld      hl,#43c0
    DB $A7 ; $2A3B | reference: and     a
    DB $ED,$52 ; $2A3C | reference: sbc     hl,de
    DB $C8 ; $2A3E | reference: ret     z
    DB $1A ; $2A3F | reference: ld      a,(de)
    DB $FE,$10 ; $2A40 | reference: cp      #10
    DB $CA,$53,$2A ; $2A42 | reference: jp      z,#2a53
    DB $FE,$12 ; $2A45 | reference: cp      #12
    DB $CA,$53,$2A ; $2A47 | reference: jp      z,#2a53
    DB $FE,$14 ; $2A4A | reference: cp      #14
    DB $CA,$53,$2A ; $2A4C | reference: jp      z,#2a53
    DB $13 ; $2A4F | reference: inc     de
    DB $C3,$38,$2A ; $2A50 | reference: jp      #2a38
    DB $3E,$40 ; $2A53 | reference: ld      a,#40
    DB $12 ; $2A55 | reference: ld      (de),a
    DB $13 ; $2A56 | reference: inc     de
    DB $C3,$38,$2A ; $2A57 | reference: jp      #2a38
    DB $3A,$00,$4E ; $2A5A | reference: ld      a,(#4e00)	; load A with game mode
    DB $FE,$01 ; $2A5D | reference: cp      #01		; is this the intro mode ?
    DB $C8 ; $2A5F | reference: ret     z		; yes, return			; change this to #00 (NOP) to enable scoring in demo mode
    DB $21,$17,$2B ; $2A60 | reference: ld      hl,#2b17	; load HL with start of scoring table data
    DB $DF ; $2A63 | reference: rst     #18		; load HL with score based on item eaten stored in A
    DB $EB ; $2A64 | reference: ex      de,hl		; copy to DE
; Direct packed-BCD DE award continuation, preserving native score carry, extra-life, display and high-score checks. DE holds four actual decimal point digits, not a binary or tens-scaled value.
    DB $CD,$0B,$2B ; $2A65 | reference: call    #2b0b		; load HL with score address for current player
    DB $7B ; $2A68 | reference: ld      a,e		; load A with low byte of score to add
    DB $86 ; $2A69 | reference: add     a,(hl)		; add player's score low byte to A
    DB $27 ; $2A6A | reference: daa     		; decimal adjust
    DB $77 ; $2A6B | reference: ld      (hl),a		; store result into score
    DB $23 ; $2A6C | reference: inc     hl		; next memory, for second byte of score
    DB $7A ; $2A6D | reference: ld      a,d		; load A with high byte of score to add
    DB $8E ; $2A6E | reference: adc     a,(hl)		; add with carry players's score second byte to A
    DB $27 ; $2A6F | reference: daa     		; decimal adjust
    DB $77 ; $2A70 | reference: ld      (hl),a		; store result into score second byte
    DB $5F ; $2A71 | reference: ld      e,a		; load E with this value as well
    DB $23 ; $2A72 | reference: inc     hl		; next memory for third byte of score
    DB $3E,$00 ; $2A73 | reference: ld      a,#00		; A := #00
    DB $8E ; $2A75 | reference: adc     a,(hl)		; add with carry third byte of score into A.  This will only add a carry bit if needed
    DB $27 ; $2A76 | reference: daa     		; decimal adjust
    DB $77 ; $2A77 | reference: ld      (hl),a		; store result into third byte of score
    DB $57 ; $2A78 | reference: ld      d,a		; load D with A.  DE now has third and second bytes of score
    DB $EB ; $2A79 | reference: ex      de,hl		; exchange DE with HL
    DB $29 ; $2A7A | reference: add     hl,hl		; double HL
    DB $29 ; $2A7B | reference: add     hl,hl		; double HL
    DB $29 ; $2A7C | reference: add     hl,hl		; double HL
    DB $29 ; $2A7D | reference: add     hl,hl		; HL now has 16 times what it had before
    DB $3A,$71,$4E ; $2A7E | reference: ld      a,(#4e71)	; load A with bonus life code
    DB $3D ; $2A81 | reference: dec     a		; decrement
    DB $BC ; $2A82 | reference: cp      h		; compare with H.  Is the players score higher than that needed for extra life?
    DB $DC,$33,$2B ; $2A83 | reference: call    c,#2b33		; if yes, call sub to continue check for extra life
    DB $CD,$AF,$2A ; $2A86 | reference: call    #2aaf		; draw player score onscreen
    DB $13 ; $2A89 | reference: inc     de		;
    DB $13 ; $2A8A | reference: inc     de
    DB $13 ; $2A8B | reference: inc     de		; DE now has msb byte of player's score
    DB $21,$8A,$4E ; $2A8C | reference: ld      hl,#4e8a	; load HL with msb high score ram area
    DB $06,$03 ; $2A8F | reference: ld      b,#03		; For B = 1 to 3 digits to check
    DB $1A ; $2A91 | reference: ld      a,(de)		; load a with score digit
    DB $BE ; $2A92 | reference: cp      (hl)		; compare to high score digit
    DB $D8 ; $2A93 | reference: ret     c		; return if high score not beat
    DB $20,$05 ; $2A94 | reference: jr      nz,#2a9b        ; if they are equal, continue, else update the high score
    DB $1B ; $2A96 | reference: dec     de		; next digit
    DB $2B ; $2A97 | reference: dec     hl		; next digit
    DB $10,$F7 ; $2A98 | reference: djnz    #2a91           ; next B
    DB $C9 ; $2A9A | reference: ret     		; return
    DB $CD,$0B,$2B ; $2A9B | reference: call    #2b0b		; load HL with score address for current player
    DB $11,$88,$4E ; $2A9E | reference: ld      de,#4e88	; load DE with lsb high score memory
    DB $01,$03,$00 ; $2AA1 | reference: ld      bc,#0003	; counter  = 3 bytes
    DB $ED,$B0 ; $2AA4 | reference: ldir    		; copy score to high score
    DB $1B ; $2AA6 | reference: dec     de		; DE now has high score
    DB $01,$04,$03 ; $2AA7 | reference: ld      bc,#0304	; set up counters
    DB $21,$F2,$43 ; $2AAA | reference: ld      hl,#43f2	; load HL with start of screen memory for high score
    DB $18,$0F ; $2AAD | reference: jr      #2abe           ; draw high score to screen and return
    DB $3A,$09,$4E ; $2AAF | reference: ld      a,(#4e09)	; load A with current player number:  0=P1, 1=P2
    DB $01,$04,$03 ; $2AB2 | reference: ld      bc,#0304	; load counters
    DB $21,$FC,$43 ; $2AB5 | reference: ld      hl,#43fc	; screen pos for player 1 score
    DB $A7 ; $2AB8 | reference: and     a		; is this player 1 ?
    DB $28,$03 ; $2AB9 | reference: jr      z,#2abe         ; yes, skip ahead
    DB $21,$E9,$43 ; $2ABB | reference: ld      hl,#43e9	; else load HL with screen pos for player 2 score
    DB $1A ; $2ABE | reference: ld      a,(de)		; load A with byte of score
    DB $0F ; $2ABF | reference: rrca
    DB $0F ; $2AC0 | reference: rrca
    DB $0F ; $2AC1 | reference: rrca
    DB $0F ; $2AC2 | reference: rrca 			; roll right 4 times through carry flag, result is digits transposed (eg. 82 converts to #28)
    DB $CD,$CE,$2A ; $2AC3 | reference: call    #2ace		; drawtens digit to screen
    DB $1A ; $2AC6 | reference: ld      a,(de)		; load A with byte of score
    DB $CD,$CE,$2A ; $2AC7 | reference: call    #2ace		; draw ones digit to screen
    DB $1B ; $2ACA | reference: dec     de		; next score digit
    DB $10,$F1 ; $2ACB | reference: djnz    #2abe           ; loop 3 times
    DB $C9 ; $2ACD | reference: ret     		; return
    DB $E6,$0F ; $2ACE | reference: and     #0f		; mask out left 4 bits to zero
    DB $28,$04 ; $2AD0 | reference: jr      z,#2ad6         ; result zero?  yes, skip next 2 steps
    DB $0E,$00 ; $2AD2 | reference: ld      c,#00		; C := #00
    DB $18,$07 ; $2AD4 | reference: jr      #2add           ; skip ahead
    DB $79 ; $2AD6 | reference: ld      a,c		; load A with C
    DB $A7 ; $2AD7 | reference: and     a		; == #00 ?
    DB $28,$03 ; $2AD8 | reference: jr      z,#2add         ; yes, skip ahead
    DB $3E,$40 ; $2ADA | reference: ld      a,#40		; else A := #40
    DB $0D ; $2ADC | reference: dec     c		; decrement C
    DB $77 ; $2ADD | reference: ld      (hl),a		; draw score to screen
    DB $2B ; $2ADE | reference: dec     hl		; next screen position
    DB $C9 ; $2ADF | reference: ret     		; return
    DB $06,$00 ; $2AE0 | reference: ld      b,#00		; B := #00
    DB $CD,$5E,$2C ; $2AE2 | reference: call    #2c5e		; print HIGH SCORE
    DB $AF ; $2AE5 | reference: xor     a		; A := #00
    DB $21,$80,$4E ; $2AE6 | reference: ld      hl,#4e80	; load HL with player 1 score start address
    DB $06,$08 ; $2AE9 | reference: ld      b,#08		; set counter to 8
    DB $CF ; $2AEB | reference: rst     #8		; clear player 1 and player 2 scores to zero
    DB $01,$04,$03 ; $2AEC | reference: ld      bc,#0304	; load BC with counters
    DB $11,$82,$4E ; $2AEF | reference: ld      de,#4e82	; load DE with p1 msb of score
    DB $21,$FC,$43 ; $2AF2 | reference: ld      hl,#43fc	; load HL with screen pos for p1 current score
    DB $CD,$BE,$2A ; $2AF5 | reference: call    #2abe		; draw score to screen
    DB $01,$04,$03 ; $2AF8 | reference: ld      bc,#0304	; load BC with counters
    DB $11,$86,$4E ; $2AFB | reference: ld      de,#4e86	; load DE with player 2 address
    DB $21,$E9,$43 ; $2AFE | reference: ld      hl,#43e9	; load HL with screen pos for player 2 score
    DB $3A,$70,$4E ; $2B01 | reference: ld      a,(#4e70)	; load A with number of players (0=1 player, 1=2 players)
    DB $A7 ; $2B04 | reference: and     a		; is this a 1 player game?
    DB $20,$B7 ; $2B05 | reference: jr      nz,#2abe        ; no, draw player 2 score and return
    DB $0E,$06 ; $2B07 | reference: ld      c,#06		; else C := #06
    DB $18,$B3 ; $2B09 | reference: jr      #2abe           ; draw player 2 score and return
    DB $3A,$09,$4E ; $2B0B | reference: ld      a,(#4e09)	; load A with current player number:  0=P1, 1=P2
    DB $21,$80,$4E ; $2B0E | reference: ld      hl,#4e80	; load HL with player 1 score start address
    DB $A7 ; $2B11 | reference: and     a		; is this player 1 ?
    DB $C8 ; $2B12 | reference: ret     z		; yes, return
    DB $21,$84,$4E ; $2B13 | reference: ld      hl,#4e84	; else load HL with player 2 start address
    DB $C9 ; $2B16 | reference: ret     		; return
    DB $10 ; $2B17 | reference: 00              		; dot        	=   10	0
    DB $00 ; $2B18
    DB $50 ; $2B19 | reference: 00              		; power pellet	=   50	1
    DB $00 ; $2B1A
    DB $00 ; $2B1B | reference: 02              		; ghost 1    	=  200	2
    DB $02 ; $2B1C
    DB $00 ; $2B1D | reference: 04              		; ghost 2    	=  400	3
    DB $04 ; $2B1E
    DB $00 ; $2B1F | reference: 08             		; ghost 3    	=  800  4
    DB $08 ; $2B20
    DB $00 ; $2B21 | reference: 16              		; ghost 4    	= 1600	5
    DB $16 ; $2B22
    DB $00 ; $2B23 | reference: 01             		; Cherry     	=  100	6
    DB $01 ; $2B24
    DB $00 ; $2B25 | reference: 02             		; Strawberry 	=  200	7	; 300 in pac-man
    DB $03 ; $2B26
    DB $00 ; $2B27 | reference: 05             		; Orange     	=  500	8
    DB $05 ; $2B28
    DB $00 ; $2B29 | reference: 07             		; Pretzel    	=  700	9
    DB $07 ; $2B2A
    DB $00 ; $2B2B | reference: 10             		; Apple      	= 1000	a
    DB $10 ; $2B2C
    DB $00 ; $2B2D | reference: 20              		; Pear       	= 2000	b
    DB $20 ; $2B2E
    DB $00 ; $2B2F | reference: 50              		; Banana     	= 5000	c	; 3000 in pac-man
    DB $30 ; $2B30
    DB $00 ; $2B31 | reference: 50              		; Junior!    	= 5000	d
    DB $50 ; $2B32
    DB $13 ; $2B33 | reference: INC	DE		; increment DE, it now points to fourth byte of score.  This is used only for extra life check
    DB $6B ; $2B34 | reference: ld      l,e		; load L with E
    DB $62 ; $2B35 | reference: ld      h,d		; load H with D.  HL now has a copy of DE, which is the fourth byte of score
    DB $1B ; $2B36 | reference: dec     de		; decrement DE, this now points to third byte again
    DB $CB,$46 ; $2B37 | reference: bit     0,(hl)		; test bit 0 of this score.  is it already set?
    DB $C0 ; $2B39 | reference: ret     nz		; no, return.  extra life has already been awarded
    DB $CB,$C6 ; $2B3A | reference: set     0,(hl)		; set bit 0 of HL. this will deny any future extra lives
    DB $21,$9C,$4E ; $2B3C | reference: ld      hl,#4e9c	; set sound 0
    DB $CB,$C6 ; $2B3F | reference: set     0,(hl)		; play bonus life sound
    DB $21,$14,$4E ; $2B41 | reference: ld      hl,#4e14	; load HL with number of lives left
    DB $34 ; $2B44 | reference: inc     (hl)		; inc lives left
    DB $21,$15,$4E ; $2B45 | reference: ld      hl,#4e15	; load HL with number of lives on the screen
    DB $34 ; $2B48 | reference: inc     (hl)		; inc lives displayed
    DB $46 ; $2B49 | reference: ld      b,(hl)		; load B with number of lives on the screen.  This is used for a loop counter at instruction #2B5F
    DB $21,$1A,$40 ; $2B4A | reference: ld      hl,#401a	; load HL with start screen location for extra lives
    DB $0E,$05 ; $2B4D | reference: ld      c,#05		; C := #05.  This counter is used to determine how many blanks to draw
    DB $78 ; $2B4F | reference: ld      a,b		; load A with B which has number of lives on the screen
    DB $A7 ; $2B50 | reference: and     a		; == #00 ?
    DB $28,$0E ; $2B51 | reference: jr      z,#2b61         ; yes, skip ahead, nothing to draw
    DB $FE,$06 ; $2B53 | reference: cp      #06		; >= #06 ?
    DB $30,$0A ; $2B55 | reference: jr      nc,#2b61        ; yes, skip ahead, we can't draw more than 5 extra lives
    DB $3E,$20 ; $2B57 | reference: ld      a,#20		; A := #20
    DB $CD,$8F,$2B ; $2B59 | reference: call    #2b8f		; draw extra life
    DB $2B ; $2B5C | reference: dec     hl		;
    DB $2B ; $2B5D | reference: dec     hl		; HL is now 2 less than before.  If another life is to be drawn, it will be in correct location.
    DB $0D ; $2B5E | reference: dec     c		; decrement C
    DB $10,$F6 ; $2B5F | reference: djnz    #2b57           ; Next B
    DB $0D ; $2B61 | reference: dec     c		; decrement C.  Are there blank spaces to be drawn next ?
    DB $F8 ; $2B62 | reference: ret     m		; No, return
    DB $CD,$7E,$2B ; $2B63 | reference: call    #2b7e		; Yes, draw blank for the next extra life position
    DB $2B ; $2B66 | reference: dec     hl		;
    DB $2B ; $2B67 | reference: dec     hl		; HL is now 2 less for next position if needed
    DB $18,$F7 ; $2B68 | reference: jr      #2b61           ; loop again
    DB $3A,$00,$4E ; $2B6A | reference: ld      a,(#4e00)	; load A with game mode
    DB $FE,$01 ; $2B6D | reference: cp      #01		; == 1 ?  Are we in demo mode?
    DB $C8 ; $2B6F | reference: ret     z		; If yes, return
    DB $CD,$CD,$2B ; $2B70 | reference: call    #2bcd		; colors the bottom two rows of 10 the color 9 (yellow)
    DB $12 ; $2B73 | reference: 44				; #4412 is starting location for above subroutine
    DB $44 ; $2B74
    DB $09 ; $2B75 | reference: 0A 02				; data used in above subroutine call.  9 is the color, #0A is the length, #02 is the number of rows
    DB $0A,$02 ; $2B76
    DB $21,$15,$4E ; $2B78 | reference: ld      hl,#4e15	; load HL with address of number of lives to display
    DB $46 ; $2B7B | reference: ld      b,(hl)		; load B with number of lives to display
    DB $18,$CC ; $2B7C | reference: jr      #2b4a           ; draw extra lives on screen and return
    DB $3E ; $2B7E | reference: 40 	LD 	A,#40 		; Used to draw clear value
    DB $40 ; $2B7F
    DB $E5 ; $2B80 | reference: PUSH 	HL 		; Save HL
    DB $D5 ; $2B81 | reference: PUSH 	DE 		; Save DE
    DB $77 ; $2B82 | reference: LD 	(HL),A 		; Draw color into first part
    DB $23 ; $2B83 | reference: INC 	HL 		; Set location to second part of fruit
    DB $77 ; $2B84 | reference: LD 	(HL),A 		; Draw color into second part
    DB $11 ; $2B85 | reference: 1F 00 	LD 	DE,#001F 	; Offset is used for third part
    DB $1F,$00 ; $2B86
    DB $19 ; $2B88 | reference: ADD 	HL,DE 		; Set location to third part of fruit
    DB $77 ; $2B89 | reference: LD 	(HL),A 		; Draw color into third part
    DB $23 ; $2B8A | reference: INC 	HL 		; Set location to fourth part of fruit
    DB $77 ; $2B8B | reference: LD 	(HL),A 		; Draw color into fourth part
    DB $D1 ; $2B8C | reference: POP 	DE 		; Restore DE
    DB $E1 ; $2B8D | reference: POP 	HL 		; Restore HL
    DB $C9 ; $2B8E | reference: RET 			; Return
    DB $E5 ; $2B8F | reference: PUSH 	HL 		; Save HL
    DB $D5 ; $2B90 | reference: PUSH 	DE 		; Save DE
    DB $11 ; $2B91 | reference: 1F 00 	LD 	DE,#001F 	; this offset is added later for third part of fruit
    DB $1F,$00 ; $2B92
    DB $77 ; $2B94 | reference: LD 	(HL),A 		; Draw first part of fruit code into screen memory
    DB $3C ; $2B95 | reference: INC 	A 		; Point to second part of fruit
    DB $23 ; $2B96 | reference: INC 	HL 		; Increment screen memory for second part of fruit
    DB $77 ; $2B97 | reference: LD 	(HL),A 		; Draw second part of fruit code into screen memory
    DB $3C ; $2B98 | reference: INC 	A 		; Point to third part of fruit
    DB $19 ; $2B99 | reference: ADD 	HL,DE 		; Add offset for third part of fruit
    DB $77 ; $2B9A | reference: LD 	(HL),A 		; Draw third part of fruit code into screen memory
    DB $3C ; $2B9B | reference: INC 	A 		; Point to fourth part of fruit
    DB $23 ; $2B9C | reference: INC 	HL 		; Increment screen memory for fourth part of fruit
    DB $77 ; $2B9D | reference: LD 	(HL),A 		; Draw fourth part of fruit code into screen memory
    DB $D1 ; $2B9E | reference: POP 	DE 		; Restore DE
    DB $E1 ; $2B9F | reference: POP 	HL 		; Restore HL
    DB $C9 ; $2BA0 | reference: RET 			; Return
    DB $3A,$6E,$4E ; $2BA1 | reference: ld      a,(#4e6e)	; load A with number of credits in ram
    DB $FE,$FF ; $2BA4 | reference: cp      #ff		; set for free play?
    DB $20,$05 ; $2BA6 | reference: jr      nz,#2bad        ; no? then skip ahead
    DB $06,$02 ; $2BA8 | reference: ld      b,#02		; load code for "FREE PLAY"
    DB $C3,$5E,$2C ; $2BAA | reference: jp      #2c5e		; print FREE PLAY and return from sub
    DB $06,$01 ; $2BAD | reference: ld      b,#01		; else load code for "CREDIT"
    DB $CD,$5E,$2C ; $2BAF | reference: call    #2c5e		; print "CREDIT" on screen
    DB $3A,$6E,$4E ; $2BB2 | reference: ld      a,(#4e6e)	; load A with number of credits in ram
    DB $E6,$F0 ; $2BB5 | reference: and     #f0		; mask bits.  is it bigger than 9?
    DB $28,$09 ; $2BB7 | reference: jr      z,#2bc2         ; yes, only draw 1 position
    DB $0F ; $2BB9 | reference: rrca  			; else ...
    DB $0F ; $2BBA | reference: rrca    		;
    DB $0F ; $2BBB | reference: rrca    		;
    DB $0F ; $2BBC | reference: rrca    		; rotate right 4 times, which moves the 10's digit to the 1's digit
    DB $C6,$30 ; $2BBD | reference: add     a,#30		; Add #30 to account for ascii code for numbers
    DB $32,$34,$40 ; $2BBF | reference: ld      (#4034),a	; put tens digit for number of credits on screen
    DB $3A,$6E,$4E ; $2BC2 | reference: ld      a,(#4e6e)	; load A with number of credits in ram
    DB $E6,$0F ; $2BC5 | reference: and     #0f		; mask out high bits.  result is between 0 and 9
    DB $C6,$30 ; $2BC7 | reference: add     a,#30		; Add #30 to account for ascii code for numbers
    DB $32,$33,$40 ; $2BC9 | reference: ld      (#4033),a	; put 1's digit number of credits on screen
    DB $C9 ; $2BCC | reference: ret     		; return
    DB $E1 ; $2BCD | reference: pop     hl		; load HL with address of next data byte in code
    DB $5E ; $2BCE | reference: ld      e,(hl)		; load E with first byte.  MSB of address to use
    DB $23 ; $2BCF | reference: inc     hl		; next adddress
    DB $56 ; $2BD0 | reference: ld      d,(hl)		; load D with second byte.  LSB of address to use
    DB $23 ; $2BD1 | reference: inc     hl		; next address
    DB $4E ; $2BD2 | reference: ld      c,(hl)		; load C with third byte.  used for data to put into these memories
    DB $23 ; $2BD3 | reference: inc     hl		; next address
    DB $46 ; $2BD4 | reference: ld      b,(hl)		; load B with fourth byte ... used for loop counter
    DB $23 ; $2BD5 | reference: inc     hl		; next address
    DB $7E ; $2BD6 | reference: ld      a,(hl)		; load A with fifth byte.  used for secondary loop counter
    DB $23 ; $2BD7 | reference: inc     hl		; next address
    DB $E5 ; $2BD8 | reference: push    hl		; push to stack for return address when done
    DB $EB ; $2BD9 | reference: ex      de,hl		; move DE into HL
    DB $11,$20,$00 ; $2BDA | reference: ld      de,#0020	; load DE with offset value of #20
    DB $E5 ; $2BDD | reference: push    hl		; save HL
    DB $C5 ; $2BDE | reference: push    bc		; save BC
    DB $71 ; $2BDF | reference: ld      (hl),c		; store data into memory
    DB $23 ; $2BE0 | reference: inc     hl		; next address
    DB $10,$FC ; $2BE1 | reference: djnz    #2bdf           ; Next B
    DB $C1 ; $2BE3 | reference: pop     bc		; restore BC
    DB $E1 ; $2BE4 | reference: pop     hl		; restore HL
    DB $19 ; $2BE5 | reference: add     hl,de		; add offset (#20)
    DB $3D ; $2BE6 | reference: dec     a		; decrease counter.  are we done ?
    DB $20,$F4 ; $2BE7 | reference: jr      nz,#2bdd        ; No, loop again
    DB $C9 ; $2BE9 | reference: ret     		; return
    DB $3A,$00,$4E ; $2BEA | reference: ld      a,(#4e00)	; load A with game mode
    DB $FE,$01 ; $2BED | reference: cp      #01		; is this the attract mode ?
    DB $C8 ; $2BEF | reference: ret     z		; yes, return
    DB $3A,$13,$4E ; $2BF0 | reference: ld      a,(#4e13)	; else Load A with current board level
    DB $3C ; $2BF3 | reference: inc     a		; increment it
    DB $FE,$08,$D2,$2E,$2C ; $2BF4
    DB $11,$08,$3B ; $2BF9 | reference: LD	DE,#3B08 	; Yes, load DE with address of cherry in fruit table
    DB $47 ; $2BFC | reference: LD	B,A 		; For B = 1 to level number
    DB $0E,$07 ; $2BFD | reference: LD	C,#07 		; C is 7 = the total number of locations to draw
    DB $21,$04,$40 ; $2BFF | reference: LD	HL,#4004 	; Load HL with the start of video memory
    DB $1A ; $2C02 | reference: LD	A,(DE) 		; Load A with value from fruit table
    DB $CD,$8F,$2B ; $2C03 | reference: CALL	#2B8F 		; Draw fruit subroutine
    DB $3E,$04 ; $2C06 | reference: LD	A,#04 		;
    DB $84 ; $2C08 | reference: ADD	A,H 		; Add 400 to HL
    DB $67 ; $2C09 | reference: LD	H,A 		; HL now points to color memory
    DB $13 ; $2C0A | reference: INC	DE 		; DE now points to color code in fruit table
    DB $1A ; $2C0B | reference: LD	A,(DE) 		; Load A with color code from fruit table
    DB $CD,$80,$2B ; $2C0C | reference: CALL	#2B80 		; Draw color subroutine
    DB $3E,$FC ; $2C0F | reference: LD	A,#FC 		;
    DB $84 ; $2C11 | reference: ADD	A,H 		; Subtract 4 from H
    DB $67 ; $2C12 | reference: LD	H,A 		; HL now points back to video memory
    DB $13 ; $2C13 | reference: INC	DE 		; Increase pointer to next fruit in table
    DB $23 ; $2C14 | reference: INC	HL 		;
    DB $23 ; $2C15 | reference: INC	HL 		; Next starting point is 2 bytes higher
    DB $0D ; $2C16 | reference: DEC	C 		; Count down how many clears to draw
    DB $10,$E9 ; $2C17 | reference: DJNZ	#2C02 		; Next B Â– loop back and draw next fruit
    DB $0D ; $2C19 | reference: DEC	C 		; Count down C. Did C just turn negative?
    DB $F8 ; $2C1A | reference: RET	M 		; Yes, return to game, we are done
    DB $CD,$7E,$2B ; $2C1B | reference: CALL	#2B7E 		; No, call subroutine to draw a clear
    DB $3E,$04 ; $2C1E | reference: LD	A,#04 		;
    DB $84 ; $2C20 | reference: ADD	A,H 		;
    DB $67 ; $2C21 | reference: LD	H,A 		; Increase HL by 400 for color value to be cleared
    DB $AF ; $2C22 | reference: XOR	A 		; Load A with 0, the code for black color
    DB $CD,$80,$2B ; $2C23 | reference: CALL	#2B80 		; Draw color subroutine Â– draws black color
    DB $3E,$FC ; $2C26 | reference: LD	A,#FC 		;
    DB $84 ; $2C28 | reference: ADD	A,H 		; Subtract 4 from H
    DB $67 ; $2C29 | reference: LD	H,A 		; HL now points back to video memory
    DB $23 ; $2C2A | reference: INC	HL 		;
    DB $23 ; $2C2B | reference: INC	HL 		; Set next starting point to be 2 bytes more
    DB $18,$EB ; $2C2C | reference: JR	#2C19 		; Jump back and draw next clear
    DB $FE,$13 ; $2C2E | reference: CP	#13 		; Is the level > #13 (19 decimal, 7th key) ?
    DB $38,$02 ; $2C30 | reference: JR	C,#2C34 	; If not, skip next step
    DB $3E,$13 ; $2C32 | reference: LD	A,#13 		; If yes, treat all levels 19 and up as if they are level 19.
    DB $D6,$07 ; $2C34 | reference: SUB	#07 		; Subtract 7 to point to first value to be drawn
    DB $4F ; $2C36 | reference: LD	C,A 		; Copy result to C
    DB $06,$00 ; $2C37 | reference: LD	B,#00 		; Load B with Zero
    DB $21,$08,$3B ; $2C39 | reference: LD	HL,#3B08 	; Load HL with pointer to start of fruit table
    DB $09 ; $2C3C | reference: ADD	HL,BC 		;
    DB $09 ; $2C3D | reference: ADD	HL,BC 		; Adjust fruit table pointer, based on current level
    DB $EB ; $2C3E | reference: EX	DE,HL 		; Load DE to point to fruit in table
    DB $06,$07 ; $2C3F | reference: LD	B,#07 		; Load B counter to draw 7 fruit
    DB $C3,$FD,$2B ; $2C41 | reference: JP	#2BFD 		; Jump back up to fruit drawing section
    DB $47 ; $2C44 | reference: ld      b,a
    DB $E6,$0F ; $2C45 | reference: and     #0f
    DB $C6,$00 ; $2C47 | reference: add     a,#00
    DB $27 ; $2C49 | reference: daa
    DB $4F ; $2C4A | reference: ld      c,a
    DB $78 ; $2C4B | reference: ld      a,b
    DB $E6,$F0 ; $2C4C | reference: and     #f0
    DB $28,$0B ; $2C4E | reference: jr      z,#2c5b
    DB $0F ; $2C50 | reference: rrca
    DB $0F ; $2C51 | reference: rrca
    DB $0F ; $2C52 | reference: rrca
    DB $0F ; $2C53 | reference: rrca
    DB $47 ; $2C54 | reference: ld      b,a
    DB $AF ; $2C55 | reference: xor     a
    DB $C6,$16 ; $2C56 | reference: add     a,#16
    DB $27 ; $2C58 | reference: daa
    DB $10,$FB ; $2C59 | reference: djnz    #2c56
    DB $81 ; $2C5B | reference: add     a,c
    DB $27 ; $2C5C | reference: daa
    DB $C9 ; $2C5D | reference: ret
    DB $21,$A5,$36 ; $2C5E | reference: ld      hl,#36a5	; load HL with the text string lookup table
    DB $DF ; $2C61 | reference: rst     #18		; (hl+2*b) -> hl
; Native2C62 uniform-color draw mode returns HL at the color byte. A private
; draw-only stream can advance once; shared erase records still need their tails.
    DB $5E ; $2C62 | reference: ld      e,(hl)		; load E with value from table
    DB $23 ; $2C63 | reference: inc     hl		; next table entry
    DB $56 ; $2C64 | reference: ld      d,(hl)  	; DE contains start offset
    DB $DD,$21,$00,$44 ; $2C65 | reference: ld      ix,#4400	; load IX with start of color RAM
    DB $DD,$19 ; $2C69 | reference: add     ix,de		; add offset to calculate start pos in CRAM
    DB $DD,$E5 ; $2C6B | reference: push    ix		; save to stack for use later (#2C93)
    DB $11,$00,$FC ; $2C6D | reference: ld      de,#fc00	; load DE with offset for VRAM
    DB $DD,$19 ; $2C70 | reference: add     ix,de		; add to calculate start position in VRAM
    DB $11,$FF,$FF ; $2C72 | reference: ld      de,#ffff	; load DE with offset for top & bottom lines (offset equals negative 1)
    DB $CB,$7E ; $2C75 | reference: bit     7,(hl)		; test bit 7 of HL.  Is this text for the top + bottom 2 lines ?
    DB $20,$03 ; $2C77 | reference: jr      nz,#2c7c        ; yes, skip next step
    DB $11,$E0,$FF ; $2C79 | reference: ld      de,#ffe0	; no, load DE with offset for normal text (equals negative #20)
    DB $23 ; $2C7C | reference: inc     hl		; next table entry
    DB $78 ; $2C7D | reference: ld      a,b		; A := B.  B was preloaded with the code # of the text to display
    DB $01,$00,$00 ; $2C7E | reference: ld      bc,#0000	; clear BC
    DB $87 ; $2C81 | reference: add     a,a		; A : = A * 2.  Is this a special entry ?
    DB $38,$28 ; $2C82 | reference: jr      c,#2cac         ; special draw for entries 80+
    DB $7E ; $2C84 | reference: ld      a,(hl)		; load A with next character
    DB $FE,$2F ; $2C85 | reference: cp      #2f		; == #2F ? (end of text code)
    DB $28,$09 ; $2C87 | reference: jr      z,#2c92         ; yes, done with VRAM, skip ahead to color
    DB $DD,$77,$00 ; $2C89 | reference: ld      (ix+#00),a	; write character to screen
    DB $23 ; $2C8C | reference: inc     hl		; next character
    DB $DD,$19 ; $2C8D | reference: add     ix,de		; calculate next VRAM pos
    DB $04 ; $2C8F | reference: inc     b		; increment counter
    DB $18,$F2 ; $2C90 | reference: jr      #2c84           ; loop
    DB $23 ; $2C92 | reference: inc     hl		; next table entry
    DB $DD,$E1 ; $2C93 | reference: pop     ix		; get CRAM start pos
    DB $7E ; $2C95 | reference: ld      a,(hl)		; load A with color
    DB $A7 ; $2C96 | reference: and     a		; > #80 ?
    DB $FA,$A4,$2C ; $2C97 | reference: jp      m,#2ca4		; yes, skip ahead
    DB $7E ; $2C9A | reference: ld      a,(hl)		; else load A with color
    DB $DD,$77,$00 ; $2C9B | reference: ld      (ix+#00),a	; color the screen position Color RAM
    DB $23 ; $2C9E | reference: inc     hl		; next color
    DB $DD,$19 ; $2C9F | reference: add     ix,de		; calc next CRAM pos
    DB $10,$F7 ; $2CA1 | reference: djnz    #2c9a           ; loop until b==0
    DB $C9 ; $2CA3 | reference: ret     		; return
    DB $DD,$77,$00 ; $2CA4 | reference: ld      (ix+#00),a	; drop in CRAM
    DB $DD,$19 ; $2CA7 | reference: add     ix,de		; calc next CRAM pos
    DB $10,$F9 ; $2CA9 | reference: djnz    #2ca4           ; loop until b==0
    DB $C9 ; $2CAB | reference: ret
    DB $7E ; $2CAC | reference: ld      a,(hl)		; read next char
    DB $FE,$2F ; $2CAD | reference: cp      #2f		; are we done ?
    DB $28,$0A ; $2CAF | reference: jr      z,#2cbb         ; yes, done with vram
    DB $DD,$36,$00,$40 ; $2CB1 | reference: ld      (ix+#00),#40	; clears the character
    DB $23 ; $2CB5 | reference: inc     hl		; next char
    DB $DD,$19 ; $2CB6 | reference: add     ix,de		; next screen pos
    DB $04 ; $2CB8 | reference: inc     b		; inc char count
    DB $18,$F1 ; $2CB9 | reference: jr      #2cac           ; loop
    DB $23 ; $2CBB | reference: inc     hl		; next char
    DB $04 ; $2CBC | reference: inc     b		; inc char count
    DB $ED,$B1 ; $2CBD | reference: cpir    		; loop until [hl] = 2f
    DB $18,$D2 ; $2CBF | reference: jr      #2c93           ; do CRAM
    DB $21,$C8,$3B,$DD,$21,$CC,$4E,$FD,$21,$8C,$4E,$CD,$44,$2D,$47,$3A ; $2CC1
    DB $CC,$4E,$A7,$28,$04,$78,$32,$91,$4E,$21,$CC,$3B,$DD,$21,$DC,$4E ; $2CD1
    DB $FD,$21,$92,$4E,$CD,$44,$2D,$47,$3A,$DC,$4E,$A7,$28,$04,$78,$32 ; $2CE1
    DB $96,$4E,$21,$D0,$3B,$DD,$21,$EC,$4E,$FD,$21,$97,$4E,$CD,$44,$2D ; $2CF1
    DB $47,$3A,$EC,$4E,$A7,$C8,$78,$32,$9B,$4E,$C9,$21,$30,$3B,$DD,$21 ; $2D01
    DB $9C,$4E,$FD,$21,$8C,$4E,$CD,$EE,$2D,$32,$91,$4E,$21,$40,$3B,$DD ; $2D11
; Native channel2 tail then channel3 table3B80. Enabled U7 has Ms. Pac-Man effects; preserved physical6J HIGH BB80 retains original Pac-Man definitions. Same sound engine/waveform hardware synthesizes both; no sampled audio is stored here.
    DB $21,$AC,$4E,$FD,$21,$92,$4E,$CD,$EE,$2D,$32,$96,$4E,$21,$80,$3B ; $2D21
    DB $DD,$21,$BC,$4E,$FD,$21,$97,$4E,$CD,$EE,$2D,$32,$9B,$4E,$AF,$32 ; $2D31
    DB $90,$4E,$C9,$DD,$7E,$00,$A7,$CA,$F4,$2D,$4F,$06,$08,$1E,$80,$7B ; $2D41
    DB $A1,$20,$05,$CB,$3B,$10,$F8,$C9,$DD,$7E,$02,$A3,$20,$07,$DD,$73 ; $2D51
    DB $02,$05,$DF,$18,$0C,$DD,$35,$0C,$C2,$D7,$2D,$DD,$6E,$06,$DD,$66 ; $2D61
    DB $07,$7E,$23,$DD,$75,$06,$DD,$74,$07,$FE,$F0,$38,$27,$21,$6C,$2D ; $2D71
    DB $E5,$E6,$0F,$E7 ; $2D81
    DB $55 ; $2D85 | reference: 2f                     ; #2F55 ; byte is F0
    DB $2F ; $2D86
    DB $65 ; $2D87 | reference: 2f                     ; #2F65 ; byte is F1
    DB $2F ; $2D88
    DB $77 ; $2D89 | reference: 2f                     ; #2F77 ; byte is F2
    DB $2F ; $2D8A
    DB $89 ; $2D8B | reference: 2f                     ; #2F89 ; byte is F3
    DB $2F ; $2D8C
    DB $9B ; $2D8D | reference: 2f                     ; #2F9B ; byte is F4
    DB $2F ; $2D8E
    DB $0C ; $2D8F | reference: 00                     ; #000C ; returns immediately ; byte is F5
    DB $00 ; $2D90
    DB $0C ; $2D91 | reference: 00                     ; #000C ; returns immediately ; byte is F6
    DB $00 ; $2D92
    DB $0C ; $2D93 | reference: 00                     ; #000C ; returns immediately ; byte is F7
    DB $00 ; $2D94
    DB $0C ; $2D95 | reference: 00                     ; #000C ; returns immediately ; byte is F8
    DB $00 ; $2D96
    DB $0C ; $2D97 | reference: 00                     ; #000C ; returns immediately ; byte is F9
    DB $00 ; $2D98
    DB $0C ; $2D99 | reference: 00                     ; #000C ; returns immediately ; byte is FA
    DB $00 ; $2D9A
    DB $0C ; $2D9B | reference: 00                     ; #000C ; returns immediately ; byte is FB
    DB $00 ; $2D9C
    DB $0C ; $2D9D | reference: 00                     ; #000C ; returns immediately ; byte is FC
    DB $00 ; $2D9E
    DB $0C ; $2D9F | reference: 00                     ; #000C ; returns immediately ; byte is FD
    DB $00 ; $2DA0
    DB $0C ; $2DA1 | reference: 00                     ; #000C ; returns immediately ; byte is FE
    DB $00 ; $2DA2
    DB $AD ; $2DA3 | reference: 2f                     ; #2FAD ; byte is FF
    DB $2F,$47,$E6,$1F,$28,$03,$DD,$70,$0D,$DD,$4E,$09,$DD,$7E,$0B,$E6 ; $2DA4
    DB $08,$28,$02,$0E,$00,$DD,$71,$0F,$78,$07,$07,$07,$E6,$07,$21,$B0 ; $2DB4
    DB $3B,$D7,$DD,$77,$0C,$78,$E6,$1F,$28,$09,$E6,$0F,$21,$B8,$3B,$D7 ; $2DC4
    DB $DD,$77,$0E,$DD,$6E,$0E,$26,$00,$DD,$7E,$0D,$E6,$10,$28,$02,$3E ; $2DD4
    DB $01,$DD,$86,$04,$CA,$E8,$2E,$C3,$E4,$2E,$DD,$7E,$00,$A7,$20,$27 ; $2DE4
    DB $DD,$7E,$02,$A7,$C8,$DD,$36,$02,$00,$DD,$36,$0D,$00,$DD,$36,$0E ; $2DF4
    DB $00,$DD,$36,$0F,$00,$FD,$36,$00,$00,$FD,$36,$01,$00,$FD,$36,$02 ; $2E04
    DB $00,$FD,$36,$03,$00,$AF,$C9,$4F,$06,$08,$1E,$80,$7B,$A1,$20,$05 ; $2E14
    DB $CB,$3B,$10,$F8,$C9,$DD,$7E,$02,$A3,$20,$3F,$DD,$73,$02,$05,$78 ; $2E24
    DB $07,$07,$07,$4F,$06,$00,$E5,$09,$DD,$E5,$D1,$13,$13,$13,$01,$08 ; $2E34
    DB $00,$ED,$B0,$E1,$DD,$7E,$06,$E6,$7F,$DD,$77,$0C,$DD,$7E,$04,$DD ; $2E44
    DB $77,$0E,$DD,$7E,$09,$47,$0F,$0F,$0F,$0F,$E6,$0F,$DD,$77,$0B,$E6 ; $2E54
    DB $08,$20,$07,$DD,$70,$0F,$DD,$36,$0D,$00,$DD,$35,$0C,$20,$5A,$DD ; $2E64
; Native effect repeat count is IX+8, descriptor byte5:2E79 decrements it.
; Nonzero repeats restart duration/frequency at2E89/2EAD; zero retires the request.
    DB $7E,$08,$A7,$28,$10,$DD,$35,$08,$20,$0B,$7B,$2F,$DD,$A6,$00,$DD ; $2E74
    DB $77,$00,$C3,$EE,$2D,$DD,$7E,$06,$E6,$7F,$DD,$77,$0C,$DD,$CB,$06 ; $2E84
    DB $7E,$28,$16,$DD,$7E,$05,$ED,$44,$DD,$77,$05,$DD,$CB,$0D,$46,$DD ; $2E94
    DB $CB,$0D,$C6,$28,$24,$DD,$CB,$0D,$86,$DD,$7E,$04,$DD,$86,$07,$DD ; $2EA4
    DB $77,$04,$DD,$77,$0E,$DD,$7E,$09,$DD,$86,$0A,$DD,$77,$09,$47,$DD ; $2EB4
    DB $7E,$0B,$E6,$08,$20,$03,$DD,$70,$0F,$DD,$7E,$0E,$DD,$86,$05,$DD ; $2EC4
    DB $77,$0E,$6F,$26,$00,$DD,$7E,$03,$E6,$70,$28,$08,$0F,$0F,$0F,$0F ; $2ED4
    DB $47,$29,$10,$FD,$FD,$75,$00,$7D,$0F,$0F,$0F,$0F,$FD,$77,$01,$FD ; $2EE4
    DB $74,$02,$7C,$0F,$0F,$0F,$0F,$FD,$77,$03,$DD,$7E,$0B,$E7 ; $2EF4
    DB $22 ; $2F02 | reference: 2f 			; #2F22
    DB $2F ; $2F03
    DB $26 ; $2F04 | reference: 2f			; #2F26
    DB $2F ; $2F05
    DB $2B ; $2F06 | reference: 2f			; #2F2B
    DB $2F ; $2F07
    DB $3C ; $2F08 | reference: 2f			; #2F3C
    DB $2F ; $2F09
    DB $43 ; $2F0A | reference: 2f			; #2F43
    DB $2F ; $2F0B
    DB $4A ; $2F0C | reference: 2f			; #2F4A
    DB $2F ; $2F0D
    DB $4B ; $2F0E | reference: 2f			; #2F4B
    DB $2F ; $2F0F
    DB $4C ; $2F10 | reference: 2f			; #2F4C
    DB $2F ; $2F11
    DB $4D ; $2F12 | reference: 2f			; #2F4D
    DB $2F ; $2F13
    DB $4E ; $2F14 | reference: 2f			; #2F4E
    DB $2F ; $2F15
    DB $4F ; $2F16 | reference: 2f			; #2F4F
    DB $2F ; $2F17
    DB $50 ; $2F18 | reference: 2f			; #2F50
    DB $2F ; $2F19
    DB $51 ; $2F1A | reference: 2f			; #2F51
    DB $2F ; $2F1B
    DB $52 ; $2F1C | reference: 2f			; #2F52
    DB $2F ; $2F1D
    DB $53 ; $2F1E | reference: 2f			; #2F53
    DB $2F ; $2F1F
    DB $54 ; $2F20 | reference: 2f			; #2F54
    DB $2F,$DD,$7E,$0F,$C9,$DD,$7E,$0F,$18,$09,$3A,$84,$4C,$E6,$01,$DD ; $2F21
    DB $7E,$0F,$C0,$E6,$0F,$C8,$3D,$DD,$77,$0F,$C9,$3A,$84,$4C,$E6,$03 ; $2F31
    DB $18,$ED,$3A,$84,$4C,$E6,$07,$18,$E6 ; $2F41
    DB $C9 ; $2F4A | reference: ret
    DB $C9 ; $2F4B | reference: ret
    DB $C9 ; $2F4C | reference: ret
    DB $C9 ; $2F4D | reference: ret
    DB $C9 ; $2F4E | reference: ret
    DB $C9 ; $2F4F | reference: ret
    DB $C9 ; $2F50 | reference: ret
    DB $C9 ; $2F51 | reference: ret
    DB $C9 ; $2F52 | reference: ret
    DB $C9 ; $2F53 | reference: ret
    DB $C9 ; $2F54 | reference: ret
    DB $DD,$6E,$06,$DD,$66,$07,$7E,$DD,$77,$06,$23,$7E,$DD,$77,$07,$C9 ; $2F55
    DB $DD,$6E,$06,$DD,$66,$07,$7E,$23,$DD,$75,$06,$DD,$74,$07,$DD,$77 ; $2F65
    DB $03,$C9,$DD,$6E,$06,$DD,$66,$07,$7E,$23,$DD,$75,$06,$DD,$74,$07 ; $2F75
    DB $DD,$77,$04,$C9,$DD,$6E,$06,$DD,$66,$07,$7E,$23,$DD,$75,$06,$DD ; $2F85
    DB $74,$07,$DD,$77,$09,$C9,$DD,$6E,$06,$DD,$66,$07,$7E,$23,$DD,$75 ; $2F95
    DB $06,$DD,$74,$07,$DD,$77,$0B,$C9,$DD,$7E,$02,$2F,$DD,$A6,$00,$DD ; $2FA5
    DB $77,$00,$C3,$F4,$2D,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; $2FB5
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; $2FC5
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; $2FD5
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; $2FE5
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$83,$4C ; $2FF5
    ASSERT $ == $3000
