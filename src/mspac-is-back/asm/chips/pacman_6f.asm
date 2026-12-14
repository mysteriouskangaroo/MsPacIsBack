; Stock Ms. Pac-Man physical chip: pacman.6f
; Raw loader origin $1000; 4096 bytes. Z80; SjASMPlus.
; U5/U6/U7 are scrambled storage, not direct CPU addresses.
; Initial reconstruction: byte declarations with verified reference hints.
; Hints are present only where the flat reference bytes match this region.
; No claim is made that the complete game has been analyzed.
    ORG $1000
CHIP_PACMAN_6F_START:
    DB $AF ; $1000 | reference: xor     a		; A := #00
    DB $32,$D4,$4D ; $1001 | reference: ld      (#4dd4),a	; clear fruit
    DB $21,$00,$00 ; $1004
    DB $22,$D2,$4D ; $1007 | reference: ld      (#4dd2),hl	; clear fruit position
    DB $C9 ; $100A | reference: ret     		; return
    DB $EF,$1C,$9B ; $100B
    DB $3A,$00,$4E ; $100E | reference: ld      a,(#4e00)	; load A with main routine number
    DB $3D ; $1011 | reference: dec     a		; decrease.  are we in the demo?
    DB $C8 ; $1012 | reference: ret     z		; yes, return
    DB $EF ; $1013 | reference: rst     #28		; no, insert task to display text code #A2
    DB $1C ; $1014 | reference: a2				; task data
    DB $A2 ; $1015
    DB $C9 ; $1016 | reference: ret     		; return
    DB $CD,$91,$12 ; $1017 | reference: call    #1291		; do things if pacman is dead
    DB $3A,$A5,$4D ; $101A | reference: ld      a,(#4da5)	; load A with pacman dead animation state (0 if pac is alive)
    DB $A7 ; $101D | reference: and     a		; is pacman alive?
    DB $C0 ; $101E | reference: ret     nz		; no, return (to #08F1)
    DB $CD,$66,$10 ; $101F | reference: call    #1066		; check for ghosts being eaten and set ghost states accordingly
    DB $CD,$94,$10 ; $1022 | reference: call    #1094		; check for red ghost state and do things if not alive
    DB $CD,$9E,$10 ; $1025 | reference: call    #109e		; check for pink ghost state and do things if not alive
    DB $CD,$A8,$10 ; $1028 | reference: call    #10a8		; check for blue ghost (inky) state and do things if not alive
    DB $CD,$B4,$10 ; $102B | reference: call    #10b4		; check for orange ghost state and do things if not alive
    DB $3A,$A4,$4D ; $102E | reference: ld      a,(#4da4)	; load A with # of ghost killed but no collision for yet [0..4]
    DB $A7 ; $1031 | reference: and     a		; == #00 ?
    DB $CA,$39,$10 ; $1032 | reference: jp      z,#1039		; yes, skip ahead
    DB $CD,$35,$12 ; $1035 | reference: call    #1235		; no, call this sub
    DB $C9 ; $1038 | reference: ret     		; and return
    DB $CD,$1D,$17 ; $1039 | reference: call    #171d		; check for collision with regular ghosts
    DB $CD,$89,$17 ; $103C | reference: call    #1789		; check for collision with blue ghosts
    DB $3A,$A4,$4D ; $103F | reference: ld      a,(#4da4)	; load A with # of ghost killed but no collision for yet [0..4]
    DB $A7 ; $1042 | reference: and     a		; is there a collsion ?
    DB $C0 ; $1043 | reference: ret     nz		; yes, return
    DB $CD,$06,$18 ; $1044 | reference: call    #1806		; handle all pac-man movement
; Catch the intermediate position before a ghost can step out of the tile
; Ms. Pac-Man just entered. Reuse8 of the9 existing NOP bytes, no new RAM.
; Native contact handles normal death/blue score once; stop this movement
; slice on4DA4 just as original103F-1043 does before player movement.
POST_PLAYER_GHOST_CONTACT:
    CALL CHECK_GHOST_CONTACT   ; $1047: existing171D tile +1789 blue contact.
    LD A,($4DA4)
    OR A
    RET NZ
GHOST_MOVEMENT_CALLSITE:
    CALL GHOSTS_BY_BOARD       ; $104F: original normal + fractional ghost passes.
    NOP                        ; last remaining byte before unchanged1053.
    ASSERT $ == $1053
    DB $3A,$04,$4E ; $1053 | reference: ld      a,(#4e04)	; load A with level state subroutine #
    DB $FE,$03 ; $1056 | reference: cp      #03		; is a game being played ?
    DB $C0 ; $1058 | reference: ret     nz		; no, return
    DB $CD,$76,$13 ; $1059 | reference: call    #1376		; control blue ghost timer and reset ghosts when it is over or when pac eats all blue ghosts
    DB $CD,$69,$20 ; $105C | reference: call    #2069		; check for pink ghost to leave the ghost house
    DB $CD,$8C,$20 ; $105F | reference: call    #208c		; check for blue ghost (inky) to leave the ghost house
    DB $CD,$AF,$20 ; $1062 | reference: call    #20af		; check for orange ghost to leave the ghost house
    DB $C9 ; $1065 | reference: ret     		; return
    DB $3A,$AB,$4D ; $1066 | reference: ld      a,(#4dab)	; load A with killing ghost state
    DB $A7 ; $1069 | reference: and     a		; is a ghost being eaten ?
    DB $C8 ; $106A | reference: ret     z		; no, return
    DB $3D ; $106B | reference: dec     a		; is the red ghost being eaten?
    DB $20,$08 ; $106C | reference: jr      nz,#1076        ; no, skip ahead and check next ghost
    DB $32,$AB,$4D ; $106E | reference: ld      (#4dab),a	; yes, store A (#00) into the killing ghost state
    DB $3C ; $1071 | reference: inc     a		; A := A + 1 [ A is now #01, code for dead ghost]
    DB $32,$AC,$4D ; $1072 | reference: ld      (#4dac),a	; store into red ghost state
    DB $C9 ; $1075 | reference: ret     		; return
    DB $3D ; $1076 | reference: dec     a		; is the pink ghost being eaten?
    DB $20,$08 ; $1077 | reference: jr      nz,#1081        ; no, skip ahead and check next ghost
    DB $32,$AB,$4D ; $1079 | reference: ld      (#4dab),a	; yes, store A (#00) into the killing ghost state
    DB $3C ; $107C | reference: inc     a		; A := #01
    DB $32,$AD,$4D ; $107D | reference: ld      (#4dad),a	; set pink ghost state to dead
    DB $C9 ; $1080 | reference: ret     		; return
    DB $3D ; $1081 | reference: dec     a		; is the blue ghost (inky) being eaten?
    DB $20,$08 ; $1082 | reference: jr      nz,#108c        ; no, skip ahead
    DB $32,$AB,$4D ; $1084 | reference: ld      (#4dab),a	; yes, store A (#00) into the killing ghost state
    DB $3C ; $1087 | reference: inc     a		; A := #01
    DB $32,$AE,$4D ; $1088 | reference: ld      (#4dae),a	; set inky ghost state to dead
    DB $C9 ; $108B | reference: ret     		; return
    DB $32,$AF,$4D ; $108C | reference: ld      (#4daf),a	; else orange ghost is being eaten.   set orange ghost state to dead
    DB $3D ; $108F | reference: dec     a		; A := #00
    DB $32,$AB,$4D ; $1090 | reference: ld      (#4dab),a	; clear killing ghost state
    DB $C9 ; $1093 | reference: ret     		; return
    DB $3A,$AC,$4D,$E7,$0C,$00,$C0,$10,$D2,$10,$3A,$AD,$4D,$E7,$0C,$00 ; $1094
    DB $18,$11,$2A,$11,$3A,$AE,$4D,$E7,$0C,$00,$5C,$11,$6E,$11,$8F,$11 ; $10A4
    DB $3A,$AF,$4D,$E7,$0C,$00,$C9,$11,$DB,$11,$FC,$11,$CD,$D8,$1B,$2A ; $10B4
    DB $00,$4D ; $10C4
    DB $11,$64,$80 ; $10C6 | reference: ld      de,#8064	; load DE with X=80, Y=64 position which is right above the ghost house
    DB $A7 ; $10C9 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $10CA | reference: sbc     hl,de		; is red ghost eyes right above the ghost house?
    DB $C0 ; $10CC | reference: ret     nz		; no, return
    DB $21,$AC,$4D ; $10CD | reference: ld      hl,#4dac	; yes, load HL with red ghost state
    DB $34 ; $10D0 | reference: inc     (hl)		; increase
    DB $C9 ; $10D1 | reference: ret			; return
    DB $DD,$21,$01,$33 ; $10D2 | reference: ld      ix,#3301	; load IX with direction address tiles for moving down
    DB $FD,$21,$00,$4D ; $10D6 | reference: ld      iy,#4d00	; load IY with red ghost position
    DB $CD,$00,$20 ; $10DA | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$00,$4D ; $10DD | reference: ld      (#4d00),hl	; store new position for red ghost
    DB $3E,$01 ; $10E0 | reference: ld      a,#01		; A := #01
    DB $32,$28,$4D ; $10E2 | reference: ld      (#4d28),a	; set previous red ghost orientation as moving down
    DB $32,$2C,$4D ; $10E5 | reference: ld      (#4d2c),a	; set red ghost orientation as moving down
    DB $3A,$00,$4D ; $10E8 | reference: ld      a,(#4d00)	; load A with red ghost Y position
    DB $FE,$80 ; $10EB | reference: cp      #80		; has the red ghost eyes fully entered the ghost house?
    DB $C0 ; $10ED | reference: ret     nz		; no, return
    DB $21,$2F,$2E ; $10EE | reference: ld      hl,#2e2f	; yes, load HL with 2E, 2F location which is the center of the ghost house
    DB $22,$0A,$4D ; $10F1 | reference: ld      (#4d0a),hl	; store into red ghost tile position
    DB $22,$31,$4D ; $10F4 | reference: ld      (#4d31),hl	; store into red ghost tile position 2
    DB $AF ; $10F7 | reference: xor     a		; A := #00
    DB $32,$A0,$4D ; $10F8 | reference: ld      (#4da0),a	; set red ghost substate as at home
    DB $32,$AC,$4D ; $10FB | reference: ld      (#4dac),a	; set red ghost state as alive
    DB $32,$A7,$4D ; $10FE | reference: ld      (#4da7),a	; set red ghost blue flag as not edible
    DB $DD,$21,$AC,$4D ; $1101 | reference: ld      ix,#4dac	; load IX with ghost state starting address
    DB $DD,$B6,$00 ; $1105 | reference: or      (ix+#00)	; is red ghost dead?
    DB $DD,$B6,$01 ; $1108 | reference: or      (ix+#01)	; or the pink ghost dead?
    DB $DD,$B6,$02 ; $110B | reference: or      (ix+#02)	; or the blue ghost dead?
    DB $DD,$B6,$03 ; $110E | reference: or      (ix+#03)	; or the orange ghost dead
    DB $C0 ; $1111 | reference: ret     nz		; yes, return
    DB $21,$AC,$4E,$CB,$B6,$C9 ; $1112
    DB $CD,$AF,$1C ; $1118 | reference: call    #1caf		; handle pink ghost movement
    DB $2A,$02,$4D ; $111B | reference: ld      hl,(#4d02)	; load HL with pink ghost position
    DB $11,$64,$80 ; $111E | reference: ld      de,#8064	; load DE with Y,X position above ghost house
    DB $A7 ; $1121 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $1122 | reference: sbc     hl,de		; subtract. is the pink ghost eyes right above the ghost home?
    DB $C0 ; $1124 | reference: ret     nz		; no, return
    DB $21,$AD,$4D ; $1125 | reference: ld      hl,#4dad	; yes, load HL with pink ghost state
    DB $34 ; $1128 | reference: inc     (hl)		; increase
    DB $C9 ; $1129 | reference: ret  			; return
    DB $DD,$21,$01,$33 ; $112A | reference: ld      ix,#3301	; load IX with direction address tiles for moving down
    DB $FD,$21,$02,$4D ; $112E | reference: ld      iy,#4d02	; load IY with pink ghost position
    DB $CD,$00,$20 ; $1132 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$02,$4D ; $1135 | reference: ld      (#4d02),hl	; store new position for pink ghost
    DB $3E,$01 ; $1138 | reference: ld      a,#01		; A := #01
    DB $32,$29,$4D ; $113A | reference: ld      (#4d29),a	; set previous pink ghost orientation as moving down
    DB $32,$2D,$4D ; $113D | reference: ld      (#4d2d),a	; set pink ghost orientation as moving down
    DB $3A,$02,$4D ; $1140 | reference: ld      a,(#4d02)	; load A with pink ghost Y position
    DB $FE,$80 ; $1143 | reference: cp      #80		; has the pink ghost eyes fully entered the ghost house?
    DB $C0 ; $1145 | reference: ret     nz		; no, return
    DB $21,$2F,$2E ; $1146 | reference: ld      hl,#2e2f	; yes, load HL with 2E, 2F location which is the center of the ghost house
    DB $22,$0C,$4D ; $1149 | reference: ld      (#4d0c),hl	; store into pink ghost tile position
    DB $22,$33,$4D ; $114C | reference: ld      (#4d33),hl	; store into pink ghost tile position 2
    DB $AF ; $114F | reference: xor     a		; A := #00
    DB $32,$A1,$4D ; $1150 | reference: ld      (#4da1),a	; set pink ghost substate as at home
    DB $32,$AD,$4D ; $1153 | reference: ld      (#4dad),a	; set pink ghost state as alive
    DB $32,$A8,$4D ; $1156 | reference: ld      (#4da8),a	; set pink ghost blue flag as not edible
    DB $C3,$01,$11 ; $1159 | reference: jp      #1101		; jump to check for clearing eyes sound
    DB $CD,$86,$1D ; $115C | reference: call    #1d86		; handle inky movement
    DB $2A,$04,$4D ; $115F | reference: ld      hl,(#4d04)	; load HL with blue ghost (inky) position
    DB $11,$64,$80 ; $1162 | reference: ld      de,#8064	; load DE with Y,X position above ghost house
    DB $A7 ; $1165 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $1166 | reference: sbc     hl,de		; subtract.  are inky's eyes right above the ghost home?
    DB $C0 ; $1168 | reference: ret     nz		; no, return
    DB $21,$AE,$4D ; $1169 | reference: ld      hl,#4dae	; yes, load HL with blue ghost (inky) state
    DB $34 ; $116C | reference: inc     (hl)		; increase
    DB $C9 ; $116D | reference: ret			; return
    DB $DD,$21,$01,$33 ; $116E | reference: ld      ix,#3301	; load IX with direction address tiles for moving down
    DB $FD,$21,$04,$4D ; $1172 | reference: ld      iy,#4d04	; load IY with inky position
    DB $CD,$00,$20 ; $1176 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$04,$4D ; $1179 | reference: ld      (#4d04),hl	; store new position for inky
    DB $3E,$01 ; $117C | reference: ld      a,#01		; A := #01
    DB $32,$2A,$4D ; $117E | reference: ld      (#4d2a),a	; set previous inky orientation as moving down
    DB $32,$2E,$4D ; $1181 | reference: ld      (#4d2e),a	; set inky orientation as moving down
    DB $3A,$04,$4D ; $1184 | reference: ld      a,(#4d04)	; load A with inky Y position
    DB $FE,$80 ; $1187 | reference: cp      #80		; have the inky eyes fully entered the ghost house?
    DB $C0 ; $1189 | reference: ret     nz		; no, return
    DB $21,$AE,$4D ; $118A | reference: ld      hl,#4dae	; yes, load HL with blue ghost (inky) state
    DB $34 ; $118D | reference: inc     (hl)		; increase
    DB $C9 ; $118E | reference: ret			; return
    DB $DD,$21,$03,$33 ; $118F | reference: ld      ix,#3303	; load IX with direction address tiles for moving left
    DB $FD,$21,$04,$4D ; $1193 | reference: ld      iy,#4d04	; load IY with inky position
    DB $CD,$00,$20 ; $1197 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$04,$4D ; $119A | reference: ld      (#4d04),hl	; store new position for inky
    DB $3E,$02 ; $119D | reference: ld      a,#02		; A := #02
    DB $32,$2A,$4D ; $119F | reference: ld      (#4d2a),a	; set previous inky orientation as moving left
    DB $32,$2E,$4D ; $11A2 | reference: ld      (#4d2e),a	; set inky orientation as moving left
    DB $3A,$05,$4D ; $11A5 | reference: ld      a,(#4d05)	; load A with inky X position
    DB $FE,$90 ; $11A8 | reference: cp      #90		; has inky reached the left side of the ghost house?
    DB $C0 ; $11AA | reference: ret     nz		; no, return
    DB $21,$2F,$30 ; $11AB | reference: ld      hl,#302f	; yes, load HL with #30, #2F for tile position inside ghost house
    DB $22,$0E,$4D ; $11AE | reference: ld      (#4d0e),hl	; store into inky tile position
    DB $22,$35,$4D ; $11B1 | reference: ld      (#4d35),hl	; store into inky tile position 2
    DB $3E,$01 ; $11B4 | reference: ld      a,#01		; A := #01
    DB $32,$2A,$4D ; $11B6 | reference: ld      (#4d2a),a	; set previous inky orientation as moving down
    DB $32,$2E,$4D ; $11B9 | reference: ld      (#4d2e),a	; set inky orientation as moving down
    DB $AF ; $11BC | reference: xor     a		; A := #00
    DB $32,$A2,$4D ; $11BD | reference: ld      (#4da2),a	; set inky substate as at home
    DB $32,$AE,$4D ; $11C0 | reference: ld      (#4dae),a	; set inky state as alive
    DB $32,$A9,$4D ; $11C3 | reference: ld      (#4da9),a	; set inky blue flag as not edible
    DB $C3,$01,$11 ; $11C6 | reference: jp      #1101		; jump to check for clearing eyes sound
    DB $CD,$5D,$1E ; $11C9 | reference: call    #1e5d		; handle orange ghost movement
    DB $2A,$06,$4D ; $11CC | reference: ld      hl,(#4d06)	; load HL with orange ghost position
    DB $11,$64,$80 ; $11CF | reference: ld      de,#8064	; load DE with Y,X position above ghost home
    DB $A7 ; $11D2 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $11D3 | reference: sbc     hl,de		; subtract.  is orange ghost eyes right above ghost home?
    DB $C0 ; $11D5 | reference: ret     nz		; no, return
    DB $21,$AF,$4D ; $11D6 | reference: ld      hl,#4daf	; yes, load HL with orange ghost state
    DB $34 ; $11D9 | reference: inc     (hl)		; increase
    DB $C9 ; $11DA | reference: ret 			; return
    DB $DD,$21,$01,$33 ; $11DB | reference: ld      ix,#3301	; load IX with direction address tiles for moving down
    DB $FD,$21,$06,$4D ; $11DF | reference: ld      iy,#4d06	; load IY with orange ghost position
    DB $CD,$00,$20 ; $11E3 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$06,$4D ; $11E6 | reference: ld      (#4d06),hl	; store new position for orange ghost
    DB $3E,$01 ; $11E9 | reference: ld      a,#01		; A := #01
    DB $32,$2B,$4D ; $11EB | reference: ld      (#4d2b),a	; set previous orange ghost orientation as moving down
    DB $32,$2F,$4D ; $11EE | reference: ld      (#4d2f),a	; set orange orientation as moving down
    DB $3A,$06,$4D ; $11F1 | reference: ld      a,(#4d06)	; load A with orange ghost Y position
    DB $FE,$80 ; $11F4 | reference: cp      #80		; has the orange ghost eyes fully entered the ghost house?
    DB $C0 ; $11F6 | reference: ret     nz		; no, return
    DB $21,$AF,$4D ; $11F7 | reference: ld      hl,#4daf	; yes, load HL with orange ghost state
    DB $34 ; $11FA | reference: inc     (hl)		; increase
    DB $C9 ; $11FB | reference: ret			; return
    DB $DD,$21,$FF,$32 ; $11FC | reference: ld      ix,#32ff	; load IX with direction address tiles for moving right
    DB $FD,$21,$06,$4D ; $1200 | reference: ld      iy,#4d06	; load IY with orange ghost position
    DB $CD,$00,$20 ; $1204 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$06,$4D ; $1207 | reference: ld      (#4d06),hl	; store new position for orange ghost
    DB $AF ; $120A | reference: xor     a		; A := #00
    DB $32,$2B,$4D ; $120B | reference: ld      (#4d2b),a	; set previous orange ghost orientation as moving right
    DB $32,$2F,$4D ; $120E | reference: ld      (#4d2f),a	; set orange orientation as moving right
    DB $3A,$07,$4D ; $1211 | reference: ld      a,(#4d07)	; load A with orange ghost X position
    DB $FE,$70 ; $1214 | reference: cp      #70		; has the orange ghost reached the right side of the ghost house?
    DB $C0 ; $1216 | reference: ret     nz		; no, return
    DB $21,$2F,$2C ; $1217 | reference: ld      hl,#2c2f	; yes, load HL with tile position of the right side of ghost house
    DB $22,$10,$4D ; $121A | reference: ld      (#4d10),hl	; store into orange ghost tile position
    DB $22,$37,$4D ; $121D | reference: ld      (#4d37),hl	; store into orange ghost tile position 2
    DB $3E,$01 ; $1220 | reference: ld      a,#01		; A := #01
    DB $32,$2B,$4D ; $1222 | reference: ld      (#4d2b),a	; set previous orange ghost orientation as moving down
    DB $32,$2F,$4D ; $1225 | reference: ld      (#4d2f),a	; set orange ghost orientation as moving down
    DB $AF ; $1228 | reference: xor     a		; A := #00
    DB $32,$A3,$4D ; $1229 | reference: ld      (#4da3),a	; set orange ghost substate as at home
    DB $32,$AF,$4D ; $122C | reference: ld      (#4daf),a	; set orange ghost state as alive
    DB $32,$AA,$4D ; $122F | reference: ld      (#4daa),a	; set orange ghost blue flag as not edible
    DB $C3,$01,$11 ; $1232 | reference: jp      #1101		; jump to check for clearing eyes sound
    DB $3A,$D1,$4D,$E7,$3F,$12,$0C,$00,$3F,$12 ; $1235
    DB $21,$00,$4C ; $123F | reference: ld      hl,#4c00	; load HL with starting address for ghost sprites and colors
    DB $3A,$A4,$4D ; $1242 | reference: ld      a,(#4da4)	; load A with # of ghost killed but no collision for yet
    DB $87 ; $1245 | reference: add     a,a		; A := A * 2
    DB $5F ; $1246 | reference: ld      e,a		; store into E
    DB $16,$00 ; $1247 | reference: ld      d,#00		; clear D
    DB $19 ; $1249 | reference: add     hl,de		; add.  now HL has the sprite address of the ghost killed
    DB $3A,$D1,$4D ; $124A | reference: ld      a,(#4dd1)	; load A with killed ghost animation state
    DB $A7 ; $124D | reference: and     a		; is this ghost killed, showing points per kill ?
    DB $20,$27 ; $124E | reference: jr      nz,#1277        ; no, skip ahead
    DB $3A,$D0,$4D ; $1250 | reference: ld      a,(#4dd0)	; yes, load A with current number of killed ghosts
    DB $06,$27 ; $1253 | reference: ld      b,#27		; B := #27
    DB $80 ; $1255 | reference: add     a,b		; add together to choose correct sprite (200, 400, 800 or 1600)
    DB $47 ; $1256 | reference: ld      b,a		; store result into B
    CALL $BE7D ; upright award/death art; preserve cabinet orientation.
    DS 5,$00
    DB $28,$04 ; $125F | reference: jr      z,#1265         ; no, skip next 2 steps
    DB $CB,$F0 ; $1261 | reference: set     6,b		; set bit 6 of B
    DB $CB,$F8 ; $1263 | reference: set     7,b		; set bit 7 of B
    DB $70 ; $1265 | reference: ld      (hl),b		; store B into ghost sprite score
    DB $23 ; $1266 | reference: inc     hl		; HL now has ghost sprite color
    DB $36,$18 ; $1267 | reference: ld      (hl),#18	; store color #18
    DB $3E,$00 ; $1269 | reference: ld      a,#00		; A := #00
    DB $32,$0B,$4C ; $126B | reference: ld      (#4c0b),a	; store into pacman sprite color
    DB $F7 ; $126E | reference: rst     #30		; set timed task to increase killed ghost animation state when a ghost is eaten
    DB $4A ; $126F | reference: 03 00				; task timer=#4A, task=3, param=0.
    DB $03,$00 ; $1270
    DB $21,$D1,$4D ; $1272 | reference: ld      hl,#4dd1	; load HL with killed ghost animation state
    DB $34 ; $1275 | reference: inc     (hl)		; increase to next type
    DB $C9 ; $1276 | reference: ret     		; return
    DB $36,$20,$3E,$09,$32,$0B,$4C,$3A,$A4,$4D,$32,$AB,$4D,$AF,$32,$A4 ; $1277
    DB $4D,$32,$D1,$4D,$21,$AC,$4E,$CB,$F6,$C9,$3A,$A5,$4D,$E7,$0C,$00 ; $1287
    DB $B7,$12,$B7,$12,$B7,$12,$B7,$12,$CB,$12,$F9,$12,$06,$13,$0E,$13 ; $1297
    DB $16,$13,$1E,$13,$26,$13,$2E,$13,$36,$13,$3E,$13,$46,$13,$53,$13 ; $12A7
    DB $2A,$C5,$4D ; $12B7 | reference: ld      hl,(#4dc5)	; load HL with counter started after pacman killed
    DB $23 ; $12BA | reference: inc     hl		; increase counter
    DB $22,$C5,$4D ; $12BB | reference: ld      (#4dc5),hl	; store counter
    DB $11,$78,$00 ; $12BE | reference: ld      de,#0078	; load DE with counter timer result
    DB $A7 ; $12C1 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $12C2 | reference: sbc     hl,de		; is the counter == #78 ?
    DB $C0 ; $12C4 | reference: ret     nz		; no, return
    DB $3E,$05 ; $12C5 | reference: ld      a,#05		; yes, A := #05
    DB $32,$A5,$4D ; $12C7 | reference: ld      (#4da5),a	; store into pacman dead animation state (0 if not dead)
    DB $C9 ; $12CA | reference: ret     		; return (to #101A)
    DB $21,$00,$00 ; $12CB | reference: ld      hl,#0000	; HL := #0000
    DB $CD,$7E,$26 ; $12CE | reference: call    #267e		; clears #4d00 through #4d07
    DB $3E,$34 ; $12D1 | reference: ld      a,#34		; A := #34
    DB $11,$B4,$00 ; $12D3 | reference: ld      de,#00b4	; DE := #00B4
    DB $4F ; $12D6 | reference: ld      c,a		; Copy A into C
    CALL $BE7D ; upright award/death art; preserve cabinet orientation.
    DS 5,$00
    DB $28,$04 ; $12DF | reference: jr      z,#12e5         ; no, skip ahead
    DB $3E,$C0 ; $12E1 | reference: ld      a,#c0		; yes, A := #C0
    DB $B1 ; $12E3 | reference: or      c		; OR with C which has mspac sprite # in it
    DB $4F ; $12E4 | reference: ld      c,a		; store result into C
    DB $79 ; $12E5 | reference: ld      a,c		; A := C
    DB $32,$0A,$4C ; $12E6 | reference: ld      (#4c0a),a	; store into mspac sprite number
    DB $2A,$C5,$4D ; $12E9 | reference: ld      hl,(#4dc5)	; load HL with counter started after pacman killed
    DB $23 ; $12EC | reference: inc     hl		; increase counter
    DB $22,$C5,$4D ; $12ED | reference: ld      (#4dc5),hl	; store counter
    DB $A7 ; $12F0 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $12F1 | reference: sbc     hl,de		; is the counter == DE ?
    DB $C0 ; $12F3 | reference: ret     nz		; no, return
    DB $21,$A5,$4D ; $12F4 | reference: ld      hl,#4da5	; yes, load HL with pacman dead animation state
    DB $34 ; $12F7 | reference: inc     (hl)		; increase pacman dead animation state
    DB $C9 ; $12F8 | reference: ret     		; return
    DB $21,$BC,$4E,$CB,$E6 ; $12F9
    DB $3E,$35 ; $12FE | reference: ld      a,#35		; mspac sprite := #35  Frame 1
    DB $11,$C3,$00 ; $1300 | reference: ld      de,#00c3	; timer := #C3
    DB $C3,$D6,$12 ; $1303 | reference: jp      #12d6		; animate dead mspac
    DB $3E,$36 ; $1306 | reference: ld      a,#36		; mspac sprite := #36  Frame 2
    DB $11,$D2,$00 ; $1308 | reference: ld      de,#00d2	; timer := #D2
    DB $C3,$D6,$12 ; $130B | reference: jp      #12d6		; animate dead mspac
    DB $3E,$37 ; $130E | reference: ld      a,#37		; mspac sprite := #37  Frame 3
    DB $11,$E1,$00 ; $1310 | reference: ld      de,#00e1	; timer := #E1
    DB $C3,$D6,$12 ; $1313 | reference: jp      #12d6		; animate dead mspac
    LD A,$34 ; $1316: native death art; free alias38 for bonus/closed eyes.
    DB $11,$F0,$00 ; $1318 | reference: ld      de,#00f0	; timer := #F0
    DB $C3,$D6,$12 ; $131B | reference: jp      #12d6		; animate dead mspac
    LD A,$35 ; $131E: native death art; free alias39 for bonus/closed eyes.
    DB $11,$FF,$00 ; $1320 | reference: ld      de,#00ff	; timer := #FF
    DB $C3,$D6,$12 ; $1323 | reference: jp      #12d6		; animate dead mspac
    LD A,$36 ; $1326: native death art; free alias3A for bonus/closed eyes.
    DB $11,$0E,$01 ; $1328 | reference: ld      de,#010e	; timer := #10E
    DB $C3,$D6,$12 ; $132B | reference: jp      #12d6		; animate dead mspac
    DB $3E,$3B ; $132E | reference: ld      a,#3b		; mspac sprite := #3B  Frame 7
    DB $11,$1D,$01 ; $1330 | reference: ld      de,#011d	; timer := #11D
    DB $C3,$D6,$12 ; $1333 | reference: jp      #12d6		; animate dead mspac
    DB $3E,$3C ; $1336 | reference: ld      a,#3c		; mspac sprite := #3C  Frame 8
    DB $11,$2C,$01 ; $1338 | reference: ld      de,#012c	; timer := #12C
    DB $C3,$D6,$12 ; $133B | reference: jp      #12d6		; animate dead mspac
    DB $3E,$3D ; $133E | reference: ld      a,#3d		; mspac sprite := #3D  Frame 9
    DB $11,$3B,$01 ; $1340 | reference: ld      de,#013b	; timer := #13B
    DB $C3,$D6,$12 ; $1343 | reference: jp      #12d6		; animate dead mspac
    DB $21,$BC,$4E,$36,$20 ; $1346
    LD A,$36 ; $134B: native death art; free alias3E for bonus/closed eyes.
    DB $11,$59,$01 ; $134D | reference: ld      de,#0159	; timer := #159
    DB $C3,$D6,$12 ; $1350 | reference: jp      #12d6		; animate dead mspac
    DB $3E,$3F ; $1353 | reference: ld      a,#3f		; A := #3F
    DB $32,$0A,$4C ; $1355 | reference: ld      (#4c0a),a	; store into mspac sprite number
    DB $2A,$C5,$4D ; $1358 | reference: ld      hl,(#4dc5)	; load HL with counter started after pacman killed
    DB $23 ; $135B | reference: inc     hl		; increase timer
    DB $22,$C5,$4D ; $135C | reference: ld      (#4dc5),hl	; store timer
    DB $11,$B8,$01 ; $135F | reference: ld      de,#01b8	; load timer check with #01B8
    DB $A7 ; $1362 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $1363 | reference: sbc     hl,de		; is timer == #01B8 ?
    DB $C0 ; $1365 | reference: ret     nz		; no, return
    DB $21,$14,$4E ; $1366 | reference: ld      hl,#4e14	; load HL with number of lives left
    DB $35 ; $1369 | reference: dec     (hl)		; subtract 1
    DB $21,$15,$4E ; $136A | reference: ld      hl,#4e15	; load HL with number of lives on screen
    DB $35 ; $136D | reference: dec     (hl)		; subtract 1
    DB $CD,$75,$26 ; $136E | reference: call    #2675		; clears all ghosts
    DB $21,$04,$4E ; $1371 | reference: ld      hl,#4e04	; load HL with game state.
    DB $34 ; $1374 | reference: inc     (hl)		; increase game state
    DB $C9 ; $1375 | reference: ret     		; return
    DB $3A,$A6,$4D ; $1376 | reference: ld      a,(#4da6)	; load A with power pill effect (1=active, 0=no effect)
    DB $A7 ; $1379 | reference: and     a		; is a power pill active ?
    DB $C8 ; $137A | reference: ret     z		; no, return
    DB $DD,$21,$A7,$4D ; $137B | reference: ld      ix,#4da7	; yes, load IX with ghost blue flag starting address
    DB $DD,$7E,$00 ; $137F | reference: ld      a,(ix+#00)	; load A with red ghost blue flag
    DB $DD,$B6,$01 ; $1382 | reference: or      (ix+#01)	; OR with pink ghost blue flag
    DB $DD,$B6,$02 ; $1385 | reference: or      (ix+#02)	; OR with blue ghost (inky) blue flag
    DB $DD,$B6,$03 ; $1388 | reference: or      (ix+#03)	; OR with oragne ghost blue flag
    DB $CA,$98,$13 ; $138B | reference: jp      z,#1398		; if all ghosts are not blue, then skip ahead and reset power pill effect
    DB $2A,$CB,$4D ; $138E | reference: ld      hl,(#4dcb)	; else load HL with blue ghost counter
    DB $2B ; $1391 | reference: dec     hl		; count down
    DB $22,$CB,$4D ; $1392 | reference: ld      (#4dcb),hl	; store result
    DB $7C ; $1395 | reference: ld      a,h		; load A with counter high byte
    DB $B5 ; $1396 | reference: or      l		; or with counter low byte.  are both counters at #00 ?
    DB $C0 ; $1397 | reference: ret     nz		; no, return
    DB $21,$0B,$4C ; $1398 | reference: ld      hl,#4c0b	; load HL with pacman color entry
    DB $36,$09 ; $139B | reference: ld      (hl),#09	; store #09 into pacman color entry
    DB $3A,$AC,$4D ; $139D | reference: ld      a,(#4dac)	; load A with red ghost state
    DB $A7 ; $13A0 | reference: and     a		; is red ghost alive ?
    DB $C2,$A7,$13 ; $13A1 | reference: jp      nz,#13a7	; yes, skip next step
    DB $32,$A7,$4D ; $13A4 | reference: ld      (#4da7),a	; clear red ghost blue state
    DB $3A,$AD,$4D ; $13A7 | reference: ld      a,(#4dad)	; load A with pink ghost state
    DB $A7 ; $13AA | reference: and     a		; is pink ghost alive ?
    DB $C2,$B1,$13 ; $13AB | reference: jp      nz,#13b1	; yes, skip next step
    DB $32,$A8,$4D ; $13AE | reference: ld      (#4da8),a	; clear pink ghost blue state
    DB $3A,$AE,$4D ; $13B1 | reference: ld      a,(#4dae)	; load A with blue ghost (inky) state
    DB $A7 ; $13B4 | reference: and     a		; is inky alive ?
    DB $C2,$BB,$13 ; $13B5 | reference: jp      nz,#13bb	; yes, skip next step
    DB $32,$A9,$4D ; $13B8 | reference: ld      (#4da9),a	; clear inky blue state
    DB $3A,$AF,$4D ; $13BB | reference: ld      a,(#4daf)	; load A with orange ghost state
    DB $A7 ; $13BE | reference: and     a		; is orange ghost alive ?
    DB $C2,$C5,$13 ; $13BF | reference: jp      nz,#13c5	; yes, skip next step
    DB $32,$AA,$4D,$AF,$32,$CB,$4D,$32,$CC,$4D,$32,$A6,$4D,$32,$C8,$4D ; $13C2
    DB $32,$D0,$4D,$21,$AC,$4E,$CB,$AE,$CB,$BE,$C9 ; $13D2
    DB $21,$9E,$4D ; $13DD | reference: ld      hl,#4d9e	; load HL with address related to number of pills eaten before last pacman move
    DB $3A,$0E,$4E ; $13E0 | reference: ld      a,(#4e0e)	; load A with # of pills eaten
    DB $BE ; $13E3 | reference: cp      (hl)		; are they equal ?
    DB $CA,$EE,$13 ; $13E4 | reference: jp      z,#13ee		; yes, skip ahead
    DB $21,$00,$00 ; $13E7 | reference: ld      hl,#0000	; else HL := #0000
    DB $22,$97,$4D ; $13EA | reference: ld      (#4d97),hl	; clear inactivity counter
    DB $C9 ; $13ED | reference: ret     		; return
    DB $2A,$97,$4D ; $13EE | reference: ld      hl,(#4d97)	; load HL with inactivity counter
    DB $23 ; $13F1 | reference: inc     hl		; increment
    DB $22,$97,$4D ; $13F2 | reference: ld      (#4d97),hl	; store
    DB $ED,$5B,$95,$4D ; $13F5 | reference: ld      de,(#4d95)	; load DE with number of units before ghost leaves home (no change w/ pills)
    DB $A7 ; $13F9 | reference: and     a		; clear carry flag
    DB $ED,$52 ; $13FA | reference: sbc     hl,de		; subtract.  are they equal ?
    DB $C0 ; $13FC | reference: ret     nz		; no, return
    DB $21,$00,$00 ; $13FD | reference: ld      hl,#0000	; else HL := #0000
    DB $22,$97,$4D ; $1400 | reference: ld      (#4d97),hl	; clear inactivity counter
    DB $3A,$A1,$4D ; $1403 | reference: ld      a,(#4da1)	; load A with pink ghost substate
    DB $A7 ; $1406 | reference: and     a		; is pink ghost in the ghost house ?
    DB $F5 ; $1407 | reference: push    af		; save AF
    DB $CC,$86,$20 ; $1408 | reference: call    z,#2086		; yes, then call this sub which will release the pink ghost
    DB $F1 ; $140B | reference: pop     af		; restore AF
    DB $C8 ; $140C | reference: ret     z		; yes, then return
    DB $3A,$A2,$4D ; $140D | reference: ld      a,(#4da2)	; else load A with blue (inky) ghost state
    DB $A7 ; $1410 | reference: and     a		; is inky in the ghost house ?
    DB $F5 ; $1411 | reference: push    af		; save AF
    DB $CC,$A9,$20 ; $1412 | reference: call    z,#20a9		; yes, then call this sub which will release Inky
    DB $F1 ; $1415 | reference: pop     af		; restore AF
    DB $C8 ; $1416 | reference: ret     z		; yes, then return
    DB $3A,$A3,$4D ; $1417 | reference: ld      a,(#4da3)	; else load A with orange ghost state
    DB $A7 ; $141A | reference: and     a		; is orange ghost in the ghost house?
    DB $CC,$D1,$20 ; $141B | reference: call    z,#20d1		; yes, then call this sub which will release orange ghost
    DB $C9 ; $141E | reference: ret     		; return
    CALL $1FEE ; cabinet orientation XOR playfield phase, preserving BC.
    DS 5,$00
    DB $C8 ; $1427 | reference: ret     z		; no, return
    DB $47 ; $1428 | reference: ld      b,a		; B := #01
    DB $DD,$21,$00,$4C ; $1429 | reference: ld      ix,#4c00	; load IX with start of sprite address
    DB $1E,$08 ; $142D | reference: ld      e,#08		; E := #08
    DB $0E,$08 ; $142F | reference: ld      c,#08		; C := #08
    DB $16,$07 ; $1431 | reference: ld      d,#07		; D := #07
    DB $3A,$00,$4D ; $1433 | reference: ld      a,(#4d00)	; load A with red ghost Y position
    DB $83 ; $1436 | reference: add     a,e		; add #08
    DB $DD,$77,$13 ; $1437 | reference: ld      (ix+#13),a	; store into #4C13 (?)
    DB $3A,$01,$4D ; $143A | reference: ld      a,(#4d01)	; load A with red ghost X position
    DB $2F ; $143D | reference: cpl     		; invert
    DB $82 ; $143E | reference: add     a,d		; add #07
    DB $DD,$77,$12 ; $143F | reference: ld      (ix+#12),a	; store into #4C12 (?)
    DB $3A,$02,$4D ; $1442 | reference: ld      a,(#4d02)	; load A with pink ghost Y position
    DB $83 ; $1445 | reference: add     a,e		; add #08
    DB $DD,$77,$15 ; $1446 | reference: ld      (ix+#15),a	; store into #4C15 (?)
    DB $3A,$03,$4D ; $1449 | reference: ld      a,(#4d03)	; load A with pink ghost X position
    DB $2F ; $144C | reference: cpl     		; invert
    DB $82 ; $144D | reference: add     a,d		; add #07
    DB $DD,$77,$14 ; $144E | reference: ld      (ix+#14),a	; store into #4C14 (?)
    DB $3A,$04,$4D ; $1451 | reference: ld      a,(#4d04)	; load A with inky Y position
    DB $83 ; $1454 | reference: add     a,e		; add #08
    DB $DD,$77,$17 ; $1455 | reference: ld      (ix+#17),a	; store into #4C17 (?)
    DB $3A,$05,$4D ; $1458 | reference: ld      a,(#4d05)	; load A with inky X position
    DB $2F ; $145B | reference: cpl     		; invert
    DB $81 ; $145C | reference: add     a,c		; add #08
    DB $DD,$77,$16 ; $145D | reference: ld      (ix+#16),a	; store into #4C16 (?)
    DB $3A,$06,$4D ; $1460 | reference: ld      a,(#4d06)	; load A with orange ghost Y position
    DB $83 ; $1463 | reference: add     a,e		; add #08
    DB $DD,$77,$19 ; $1464 | reference: ld      (ix+#19),a	; store into #4C19 (?)
    DB $3A,$07,$4D ; $1467 | reference: ld      a,(#4d07)	; load A with orange ghost X position
    DB $2F ; $146A | reference: cpl     		; invert
    DB $81 ; $146B | reference: add     a,c		; add #08
    DB $DD,$77,$18 ; $146C | reference: ld      (ix+#18),a	; store into #4C18 (?)
    DB $3A,$08,$4D ; $146F | reference: ld      a,(#4d08)	; load A with pacman Y position
    DB $83 ; $1472 | reference: add     a,e		; add #08
    DB $DD,$77,$1B ; $1473 | reference: ld      (ix+#1b),a	; store into #4C1B (?)
    DB $3A,$09,$4D ; $1476 | reference: ld      a,(#4d09)	; load A with pacman X position
    DB $2F ; $1479 | reference: cpl     		; invert
    DB $81 ; $147A | reference: add     a,c		; add #08
    DB $DD,$77,$1A ; $147B | reference: ld      (ix+#1a),a	; store into #4C1A (?)
    DB $3A,$D2,$4D ; $147E | reference: ld      a,(#4dd2)	; load A with fruit Y position
    DB $83 ; $1481 | reference: add     a,e		; add #08
    DB $DD,$77,$1D ; $1482 | reference: ld      (ix+#1d),a	; store into #4C1D (?)
    DB $3A,$D3,$4D ; $1485 | reference: ld      a,(#4dd3)	; load A with fruit X position
    DB $2F ; $1488 | reference: cpl     		; invert
    DB $81 ; $1489 | reference: add     a,c		; add #08
    DB $DD,$77,$1C ; $148A | reference: ld      (ix+#1c),a	; store into #4C1C (?)
    DB $C3,$FE,$14 ; $148D | reference: jp      #14fe		; jump ahead
    CALL $1FEE ; cabinet orientation XOR playfield phase, preserving BC.
    DS 5,$00
    DB $C0 ; $1498 | reference: ret     nz		; yes, return
    DB $47 ; $1499 | reference: ld      b,a		; B := #00
    DB $1E,$09 ; $149A | reference: ld      e,#09		; E := #09
    DB $0E,$07 ; $149C | reference: ld      c,#07		; C := #07
    DB $16,$06 ; $149E | reference: ld      d,#06		; D := #06
    DB $DD,$21,$00,$4C ; $14A0 | reference: ld      ix,#4c00	; load IX with starting address of sprite values
    DB $3A,$00,$4D ; $14A4 | reference: ld      a,(#4d00)	; load A with red ghost Y position
    DB $2F ; $14A7 | reference: cpl			; invert A
    DB $83 ; $14A8 | reference: add     a,e		; Add #09
    DB $DD,$77,$13 ; $14A9 | reference: ld      (ix+#13),a	; store into #4C13 (?)
    DB $3A,$01,$4D ; $14AC | reference: ld      a,(#4d01)	; load A with red ghost X position
    DB $82 ; $14AF | reference: add     a,d		; add #06
    DB $DD,$77,$12 ; $14B0 | reference: ld      (ix+#12),a	; store into #4C12 (?)
    DB $3A,$02,$4D ; $14B3 | reference: ld      a,(#4d02)	; load A with pink ghost Y position
    DB $2F ; $14B6 | reference: cpl     		; invert
    DB $83 ; $14B7 | reference: add     a,e		; add #09
    DB $DD,$77,$15 ; $14B8 | reference: ld      (ix+#15),a	; store into #4C15 (?)
    DB $3A,$03,$4D ; $14BB | reference: ld      a,(#4d03)	; load A with pink ghost X position
    DB $82 ; $14BE | reference: add     a,d		; add #06
    DB $DD,$77,$14 ; $14BF | reference: ld      (ix+#14),a	; store into #4C14 (?)
    DB $3A,$04,$4D ; $14C2 | reference: ld      a,(#4d04)	; load A with inky Y position
    DB $2F ; $14C5 | reference: cpl     		; invert
    DB $83 ; $14C6 | reference: add     a,e		; add #06
    DB $DD,$77,$17 ; $14C7 | reference: ld      (ix+#17),a	; store into #4C17 (?)
    DB $3A,$05,$4D ; $14CA | reference: ld      a,(#4d05)	; load A with inky X position
    DB $81 ; $14CD | reference: add     a,c		; add #07
    DB $DD,$77,$16 ; $14CE | reference: ld      (ix+#16),a	; store into #4C16 (?)
    DB $3A,$06,$4D ; $14D1 | reference: ld      a,(#4d06)	; load A with orange ghost Y position
    DB $2F ; $14D4 | reference: cpl     		; invert
    DB $83 ; $14D5 | reference: add     a,e		; add #09
    DB $DD,$77,$19 ; $14D6 | reference: ld      (ix+#19),a	; store into #4C19 (?)
    DB $3A,$07,$4D ; $14D9 | reference: ld      a,(#4d07)	; load A with orange ghost X position
    DB $81 ; $14DC | reference: add     a,c		; add #07
    DB $DD,$77,$18 ; $14DD | reference: ld      (ix+#18),a	; store into #4C18 (?)
    DB $3A,$08,$4D ; $14E0 | reference: ld      a,(#4d08)	; load A with pacman Y position
    DB $2F ; $14E3 | reference: cpl     		; invert
    DB $83 ; $14E4 | reference: add     a,e		; add #09
    DB $DD,$77,$1B ; $14E5 | reference: ld      (ix+#1b),a	; store into #4C1B (?)
    DB $3A,$09,$4D ; $14E8 | reference: ld      a,(#4d09)	; load A with pacman X position
    DB $81 ; $14EB | reference: add     a,c		; add #07
    DB $DD,$77,$1A ; $14EC | reference: ld      (ix+#1a),a	; store into #4C1A (?)
    DB $3A,$D2,$4D ; $14EF | reference: ld      a,(#4dd2)	; load A with fruit Y position
    DB $2F ; $14F2 | reference: cpl     		; invert
    DB $83 ; $14F3 | reference: add     a,e		; add #09
    DB $DD,$77,$1D ; $14F4 | reference: ld      (ix+#1d),a	; store into #4C1D (?)
    DB $3A,$D3,$4D ; $14F7 | reference: ld      a,(#4dd3)	; load A with fruit X position
    DB $81 ; $14FA | reference: add     a,c		; add #07
    DB $DD,$77,$1C ; $14FB | reference: ld      (ix+#1c),a	; store into #4C1C (?)
    JP $BE7A ; finalize centered positions and separate upright art orientation.
    DB $A7 ; $1501 | reference: and     a		; is pacman dead ?
    DB $C2,$4B,$15 ; $1502 | reference: jp      nz,#154b	; yes, jump ahead
    DB $3A,$A4,$4D ; $1505 | reference: ld      a,(#4da4)	; no, load A with # of ghost killed but no collision for yet
    DB $A7 ; $1508 | reference: and     a		; are we currently eating a ghost ?
    DB $C2,$B4,$15 ; $1509 | reference: jp      nz,#15b4	; yes, jump ahead
    DB $21,$1C,$15 ; $150C | reference: ld      hl,#151c	; no, load HL with return address
    DB $E5 ; $150F | reference: push    hl		; push return address to stack so RET comes back to #151C
    CALL $BE80 ; choose screen-relative Ms. Pac-Man facing.
    DB $E7,$8C,$16,$B1,$16,$D6,$16,$F7,$16,$78,$A7 ; $1513
    DB $28,$2B ; $151E | reference: jr      z,#154b         ; no, skip ahead
    DB $0E,$C0 ; $1520 | reference: ld      c,#c0		; yes, C := #C0
    DB $3A,$0A,$4C ; $1522 | reference: ld      a,(#4c0a)	; load A with mspac sprite number
    DB $57 ; $1525 | reference: ld      d,a		; copy into D
    DB $A1 ; $1526 | reference: and     c		; apply mask of #1100 0000 = #C0
    DB $20,$05 ; $1527 | reference: jr      nz,#152e        ; not zero, skip ahead
    DB $7A ; $1529 | reference: ld      a,d		; zero, load A with original value
    DB $B1 ; $152A | reference: or      c		; turn on bits 7 and 6
    DB $C3,$48,$15 ; $152B | reference: jp      #1548		; skip ahead
    CALL $BE80 ; same facing for the original cabinet artwork correction.
    DB $FE,$02 ; $1531 | reference: cp      #02		; pacman facing left ?
    DB $20,$09 ; $1533 | reference: jr      nz,#153e        ; no, skip ahead
    DB $CB,$7A ; $1535 | reference: bit     7,d		; yes, turn on bit 7 of D
    DB $28,$12 ; $1537 | reference: jr      z,#154b         ; if zero, skip ahead
    DB $7A ; $1539 | reference: ld      a,d		; else A := D
    DB $A9 ; $153A | reference: xor     c		; flip bits 6 and 7
    DB $C3,$48,$15 ; $153B | reference: jp      #1548		; skip ahead
    DB $FE,$03 ; $153E | reference: cp      #03		; pacman facing up ?
    DB $20,$09 ; $1540 | reference: jr      nz,#154b        ; no, skip ahead
    DB $CB,$72 ; $1542 | reference: bit     6,d		; yes, turn on bit 6 of D
    DB $28,$05 ; $1544 | reference: jr      z,#154b         ; if zero, skip ahead
    DB $7A ; $1546 | reference: ld      a,d		; else A := D
    DB $A9 ; $1547 | reference: xor     c		; flip bits 6 and 7
    DB $32,$0A,$4C ; $1548 | reference: ld      (#4c0a),a	; store result into mspac sprite number
    DB $21,$C0,$4D ; $154B | reference: ld      hl,#4dc0	; load HL with counter that changes from 0 to 1 and back every 8 frames; used for ghost animations
    DB $56 ; $154E | reference: ld      d,(hl)		; load D with the counter
    DB $3E,$1C ; $154F | reference: ld      a,#1c		; A := #1C
    DB $82 ; $1551 | reference: add     a,d		; add to counter
    DB $DD,$77,$02 ; $1552 | reference: ld      (ix+#02),a	; store into red ghost sprite
    DB $DD,$77,$04 ; $1555 | reference: ld      (ix+#04),a	; store into pink ghost sprite
    DB $DD,$77,$06 ; $1558 | reference: ld      (ix+#06),a	; store into inky sprite
    DB $DD,$77,$08 ; $155B | reference: ld      (ix+#08),a	; store into orange ghost sprite
    DB $0E,$20 ; $155E | reference: ld      c,#20		; C := #20
    DB $3A,$AC,$4D ; $1560 | reference: ld      a,(#4dac)	; load A with red ghost state
    DB $A7 ; $1563 | reference: and     a		; is red ghost alive ?
    DB $20,$06 ; $1564 | reference: jr      nz,#156c        ; no, skip next 3 steps
    DB $3A,$A7,$4D ; $1566 | reference: ld      a,(#4da7)	; yes, load A with red ghost blue flag (0=not blue)
    DB $A7 ; $1569 | reference: and     a		; is red ghost blue (edible) ?
    DB $20,$09 ; $156A | reference: jr      nz,#1575        ; yes, skip ahead and check next ghost
    DB $3A,$2C,$4D ; $156C | reference: ld      a,(#4d2c)	; no, load A with red ghost orientation
    CALL $BE83 ; upright ghost body with screen-relative eyes.
    DB $DD,$77,$02 ; $1572 | reference: ld      (ix+#02),a	; store into red ghost sprite
    DB $3A,$AD,$4D ; $1575 | reference: ld      a,(#4dad)	; load A with pink ghost state
    DB $A7 ; $1578 | reference: and     a		; is pink ghost alive ?
    DB $20,$06 ; $1579 | reference: jr      nz,#1581        ; no, skip next 3 steps
    DB $3A,$A8,$4D ; $157B | reference: ld      a,(#4da8)	; load A with pink ghost blue flag
    DB $A7 ; $157E | reference: and     a		; is pink ghost blue (edible) ?
    DB $20,$09 ; $157F | reference: jr      nz,#158a        ; yes, skip ahead and check next ghost
    DB $3A,$2D,$4D ; $1581 | reference: ld      a,(#4d2d)	; no, load A with pink ghost orientation
    CALL $BE83 ; upright ghost body with screen-relative eyes.
    DB $DD,$77,$04 ; $1587 | reference: ld      (ix+#04),a	; store into pink ghost sprite
    DB $3A,$AE,$4D ; $158A | reference: ld      a,(#4dae)	; load A with inky state
    DB $A7 ; $158D | reference: and     a		; is inky alive ?
    DB $20,$06 ; $158E | reference: jr      nz,#1596        ; no, skip next 3 steps
    DB $3A,$A9,$4D ; $1590 | reference: ld      a,(#4da9)	; load A with inky blue flag
    DB $A7 ; $1593 | reference: and     a		; is inky edible ?
    DB $20,$09 ; $1594 | reference: jr      nz,#159f        ; yes, skip ahead and check next ghost
    DB $3A,$2E,$4D ; $1596 | reference: ld      a,(#4d2e)	; no, load A with inky orientation
    CALL $BE83 ; upright ghost body with screen-relative eyes.
    DB $DD,$77,$06 ; $159C | reference: ld      (ix+#06),a	; store into inky sprite
    DB $3A,$AF,$4D ; $159F | reference: ld      a,(#4daf)	; load A with orange ghost state
    DB $A7 ; $15A2 | reference: and     a		; is orange ghost alive ?
    DB $20,$06 ; $15A3 | reference: jr      nz,#15ab        ; no, skip next 3 steps
    DB $3A,$AA,$4D ; $15A5 | reference: ld      a,(#4daa)	; load A with orange ghost blue flag
    DB $A7 ; $15A8 | reference: and     a		; is orange ghost blue (edible) ?
    DB $20,$09 ; $15A9 | reference: jr      nz,#15b4        ; yes, skip ahead
    DB $3A,$2F,$4D ; $15AB | reference: ld      a,(#4d2f)	; load A with orange ghost orienation
    CALL $BE83 ; upright ghost body with screen-relative eyes.
    DB $DD,$77,$08 ; $15B1 | reference: ld      (ix+#08),a	; store into orange ghost sprite
    CALL GHOST_BLINK_RENDER     ; renderer-only replacement for three inactive Pac-Man overrides.
    DS 6,$00                   ; original continuation15BD/cabinet art remains exact.
    DB $78 ; $15BD | reference: ld      a,b		; A := B
    DB $A7 ; $15BE | reference: and     a		; is this player 2 and cocktail mode ?
    DB $C8 ; $15BF | reference: ret     z		; no, return
    DB $0E,$C0 ; $15C0 | reference: ld      c,#c0		; C := #C0 (binary 1100 0000)
    DB $3A,$02,$4C ; $15C2 | reference: ld      a,(#4c02)	; load A with red ghost sprite
    DB $B1 ; $15C5 | reference: or      c		; make upside down
    DB $32,$02,$4C ; $15C6 | reference: ld      (#4c02),a	; store
    DB $3A,$04,$4C ; $15C9 | reference: ld      a,(#4c04)	; load A with pink ghost sprite
    DB $B1 ; $15CC | reference: or      c		; make upside down
    DB $32,$04,$4C ; $15CD | reference: ld      (#4c04),a	; store
    DB $3A,$06,$4C ; $15D0 | reference: ld      a,(#4c06)	; load A with inky sprite
    DB $B1 ; $15D3 | reference: or      c		; make upside down
    DB $32,$06,$4C ; $15D4 | reference: ld      (#4c06),a	; store
    DB $3A,$08,$4C ; $15D7 | reference: ld      a,(#4c08)	; load A with orange ghost sprite
    DB $B1 ; $15DA | reference: or      c		; make upside down
    DB $32,$08,$4C ; $15DB | reference: ld      (#4c08),a	; store
    DB $3A,$0C,$4C ; $15DE | reference: ld      a,(#4c0c)	; load A with pacman sprite
    DB $B1 ; $15E1 | reference: or      c		; make upside down
    DB $32,$0C,$4C ; $15E2 | reference: ld      (#4c0c),a	; store
    DB $C9 ; $15E5 | reference: ret     		; return
    ASSERT $ == $15E6
; Canonical Ms.Pac-Man leaves Pac-Man-only4E06/07/08 counters zero, so their
; old15E6/162D/1652 bodies never affect this game.15B4 was their only caller.
; Publish only ghost artwork; scheduler0E36, direction/state/colors are read-only.
GHOST_BLINK_RENDER:
    PUSH AF
    PUSH BC
    PUSH DE
    PUSH HL
    PUSH IX
    LD A,($4E00)
    CP $03
    JP NZ,GHOST_BLINK_DONE
    LD A,($4E04)
    CP $03
    JP NZ,GHOST_BLINK_DONE
    JP GHOST_BLINK_WINDOW      ; jump BEFORE the decoder-disable operand/fetch gap.
    DS $1600-$,$00
    DB $0A,$FE,$04,$38,$04,$16,$10,$18 ; original trap1600-1607, never executed.
    ASSERT $ == $1608
GHOST_BLINK_WINDOW:
    LD A,($4DA4)              ; freeze/death/energizer all suppress telegraph.
    LD HL,$4DA5
    OR (HL)
    INC HL
    OR (HL)
    JR NZ,GHOST_BLINK_DONE
    LD A,($4DC1)
    CP $07
    JR NC,GHOST_BLINK_DONE
    ADD A,A
    LD E,A
    LD D,$00
    LD HL,$4D86
    ADD HL,DE
    LD E,(HL)
    INC HL
    LD D,(HL)
    EX DE,HL                  ; HL=actual next absolute reversal threshold.
    LD DE,($4DC2)
    OR A
    SBC HL,DE
    JR C,GHOST_BLINK_DONE      ; elapsed threshold; do not predict modulo wrap.
    LD A,H
    OR A
    JR NZ,GHOST_BLINK_DONE
    DEC L                     ; H=0; remaining0 wraps toFF and fails range below.
    LD A,$5F
    SUB L                     ; A=96-remaining; carry excludes remaining0 or>96.
    JR C,GHOST_BLINK_DONE      ; 96 ticks: same duration as three normal cycles.
    CP $40
    JR C,GHOST_BLINK_PHASE     ; first64 ticks: two16-closed/16-open cycles.
    ADD A,A                   ; final32 ticks: two8-closed/8-open cycles.
GHOST_BLINK_PHASE:
    AND $10
    JR NZ,GHOST_BLINK_DONE     ; closed spans96..81,64..49,32..25,16..9.
    LD A,($4DC0)
    ADD A,$39                 ; retain original two-phase foot animation.
    LD C,A
    LD B,$04
    LD IX,$4DA0
    LD HL,$4C02
GHOST_BLINK_EACH:
    LD A,(IX+$00)
    DEC A
    JR NZ,GHOST_BLINK_NEXT     ; only state1, roaming outside the house.
    LD A,(IX+$07)
    OR (IX+$0C)
    JR NZ,GHOST_BLINK_NEXT     ; preserve each blue ghost/returning pair of eyes.
    LD (HL),C
GHOST_BLINK_NEXT:
    INC IX
    INC HL
    INC HL
    DJNZ GHOST_BLINK_EACH
GHOST_BLINK_DONE:
    POP IX
    POP HL
    POP DE
    POP BC
    POP AF
    RET
    ASSERT $ <= $166D
    DS $166D-$,0
; Board setup only, entered by22FD after native history. Native task070E's
; final history call already clobbers AF/BC/DE/HL; IX/IY stay untouched.
HUD_SPEED_SELECT:
    JP $BE24 ; cached approximate8/13/18/21 pixels for+33/+50/+60/+70%; max70%.
    ASSERT $ == $1670
; Enabled U5 overlay2D62 routes music selection here. Only the final owner
; selects Chase index2 regardless of the board; all other music stays native.
ACT6_MUSIC_SELECT:
    LD A,($4FCE)
    OR A
    JP Z,$364E
    DEC B
    PUSH BC
    LD B,2
    RST $18
    POP BC
    JP $2D72
    ASSERT $ == $1680
    DS $1680-$,0
HUD_ENERGY_DRAW:
    LD HL,$400E ; second horizontal meter, upright(120,272)
    JP $21CA
    ASSERT $ <= $1687
    DS $1687-$,0
    DB $DD,$36,$0D,$1E ; $1687 | reference: ld      (ix+#0d),#1e
    DB $C9 ; $168B | reference: ret
    DB $3A,$09,$4D ; $168C
    DB $E6 ; $168F
    DB $E6 ; HSS generated physical pacman.6f+690; high-scores.asm.
    DB $60,$C2 ; HSS generated physical pacman.6f+691; high-scores.asm.
    DB $9E,$03 ; HSS generated physical pacman.6f+693; high-scores.asm.
    DB $CD,$CD,$05,$7E ; HSS generated physical pacman.6f+695; high-scores.asm.
    DB $2F ; HSS generated physical pacman.6f+699; high-scores.asm.
    DB $E6,$09 ; HSS generated physical pacman.6f+69A; high-scores.asm.
    DB $4F,$21 ; HSS generated physical pacman.6f+69C; high-scores.asm.
    DB $D8,$4F,$BE,$71 ; HSS generated physical pacman.6f+69E; high-scores.asm.
    DB $23 ; HSS generated physical pacman.6f+6A2; high-scores.asm.
    DB $06,$18 ; HSS generated physical pacman.6f+6A3; high-scores.asm.
    DB $20,$06 ; HSS generated physical pacman.6f+6A5; high-scores.asm.
    DB $35,$C2,$93,$05 ; HSS generated physical pacman.6f+6A7; high-scores.asm.
    DB $06 ; HSS generated physical pacman.6f+6AB; high-scores.asm.
    DB $06,$C3,$74,$04 ; HSS generated physical pacman.6f+6AC; high-scores.asm.
    DB $C9 ; $16B0 | reference: ret
    DB $3A,$08,$4D ; $16B1
    DB $E6 ; Disabled native overlay bytes retained from source-built predecessor.
    DB $07 ; Disabled native overlay bytes retained from source-built predecessor.
    DB $FE,$06 ; Disabled native overlay bytes retained from source-built predecessor.
    DB $3E,$60 ; HSS generated physical pacman.6f+6B8; high-scores.asm.
    DB $DD,$95,$CA,$80 ; HSS generated physical pacman.6f+6BA; high-scores.asm.
    DB $BC ; HSS generated physical pacman.6f+6BE; high-scores.asm.
    DB $4F,$06 ; HSS generated physical pacman.6f+6BF; high-scores.asm.
    DB $00,$21 ; HSS generated physical pacman.6f+6C1; high-scores.asm.
    DB $5F,$4C,$11,$66 ; HSS generated physical pacman.6f+6C3; high-scores.asm.
    DB $4C ; HSS generated physical pacman.6f+6C7; high-scores.asm.
    DB $ED,$B8 ; HSS generated physical pacman.6f+6C8; high-scores.asm.
    DB $C3,$80 ; HSS generated physical pacman.6f+6CA; high-scores.asm.
    DB $BC,$77,$CB,$D4 ; HSS generated physical pacman.6f+6CC; high-scores.asm.
    DB $73 ; HSS generated physical pacman.6f+6D0; high-scores.asm.
    DB $CB,$94,$C3,$C4 ; HSS generated physical pacman.6f+6D1; high-scores.asm.
    DB $B7 ; HSS generated physical pacman.6f+6D5; high-scores.asm.
    DB $3A,$09,$4D ; $16D6 | reference: ld      a,(#4d09)
    DB $E6,$07,$FE ; $16D9
    DB $06 ; Disabled native overlay bytes retained from source-built predecessor.
    DB $38,$08 ; Disabled native overlay bytes retained from source-built predecessor.
    DB $1E,$3A ; HSS generated physical pacman.6f+6DF; high-scores.asm.
    DB $01,$4F ; HSS generated physical pacman.6f+6E1; high-scores.asm.
    DB $3C,$CA,$C9 ; HSS generated physical pacman.6f+6E3; high-scores.asm.
    DB $3E ; HSS generated physical pacman.6f+6E6; high-scores.asm.
    DB $3C,$CA ; HSS generated physical pacman.6f+6E7; high-scores.asm.
    DB $EC,$37 ; HSS generated physical pacman.6f+6E9; high-scores.asm.
    DB $C3,$79 ; HSS generated physical pacman.6f+6EB; high-scores.asm.
    DB $04,$CD ; HSS generated physical pacman.6f+6ED; high-scores.asm.
    DB $00,$24 ; HSS generated physical pacman.6f+6EF; high-scores.asm.
    DB $21,$55 ; HSS generated physical pacman.6f+6F1; high-scores.asm.
    DB $3D,$C3 ; HSS generated physical pacman.6f+6F3; high-scores.asm.
    DB $62,$2C ; HSS generated physical pacman.6f+6F5; high-scores.asm.
    DB $3A,$08,$4D ; $16F7 | reference: ld      a,(#4d08)
    DB $E6,$07,$FE ; $16FA
    DB $06 ; Disabled native overlay bytes retained from source-built predecessor.
    DB $38,$05 ; Disabled native overlay bytes retained from source-built predecessor.
    DB $1E,$0F,$01,$46 ; HSS generated physical pacman.6f+700; high-scores.asm.
    DB $3A ; HSS generated physical pacman.6f+704; high-scores.asm.
    DB $3A,$6E ; HSS generated physical pacman.6f+705; high-scores.asm.
    DB $4E,$B7 ; HSS generated physical pacman.6f+707; high-scores.asm.
    DB $28,$0C ; HSS generated physical pacman.6f+709; high-scores.asm.
    DB $3A,$D0 ; HSS generated physical pacman.6f+70B; high-scores.asm.
    DB $4F,$FE,$1F ; HSS generated physical pacman.6f+70D; high-scores.asm.
    DB $9F ; HSS generated physical pacman.6f+710; high-scores.asm.
    DB $E6,$0F ; HSS generated physical pacman.6f+711; high-scores.asm.
    DB $5F,$01 ; HSS generated physical pacman.6f+713; high-scores.asm.
    DB $97,$BB ; HSS generated physical pacman.6f+715; high-scores.asm.
    DB $21,$59 ; HSS generated physical pacman.6f+717; high-scores.asm.
    DB $41,$C3 ; HSS generated physical pacman.6f+719; high-scores.asm.
    DB $60,$BB ; HSS generated physical pacman.6f+71B; high-scores.asm.
    DB $06,$04 ; $171D | reference: ld      b,#04		; B := #04
    DB $ED,$5B,$39,$4D ; $171F | reference: ld      de,(#4d39)	; load DE with pacman Y and X tile positions
    DB $3A,$AF,$4D ; $1723 | reference: ld      a,(#4daf)	; load A with orange ghost state
    DB $A7 ; $1726 | reference: and     a		; is orange ghost alive ?
    DB $20,$09 ; $1727 | reference: jr      nz,#1732        ; no, skip ahead for next ghost
    DB $2A,$37,$4D ; $1729 | reference: ld      hl,(#4d37)	; else load HL with orange ghost Y and X tile positions
    DB $A7 ; $172C | reference: and     a		; clear the carry flag
    DB $ED,$52 ; $172D | reference: sbc     hl,de		; is pacman colliding with orange ghost?
    DB $CA,$63,$17 ; $172F | reference: jp      z,#1763		; yes, jump ahead and continue checks
    DB $05 ; $1732 | reference: dec     b		; B := #03
    DB $3A,$AE,$4D ; $1733 | reference: ld      a,(#4dae)	; load A with blue ghost (inky) state
    DB $A7 ; $1736 | reference: and     a		; is inky alive ?
    DB $20,$09 ; $1737 | reference: jr      nz,#1742        ; no, skip ahead for next ghost
    DB $2A,$35,$4D ; $1739 | reference: ld      hl,(#4d35)	; else load HL with inky's Y and X tile positions
    DB $A7 ; $173C | reference: and     a		; clear carry flag
    DB $ED,$52 ; $173D | reference: sbc     hl,de		; is pacman colliding with inky ?
    DB $CA,$63,$17 ; $173F | reference: jp      z,#1763		; yes, jump ahead and continue checks
    DB $05 ; $1742 | reference: dec     b		; B := #02
    DB $3A,$AD,$4D ; $1743 | reference: ld      a,(#4dad)	; load A with pink ghost state
    DB $A7 ; $1746 | reference: and     a		; is pink ghost alive ?
    DB $20,$09 ; $1747 | reference: jr      nz,#1752        ; no, skip ahead
    DB $2A,$33,$4D ; $1749 | reference: ld      hl,(#4d33)	; else load HL with pink ghost Y and X tile positions
    DB $A7 ; $174C | reference: and     a		; clear carry flag
    DB $ED,$52 ; $174D | reference: sbc     hl,de		; is pacman colliding with pink ghost?
    DB $CA,$63,$17 ; $174F | reference: jp      z,#1763		; yes, jump ahead and continue checks
    DB $05 ; $1752 | reference: dec     b		; B := #01
    DB $3A,$AC,$4D ; $1753 | reference: ld      a,(#4dac)	; load A with red ghost state
    DB $A7 ; $1756 | reference: and     a		; is red ghost alive ?
    DB $20,$09 ; $1757 | reference: jr      nz,#1762        ; no, skip ahead
    DB $2A,$31,$4D ; $1759 | reference: ld      hl,(#4d31)	; else load HL with red ghost Y and X tile positions
    DB $A7 ; $175C | reference: and     a		; clear carry flag
    DB $ED,$52 ; $175D | reference: sbc     hl,de		; is pacman colliding with red ghost?
    DB $CA,$63,$17 ; $175F | reference: jp      z,#1763		; yes, jump ahead and continue checks
    DB $05 ; $1762 | reference: dec     b		; B := #00 , no collision occurred
    DB $78 ; $1763 | reference: ld      a,b		; load A with ghost # that collided with pacman
    DB $32,$A4,$4D ; $1764 | reference: ld      (#4da4),a	; store
    DB $32,$A5,$4D ; $1767 | reference: ld      (#4da5),a	; store into pacman dead animation state (0 if not dead)
    DB $A7 ; $176A | reference: and     a		; was there a collision?
    DB $C8 ; $176B | reference: ret     z		; no, return
    DB $21,$A6,$4D ; $176C | reference: ld      hl,#4da6	; else load HL with start of ghost flags
    DB $5F ; $176F | reference: ld      e,a		; load E with ghost # that collided
    DB $16,$00 ; $1770 | reference: ld      d,#00		; D := #00
    DB $19 ; $1772 | reference: add     hl,de		; add.  HL now has the ghost blue flag (0 if not blue)
    DB $7E ; $1773 | reference: ld      a,(hl)		; load A with the ghost's status
    DB $A7 ; $1774 | reference: and     a		; is this ghost blue (eatable) ?
    DB $C8 ; $1775 | reference: ret     z		; no, return
    DB $AF ; $1776 | reference: xor     a		; A := #00
    DB $32,$A5,$4D ; $1777 | reference: ld      (#4da5),a	; store into pacman dead animation state (0 if not dead)
    DB $21,$D0,$4D ; $177A | reference: ld      hl,#4dd0	; load HL with # of ghosts killed
    DB $34 ; $177D | reference: inc     (hl)		; increase
    DB $46 ; $177E | reference: ld      b,(hl)		; load B with this # of ghosts killed
    DB $04 ; $177F | reference: inc     b		; increase by one, used for scoring routine
    DB $CD,$5A,$2A ; $1780 | reference: call    #2a5a		; update score.  B has code for items scored. draws score on screen, checks for high score and extra lives
    DB $21,$BC,$4E,$CB,$DE,$C9 ; $1783
    DB $3A,$A4,$4D ; $1789 | reference: ld      a,(#4da4)	; load A with ghost # that collided with pacman (0=no collision)
    DB $A7 ; $178C | reference: and     a		; was there a collision ?
    DB $C0 ; $178D | reference: ret     nz		; yes, return
    DB $3A,$A6,$4D ; $178E | reference: ld      a,(#4da6)	; no, load A with power pill status
    DB $A7 ; $1791 | reference: and     a		; is a power pill active ?
    DB $C8 ; $1792 | reference: ret     z		; no, return
    DB $0E,$04 ; $1793 | reference: ld      c,#04		; else C := #04
    DB $06,$04 ; $1795 | reference: ld      b,#04		; B := #04
    DB $DD,$21,$08,$4D ; $1797 | reference: ld      ix,#4d08	; load IX with pacman Y position
    DB $3A,$AF,$4D ; $179B | reference: ld      a,(#4daf)	; load A with orange ghost state
    DB $A7 ; $179E | reference: and     a		; is ghost alive ?
    DB $20,$13 ; $179F | reference: jr      nz,#17b4        ; no, skip ahead for next ghost
    DB $3A,$06,$4D ; $17A1 | reference: ld      a,(#4d06)	; yes, load A with orange ghost Y position
    DB $DD,$96,$00 ; $17A4 | reference: sub     (ix+#00)	; subtract pacman's Y position
    DB $B9 ; $17A7 | reference: cp      c		; <= #04 ?
    DB $30,$0A ; $17A8 | reference: jr      nc,#17b4        ; no, skip ahead for next ghost
    DB $3A,$07,$4D ; $17AA | reference: ld      a,(#4d07)	; yes, load A with orange ghost X position
    DB $DD,$96,$01 ; $17AD | reference: sub     (ix+#01)	; subtract pacman's X position
    DB $B9 ; $17B0 | reference: cp      c		; <= #04 ?
    DB $DA,$63,$17 ; $17B1 | reference: jp      c,#1763		; yes, jump back and set collision
    DB $05 ; $17B4 | reference: dec     b		; B := #03
    DB $3A,$AE,$4D ; $17B5 | reference: ld      a,(#4dae)	; load A with blue ghost (inky) state
    DB $A7 ; $17B8 | reference: and     a		; is inky alive ?
    DB $20,$13 ; $17B9 | reference: jr      nz,#17ce        ; no, skip ahead for next ghost
    DB $3A,$04,$4D ; $17BB | reference: ld      a,(#4d04)	; load A with inky's Y position
    DB $DD,$96,$00 ; $17BE | reference: sub     (ix+#00)	; subtract pacman's Y position
    DB $B9 ; $17C1 | reference: cp      c		; <= #04 ?
    DB $30,$0A ; $17C2 | reference: jr      nc,#17ce        ; no, skip ahead for next ghost
    DB $3A,$05,$4D ; $17C4 | reference: ld      a,(#4d05)	; yes, load A with inky's X position
    DB $DD,$96,$01 ; $17C7 | reference: sub     (ix+#01)	; subtract pacman's X position
    DB $B9 ; $17CA | reference: cp      c		; <= #04 ?
    DB $DA,$63,$17 ; $17CB | reference: jp      c,#1763		; yes, jump back and set collision
    DB $05 ; $17CE | reference: dec     b		; B := #02
    DB $3A,$AD,$4D ; $17CF | reference: ld      a,(#4dad)	; load A with pink ghost state
    DB $A7 ; $17D2 | reference: and     a		; is pink ghost alive ?
    DB $20,$13 ; $17D3 | reference: jr      nz,#17e8        ; no, skip ahead for next ghost
    DB $3A,$02,$4D ; $17D5 | reference: ld      a,(#4d02)	; load A with pink ghost Y position
    DB $DD,$96,$00 ; $17D8 | reference: sub     (ix+#00)	; subtract pacman's Y position
    DB $B9 ; $17DB | reference: cp      c		; <= #04 ?
    DB $30,$0A ; $17DC | reference: jr      nc,#17e8        ; no, skip ahead for next ghost
    DB $3A,$03,$4D ; $17DE | reference: ld      a,(#4d03)	; yes, load A with pink ghost X position
    DB $DD,$96,$01 ; $17E1 | reference: sub     (ix+#01)	; subtract pacman's X position
    DB $B9 ; $17E4 | reference: cp      c		; <= #04 ?
    DB $DA,$63,$17 ; $17E5 | reference: jp      c,#1763		; yes, jump back and set collision
    DB $05 ; $17E8 | reference: dec     b		; B := #01
    DB $3A,$AC,$4D ; $17E9 | reference: ld      a,(#4dac)	; load A with red ghost state
    DB $A7 ; $17EC | reference: and     a		; is red ghost alive ?
    DB $20,$13 ; $17ED | reference: jr      nz,#1802        ; no, skip ahead
    DB $3A,$00,$4D ; $17EF | reference: ld      a,(#4d00)	; yes, load A with red ghost Y position
    DB $DD,$96,$00 ; $17F2 | reference: sub     (ix+#00)	; subtract pacman's Y position
    DB $B9 ; $17F5 | reference: cp      c		; <= #04 ?
    DB $30,$0A ; $17F6 | reference: jr      nc,#1802        ; no, skip ahead
    DB $3A,$01,$4D ; $17F8 | reference: ld      a,(#4d01)	; yes, load A with red ghost X position
    DB $DD,$96,$01 ; $17FB | reference: sub     (ix+#01)	; subtract pacman's X position
    DB $B9 ; $17FE | reference: cp      c		; <= #04 ?
    DB $DA,$63,$17 ; $17FF | reference: jp      c,#1763		; yes, jump back and set collision
    DB $05 ; $1802 | reference: dec     b		; else no collision ; B := #00
    DB $C3,$63,$17 ; $1803 | reference: jp      #1763		; jump back and set collision
    DB $21,$9D,$4D ; $1806 | reference: ld      hl,#4d9d	; load HL with address of delay to update pacman movement
    DB $3E,$FF ; $1809 | reference: ld      a,#ff		; A := #FF = code for no delay
    DB $01 ; $180B: original speedup-chip entry (LD BC consumes following CA 11).
    DB $CA,$11,$18 ; $180C | reference: jp      z,#1811		; no, skip ahead
    DB $35 ; $180F | reference: dec     (hl)		; yes, decrement the counter to delay pacman movement
    DB $C9 ; $1810 | reference: ret     		; return without movement
    DB $3A,$A6,$4D ; $1811 | reference: ld      a,(#4da6)	; load A with power pill effect (1=active, 0=no effect)
    DB $A7 ; $1814 | reference: and     a		; is a power pill active ?
    DB $CA,$2F,$18 ; $1815 | reference: jp      z,#182f		; no, skip ahead
    DB $2A,$4C,$4D ; $1818 | reference: ld      hl,(#4d4c)	; yes, load HL with speed bit patterns for pacman in power pill state (low bytes)
    DB $29 ; $181B | reference: add     hl,hl		; double
    DB $22,$4C,$4D ; $181C | reference: ld      (#4d4c),hl	; store result
    DB $2A,$4A,$4D ; $181F | reference: ld      hl,(#4d4a)	; load HL with speed bit patterns for pacman in power pill state (high bytes)
    DB $ED,$6A ; $1822 | reference: adc     hl,hl		; double, with the carry = we have doubled the speed
    DB $22,$4A,$4D ; $1824 | reference: ld      (#4d4a),hl	; store result. have we reached the threshold ?
    DB $D0 ; $1827 | reference: ret     nc		; no, return
    DB $21,$4C,$4D ; $1828 | reference: ld      hl,#4d4c	; yes, load HL with speed bit patterns for pacman in power pill state (low bytes)
    DB $34 ; $182B | reference: inc     (hl)		; increase
    DB $C3,$43,$18 ; $182C | reference: jp      #1843		; skip ahead to move pacman
    DB $2A,$48,$4D ; $182F | reference: ld      hl,(#4d48)	; load HL with speed for pacman in normal state (low bytes)
    DB $29 ; $1832 | reference: add     hl,hl		; double
    DB $22,$48,$4D ; $1833 | reference: ld      (#4d48),hl	; store result
    DB $2A,$46,$4D ; $1836 | reference: ld      hl,(#4d46)	; load HL with speed for pacman in normal state (high bytes)
    DB $ED,$6A ; $1839 | reference: adc     hl,hl		; double with carry
    DB $22,$46,$4D ; $183B | reference: ld      (#4d46),hl	; store result.  is it time for pacman to move?
    DB $D0 ; $183E | reference: ret     nc		; no, return.  pacman will be idle this time.
    DB $21,$48,$4D ; $183F | reference: ld      hl,#4d48	; yes, load HL with speed for pacman in normal state (low byte)
    DB $34 ; $1842 | reference: inc     (hl)		; increase by one
    DB $3A,$0E,$4E ; $1843 | reference: ld      a,(#4e0e)	; load A with number of pills eaten in this level
    DB $32,$9E,$4D ; $1846 | reference: ld      (#4d9e),a	; store into counter related to number of pills eaten before last pacman move
    DB $3A,$72,$4E ; $1849 | reference: ld      a,(#4e72)	; load A with cocktail mode (0=no, 1=yes)
    DB $4F ; $184C | reference: ld      c,a		; copy to C
    DB $3A,$09,$4E ; $184D | reference: ld      a,(#4e09)	; load A with current player number:  0=P1, 1=P2
    DB $A1 ; $1850 | reference: and     c		; mix together
    DB $4F ; $1851 | reference: ld      c,a		; copy to C.  This is checked at #1879 and #18BB
    DB $21,$3A,$4D ; $1852 | reference: ld      hl,#4d3a	; load HL with address of pacman X tile position
    DB $7E ; $1855 | reference: ld      a,(hl)		; load A with pacman X tile position
    DB $06,$21 ; $1856 | reference: ld      b,#21		; B := #21
    DB $90 ; $1858 | reference: sub     b		; subtract.  is pacman past the right edge of the screen?
    DB $38,$09 ; $1859 | reference: jr      c,#1864         ; yes, skip ahead to handle tunnel movement
    DB $7E ; $185B | reference: ld      a,(hl)		; load A with pacman X tile position
    DB $06,$3B ; $185C | reference: ld      b,#3b		; B := #3B
    DB $90 ; $185E | reference: sub     b		; subtract. is pacman pas the left edge of the screen?
    DB $30,$03 ; $185F | reference: jr      nc,#1864        ; yes, skip ahead to handle tunnel movement
    DB $C3,$AB,$18 ; $1861 | reference: jp      #18ab		; no tunnel movement.  jump ahead to handle normal movement
    DB $3E,$01 ; $1864 | reference: ld      a,#01		; A := #01
    DB $32,$BF,$4D ; $1866 | reference: ld      (#4dbf),a	; store into pacman about to enter a tunnel flag
    DB $3A,$00,$4E ; $1869 | reference: ld      a,(#4e00)	; load A with game state
    DB $FE,$01 ; $186C | reference: cp      #01		; are we in demo mode ?
    DB $CA,$19,$1A ; $186E | reference: jp      z,#1a19		; yes, skip ahead [ zero this instruction to NOP's to enable playing in demo mode (part 1/2) ]
    DB $3A,$04,$4E ; $1871 | reference: ld      a,(#4e04)	; else load A with subroutine #
    DB $FE,$10 ; $1874 | reference: cp      #10		; <=#10 ?
    DB $D2,$19,$1A ; $1876 | reference: jp      nc,#1a19	; no, skip ahead
    DB $79 ; $1879 | reference: ld      a,c		; load A with mix of cocktail mode and player number, created above at #1849-#1851
    DB $A7 ; $187A | reference: and     a		; is this player 2 and cocktail mode ?
    DB $28,$06 ; $187B | reference: jr      z,#1883         ; No, skip ahead and check IN0
    CALL $0F4E ; original input port, with phase-aware direction remap.
    DB $C3,$86,$18 ; $1880 | reference: jp      #1886		; skip ahead
    CALL $0F4B ; original input port, with phase-aware direction remap.
    DB $CB,$4F ; $1886 | reference: bit     1,a		; is joystick pushed to left?
    DB $C2,$99,$18 ; $1888 | reference: jp      nz,#1899	; no, skip ahead
    DB $2A,$03,$33 ; $188B | reference: ld      hl,(#3303)	; yes, load HL with move left tile change
    DB $3E,$02 ; $188E | reference: ld      a,#02		; A := #02
    DB $32,$30,$4D ; $1890 | reference: ld      (#4d30),a	; store into pac orientation
    DB $22,$1C,$4D ; $1893 | reference: ld      (#4d1c),hl	; store HL into pacman Y tile changes (A)
    DB $C3,$50,$19 ; $1896 | reference: jp      #1950		; jump back to program
    DB $CB,$57 ; $1899 | reference: bit     2,a		; is joystick pushed to right?
    DB $C2,$50,$19 ; $189B | reference: jp      nz,#1950	; no, skip ahead
    DB $2A,$FF,$32 ; $189E | reference: ld      hl,(#32ff)	; load HL with move right tile change
    DB $AF ; $18A1 | reference: xor     a		; A := #00
    DB $32,$30,$4D ; $18A2 | reference: ld      (#4d30),a	; store into pac orientation
    DB $22,$1C,$4D ; $18A5 | reference: ld      (#4d1c),hl	; store HL into pacman Y tile changes (A)
    DB $C3,$50,$19 ; $18A8 | reference: jp      #1950		; jump back to program
    DB $3A,$00,$4E ; $18AB | reference: ld      a,(#4e00)	; load A with game state
    DB $FE,$01 ; $18AE | reference: cp      #01		; are we in demo mode ?
    DB $CA,$19,$1A ; $18B0 | reference: jp      z,#1a19		; yes, skip ahead [ zero this instruction into NOP's to enable playable demo mode, (part 2/2) ]
    DB $3A,$04,$4E ; $18B3 | reference: ld      a,(#4e04)	; else load A with subroutine #
    DB $FE,$10 ; $18B6 | reference: cp      #10		; <= #10 ?
    DB $D2,$19,$1A ; $18B8 | reference: jp      nc,#1a19	; no, skip ahead
    DB $79 ; $18BB | reference: ld      a,c		; A := C
    DB $A7 ; $18BC | reference: and     a		; is this player 2 and cocktail mode ?
    DB $28,$06 ; $18BD | reference: jr      z,#18c5         ; yes, skip next 2 steps
    CALL $0F4E ; original input port, with phase-aware direction remap.
    DB $C3,$C8,$18 ; $18C2 | reference: jp      #18c8		; skip next step
    CALL $0F4B ; original input port, with phase-aware direction remap.
    DB $CB,$4F ; $18C8 | reference: bit     1,a		; joystick pressed left?
    DB $CA,$C9,$1A ; $18CA | reference: jp      z,#1ac9		; yes, jump to process
    DB $CB,$57 ; $18CD | reference: bit     2,a		; joystick pressed right?
    DB $CA,$D9,$1A ; $18CF | reference: jp      z,#1ad9		; yes, jump to process
    DB $CB,$47 ; $18D2 | reference: bit     0,a		; joystick pressed up?
    DB $CA,$E8,$1A ; $18D4 | reference: jp      z,#1ae8		; yes, jump to process
    DB $CB,$5F ; $18D7 | reference: bit     3,a		; joystick pressed down?
    DB $CA,$F8,$1A ; $18D9 | reference: jp      z,#1af8		; yes, jump to process
    DB $2A,$1C,$4D ; $18DC | reference: ld      hl,(#4d1c)	; load HL with pacman tile change
    DB $22,$26,$4D ; $18DF | reference: ld      (#4d26),hl	; store into wanted pacman tile changes
    DB $06,$01 ; $18E2 | reference: ld      b,#01		; B := #01 - this codes that the joystick was not moved
    DB $DD,$21,$26,$4D ; $18E4 | reference: ld      ix,#4d26	; load IX with wanted pacman tile changes
    DB $FD,$21,$39,$4D ; $18E8 | reference: ld      iy,#4d39	; load IY with pacman tile position
    DB $CD,$0F,$20 ; $18EC | reference: call    #200f		; load A with screen value of position computed in (IX) + (IY)
    DB $E6,$C0 ; $18EF | reference: and     #c0		; mask bits
    DB $D6,$C0 ; $18F1 | reference: sub     #c0		; subtract.  is the maze blocking pacman from moving this way?
    DB $20,$4B ; $18F3 | reference: jr      nz,#1940        ; no, skip ahead
    DB $05 ; $18F5 | reference: dec     b		; yes, was the joystick moved ?
    DB $C2,$16,$19 ; $18F6 | reference: jp      nz,#1916	; yes, skip ahead
    DB $3A,$30,$4D ; $18F9 | reference: ld      a,(#4d30)	; no, load A with pacman orientation
    DB $0F ; $18FC | reference: rrca    		; roll right with carry.  is pacman moving either up or down?
    DB $DA,$0B,$19 ; $18FD | reference: jp      c,#190b		; yes, skip next 5 steps
    DB $3A,$09,$4D ; $1900 | reference: ld      a,(#4d09)	; no, load A with pacman X position
    DB $E6,$07 ; $1903 | reference: and     #07		; mask bits, now between 0 and 7
    DB $FE,$04 ; $1905 | reference: cp      #04		; == #04 ?  (In center of tile ?)
    DB $C8 ; $1907 | reference: ret     z		; yes, return
    DB $C3,$40,$19 ; $1908 | reference: jp      #1940		; else skip ahead
    DB $3A,$08,$4D ; $190B | reference: ld      a,(#4d08)	; load A with pacman Y position
    DB $E6,$07 ; $190E | reference: and     #07		; mask bits, now between 0 and 7
    DB $FE,$04 ; $1910 | reference: cp      #04		; == #04 ? (In center of tile ?)
    DB $C8 ; $1912 | reference: ret     z		; yes, return
    DB $C3,$40,$19 ; $1913 | reference: jp      #1940		; no, skip ahead
    DB $DD,$21,$1C,$4D ; $1916 | reference: ld      ix,#4d1c	; load IX with pacman Y,X tile changes
    DB $CD,$0F,$20 ; $191A | reference: call    #200f		; load A with screen value of position computed in (IX) + (IY)
    DB $E6,$C0 ; $191D | reference: and     #c0		; mask bits
    DB $D6,$C0 ; $191F | reference: sub     #c0		; subtract.  is the maze blocking pacman from moving this way?
    DB $20,$2D ; $1921 | reference: jr      nz,#1950        ; no, skip ahead
    DB $3A,$30,$4D ; $1923 | reference: ld      a,(#4d30)	; yes, load A with pacman orientation
    DB $0F ; $1926 | reference: rrca    		; roll right with carry.  is pacman moving either up or down ?
    DB $DA,$35,$19 ; $1927 | reference: jp      c,#1935		; yes, skip next 5 steps
    DB $3A,$09,$4D ; $192A | reference: ld      a,(#4d09)	; no, load A with pacman X position
    DB $E6,$07 ; $192D | reference: and     #07		; mask bits, now between 0 and 7
    DB $FE,$04 ; $192F | reference: cp      #04		; == #04 ? ( In center of tile ? )
    DB $C8 ; $1931 | reference: ret     z		; yes, return
    DB $C3,$50,$19 ; $1932 | reference: jp      #1950		; no, skip ahead
    DB $3A,$08,$4D ; $1935 | reference: ld      a,(#4d08)	; load A with pacman Y position
    DB $E6,$07 ; $1938 | reference: and     #07		; mask bits, now between 0 and 7
    DB $FE,$04 ; $193A | reference: cp      #04		; == #04 ( In center of tile?)
    DB $C8 ; $193C | reference: ret     z		; yes, return
    DB $C3,$50,$19 ; $193D | reference: jp      #1950		; no, jump ahead
    DB $2A,$26,$4D ; $1940 | reference: ld      hl,(#4d26)	; load HL with wanted pacman tile changes
    DB $22,$1C,$4D ; $1943 | reference: ld      (#4d1c),hl	; store into pacman tile changes
    DB $05 ; $1946 | reference: dec     b		; was the joystick moved?
    DB $CA,$50,$19 ; $1947 | reference: jp      z,#1950		; no, skip ahead
    DB $3A,$3C,$4D ; $194A | reference: ld      a,(#4d3c)	; yes, load A with wanted pacman orientation
    DB $32,$30,$4D ; $194D | reference: ld      (#4d30),a	; store into pacman orientation
    DB $DD,$21,$1C,$4D ; $1950 | reference: ld      ix,#4d1c	; load IX with pacman Y,X tile changes
    DB $FD,$21,$08,$4D ; $1954 | reference: ld      iy,#4d08	; load IY with pacman position
    DB $CD,$00,$20 ; $1958 | reference: call    #2000		; HL := (IX) + (IY)
    DB $3A,$30,$4D ; $195B | reference: ld      a,(#4d30)	; load A with pacman orientation
    DB $0F ; $195E | reference: rrca    		; roll right, is pacman moving either up or down ?
    DB $DA,$75,$19 ; $195F | reference: jp      c,#1975		; yes, skip ahead
    DB $7D ; $1962 | reference: ld      a,l		; load A with X position of new location
    DB $E6,$07 ; $1963 | reference: and     #07		; mask bits, now between 0 and 7
    DB $FE,$04 ; $1965 | reference: cp      #04		; == #04 ( in center of tile ?)
    DB $CA,$85,$19 ; $1967 | reference: jp      z,#1985		; yes, skip ahead
    DB $DA,$71,$19 ; $196A | reference: jp      c,#1971		; was the last comparison less than #04 ?, if yes, skip next 2 steps
    DB $2D ; $196D | reference: dec     l		; lower the X position
    DB $C3,$85,$19 ; $196E | reference: jp      #1985		; skip ahead
    DB $2C ; $1971 | reference: inc     l		; else increase the X position
    DB $C3,$85,$19 ; $1972 | reference: jp      #1985		; skip ahead
    DB $7C ; $1975 | reference: ld      a,h		; load A with Y position of new loctaion
    DB $E6,$07 ; $1976 | reference: and     #07		; mask bits, now between 0 and 7
    DB $FE,$04 ; $1978 | reference: cp      #04		; == #04 ( in center of tile ?)
    DB $CA,$85,$19 ; $197A | reference: jp      z,#1985		; yes, skip ahead
    DB $DA,$84,$19 ; $197D | reference: jp      c,#1984		; was the last comparison less than #04 ?, if yes, skip next 2 steps
    DB $25 ; $1980 | reference: dec     h		; else lower the Y position
    DB $C3,$85,$19 ; $1981 | reference: jp      #1985		; skip ahead
    DB $24 ; $1984 | reference: inc     h		; increase the Y position
    DB $22,$08,$4D ; $1985 | reference: ld      (#4d08),hl	; store the new sprite position into pacman position
    DB $CD,$18,$20 ; $1988 | reference: call    #2018		; convert sprite position into a tile position
    DB $22,$39,$4D ; $198B | reference: ld      (#4d39),hl	; store tile position into pacman's tile position
; Check moving fruit before consuming the edge-tunnel flag. A visible fruit
; remains collectible there; dots/energizers still return without a tile read.
; Fits the old198E-19AF body exactly. U5's19A8 overlay must mirror the tail.
    ASSERT $ == $198E
CHECK_ACTIVE_MOVING_FRUIT:
    LD A,($4DD2)
    AND A
    JR Z,FRUIT_THEN_TUNNEL_GATE
    LD A,($4DD4)               ; zero means a popup, not an edible fruit.
    AND A
    JR Z,FRUIT_THEN_TUNNEL_GATE
    LD HL,($4D08)
    JP $8818                  ; miss and successful award both reach the gate.
    ASSERT $ == $19A0
FRUIT_THEN_TUNNEL_GATE:
    LD HL,$4DBF
    LD A,(HL)
    LD (HL),$00               ; consume on EVERY path, including fruit pickup.
    AND A
    RET NZ                    ; preserve tunnel protection for maze items.
    ASSERT $ == $19A8
    LD A,$FF                  ; original19CD-19D1, relocated into the old gate.
    LD ($4D9D),A
    JP $19D2                  ; original logical-tile lookup, dots/energizers.
    ASSERT $ == $19B0
    DB $20,$1B                ; bypassed old Pac-Man-only fruit comparison.
    DB $06,$19,$4F,$CD,$42,$00,$0E,$15,$81 ; $19B2: native award task.
    DB $4F,$06,$1C,$CD,$42,$00,$CD,$04,$10,$F7,$54,$05,$00,$21,$BC,$4E ; $19BB
    DB $CB,$D6                 ; $19CB: native pickup tone request.
    JP FRUIT_THEN_TUNNEL_GATE ; $19CD: shared no-fruit/miss/post-award exit.
    NOP
    NOP
    ASSERT $ == $19D2
    DB $2A,$39,$4D,$CD,$65,$00,$7E,$FE,$10 ; original tile/item path.
    DB $28,$03,$FE,$14,$C0,$DD,$21,$0E,$4E,$DD,$34,$00,$E6,$0F,$CB,$3F ; $19DB
    DB $06,$40,$70,$06,$19,$4F,$CB,$39,$CD,$42,$00,$3C,$FE,$01,$CA,$FD ; $19EB
    DB $19,$87,$32,$9D,$4D,$CD,$08,$1B,$CD,$6A,$1A,$21,$BC,$4E,$3A,$0E ; $19FB
    DB $4E,$0F,$38,$05,$CB,$C6,$CB,$8E,$C9,$CB,$86,$CB,$CE,$C9 ; $1A0B
    DB $21,$1C,$4D ; $1A19 | reference: ld      hl,#4d1c	; load HL with pacman Y tile changes (A) location
    DB $7E ; $1A1C | reference: ld      a,(hl)		; load A pacman Y tile changes (A)
    DB $A7 ; $1A1D | reference: and     a		; == #00 ?  is pacman moving left-right ?
    DB $CA,$2E,$1A ; $1A1E | reference: jp      z,#1a2e		; yes, skip ahead
    DB $3A,$08,$4D ; $1A21 | reference: ld      a,(#4d08)	; else load A with pacman Y position
    DB $E6,$07 ; $1A24 | reference: and     #07		; mask bits, now between 0 and 7
    DB $FE,$04 ; $1A26 | reference: cp      #04		; == #04?
    DB $CA,$38,$1A ; $1A28 | reference: jp      z,#1a38		; yes, skip ahead
    DB $C3,$5C,$1A ; $1A2B | reference: jp      #1a5c		; else jump ahead
    DB $3A,$09,$4D ; $1A2E | reference: ld      a,(#4d09)	; load A with pacman X position
    DB $E6,$07 ; $1A31 | reference: and     #07		; mask bits, now between 0 and 7
    DB $FE,$04 ; $1A33 | reference: cp      #04		; == #04 ?
    DB $C2,$5C,$1A ; $1A35 | reference: jp      nz,#1a5c	; no, skip ahead
    DB $3E,$05 ; $1A38 | reference: ld      a,#05		; yes, A := #05. sets up call below to check if pacman is using tunnel in demo
    DB $CD,$D0,$1E ; $1A3A | reference: call    #1ed0		; if using tunnel, set carry flag
    DB $38,$03 ; $1A3D | reference: jr      c,#1a42		; is pacman in tunnel?  no, skip next 2 steps
    DB $EF ; $1A3F | reference: rst     #28		; insert task to control pacman AI during demo mode.
    DB $17 ; $1A40 | reference: 00				; task #17, parameter #00
    DB $00 ; $1A41
    DB $DD,$21,$26,$4D ; $1A42 | reference: ld      ix,#4d26	; load IX with wanted pacman tile changes
    DB $FD,$21,$12,$4D ; $1A46 | reference: ld      iy,#4d12	; load IY with pacman tile pos in demo and cut scenes
    DB $CD,$00,$20 ; $1A4A | reference: call    #2000		; load HL with new position of pacman
    DB $22,$12,$4D ; $1A4D | reference: ld      (#4d12),hl	; store new position into pacman tile position in demo and cut scenes
    DB $2A,$26,$4D ; $1A50 | reference: ld      hl,(#4d26)	; load HL with wanted pacman tile changes
    DB $22,$1C,$4D ; $1A53 | reference: ld      (#4d1c),hl	; store into pacman tile changes (Y,X)
    DB $3A,$3C,$4D ; $1A56 | reference: ld      a,(#4d3c)	; load A with wanted pacman orientation
    DB $32,$30,$4D ; $1A59 | reference: ld      (#4d30),a	; store into pacman orientation
    DB $DD,$21,$1C,$4D ; $1A5C | reference: ld      ix,#4d1c	; load IX with pacman tile changes (Y,X)
    DB $FD,$21,$08,$4D ; $1A60 | reference: ld      iy,#4d08	; load IY with pacman position (Y,X) address
    DB $CD,$00,$20 ; $1A64 | reference: call    #2000		; load HL with new position of pacman
    DB $C3,$85,$19 ; $1A67 | reference: jp      #1985		; jump to movement check
    DB $3A,$9D,$4D ; $1A6A | reference: ld      a,(#4d9d)	; load A with dot just eaten
    DB $FE,$06 ; $1A6D | reference: cp      #06		; was it an energizer?
    DB $C0 ; $1A6F | reference: ret     nz		; no, return
    CALL $38D6 ; energizer-only HUD refresh; returns original HL=(4DBD).
    DB $22,$CB,$4D ; $1A73 | reference: ld      (#4dcb),hl	; store into counter used while ghosts are blue
    DB $3E,$01 ; $1A76 | reference: ld      a,#01		; A := #01
    DB $32,$A6,$4D ; $1A78 | reference: ld      (#4da6),a	; set power pill to active
    DB $32,$A7,$4D ; $1A7B | reference: ld      (#4da7),a	; set red ghost blue flag
    DB $32,$A8,$4D ; $1A7E | reference: ld      (#4da8),a	; set pink ghost blue flag
    DB $32,$A9,$4D ; $1A81 | reference: ld      (#4da9),a	; set inky blue flag
    DB $32,$AA,$4D ; $1A84 | reference: ld      (#4daa),a	; set orange ghost blue flag
    DB $32,$B1,$4D ; $1A87 | reference: ld      (#4db1),a	; set red ghost change orientation flag
    DB $32,$B2,$4D ; $1A8A | reference: ld      (#4db2),a	; set pink ghost change orientation flag
    DB $32,$B3,$4D ; $1A8D | reference: ld      (#4db3),a	; set blue ghost (inky) change orientation flag
    DB $32,$B4,$4D ; $1A90 | reference: ld      (#4db4),a	; set orange ghost change orientation flag
    DB $32,$B5,$4D ; $1A93 | reference: ld      (#4db5),a	; set pacman change orientation flag (?)
    DB $AF ; $1A96 | reference: xor     a		; A := #00
    DB $32,$C8,$4D ; $1A97 | reference: ld      (#4dc8),a	; clear counter used to change ghost colors under big pill effects
    DB $32,$D0,$4D ; $1A9A | reference: ld      (#4dd0),a	; clear current number of killed ghosts (used for scoring)
    DB $DD,$21,$00,$4C ; $1A9D | reference: ld      ix,#4c00	; load IX with start of sprites address
; An energizer may be followed by post-player contact1047 in the SAME slice.
; While that score popup is active1509 skips the ordinary ghost-frame refresh,
; but returning ghosts keep moving. Unconditionally writing frightened1C here
; therefore made existing eyes look like hollow ghosts for the entire popup.
; Select frames through the existing state-aware renderer immediately: alive
; ghosts become frightened, returning states retain directional20..27 eyes.
; Preserve BC/DE like the displaced four stores; keep native palette writes
; below and the final0BD6 eyes-color pass. Cabinet art stays native/upright.
ENERGIZER_GHOST_FRAMES:
    PUSH BC
    PUSH DE
    CALL $BE7D                 ; native cabinet artwork orientation in A.
    LD B,A
    CALL $154B                 ; ignores score-popup skip, honors4DAC..4DAF.
    POP DE
    POP BC
    DS $1AB1-$,$00             ; reuse only the existing16-byte sprite reset.
    ASSERT $ == $1AB1
    DB $DD,$36,$03,$11 ; $1AB1 | reference: ld      (ix+#03),#11	; set red ghost color to blue
    DB $DD,$36,$05,$11 ; $1AB5 | reference: ld      (ix+#05),#11	; set pink ghost color to blue
    DB $DD,$36,$07,$11 ; $1AB9 | reference: ld      (ix+#07),#11	; set inky color to blue
    DB $DD,$36,$09,$11 ; $1ABD | reference: ld      (ix+#09),#11	; set orange ghost color to blue
    DB $21,$AC,$4E,$CB,$EE,$CB,$BE,$C9 ; $1AC1
    DB $2A,$03,$33 ; $1AC9 | reference: ld      hl,(#3303)	; load HL with tile movement left
    DB $3E,$02 ; $1ACC | reference: ld      a,#02		; load A with code for moving left
    DB $32,$3C,$4D ; $1ACE | reference: ld      (#4d3c),a	; store into wanted pacman orientation
    DB $22,$26,$4D ; $1AD1 | reference: ld      (#4d26),hl	; store into wanted pacman tile changes
    DB $06,$00 ; $1AD4 | reference: ld      b,#00		; B := #00
    DB $C3,$E4,$18 ; $1AD6 | reference: jp      #18e4		; return to program
    DB $2A,$FF,$32 ; $1AD9 | reference: ld      hl,(#32ff)	; load HL with tile movement right
    DB $AF ; $1ADC | reference: xor     a		; A := #00, code for moving right
    DB $32,$3C,$4D ; $1ADD | reference: ld      (#4d3c),a	; store into wanted pacman orientation
    DB $22,$26,$4D ; $1AE0 | reference: ld      (#4d26),hl	; store into wanted pacman tile changes
    DB $06,$00 ; $1AE3 | reference: ld      b,#00		; B := #00
    DB $C3,$E4,$18 ; $1AE5 | reference: jp      #18e4		; return to program
    DB $2A,$05,$33 ; $1AE8 | reference: ld      hl,(#3305)	; load HL with tile movement up
    DB $3E,$03 ; $1AEB | reference: ld      a,#03		; load A with code for moving up
    DB $32,$3C,$4D ; $1AED | reference: ld      (#4d3c),a	; store into wanted pacman orientation
    DB $22,$26,$4D ; $1AF0 | reference: ld      (#4d26),hl	; store into wanted pacman tile changes
    DB $06,$00 ; $1AF3 | reference: ld      b,#00		; B := #00
    DB $C3,$E4,$18 ; $1AF5 | reference: jp      #18e4		; return to program
    DB $2A,$01,$33 ; $1AF8 | reference: ld      hl,(#3301)	; load HL with tile movement down
    DB $3E,$01 ; $1AFB | reference: ld      a,#01		; load A with code for moving down
    DB $32,$3C,$4D ; $1AFD | reference: ld      (#4d3c),a	; store into wanted pacman orientation
    DB $22,$26,$4D ; $1B00 | reference: ld      (#4d26),hl	; store into wanted pacman tile changes
    DB $06,$00 ; $1B03 | reference: ld      b,#00		; B := #00
    DB $C3,$E4,$18 ; $1B05 | reference: jp      #18e4		; return to program
    DB $3A,$12,$4E ; $1B08 | reference: ld      a,(#4e12)	; load A with flag set to 1 after dying in a level, reset to 0 if ghosts have left home
    DB $A7 ; $1B0B | reference: and     a		; has pacman died this level?  (or has this flag been reset after eating enough dots after death) ?
    DB $CA,$14,$1B ; $1B0C | reference: jp      z,#1b14		; no, skip ahead
    DB $21,$9F,$4D ; $1B0F | reference: ld      hl,#4d9f	; no, load HL with eaten pills counter after pacman has died in a level
    DB $34 ; $1B12 | reference: inc     (hl)		; increase
    DB $C9 ; $1B13 | reference: ret     		; return
    DB $3A,$A3,$4D ; $1B14 | reference: ld      a,(#4da3)	; load A with orange ghost substate
    DB $A7 ; $1B17 | reference: and     a		; is orange ghost at home ?
    DB $C0 ; $1B18 | reference: ret     nz		; no, return
    DB $3A,$A2,$4D ; $1B19 | reference: ld      a,(#4da2)	; yes, load A with inky substate
    DB $A7 ; $1B1C | reference: and     a		; is inky at home ?
    DB $CA,$25,$1B ; $1B1D | reference: jp      z,#1b25		; yes, skip ahead
    DB $21,$11,$4E ; $1B20 | reference: ld      hl,#4e11	; no, load HL with counter incremented if orange ghost is home but inky is not
    DB $34 ; $1B23 | reference: inc     (hl)		; increase counter
    DB $C9 ; $1B24 | reference: ret     		; return
    DB $3A,$A1,$4D ; $1B25 | reference: ld      a,(#4da1)	; load A with pink ghost substate
    DB $A7 ; $1B28 | reference: and     a		; is pink ghost at home ?
    DB $CA,$31,$1B ; $1B29 | reference: jp      z,#1b31		; yes, skip ahead
    DB $21,$10,$4E ; $1B2C | reference: ld      hl,#4e10	; no, load HL with counter incremented if inky and orange ghost are home but pinky is not
    DB $34 ; $1B2F | reference: inc     (hl)		; increase counter
    DB $C9 ; $1B30 | reference: ret     		; return
    DB $21,$0F,$4E ; $1B31 | reference: ld      hl,#4e0f	; load HL with counter incremented if pink ghost is home
    DB $34 ; $1B34 | reference: inc     (hl)		; increase counter
    DB $C9 ; $1B35 | reference: ret     		; return
    DB $3A,$A0,$4D ; $1B36 | reference: ld      a,(#4da0)	; load A with red ghost substate
    DB $A7 ; $1B39 | reference: and     a		; is red ghost at home ?
    DB $C8 ; $1B3A | reference: ret     z		; yes, return
    DB $3A,$AC,$4D ; $1B3B | reference: ld      a,(#4dac)	; else load A with red ghost state
    DB $A7 ; $1B3E | reference: and     a		; is red ghost alive ?
    DB $C0 ; $1B3F | reference: ret     nz		; no, return
    DB $CD,$D7,$20 ; $1B40 | reference: call    #20d7		; checks for and sets the difficulty flags based on number of pellets eaten
    DB $2A,$31,$4D ; $1B43 | reference: ld      hl,(#4d31)	; load HL with red ghost Y, X tile position 2
    DB $01,$99,$4D ; $1B46 | reference: ld      bc,#4d99	; load BC with address of aux var used by red ghost to check positions
    DB $CD,$5A,$20 ; $1B49 | reference: call    #205a		; check to see if red ghost has entered a tunnel slowdown area
    DB $3A,$99,$4D ; $1B4C | reference: ld      a,(#4d99)	; load A with aux var used by red ghost to check positions
    DB $A7 ; $1B4F | reference: and     a		; is the red ghost in a tunnel slowdown area ?
    DB $CA,$6A,$1B ; $1B50 | reference: jp      z,#1b6a		; no, skip ahead
    DB $2A,$60,$4D ; $1B53 | reference: ld      hl,(#4d60)	; else load HL with red ghost speed bit patterns for tunnel areas
    DB $29 ; $1B56 | reference: add     hl,hl		; double it
    DB $22,$60,$4D ; $1B57 | reference: ld      (#4d60),hl	; store result
    DB $2A,$5E,$4D ; $1B5A | reference: ld      hl,(#4d5e)	; load HL with red ghost speed bit patterns for tunnel areas
    DB $ED,$6A ; $1B5D | reference: adc     hl,hl		; double it
    DB $22,$5E,$4D ; $1B5F | reference: ld      (#4d5e),hl	; store result.  have we exceeded the threshold ?
    DB $D0 ; $1B62 | reference: ret     nc		; no, return
    DB $21,$60,$4D ; $1B63 | reference: ld      hl,#4d60	; else load HL with red ghost speed bit patterns for tunnel areas
    DB $34 ; $1B66 | reference: inc     (hl)		; increase
    DB $C3,$D8,$1B ; $1B67 | reference: jp      #1bd8		; skip ahead
    DB $3A,$A7,$4D ; $1B6A | reference: ld      a,(#4da7)	; load A with red ghost blue flag (0=not blue)
    DB $A7 ; $1B6D | reference: and     a		; is red ghost blue ?
    DB $CA,$88,$1B ; $1B6E | reference: jp      z,#1b88		; no, skip ahead
    DB $2A,$5C,$4D ; $1B71 | reference: ld      hl,(#4d5c)	; yes, load HL with red ghost speed bit patterns for blue state
    DB $29 ; $1B74 | reference: add     hl,hl		; double it
    DB $22,$5C,$4D ; $1B75 | reference: ld      (#4d5c),hl	; store result
    DB $2A,$5A,$4D ; $1B78 | reference: ld      hl,(#4d5a)	; load HL with red ghost speed bit patterns for blue state
    DB $ED,$6A ; $1B7B | reference: adc     hl,hl		; double it
    DB $22,$5A,$4D ; $1B7D | reference: ld      (#4d5a),hl	; store result.  have we exceeded the threshold ?
    DB $D0 ; $1B80 | reference: ret     nc		; no, return
    DB $21,$5C,$4D ; $1B81 | reference: ld      hl,#4d5c	; yes, load HL with red ghost speed bit patterns for blue state
    DB $34 ; $1B84 | reference: inc     (hl)		; increase
    DB $C3,$D8,$1B ; $1B85 | reference: jp      #1bd8		; skip ahead
    DB $3A,$B7,$4D ; $1B88 | reference: ld      a,(#4db7)	; load A with 2nd difficulty flag
    DB $A7 ; $1B8B | reference: and     a		; is cruise elroy 2 active ?
    DB $CA,$A6,$1B ; $1B8C | reference: jp      z,#1ba6		; no, skip ahead
    DB $2A,$50,$4D ; $1B8F | reference: ld      hl,(#4d50)	; yes, load HL with speed bit patterns for second difficulty flag
    DB $29 ; $1B92 | reference: add     hl,hl		; double
    DB $22,$50,$4D ; $1B93 | reference: ld      (#4d50),hl	; store result
    DB $2A,$4E,$4D ; $1B96 | reference: ld      hl,(#4d4e)	; load HL with speed bit patterns for second difficulty flag
    DB $ED,$6A ; $1B99 | reference: adc     hl,hl		; double
    DB $22,$4E,$4D ; $1B9B | reference: ld      (#4d4e),hl	; store result.  have we exceeded the threshold ?
    DB $D0 ; $1B9E | reference: ret     nc		; no, return
    DB $21,$50,$4D ; $1B9F | reference: ld      hl,#4d50	; yes, load HL with movement bit patterns for second difficulty flag
    DB $34 ; $1BA2 | reference: inc     (hl)		; increase
    DB $C3,$D8,$1B ; $1BA3 | reference: jp      #1bd8		; skip ahead
    DB $3A,$B6,$4D ; $1BA6 | reference: ld      a,(#4db6)	; load A with 1st difficulty flag
    DB $A7 ; $1BA9 | reference: and     a		; is cruise elroy 1 active?
    DB $CA,$C4,$1B ; $1BAA | reference: jp      z,#1bc4		; no, skip ahead
    DB $2A,$54,$4D ; $1BAD | reference: ld      hl,(#4d54)	; yes, load HL with speed bit patterns for first difficulty flag
    DB $29 ; $1BB0 | reference: add     hl,hl		; double
    DB $22,$54,$4D ; $1BB1 | reference: ld      (#4d54),hl	; store result
    DB $2A,$52,$4D ; $1BB4 | reference: ld      hl,(#4d52)	; load HL with speed bit patterns for first difficulty flag
    DB $ED,$6A ; $1BB7 | reference: adc     hl,hl		; double
    DB $22,$52,$4D ; $1BB9 | reference: ld      (#4d52),hl	; store result.  have we exceeded the threshold ?
    DB $D0 ; $1BBC | reference: ret     nc		; no, return
    DB $21,$54,$4D ; $1BBD | reference: ld      hl,#4d54	; yes, load HL with speed bit patterns for first difficulty flag
    DB $34 ; $1BC0 | reference: inc     (hl)		; increase
    DB $C3,$D8,$1B ; $1BC1 | reference: jp      #1bd8		; skip ahead
    DB $2A,$58,$4D ; $1BC4 | reference: ld      hl,(#4d58)	; load HL with speed bit patterns for red ghost normal state
    DB $29 ; $1BC7 | reference: add     hl,hl		; double
    DB $22,$58,$4D ; $1BC8 | reference: ld      (#4d58),hl	; store result
    DB $2A,$56,$4D ; $1BCB | reference: ld      hl,(#4d56)	; load HL with  speed bit patterns for red ghost normal state
    DB $ED,$6A ; $1BCE | reference: adc     hl,hl		; double
    DB $22,$56,$4D ; $1BD0 | reference: ld      (#4d56),hl	; store result.  have we exceed the threshold ?
    DB $D0 ; $1BD3 | reference: ret     nc		; no, return
    DB $21,$58,$4D ; $1BD4 | reference: ld      hl,#4d58	; yes, load HL with speed bit patterns for red ghost normal state
    DB $34 ; $1BD7 | reference: inc     (hl)		; increase
    DB $21,$14,$4D ; $1BD8 | reference: ld      hl,#4d14	; load HL with red ghost Y tile changes address
    DB $7E ; $1BDB | reference: ld      a,(hl)		; load A with red ghost Y tile changes
    DB $A7 ; $1BDC | reference: and     a		; is the red ghost moving left to right or right to left ?
    DB $CA,$ED,$1B ; $1BDD | reference: jp      z,#1bed		; yes, skip ahead
    DB $3A,$00,$4D ; $1BE0 | reference: ld      a,(#4d00)	; load A with red ghost Y position
    DB $E6,$07 ; $1BE3 | reference: and     #07		; mask out bits, result is between 0 and 7
    DB $FE,$04 ; $1BE5 | reference: cp      #04		; == #04 ?  Is the red ghost in the middle of a tile where he can change direction?
    DB $CA,$F7,$1B ; $1BE7 | reference: jp      z,#1bf7		; yes, skip ahead
    DB $C3,$36,$1C ; $1BEA | reference: jp      #1c36		; no, jump ahead
    DB $3A,$01,$4D ; $1BED | reference: ld      a,(#4d01)	; load A with red ghost X position
    DB $E6,$07 ; $1BF0 | reference: and     #07		; mask bits.  result is between 0 and 7
    DB $FE,$04 ; $1BF2 | reference: cp      #04		; == #04 ? Is the red ghost in the middle of a tile where he can change direction?
    DB $C2,$36,$1C ; $1BF4 | reference: jp      nz,#1c36	; no, jump ahead
    DB $3E,$01 ; $1BF7 | reference: ld      a,#01		; A := #01
    DB $CD,$D0,$1E ; $1BF9 | reference: call    #1ed0		; check to see if red ghost is on the edge of the screen (tunnel)
    DB $38,$1B ; $1BFC | reference: jr      c,#1c19         ; yes, jump ahead
    DB $3A,$A7,$4D ; $1BFE | reference: ld      a,(#4da7)	; no, load A with red ghost blue flag (0=not blue)
    DB $A7 ; $1C01 | reference: and     a		; is the red ghost blue (edible) ?
    DB $CA,$0B,$1C ; $1C02 | reference: jp      z,#1c0b		; no, skip ahead
    DB $EF ; $1C05 | reference: rst     #28		; yes, insert task #0C to control red ghost movement when power pill active
    DB $0C ; $1C06 | reference: 00
    DB $00 ; $1C07
    DB $C3,$19,$1C ; $1C08 | reference: jp      #1c19		; skip ahead
    DB $2A,$0A,$4D ; $1C0B | reference: ld      hl,(#4d0a)	; else load HL with red tile position (Y,X)
    DB $CD,$52,$20 ; $1C0E | reference: call    #2052		; convert ghost Y,X position in HL to a color screen location
    DB $7E ; $1C11 | reference: ld      a,(hl)		; load A with color of screen location of ghost
    DB $FE,$1A ; $1C12 | reference: cp      #1a		; == #1A ?  (this color marks zones where ghosts cannot change direction, e.g. above the ghost house in pac-man)
    DB $28,$03 ; $1C14 | reference: jr      z,#1c19         ; yes, skip next step
    DB $EF ; $1C16 | reference: rst     #28		; no, insert task #08 to control red ghost AI
    DB $08 ; $1C17 | reference: 00
    DB $00 ; $1C18
    DB $CD,$FE,$1E ; $1C19 | reference: call    #1efe		; check for and handle red ghost direction reversals
    DB $DD,$21,$1E,$4D ; $1C1C | reference: ld      ix,#4d1e	; load IX with red ghost tile changes
    DB $FD,$21,$0A,$4D ; $1C20 | reference: ld      iy,#4d0a	; load IY with red ghost tile position
    DB $CD,$00,$20 ; $1C24 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$0A,$4D ; $1C27 | reference: ld      (#4d0a),hl	; store new result into red ghost tile position
    DB $2A,$1E,$4D ; $1C2A | reference: ld      hl,(#4d1e)	; load HL with red ghost tile changes
    DB $22,$14,$4D ; $1C2D | reference: ld      (#4d14),hl	; store into red ghost tile changes (A)
    DB $3A,$2C,$4D ; $1C30 | reference: ld      a,(#4d2c)	; load A with red ghost orientation
    DB $32,$28,$4D ; $1C33 | reference: ld      (#4d28),a	; store into previous red ghost orientation
    DB $DD,$21,$14,$4D ; $1C36 | reference: ld      ix,#4d14	; load IX with red ghost tile changes (A)
    DB $FD,$21,$00,$4D ; $1C3A | reference: ld      iy,#4d00	; load IY with red ghost position
    DB $CD,$00,$20 ; $1C3E | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$00,$4D ; $1C41 | reference: ld      (#4d00),hl	; store result into red ghost position
    DB $CD,$18,$20 ; $1C44 | reference: call    #2018		; convert sprite position into a tile position
    DB $22,$31,$4D ; $1C47 | reference: ld      (#4d31),hl	; store into red ghost tile position 2
    DB $C9 ; $1C4A | reference: ret			; return
    DB $3A,$A1,$4D ; $1C4B | reference: ld      a,(#4da1)	; load A with pink ghost substate
    DB $FE,$01 ; $1C4E | reference: cp      #01		; is pink ghost at home ?
    DB $C0 ; $1C50 | reference: ret     nz		; yes, return
    DB $3A,$AD,$4D ; $1C51 | reference: ld      a,(#4dad)	; else load A with pink ghost state
    DB $A7 ; $1C54 | reference: and     a		; is pink ghost alive ?
    DB $C0 ; $1C55 | reference: ret     nz		; no, return
    DB $2A,$33,$4D ; $1C56 | reference: ld      hl,(#4d33)	; load HL with pink ghost tile position 2
    DB $01,$9A,$4D ; $1C59 | reference: ld      bc,#4d9a	; load BC with address of aux var used by pink ghost to check positions
    DB $CD,$5A,$20 ; $1C5C | reference: call    #205a		; check to see if pink ghost has entered a tunnel slowdown area
    DB $3A,$9A,$4D ; $1C5F | reference: ld      a,(#4d9a)	; load A with aux var used by pink ghost to check positions
    DB $A7 ; $1C62 | reference: and     a		; is the pink ghost in a tunnel slowdown area ?
    DB $CA,$7D,$1C ; $1C63 | reference: jp      z,#1c7d		; no, skip ahead
    DB $2A,$6C,$4D ; $1C66 | reference: ld      hl,(#4d6c)	; else load HL with speed bit patterns for pink ghost tunnel areas
    DB $29 ; $1C69 | reference: add     hl,hl		; double it
    DB $22,$6C,$4D ; $1C6A | reference: ld      (#4d6c),hl	; store result
    DB $2A,$6A,$4D ; $1C6D | reference: ld      hl,(#4d6a)	; load HL with speed bit patterns for pink ghost tunnel areas
    DB $ED,$6A ; $1C70 | reference: adc     hl,hl		; double it
    DB $22,$6A,$4D ; $1C72 | reference: ld      (#4d6a),hl	; store result.   Have we exceeded the threshold ?
    DB $D0 ; $1C75 | reference: ret     nc		; no, return
    DB $21,$6C,$4D ; $1C76 | reference: ld      hl,#4d6c	; else load HL with address of speed bit patterns for pink ghost tunnel areas
    DB $34 ; $1C79 | reference: inc     (hl)		; increase
    DB $C3,$AF,$1C ; $1C7A | reference: jp      #1caf		; skip ahead
    DB $3A,$A8,$4D ; $1C7D | reference: ld      a,(#4da8)	; load A with pink ghost blue flag
    DB $A7 ; $1C80 | reference: and     a		; is the pink ghost blue ?
    DB $CA,$9B,$1C ; $1C81 | reference: jp      z,#1c9b		; no, skip ahead
    DB $2A,$68,$4D ; $1C84 | reference: ld      hl,(#4d68)	; yes, load HL with speed bit patterns for pink ghost blue state
    DB $29 ; $1C87 | reference: add     hl,hl		; double it
    DB $22,$68,$4D ; $1C88 | reference: ld      (#4d68),hl	; store result
    DB $2A,$66,$4D ; $1C8B | reference: ld      hl,(#4d66)	; load HL with speed bit patterns for pink ghost blue state
    DB $ED,$6A ; $1C8E | reference: adc     hl,hl		; double it
    DB $22,$66,$4D ; $1C90 | reference: ld      (#4d66),hl	; store result.  have we exceeded the threshold ?
    DB $D0 ; $1C93 | reference: ret     nc		; no, return
    DB $21,$68,$4D ; $1C94 | reference: ld      hl,#4d68	; yes, load HL with speed bit patterns for pink ghost blue state
    DB $34 ; $1C97 | reference: inc     (hl)		; increase
    DB $C3,$AF,$1C ; $1C98 | reference: jp      #1caf		; skip ahead
    DB $2A,$64,$4D ; $1C9B | reference: ld      hl,(#4d64)	; load HL with speed bit patterns for pink ghost normal state
    DB $29 ; $1C9E | reference: add     hl,hl		; double it
    DB $22,$64,$4D ; $1C9F | reference: ld      (#4d64),hl	; store result
    DB $2A,$62,$4D ; $1CA2 | reference: ld      hl,(#4d62)	; load HL with speed bit patterns for pink ghost normal state
    DB $ED,$6A ; $1CA5 | reference: adc     hl,hl		; double it
    DB $22,$62,$4D ; $1CA7 | reference: ld      (#4d62),hl	; store result.  have we exceeded the threshold ?
    DB $D0 ; $1CAA | reference: ret     nc		; no, return
    DB $21,$64,$4D ; $1CAB | reference: ld      hl,#4d64	; yes, load HL with speed bit patterns for pink ghost normal state
    DB $34 ; $1CAE | reference: inc     (hl)		; increase
    DB $21,$16,$4D ; $1CAF | reference: ld      hl,#4d16	; load HL with address for pink ghost Y tile changes
    DB $7E ; $1CB2 | reference: ld      a,(hl)		; load A with pink ghost Y tile changes
    DB $A7 ; $1CB3 | reference: and     a		; Is the pink ghost moving left-right or right-left ?
    DB $CA,$C4,$1C ; $1CB4 | reference: jp      z,#1cc4		; yes, skip ahead
    DB $3A,$02,$4D ; $1CB7 | reference: ld      a,(#4d02)	; no, load A with pink ghost Y position
    DB $E6,$07 ; $1CBA | reference: and     #07		; mask bits
    DB $FE,$04 ; $1CBC | reference: cp      #04		; is pink ghost in the middle of the tile ?
    DB $CA,$CE,$1C ; $1CBE | reference: jp      z,#1cce		; yes, skip ahead
    DB $C3,$0D,$1D ; $1CC1 | reference: jp      #1d0d		; no, jump ahead
    DB $3A,$03,$4D ; $1CC4 | reference: ld      a,(#4d03)	; load A with pink ghost X position
    DB $E6,$07 ; $1CC7 | reference: and     #07		; mask bits
    DB $FE,$04 ; $1CC9 | reference: cp      #04		; is pink ghost in the middle of the tile ?
    DB $C2,$0D,$1D ; $1CCB | reference: jp      nz,#1d0d	; no, skip ahead
    DB $3E,$02 ; $1CCE | reference: ld      a,#02		; yes, A := #02
    DB $CD,$D0,$1E ; $1CD0 | reference: call    #1ed0		; check to see if pink ghost is on the edge of the screen (tunnel)
    DB $38,$1B ; $1CD3 | reference: jr      c,#1cf0         ; yes, jump ahead
    DB $3A,$A8,$4D ; $1CD5 | reference: ld      a,(#4da8)	; no, load A with pink ghost blue flag (0=not blue)
    DB $A7 ; $1CD8 | reference: and     a		; is the pink ghost blue ?
    DB $CA,$E2,$1C ; $1CD9 | reference: jp      z,#1ce2		; no, skip ahead
    DB $EF ; $1CDC | reference: rst     #28		; yes, insert task to handle pink ghost movement when power pill active
    DB $0D ; $1CDD | reference: 00				; task data
    DB $00 ; $1CDE
    DB $C3,$F0,$1C ; $1CDF | reference: jp      #1cf0		; skip ahead
    DB $2A,$0C,$4D ; $1CE2 | reference: ld      hl,(#4d0c)	; load HL with pink ghost Y,X tile pos
    DB $CD,$52,$20 ; $1CE5 | reference: call    #2052		; convert ghost Y,X position in HL to a color screen location
    DB $7E ; $1CE8 | reference: ld      a,(hl)		; load A with color screen position of ghost
    DB $FE,$1A ; $1CE9 | reference: cp      #1a		; == #1A? (this color marks zones where ghosts cannot change direction, e.g. above the ghost house in pac-man)
    DB $28,$03 ; $1CEB | reference: jr      z,#1cf0         ; yes, skip next step
    DB $EF ; $1CED | reference: rst     #28		; insert task to handle pink ghost AI
    DB $09 ; $1CEE | reference: 00				; task data
    DB $00 ; $1CEF
    DB $CD,$25,$1F ; $1CF0 | reference: call    #1f25		; check for and handle when pink ghost reverses directions
    DB $DD,$21,$20,$4D ; $1CF3 | reference: ld      ix,#4d20	; load IX with pink ghost tile changes
    DB $FD,$21,$0C,$4D ; $1CF7 | reference: ld      iy,#4d0c	; load IY with pink ghost tile position
    DB $CD,$00,$20 ; $1CFB | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$0C,$4D ; $1CFE | reference: ld      (#4d0c),hl	; store new result into pink ghost tile position
    DB $2A,$20,$4D ; $1D01 | reference: ld      hl,(#4d20)	; load HL with pink ghost tile changes
    DB $22,$16,$4D ; $1D04 | reference: ld      (#4d16),hl	; store into pink ghost tile changes (A)
    DB $3A,$2D,$4D ; $1D07 | reference: ld      a,(#4d2d)	; load A with pink ghost orientation
    DB $32,$29,$4D ; $1D0A | reference: ld      (#4d29),a	; store into previous pink ghost orientation
    DB $DD,$21,$16,$4D ; $1D0D | reference: ld      ix,#4d16	; load IX with pink ghost tile changes (A)
    DB $FD,$21,$02,$4D ; $1D11 | reference: ld      iy,#4d02	; load IY with pink ghost position
    DB $CD,$00,$20 ; $1D15 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$02,$4D ; $1D18 | reference: ld      (#4d02),hl	; store result into pink ghost postion
    DB $CD,$18,$20 ; $1D1B | reference: call    #2018		; convert sprite position into a tile position
    DB $22,$33,$4D ; $1D1E | reference: ld      (#4d33),hl	; store into pink ghost tile position 2
    DB $C9 ; $1D21 | reference: ret     		; return
    DB $3A,$A2,$4D ; $1D22 | reference: ld      a,(#4da2)	; load A with blue ghost (inky) substate
    DB $FE,$01 ; $1D25 | reference: cp      #01		; is blue ghost at home ?
    DB $C0 ; $1D27 | reference: ret     nz		; yes, return
    DB $3A,$AE,$4D ; $1D28 | reference: ld      a,(#4dae)	; else load A with blue ghost (inky) state
    DB $A7 ; $1D2B | reference: and     a		; is inky alive ?
    DB $C0 ; $1D2C | reference: ret     nz		; no, return
    DB $2A,$35,$4D ; $1D2D | reference: ld      hl,(#4d35)	; load HL with inky tile position 2
    DB $01,$9B,$4D ; $1D30 | reference: ld      bc,#4d9b	; load BC with address of aux var used by inky to check positions
    DB $CD,$5A,$20 ; $1D33 | reference: call    #205a		; check to see if inky has entered a tunnel slowdown area
    DB $3A,$9B,$4D ; $1D36 | reference: ld      a,(#4d9b)	; load A with aux var used by inky to check positions
    DB $A7 ; $1D39 | reference: and     a		; is inky in a tunnel slowdown area?
    DB $CA,$54,$1D ; $1D3A | reference: jp      z,#1d54		; no, skip ahead
    DB $2A,$78,$4D ; $1D3D | reference: ld      hl,(#4d78)	; yes, load HL with speed bit patterns for inky tunnel areas
    DB $29 ; $1D40 | reference: add     hl,hl		; double it
    DB $22,$78,$4D ; $1D41 | reference: ld      (#4d78),hl	; store result
    DB $2A,$76,$4D ; $1D44 | reference: ld      hl,(#4d76)	; load HL with speed bit patterns for inky tunnel areas
    DB $ED,$6A ; $1D47 | reference: adc     hl,hl		; double it
    DB $22,$76,$4D ; $1D49 | reference: ld      (#4d76),hl	; store result.  have we exceeded the threshold?
    DB $D0 ; $1D4C | reference: ret     nc		; no, return
    DB $21,$78,$4D ; $1D4D | reference: ld      hl,#4d78	; yes, load HL with address of speed bit patterns for inky tunnel areas
    DB $34 ; $1D50 | reference: inc     (hl)		; increase
    DB $C3,$86,$1D ; $1D51 | reference: jp      #1d86		; skip ahead
    DB $3A,$A9,$4D ; $1D54 | reference: ld      a,(#4da9)	; load A with inky blue flag
    DB $A7 ; $1D57 | reference: and     a		; is inky edible ?
    DB $CA,$72,$1D ; $1D58 | reference: jp      z,#1d72		; no, skip ahead
    DB $2A,$74,$4D ; $1D5B | reference: ld      hl,(#4d74)	; yes, load HL with speed bit patterns for inky in blue state
    DB $29 ; $1D5E | reference: add     hl,hl		; double it
    DB $22,$74,$4D ; $1D5F | reference: ld      (#4d74),hl	; store result
    DB $2A,$72,$4D ; $1D62 | reference: ld      hl,(#4d72)	; load HL with speed bit patterns for inky in blue state
    DB $ED,$6A ; $1D65 | reference: adc     hl,hl		; double it
    DB $22,$72,$4D ; $1D67 | reference: ld      (#4d72),hl	; store result.  have we exceeded the threshold?
    DB $D0 ; $1D6A | reference: ret     nc		; no, return
    DB $21,$74,$4D ; $1D6B | reference: ld      hl,#4d74	; yes, load HL with speed bit patterns for inky in blue state
    DB $34 ; $1D6E | reference: inc     (hl)		; increase
    DB $C3,$86,$1D ; $1D6F | reference: jp      #1d86		; jump ahead
    DB $2A,$70,$4D ; $1D72 | reference: ld      hl,(#4d70)	; load HL with speed bit patterns for inky normal state
    DB $29 ; $1D75 | reference: add     hl,hl		; double it
    DB $22,$70,$4D ; $1D76 | reference: ld      (#4d70),hl	; store result
    DB $2A,$6E,$4D ; $1D79 | reference: ld      hl,(#4d6e)	; load HL with speed bit patterns for inky normal state
    DB $ED,$6A ; $1D7C | reference: adc     hl,hl		; double it
    DB $22,$6E,$4D ; $1D7E | reference: ld      (#4d6e),hl	; store result. have we exceeded the threshold ?
    DB $D0 ; $1D81 | reference: ret     nc		; no, return
    DB $21,$70,$4D ; $1D82 | reference: ld      hl,#4d70	; yes, load HL with speed bit patterns for inky normal state
    DB $34 ; $1D85 | reference: inc     (hl)		; increase
    DB $21,$18,$4D ; $1D86 | reference: ld      hl,#4d18	; load HL with address of inky Y tile changes
    DB $7E ; $1D89 | reference: ld      a,(hl)		; load A with inky Y tile changes
    DB $A7 ; $1D8A | reference: and     a		; is inky moving left-right or right left ?
    DB $CA,$9B,$1D ; $1D8B | reference: jp      z,#1d9b		; yes, skip ahead
    DB $3A,$04,$4D ; $1D8E | reference: ld      a,(#4d04)	; no, load A with inky Y position
    DB $E6,$07 ; $1D91 | reference: and     #07		; mask bits
    DB $FE,$04 ; $1D93 | reference: cp      #04		; is inky in the middle of a tile ?
    DB $CA,$A5,$1D ; $1D95 | reference: jp      z,#1da5		; yes, skip ahead
    DB $C3,$E4,$1D ; $1D98 | reference: jp      #1de4		; no, jump ahead
    DB $3A,$05,$4D ; $1D9B | reference: ld      a,(#4d05)	; load A with inky X position
    DB $E6,$07 ; $1D9E | reference: and     #07		; mask bits
    DB $FE,$04 ; $1DA0 | reference: cp      #04		; is inky in the middle of the tile ?
    DB $C2,$E4,$1D ; $1DA2 | reference: jp      nz,#1de4	; no, skip ahead
    DB $3E,$03 ; $1DA5 | reference: ld      a,#03		; yes, A := #03
    DB $CD,$D0,$1E ; $1DA7 | reference: call    #1ed0		; check to see if inky is on the edge of the screen (tunnel)
    DB $38,$1B ; $1DAA | reference: jr      c,#1dc7         ; yes, jump ahead
    DB $3A,$A9,$4D ; $1DAC | reference: ld      a,(#4da9)	; no, load A with inky blue flag (0 = not blue)
    DB $A7 ; $1DAF | reference: and     a		; is inky edible ?
    DB $CA,$B9,$1D ; $1DB0 | reference: jp      z,#1db9		; no, skip ahead
    DB $EF ; $1DB3 | reference: rst     #28		; yes, insert task to handle blue ghost (inky) movement when power pill active
    DB $0E ; $1DB4 | reference: 00
    DB $00 ; $1DB5
    DB $C3,$C7,$1D ; $1DB6 | reference: jp      #1dc7		; skip ahead
    DB $2A,$0E,$4D ; $1DB9 | reference: ld      hl,(#4d0e)	; load HL with inky tile position
    DB $CD,$52,$20 ; $1DBC | reference: call    #2052		; covert to color screen location
    DB $7E ; $1DBF | reference: ld      a,(hl)		; load A with color of screen location
    DB $FE,$1A ; $1DC0 | reference: cp      #1a		; == #1A ? (this color marks zones where ghosts cannot change direction, e.g. above the ghost house in pac-man)
    DB $28,$03 ; $1DC2 | reference: jr      z,#1dc7         ; yes, skip next step
    DB $EF ; $1DC4 | reference: rst     #28		; insert task to handle blue ghost (inky) AI
    DB $0A ; $1DC5 | reference: 00
    DB $00 ; $1DC6
    DB $CD,$4C,$1F ; $1DC7 | reference: call    #1f4c		; check for and handle when inky reverses directions
    DB $DD,$21,$22,$4D ; $1DCA | reference: ld      ix,#4d22	; load IX with inky tile changes
    DB $FD,$21,$0E,$4D ; $1DCE | reference: ld      iy,#4d0e	; load IY with inky tile position
    DB $CD,$00,$20 ; $1DD2 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$0E,$4D ; $1DD5 | reference: ld      (#4d0e),hl	; store new result into inky tile position
    DB $2A,$22,$4D ; $1DD8 | reference: ld      hl,(#4d22)	; load HL with inky tile changes
    DB $22,$18,$4D ; $1DDB | reference: ld      (#4d18),hl	; store into inky tile changes (A)
    DB $3A,$2E,$4D ; $1DDE | reference: ld      a,(#4d2e)	; load A with inky orientation
    DB $32,$2A,$4D ; $1DE1 | reference: ld      (#4d2a),a	; store into inky previous orientation
    DB $DD,$21,$18,$4D ; $1DE4 | reference: ld      ix,#4d18	; load IX with inky tile changes (A)
    DB $FD,$21,$04,$4D ; $1DE8 | reference: ld      iy,#4d04	; load IY with inky position
    DB $CD,$00,$20 ; $1DEC | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$04,$4D ; $1DEF | reference: ld      (#4d04),hl	; store result into inky position
    DB $CD,$18,$20 ; $1DF2 | reference: call    #2018		; convert sprite position into a tile position
    DB $22,$35,$4D ; $1DF5 | reference: ld      (#4d35),hl	; store into inky tile position 2
    DB $C9 ; $1DF8 | reference: ret     		; return
    DB $3A,$A3,$4D ; $1DF9 | reference: ld      a,(#4da3)	; load A with orange ghost substate
    DB $FE,$01 ; $1DFC | reference: cp      #01		; is orange ghost at home ?
    DB $C0 ; $1DFE | reference: ret     nz		; yes, return
    DB $3A,$AF,$4D ; $1DFF | reference: ld      a,(#4daf)	; else load A with orange ghost state
    DB $A7 ; $1E02 | reference: and     a		; is orange ghost alive ?
    DB $C0 ; $1E03 | reference: ret     nz		; no, return
    DB $2A,$37,$4D ; $1E04 | reference: ld      hl,(#4d37)	; load HL with orange ghost tile position 2
    DB $01,$9C,$4D ; $1E07 | reference: ld      bc,#4d9c	; load BC with address of aux var used by orange ghost to check positions
    DB $CD,$5A,$20 ; $1E0A | reference: call    #205a		; check to see if orange ghost has entered a tunnel slowdown area
    DB $3A,$9C,$4D ; $1E0D | reference: ld      a,(#4d9c)	; load A with aux var used by orange ghost to check positions
    DB $A7 ; $1E10 | reference: and     a		; is the orange ghost in a tunnel slowdown area?
    DB $CA,$2B,$1E ; $1E11 | reference: jp      z,#1e2b		; no, skip ahead
    DB $2A,$84,$4D ; $1E14 | reference: ld      hl,(#4d84)	; yes, load HL with speed bit patterns for orange ghost tunnel areas
    DB $29 ; $1E17 | reference: add     hl,hl		; double it
    DB $22,$84,$4D ; $1E18 | reference: ld      (#4d84),hl	; store result
    DB $2A,$82,$4D ; $1E1B | reference: ld      hl,(#4d82)	; load HL with speed bit patterns for orange ghost tunnel areas
    DB $ED,$6A ; $1E1E | reference: adc     hl,hl		; double it
    DB $22,$82,$4D ; $1E20 | reference: ld      (#4d82),hl	; store result.  have we exceeded the threshold?
    DB $D0 ; $1E23 | reference: ret     nc		; no, return
    DB $21,$84,$4D ; $1E24 | reference: ld      hl,#4d84	; yes, load HL with speed bit patterns for orange ghost tunnel areas
    DB $34 ; $1E27 | reference: inc     (hl)		; increase
    DB $C3,$5D,$1E ; $1E28 | reference: jp      #1e5d		; skip ahead
    DB $3A,$AA,$4D ; $1E2B | reference: ld      a,(#4daa)	; load A with orange ghost blue flag
    DB $A7 ; $1E2E | reference: and     a		; is the orange ghost blue ( edible ) ?
    DB $CA,$49,$1E ; $1E2F | reference: jp      z,#1e49		; no, skip ahead
    DB $2A,$80,$4D ; $1E32 | reference: ld      hl,(#4d80)	; yes, load HL with speed bit patterns for orange ghost blue state
    DB $29 ; $1E35 | reference: add     hl,hl		; double it
    DB $22,$80,$4D ; $1E36 | reference: ld      (#4d80),hl	; store result
    DB $2A,$7E,$4D ; $1E39 | reference: ld      hl,(#4d7e)	; load HL with speed bit patterns for orange ghost blue state
    DB $ED,$6A ; $1E3C | reference: adc     hl,hl		; double it
    DB $22,$7E,$4D ; $1E3E | reference: ld      (#4d7e),hl	; store result.  have we exceeded the threshold ?
    DB $D0 ; $1E41 | reference: ret     nc		; no, return
    DB $21,$80,$4D ; $1E42 | reference: ld      hl,#4d80	; yes, load HL with speed bit patterns for orange ghost blue state
    DB $34 ; $1E45 | reference: inc     (hl)		; increase
    DB $C3,$5D,$1E ; $1E46 | reference: jp      #1e5d		; skip ahead
    DB $2A,$7C,$4D ; $1E49 | reference: ld      hl,(#4d7c)	; load HL with speed bit patterns for orange ghost normal state
    DB $29 ; $1E4C | reference: add     hl,hl		; double it
    DB $22,$7C,$4D ; $1E4D | reference: ld      (#4d7c),hl	; store result
    DB $2A,$7A,$4D ; $1E50 | reference: ld      hl,(#4d7a)	; load HL with speed bit patterns for orange ghost normal state
    DB $ED,$6A ; $1E53 | reference: adc     hl,hl		; double it
    DB $22,$7A,$4D ; $1E55 | reference: ld      (#4d7a),hl	; store result.  have we exceeded the threshold ?
    DB $D0 ; $1E58 | reference: ret     nc		; no, return
    DB $21,$7C,$4D ; $1E59 | reference: ld      hl,#4d7c	; yes, load HL with speed bit patterns for orange ghost normal state
    DB $34 ; $1E5C | reference: inc     (hl)		; increase
    DB $21,$1A,$4D ; $1E5D | reference: ld      hl,#4d1a	; load HL with address for orange ghost Y tile changes
    DB $7E ; $1E60 | reference: ld      a,(hl)		; load A with orange ghost Y tile changes
    DB $A7 ; $1E61 | reference: and     a		; is the orange ghost moving left-right or right-left ?
    DB $CA,$72,$1E ; $1E62 | reference: jp      z,#1e72		; yes, skip ahead
    DB $3A,$06,$4D ; $1E65 | reference: ld      a,(#4d06)	; no, load A with orange ghost Y position
    DB $E6,$07 ; $1E68 | reference: and     #07		; mask bits
    DB $FE,$04 ; $1E6A | reference: cp      #04		; is orange ghost in the middle of the tile ?
    DB $CA,$7C,$1E ; $1E6C | reference: jp      z,#1e7c		; yes, skip ahead
    DB $C3,$BB,$1E ; $1E6F | reference: jp      #1ebb		; no, jump ahead
    DB $3A,$07,$4D ; $1E72 | reference: ld      a,(#4d07)	; load A with orange ghost X position
    DB $E6,$07 ; $1E75 | reference: and     #07		; mask bits
    DB $FE,$04 ; $1E77 | reference: cp      #04		; is orange ghost in the middle of the tile ?
    DB $C2,$BB,$1E ; $1E79 | reference: jp      nz,#1ebb	; no, skip ahead
    DB $3E,$04 ; $1E7C | reference: ld      a,#04		; yes, A := #04
    DB $CD,$D0,$1E ; $1E7E | reference: call    #1ed0		; check to see if orange ghost is on the edge of the screen (tunnel)
    DB $38,$1B ; $1E81 | reference: jr      c,#1e9e         ; yes, jump ahead
    DB $3A,$AA,$4D ; $1E83 | reference: ld      a,(#4daa)	; no, load A with orange ghost blue flag (0 = not blue)
    DB $A7 ; $1E86 | reference: and     a		; is the orange ghost blue (edible) ?
    DB $CA,$90,$1E ; $1E87 | reference: jp      z,#1e90		; no, skip ahead
    DB $EF ; $1E8A | reference: rst     #28		; yes, insert task to handle orange ghost movement when power pill active
    DB $0F ; $1E8B | reference: 00				; task data
    DB $00 ; $1E8C
    DB $C3,$9E,$1E ; $1E8D | reference: jp      #1e9e		; skip ahead
    DB $2A,$10,$4D ; $1E90 | reference: ld      hl,(#4d10)	; load HL with orange ghost Y,X tile position
    DB $CD,$52,$20 ; $1E93 | reference: call    #2052		; covert Y,X position in HL to color screen location
    DB $7E ; $1E96 | reference: ld      a,(hl)		; load A with color screen position of ghost
    DB $FE,$1A ; $1E97 | reference: cp      #1a		; == #1A ((this color marks zones where ghosts cannot change direction, e.g. above the ghost house in pac-man)
    DB $28,$03 ; $1E99 | reference: jr      z,#1e9e         ; yes, skip next step
    DB $EF ; $1E9B | reference: rst     #28		; insert task to control orange ghost AI
    DB $0B ; $1E9C | reference: 00				; task data
    DB $00 ; $1E9D
    DB $CD,$73,$1F ; $1E9E | reference: call    #1f73		; check for and handle when orange ghost reverses directions
    DB $DD,$21,$24,$4D ; $1EA1 | reference: ld      ix,#4d24	; load IX with orange ghost tile changes
    DB $FD,$21,$10,$4D ; $1EA5 | reference: ld      iy,#4d10	; load IY with orange ghost tile position
    DB $CD,$00,$20 ; $1EA9 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$10,$4D ; $1EAC | reference: ld      (#4d10),hl	; store result into orange ghost tile position
    DB $2A,$24,$4D ; $1EAF | reference: ld      hl,(#4d24)	; load HL with orange ghost tile changes
    DB $22,$1A,$4D ; $1EB2 | reference: ld      (#4d1a),hl	; store into orange ghost tile changes (A)
    DB $3A,$2F,$4D ; $1EB5 | reference: ld      a,(#4d2f)	; load A with orange ghost orientation
    DB $32,$2B,$4D ; $1EB8 | reference: ld      (#4d2b),a	; store into previous orange ghost orientation
    DB $DD,$21,$1A,$4D ; $1EBB | reference: ld      ix,#4d1a	; load IX with orange ghost tile changes (A)
    DB $FD,$21,$06,$4D ; $1EBF | reference: ld      iy,#4d06	; load IY with orange ghost position
    DB $CD,$00,$20 ; $1EC3 | reference: call    #2000		; HL := (IX) + (IY)
    DB $22,$06,$4D ; $1EC6 | reference: ld      (#4d06),hl	; store result into orange ghost position
    DB $CD,$18,$20 ; $1EC9 | reference: call    #2018		; convert sprite position into a tile position
    DB $22,$37,$4D ; $1ECC | reference: ld      (#4d37),hl	; store into orange ghost tile position 2
    DB $C9 ; $1ECF | reference: ret			; return
    DB $87 ; $1ED0 | reference: add     a,a		; A := A * 2
    DB $4F ; $1ED1 | reference: ld      c,a		; copy to C
    DB $06,$00 ; $1ED2 | reference: ld      b,#00		; B := #00
    DB $21,$09,$4D ; $1ED4 | reference: ld      hl,#4d09	; load HL with pacman X position address
    DB $09 ; $1ED7 | reference: add     hl,bc		; add offset to HL.  HL how has the ghost/pacman tile position address
    DB $7E ; $1ED8 | reference: ld      a,(hl)		; load A with ghost/pacman tile X position
    DB $FE,$1D ; $1ED9 | reference: cp      #1d		; has the ghost moved off the far right side of the screen?
    DB $C2,$E3,$1E ; $1EDB | reference: jp      nz,#1ee3	; no, skip next 2 steps
    DB $36,$3D ; $1EDE | reference: ld      (hl),#3d	; yes, change ghost/pacman X position to far left side of screen
    DB $C3,$FC,$1E ; $1EE0 | reference: jp      #1efc		; jump ahead, set carry flag and return
    DB $FE,$3E ; $1EE3 | reference: cp      #3e		; has the ghost/pacman moved off the far left side of the screen ?
    DB $C2,$ED,$1E ; $1EE5 | reference: jp      nz,#1eed	; no, skip next 2 steps
    DB $36,$1E ; $1EE8 | reference: ld      (hl),#1e	; yes, change ghost/pacman X position to far right side of screen
    DB $C3,$FC,$1E ; $1EEA | reference: jp      #1efc		; jump ahead, set carry flag and return
    DB $06,$21 ; $1EED | reference: ld      b,#21		; B := #21
    DB $90 ; $1EEF | reference: sub     b		; subtract from ghost/pacman X position.  is the ghost on the far right edge ?
    DB $DA,$FC,$1E ; $1EF0 | reference: jp      c,#1efc		; yes, set carry flag and return
    DB $7E ; $1EF3 | reference: ld      a,(hl)		; else load A with ghost/pacman tile X position
    DB $06,$3B ; $1EF4 | reference: ld      b,#3b		; B := #3B
    DB $90 ; $1EF6 | reference: sub     b		; subtract.  is the ghost/pacman on the far left edge?
    DB $D2,$FC,$1E ; $1EF7 | reference: jp      nc,#1efc	; yes, set carry flag and return
    DB $A7 ; $1EFA | reference: and     a		; else clear carry flag
    DB $C9 ; $1EFB | reference: ret			; return
    DB $37 ; $1EFC | reference: scf			; set carry flag
    DB $C9 ; $1EFD | reference: ret			; return
    DB $3A,$B1,$4D ; $1EFE | reference: ld      a,(#4db1)	; load A with red ghost change orientation flag
    DB $A7 ; $1F01 | reference: and     a		; is the red ghost reversing direction ?
    DB $C8 ; $1F02 | reference: ret     z		; no, return
    DB $AF ; $1F03 | reference: xor     a		; yes, A := #00
    DB $32,$B1,$4D ; $1F04 | reference: ld      (#4db1),a	; clear red ghost change orientation flag
    DB $21,$FF,$32 ; $1F07 | reference: ld      hl,#32ff	; load HL with table data - tile differences tables for movements
    DB $3A,$28,$4D ; $1F0A | reference: ld      a,(#4d28)	; load A with previous red ghost orientation
    DB $EE,$02 ; $1F0D | reference: xor     #02		; toggle bit 1
    DB $32,$2C,$4D ; $1F0F | reference: ld      (#4d2c),a	; store into red ghost orientation
    DB $47 ; $1F12 | reference: ld      b,a		; copy to B
    DB $DF ; $1F13 | reference: rst     #18		; load HL with tile difference for movements based on table at #32FF
    DB $22,$1E,$4D ; $1F14 | reference: ld      (#4d1e),hl	; store into red ghost tile changes
    DB $3A,$02,$4E ; $1F17 | reference: ld      a,(#4e02)	; load A with main routine 1, subroutine #
    DB $FE,$22 ; $1F1A | reference: cp      #22		; == #22 ?
    DB $C0 ; $1F1C | reference: ret     nz		; no, return
    DB $22,$14,$4D ; $1F1D | reference: ld      (#4d14),hl	; yes, store movement into alternate red ghost tile changes
    DB $78 ; $1F20 | reference: ld      a,b		; load A with red ghost orientation
    DB $32,$28,$4D ; $1F21 | reference: ld      (#4d28),a	; store into previous red ghost orientation
    DB $C9 ; $1F24 | reference: ret			; return
    DB $3A,$B2,$4D ; $1F25 | reference: ld      a,(#4db2)	; load A with pink ghost change orientation flag
    DB $A7 ; $1F28 | reference: and     a		; is the pink ghost reversing direction ?
    DB $C8 ; $1F29 | reference: ret     z		; no, return
    DB $AF ; $1F2A | reference: xor     a		; yes, A := #00
    DB $32,$B2,$4D ; $1F2B | reference: ld      (#4db2),a	; clear pink ghost change orientation flag
    DB $21,$FF,$32 ; $1F2E | reference: ld      hl,#32ff	; load HL with table data - tile differences tables for movements
    DB $3A,$29,$4D ; $1F31 | reference: ld      a,(#4d29)	; load A with previous pink ghost orientation
    DB $EE,$02 ; $1F34 | reference: xor     #02		; flip bit #1
    DB $32,$2D,$4D ; $1F36 | reference: ld      (#4d2d),a	; store into pink ghost orientation
    DB $47 ; $1F39 | reference: ld      b,a		; copy to B
    DB $DF ; $1F3A | reference: rst     #18		; load HL with new direction tile offsets
    DB $22,$20,$4D ; $1F3B | reference: ld      (#4d20),hl	; store into pink ghost tile offsets
    DB $3A,$02,$4E ; $1F3E | reference: ld      a,(#4e02)	; load A with main routine 1, subroutine #
    DB $FE,$22 ; $1F41 | reference: cp      #22		; == #22 (check for demo mode, pac-man only, when pac-man is chased by 4 ghosts on title screen)
    DB $C0 ; $1F43 | reference: ret     nz		; no, return
    DB $22,$16,$4D ; $1F44 | reference: ld      (#4d16),hl	; yes, store new direction tile offsets into alternate pink ghost tile changes
    DB $78 ; $1F47 | reference: ld      a,b		; load A with pink ghost orientation
    DB $32,$29,$4D ; $1F48 | reference: ld      (#4d29),a	; store into previous pink ghost direction
    DB $C9 ; $1F4B | reference: ret     		; return
    DB $3A,$B3,$4D ; $1F4C | reference: ld      a,(#4db3)	; load A with blue ghost (inky) change orientation flag
    DB $A7 ; $1F4F | reference: and     a		; is inky reversing direction ?
    DB $C8 ; $1F50 | reference: ret     z		; no, return
    DB $AF ; $1F51
    DB $32,$B3,$4D ; $1F52 | reference: ld      (#4db3),a	; clear inky ghost change orienation flag
    DB $21,$FF,$32 ; $1F55 | reference: ld      hl,#32ff	; load HL with table data - tile differences tables for movements
    DB $3A,$2A,$4D ; $1F58 | reference: ld      a,(#4d2a)	; load A with previous inky orientation
    DB $EE,$02 ; $1F5B | reference: xor     #02		; flip bit #1
    DB $32,$2E,$4D ; $1F5D | reference: ld      (#4d2e),a	; store into inky orientation
    DB $47 ; $1F60 | reference: ld      b,a		; copy to B
    DB $DF ; $1F61 | reference: rst     #18		; load HL with new direction tile offsets
    DB $22,$22,$4D ; $1F62 | reference: ld      (#4d22),hl	; store into inky ghost tile offsets
    DB $3A,$02,$4E ; $1F65 | reference: ld      a,(#4e02)	; load A with main routine 1, subroutine #
    DB $FE,$22 ; $1F68 | reference: cp      #22		; == #22 ? (check for demo mode, pac-man only, when pac-man is chased by 4 ghosts on title screen)
    DB $C0 ; $1F6A | reference: ret     nz		; no, return
    DB $22,$18,$4D ; $1F6B | reference: ld      (#4d18),hl	; yes, store new direction tile offsets into alternate inky ghost tile changes
    DB $78 ; $1F6E | reference: ld      a,b		; load A with inky orientation
    DB $32,$2A,$4D ; $1F6F | reference: ld      (#4d2a),a	; store into previous inky direction
    DB $C9 ; $1F72 | reference: ret			; return
    DB $3A,$B4,$4D ; $1F73 | reference: ld      a,(#4db4)	; load A with orange ghost change orientation flag
    DB $A7 ; $1F76 | reference: and     a		; is orange ghost reversing direction ?
    DB $C8 ; $1F77 | reference: ret     z		; no, return
    DB $AF ; $1F78 | reference: xor     a		; yes, A := #00
    DB $32,$B4,$4D ; $1F79 | reference: ld      (#4db4),a	; clear orange ghost change orientation flag
    DB $21,$FF,$32 ; $1F7C | reference: ld      hl,#32ff	; load HL with table data - tile differences tables for movements
    DB $3A,$2B,$4D ; $1F7F | reference: ld      a,(#4d2b)	; load A with previous orange ghost orienation
    DB $EE,$02 ; $1F82 | reference: xor     #02		; flip bit #1
    DB $32,$2F,$4D ; $1F84 | reference: ld      (#4d2f),a	; store into orange ghost orienation
    DB $47 ; $1F87 | reference: ld      b,a		; copy to B
    DB $DF ; $1F88 | reference: rst     #18		; load HL with new direction tile offsets
    DB $22,$24,$4D ; $1F89 | reference: ld      (#4d24),hl	; store into orange ghost tile offsets
    DB $3A,$02,$4E ; $1F8C | reference: ld      a,(#4e02)	; load A with main routine 1, subroutine #
    DB $FE,$22 ; $1F8F | reference: cp      #22		; == #22 ? (check for demo mode, pac-man only, when pac-man is chased by 4 ghosts on title screen)
    DB $C0 ; $1F91 | reference: ret     nz		; no, return
    DB $22,$1A,$4D ; $1F92 | reference: ld      (#4d1a),hl	; yes, store new direction tile offsets into alternate orange ghost tile changes
    DB $78 ; $1F95 | reference: ld      a,b		; load A with orange ghost orienation
    DB $32,$2B,$4D ; $1F96 | reference: ld      (#4d2b),a	; store into previous orange ghost direction
    DB $C9 ; $1F99 | reference: ret     		; return
    ASSERT $ == $1F9A
; $1F9A-$1FFC was zero-filled, unreachable slack in the reconstructed fast chip.
; No daughterboard overlay or decode trap covers this region. Both CPU banks
; see the same helper here. Pac-Man's fast gate at $180B stays byte-for-byte.
;
; Caller $1017 runs twice per video frame. Keep both stock ghost passes,
; then add fractional non-blue passes selected by overall board $4E13.
; Targets are +33%, +50%, +60%, +70% relative to STOCK BOARD-1 normal ghosts,
; not multipliers on top of the original game's rising difficulty speeds.
; Original normal populations are 15/32, 17/32, 19/32 (boards 1, 2-4, 5+).
; First five boards all retain the CURRENT board1 target, exactly +33%.
; Bonus fractions33/100,59/340,19/380 cancel native populations15/17/19.
; Boards6-18 use7/38;19-36 use10/38;37-54 use13/38 extra passes.
; Blinky still selects his original Elroy masks: preserve each board's
; proportional low-dot boost. Blue/tunnel mask selection stays in stock code.
;
; $4FC0-4FC1 is a16-bit fractional phase; $4FC2 remembers the previous board.
; All three bytes are above the downward
; growing stack (initial SP=4FC0). Stock code leaves $4FC0-$4FEF unused;
; startup clears this RAM. The U6 selector resets phase on board changes.
; The U6 helpers occupy unused trailer $97C4+, after the terminal JP at
; $97C1. Original unused credit text is retained in the canonical tree.
; Home/returning-eye handlers run earlier at $1022-$102B and are not repeated.
GHOST_PASS EQU $97C4
GHOST_SPEED_TIER EQU $97D0
GHOSTS_BY_BOARD:
    CALL GHOST_PASS
    LD A,($4E00)
    CP $03                     ; active game only; retain attract/intermissions.
    RET NZ
    LD A,($4E04)
    CP $03                     ; retain ready, death, level-end and service flow.
    RET NZ
    CALL GHOST_SPEED_TIER      ; BC=denominator, DE=bonus numerator; board resets phase.
    LD HL,($4FC0)
    ADD HL,DE
    OR A
    SBC HL,BC
    JR NC,GHOST_BONUS_DUE
    ADD HL,BC
    LD ($4FC0),HL
    RET
GHOST_BONUS_DUE:
    LD ($4FC0),HL              ; at most one extra pass per slice, fraction always<1.
    CALL CHECK_GHOST_CONTACT    ; don't step through a collision before bonus.
    LD A,($4DA4)
    OR A
    RET NZ                     ; preserve death/eaten-ghost handoff and awards.
    CALL NON_BLUE_PASS
    JP CHECK_GHOST_CONTACT     ; catch contact after the additional pixel step.
NON_BLUE_PASS:
    LD A,($4DA7)               ; each ghost may leave blue state independently.
    OR A
    CALL Z,$1B36               ; Blinky gets bonus only while not frightened.
    LD A,($4DA8)
    OR A
    CALL Z,$1C4B               ; Pinky.
    LD A,($4DA9)
    OR A
    CALL Z,$1D22               ; Inky.
    LD A,($4DAA)
    OR A
    CALL Z,$1DF9               ; Sue.
    RET
CHECK_GHOST_CONTACT:
    CALL $171D                 ; tile collision, death/ghost score and sound bit.
    JP $1789                   ; frightened pixel collision, same stock handler.
    ASSERT $ <= $1FEE
    DS $1FEE-$,$00             ; retain the sprite helper ABI used elsewhere.
EFFECTIVE_SPRITE_ORIENTATION:
    PUSH BC
    CALL $0F3C
    LD B,A
    LD A,($4E72)
    LD C,A
    LD A,($4E09)
    AND C
    XOR B
    POP BC
    RET
    ASSERT $ == $1FFE
    DS $1FFE-$,$00
; Generated independently for the two byte lanes by build.ps1's two passes.
; The startup JR NZ at $301A remains enabled; no post-assembly binary patching.
    DB CHECKSUM_EVEN,CHECKSUM_ODD
    ASSERT $ == $2000
