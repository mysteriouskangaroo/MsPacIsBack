; U5 variation in decoded CPU order $8000-$87FF.
; Build scrambles this assembly back to the physical 2048-byte daughterboard chip.
; Low-ROM overlays below are named by their destination; other regions remain DB.
    ORG $8000
CHIP_U5_DECODED_START:
    DB $C9 ; $8000
; Overlay at 2419: draw mirrored maze walls through the rotation-aware renderer.
    JP $BE5C
    DB $CD,$6A,$94,$0A,$4E,$34,$C9,$C3,$5C,$3E,$E7,$5F ; $8004
    DB $D2,$4D,$C9,$C3,$78,$36,$3A,$00,$C3,$35,$34,$E7,$1A,$21,$40,$21 ; $8010
    DB $AF,$32,$D4,$4D,$C9,$00,$00,$22,$2A,$10,$4D,$CD,$5E,$95,$11,$40 ; $8020
    ASSERT $ == $8030
BONUS_POINTS_FRAME:
    JP BONUS_POINTS_FRAME_BODY
RISK_HISTORY:
    LD A,($4E13)               ; zero-based overall board, including board256.
    CP $05
    JP NC,HISTORY_LAST_FIVE
    INC A
    LD B,A                     ; opening boards1-5 draw that many icons.
    XOR A                      ; first fixed-stage pair.
HISTORY_POINTER:
    LD DE,GALAXIAN_HISTORY_TABLE
    ADD A,A                    ; index at most11; low-byte addition cannot carry.
    ADD A,E
    LD E,A
    JP $2BFD                   ; stock bounded draw/clear loop.
    DS $8048-$,$FF
    DB $4E,$36,$00,$3E,$36,$11,$59,$01 ; death overlay1348: use original36, free3E for7650.
    DB $3A,$2C,$4D,$CD,$61,$95,$CD,$66 ; $8050
; Overlay at 2448: draw the current player's dot map.
    JP $BE5F
    DB $C3,$7C,$94,$4E,$FD ; $805B
    ASSERT $ == $8060
GALAXIAN_HISTORY_TABLE:
    DB $90,$14,$94,$0F,$98,$15,$9C,$07
    DB $A0,$14,$A4,$17,$A8,$16,$A8,$16 ; banana on BOTH boards7 and8.
    DB $78,$09                  ; fixed Galaxian moves to board9.
RISK_HISTORY_PAIRS:
    DB $7C,$14,$7D,$17,$7E,$16,$7F,$09 ; ?apple,?pear,?banana,?Galaxian.
    ASSERT $ == $807A
RISK_ICON_LOOKUP:
    JP $BE40                   ; make room for the ninth fixed history pair.
    DS $8080-$,$FF
    DB $00,$40 ; $8080
; Overlay at 248A: save the current player's remaining dots.
    JP $BE62
    DB $4E,$FD,$21,$36,$0D,$1E,$C9,$C3,$9C,$86,$C9 ; $8085
    DB $4D,$CD,$61,$95,$CD,$66,$29,$22,$32,$D1,$4D,$21,$AC,$4E,$CB,$F6 ; $8090
    DB $08,$4E ; $80A0: finish original LD A,(4E08) at $2297.
    JP $21D0                   ; overlay $229A: ACT 4 wrapper for the second Act III.
    DB $BE,$22,$0C             ; $80A5: finish the preceding overlay.
; Overlay19A8-19AF: relocated original19CD initialization, then item lookup.
; Base6F and this daughterboard window must agree; no new overlay is added.
    ASSERT $ == $80A8
    LD A,$FF
    LD ($4D9D),A
    JP $19D2
    ASSERT $ == $80B0
HISTORY_NEXT_PAIR:
    INC DE
    LD A,E
    CP $7A                     ; after the fourth risk-stage pair, wrap the cycle.
    JR NZ,HISTORY_PAIR_READY
    LD E,$72
HISTORY_PAIR_READY:
    INC HL
    INC HL
    RET
    ASSERT $ == $80BB
RISK_ICON_INDEX_READ:
    RST $10                    ; native quartet base A0/A4/A8/78.
    POP HL
    JP RISK_ICON_NATIVE
    DS $80C0-$,$FF
    DB $78,$FE,$02,$3E,$1F,$C3,$80,$95,$4D,$C3,$C5,$86,$C9,$38,$08,$1E ; $80C0
    DB $D2,$C3,$97,$97,$DD,$21,$CC,$4E,$09,$07,$FD,$35,$00,$C9,$06,$19 ; $80D0
    DB $91,$4E,$21,$7D,$96,$DD,$21,$DC,$E3,$95,$A1,$2B,$75,$26,$B2,$26 ; $80E0
    ASSERT $ == $80F0
RISK_HISTORY_ICON:
    CP $7C
    JP C,$2B8F
    CP $80
    JP NC,$2B8F                ; all original fixed-stage icons unchanged.
    PUSH BC
    LD C,A                     ; requested top-left corner7C..7F.
    JP RISK_ICON_LOOKUP
    DS $8100-$,$FF
    ASSERT $ == $8100
    DB $08,$00,$16,$00,$01,$00,$02,$00 ; original8100-8107 overlay storage.
    ASSERT $ == $8108
RISK_HISTORY_COLOR:
    CALL $2B80                 ; native palette for all four quadrants.
    JP RISK_COLOR_CORNER
    DS $8110-$,$FF
    DB $50,$50,$76,$13,$6B,$62,$1B,$CB,$32,$BC,$4E,$18,$06,$32,$CC,$4E ; $8110
    DB $44,$C3,$24,$95,$20,$02,$3E,$00 ; original8120-8127 overlay storage.
    ASSERT $ == $8128
SELECT_ENERGIZER_BONUS:
    CALL $9504                 ; refresh current-player4E34..37 from live mapped tiles.
    LD HL,$4E34
    LD BC,$0400
COUNT_LIVE_ENERGIZERS:
    LD A,(HL)
    CP $14                     ; blinking changes color only; glyph14 remains present.
    JR NZ,ENERGIZER_ABSENT
    INC C
ENERGIZER_ABSENT:
    INC HL
    DJNZ COUNT_LIVE_ENERGIZERS
    LD A,($4E13)
    DEC A                      ; risk cycle begins at overall board10.
    JR RISK_BONUS_INDEX
    DS $8140-$,$FF
    DB $34,$4E,$C3,$EC,$94,$ED,$A0,$11,$C3,$6F,$36,$00,$02,$C9,$AF,$02 ; $8140
    ASSERT $ == $8150
RISK_BONUS_INDEX:
    AND $03                    ; board10 phase0, then1,2,3, repeating.
    ADD A,C                    ; index = phase + live remaining0..4.
    JP BONUS_INDEX_READY
    ASSERT $ == $8156
RISK_ICON_NATIVE:
    CALL $2B8F                 ; draw exact full-sized native quartet.
    INC L                      ; bounded HUD low byte02..0C -> top-left.
    JP RISK_ICON_CORNER
    DS $8160-$,$FF
    DB $73,$02                 ; original2D60 store finishes here.
    JP $1670                   ; overlay2D62: Act6 selects Chase; ordinary364E unchanged.
    DB $0C,$DD,$35,$A7,$ED,$52,$C0,$AF,$00,$3C,$32
    ASSERT $ == $8170
BONUS_POINTS_FRAME_BODY:
    LD C,A
    CP $0D
    LD A,$3E
    RET Z
    LD A,C
    ADD A,$02
    RET
    ASSERT $ == $817A
RISK_COLOR_WHITE:
    INC L
    LD (HL),$13                ; Galaxian corner only: red/yellow/white.
    DEC L
    RET
    DS $8180-$,$FF
    DB $E5,$21,$64,$40,$C3,$04,$95,$ED,$C9,$C3,$B1,$86,$C9,$07,$FE,$06 ; $8180
    DB $2A,$0E,$4D,$CD,$59,$95,$11,$40,$A6,$CB,$C7,$77,$C9,$C3,$EE,$86 ; $8190
    DB $4E                     ; $81A0: finish LD A,(4E07) in the enabled overlay.
    JP CHASE_DOUBLE_STEP       ; $21A1: only Act II uses two script ticks/frame.
    DB $41,$E7,$C2,$21,$CD,$00,$10,$18,$07,$1C,$CD,$42 ; $81A4
    ASSERT $ == $81B0
HISTORY_LAST_FIVE:
    SUB $04                    ; oldest of five visible stages, never count wrap.
    CP $09
    JR C,HISTORY_START_READY
    DEC A                      ; subtract9 modulo4, without a larger helper.
    AND $03
    ADD A,$09                  ; periodic section at table pair9..12.
HISTORY_START_READY:
    LD B,$05
    JP HISTORY_POINTER
    DS $81C0-$,$FF
    DB $1A,$C3,$C3,$95,$06,$06,$DD,$21,$08,$4D,$C3,$D9,$86,$C9,$38,$05 ; $81C0
    DB $3A,$13,$4E,$3C,$C3,$93,$87,$2E,$4E,$C3,$A1,$94,$00 ; $81D0
    CALL $B719                 ; enabled08E5 natural clear; latch and return HL4E04.
    DB $32,$96,$4E,$21,$8D,$96,$DD,$21 ; original81E0-81E7 overlay storage.
    ASSERT $ == $81E8
RISK_ICON_CORNER:
    LD (HL),C                  ; replace just top-left; fruit pixels stay exact.
    DEC L
    POP BC
    RET
RISK_NATIVE_BASES:
    DB $A0,$A4,$A8,$78
    ASSERT $ == $81F0
    DB $51,$82,$A3,$82,$12,$83,$4C,$83,$69,$85,$7C,$85,$95,$83,$F0,$83 ; $81F0
    DB $2B,$85,$4A,$85,$69,$85,$7C,$85,$51,$84,$6D,$84,$CF,$84,$FD,$84 ; $8200
    DB $89,$84,$7C,$85,$94,$85,$50,$82,$50,$82,$50,$82,$50,$82,$50,$82 ; $8210
    DB $50,$82,$B0,$85,$50,$82,$50,$82,$50,$82,$50,$82,$50,$82,$50,$82 ; $8220
    DB $CC,$85,$50,$82,$50,$82,$50,$82,$50,$82,$50,$82,$50,$82,$E8,$85 ; $8230
    DB $50,$82,$50,$82,$50,$82,$50,$82,$50,$82,$50,$82,$04,$86,$50,$82 ; $8240
    DB $FF,$F1,$00,$00,$F3,$75,$86,$F2,$01,$F0,$00,$00,$16,$F1,$BD,$52 ; $8250
    DB $F2,$28,$F6,$F2,$16,$F0,$00,$00,$16,$F2,$16,$F6,$F1,$FF,$54,$F3 ; $8260
    DB $14,$86,$F2,$7F,$F0,$F0,$00,$09,$F2,$7F,$F0,$F0,$00,$09,$F1,$00 ; $8270
    DB $7F,$F3,$1D,$86,$F2,$75,$F0,$10,$00,$09,$F2,$04,$F0,$10,$F0,$09 ; $8280
    DB $F3,$26,$86,$F2,$30,$F0,$00,$F0,$09,$F3,$1D,$86,$F2,$10,$F0,$00 ; $8290
    DB $00,$09,$FF,$F1,$00,$00,$F3,$7F,$86,$F2,$01,$F0,$00,$00,$16,$F1 ; $82A0
    DB $AD,$52,$F2,$28,$F6,$F2,$16,$F0,$00,$00,$16,$F2,$16,$F6,$F1,$FF ; $82B0
    DB $54,$F3,$5C,$86,$F2,$2F,$F6,$F2,$70,$F0,$EF,$00,$05,$F2,$74,$F0 ; $82C0
    DB $EC,$00,$05,$F1,$00,$7F,$F3,$63,$86,$F2,$1C,$F6,$F2,$58,$F0,$16 ; $82D0
    DB $00,$05,$F5,$10,$F2,$06,$F0,$F8,$F8,$05,$F2,$06,$F0,$F8,$08,$05 ; $82E0
    DB $F2,$06,$F0,$F8,$F8,$05,$F2,$06,$F0,$F8,$08,$05,$F1,$00,$00,$F3 ; $82F0
    DB $73,$86,$F2,$01,$F0,$00,$00,$03,$F1,$7F,$3A,$F2,$40,$F0,$00,$00 ; $8300
    DB $03,$FF,$F2,$5A,$F6,$F1,$00,$A4,$F3,$41,$86,$F2,$7F,$F0,$10,$00 ; $8310
    DB $09,$F2,$7F,$F0,$10,$00,$09,$F1,$FF,$7F,$F3,$38,$86,$F2,$76,$F0 ; $8320
    DB $F0,$00,$09,$F2,$04,$F0,$F0,$F0,$09,$F3,$4A,$86,$F2,$30,$F0,$00 ; $8330
    DB $F0,$09,$F3,$38,$86,$F2,$10,$F0,$00,$00,$09,$FF,$F2,$5F,$F6,$F1 ; $8340
    DB $01,$A4,$F3,$63,$86,$F2,$2F,$F6,$F2,$70,$F0,$11,$00,$03,$F2,$74 ; $8350
    DB $F0,$14,$00,$03,$F1,$FF,$7F,$F3,$5C,$86,$F2,$1C,$F6,$F2,$58,$F0 ; $8360
    DB $EA,$00,$03,$F2,$06,$F0,$08,$F8,$03,$F2,$06,$F0,$08,$08,$03,$F2 ; $8370
    DB $06,$F0,$08,$F8,$03,$F2,$06,$F0,$08,$08,$03,$F3,$71,$86,$F2,$10 ; $8380
    DB $F0,$00,$00,$16,$FF,$F2,$5A,$F6,$F1,$FF,$34,$F3,$14,$86,$F2,$7F ; $8390
    DB $F6,$F2,$24,$F6,$F2,$68,$F0,$D8,$00,$09,$F2,$7F,$F6,$F2,$18,$F6 ; $83A0
    DB $F1,$00,$94,$F3,$41,$86,$F2,$68,$F0,$28,$00,$09,$F2,$7F,$F6,$F1 ; $83B0
    DB $FC,$7F,$F3,$14,$86,$F2,$18,$F6,$F2,$68,$F0,$D8,$00,$09,$F2,$7F ; $83C0
    DB $F6,$F2,$18,$F6,$F1,$00,$54,$F3,$41,$86,$F2,$20,$F0,$70,$00,$09 ; $83D0
    DB $F1,$FF,$B4,$F3,$14,$86,$F2,$10,$F6,$F2,$24,$F0,$90,$00,$09,$FF ; $83E0
    DB $F2,$63,$F6,$F1,$FF,$34,$F3,$38,$86,$F2,$24,$F6,$F2,$7F,$F6,$F2 ; $83F0
    DB $18,$F6,$F2,$57,$F0,$D0,$00,$09,$F2,$7F,$F6,$F2,$28,$F6,$F1,$00 ; $8400
    DB $94,$F3,$1D,$86,$F2,$58,$F0,$30,$00,$09,$F2,$7F,$F6,$F2,$24,$F6 ; $8410
    DB $F1,$FF,$7F,$F3,$38,$86,$F2,$58,$F0,$D0,$00,$09,$F2,$7F,$F6,$F2 ; $8420
    DB $20,$F6,$F1,$00,$54,$F3,$1D,$86,$F2,$20,$F0,$70,$00,$09,$F1,$FF ; $8430
    DB $B4,$F3,$38,$86,$F2,$10,$F6,$F2,$24,$F0,$90,$00,$09,$F2,$7F,$F6 ; $8440
    DB $FF,$F2,$5A,$F6,$F1,$00,$60,$F3,$8D,$86,$F2,$7F,$F0,$0A,$00,$16 ; $8450
    DB $F2,$7F,$F0,$10,$00,$16,$F2,$30,$F0,$10,$00,$16,$FF,$F2,$6F,$F6 ; $8460
    DB $F1,$00,$60,$F3,$8F,$86,$F2,$6A,$F0,$0A,$00,$16,$F2,$7F,$F0,$10 ; $8470
    DB $00,$16,$F2,$3A,$F0,$10,$00,$16,$FF,$F3,$89,$86,$F2,$01,$F0,$00 ; $8480
    DB $00,$16,$F1,$BD,$62,$F2,$5A,$F6,$F1,$05,$60,$F3,$98,$86,$F2,$7F ; $8490
    DB $F0,$0A,$00,$16,$F2,$7F,$F0,$06,$0C,$16,$F2,$06,$F0,$06,$F0,$16 ; $84A0
    DB $F2,$0C,$F0,$03,$09,$16,$F2,$05,$F0,$05,$F6,$16,$F2,$0A,$F0,$04 ; $84B0
    DB $03,$16,$F3,$9A,$86,$F2,$01,$F0,$00,$00,$16,$F2,$20,$F6,$FF,$F1 ; $84C0
    DB $00,$00,$F3,$75,$86,$F2,$01,$F0,$00,$00,$16,$F1,$BD,$52,$F2,$28 ; $84D0
    DB $F6,$F2,$16,$F0,$00,$00,$16,$F2,$16,$F6,$F1,$00,$00,$F3,$38,$86 ; $84E0
    DB $F2,$01,$F0,$00,$00,$09,$F1,$C0,$C0,$F2,$30,$F6,$FF,$F1,$00,$00 ; $84F0
    DB $F3,$7F,$86,$F2,$01,$F0,$00,$00,$16,$F1,$AD,$52,$F2,$28,$F6,$F2 ; $8500
    DB $16,$F0,$00,$00,$16,$F2,$16,$F6,$F1,$00,$00,$F3,$14,$86,$F2,$01 ; $8510
    DB $F0,$00,$00,$09,$F1,$D0,$C0,$F2,$30,$F6,$FF,$F1,$00,$00,$F3,$75 ; $8520
    DB $86,$F2,$01,$F0,$00,$00,$16,$F1,$BD,$52,$F2,$28,$F6,$F2,$16,$F0 ; $8530
    DB $00,$00,$16,$F2,$16,$F6,$F1,$00,$00,$FF,$F1,$00,$00,$F3,$7F,$86 ; $8540
    DB $F2,$01,$F0,$00,$00,$16,$F1,$AD,$52,$F2,$28,$F6,$F2,$16,$F0,$00 ; $8550
    DB $00,$16,$F2,$16,$F6,$F1,$00,$00,$FF,$F3,$89,$86,$F2,$01,$F0,$00 ; $8560
    DB $00,$16,$F1,$BD,$62,$F2,$5A,$F6,$F1,$00,$00,$FF,$F3,$8B,$86,$F2 ; $8570
    DB $01,$F0,$00,$00,$16,$F1,$AD,$62,$F2,$39,$F6,$F7,$F2,$1E,$F6,$F8 ; $8580
    DB $F1,$00,$00,$FF,$F1,$00,$94,$F3,$63,$86,$F2,$70,$F0,$10,$00,$01 ; $8590
    DB $F2,$50,$F0,$10,$00,$01,$F3,$6A,$86,$F2,$48,$F0,$00,$F0,$01,$FF ; $85A0
    DB $F1,$00,$94,$F3,$63,$86,$F2,$70,$F0,$10,$00,$03,$F2,$50,$F0,$10 ; $85B0
    DB $00,$03,$F3,$6A,$86,$F2,$38,$F0,$00,$F0,$03,$FF,$F1,$00,$94,$F3 ; $85C0
    DB $63,$86,$F2,$70,$F0,$10,$00,$05,$F2,$50,$F0,$10,$00,$05,$F3,$6A ; $85D0
    DB $86,$F2,$28,$F0,$00,$F0,$05,$FF,$F1,$00,$94,$F3,$63,$86,$F2,$70 ; $85E0
    DB $F0,$10,$00,$07,$F2,$50,$F0,$10,$00,$07,$F3,$6A,$86,$F2,$18,$F0 ; $85F0
    DB $00,$F0,$07,$FF,$F1,$00,$94,$F3,$41,$86,$F2,$72,$F0,$10,$00,$09 ; $8600
    DB $F2,$7F,$F6,$FF,$1B,$1B,$19,$19,$1B,$1B,$32,$32,$FF,$9B,$9B,$99 ; $8610
    DB $99,$9B,$9B,$B2,$B2,$FF,$6E,$6E,$5A,$5A,$6E,$6E,$72,$72,$FF,$EE ; $8620
    DB $EE,$DA,$DA,$EE,$EE,$F2,$F2,$FF,$37,$37,$2D,$2D,$37,$37,$2F,$2F ; $8630
    DB $FF,$B7,$B7,$AD,$AD,$B7,$B7,$AF,$AF,$FF,$36,$36,$F1,$F1,$36,$36 ; $8640
    DB $F3,$F3,$FF,$34,$34,$31,$31,$34,$34,$33,$33,$FF,$A4,$A4,$A4,$A5 ; $8650
    DB $A5,$A5,$FF,$24,$24,$24,$25,$25,$25,$FF,$26,$26,$26,$27,$27,$27 ; $8660
    DB $FF,$1F,$FF,$1E,$FF,$10,$10,$10,$14,$14,$14,$16,$16,$16,$FF,$11 ; $8670
    DB $11,$11,$15,$15,$15,$17,$17,$17,$FF,$12,$FF,$13,$FF,$30,$FF,$18 ; $8680
    DB $18,$18,$18,$2C,$2C,$2C,$2C,$FF,$07,$FF,$0F,$FF ; $8690
    CALL $BE89 ; original animation coordinate with rotated mouth phase.
    DB $E6 ; $869F
    DB $07,$CB,$3F,$2F,$1E,$30,$83,$CB,$47,$20,$02,$3E,$37,$32,$0A,$4C ; $86A0
    DB $C9 ; $86B0
    CALL $BE8C ; original animation coordinate with rotated mouth phase.
    DB $E6,$07,$CB,$3F,$1E,$30,$83,$CB,$47,$20,$02,$3E ; $86B4
    DB $34,$32,$0A,$4C,$C9 ; $86C0
    CALL $BE89 ; original animation coordinate with rotated mouth phase.
    DB $E6,$07,$CB,$3F,$1E,$AC,$83,$CB ; $86C8
    DB $47,$20,$02,$3E,$35,$32,$0A,$4C,$C9 ; $86D0
    CALL $BE8C ; original animation coordinate with rotated mouth phase.
    DB $E6,$07,$CB,$3F ; $86DC
    DB $2F,$1E,$F4,$83,$CB,$47,$20,$02,$3E,$36,$32,$0A,$4C,$C9,$3A,$A4 ; $86E0
    DB $4D,$A7,$C0,$3A,$D4,$4D,$A7,$CA,$47,$87,$3A,$D2,$4D,$A7,$CA,$47 ; $86F0
    DB $87,$3A,$41,$4C,$47,$21,$41,$88,$DF,$ED,$5B,$D2,$4D,$19,$22,$D2 ; $8700
    DB $4D,$21,$41,$4C,$34,$7E,$E6,$0F,$C0,$21,$40,$4C,$35,$FA,$B5,$87 ; $8710
    DB $7E,$57,$CB,$3F,$CB,$3F,$21,$BC,$4E,$CB,$EE,$2A,$42,$4C,$D7,$4F ; $8720
    DB $3E,$03,$A2,$28,$07,$CB,$39,$CB,$39,$3D,$20,$F9,$3E,$03,$A1,$07 ; $8730
    DB $07,$07,$07,$32,$41,$4C,$C9,$3A,$0E,$4E,$FE,$40,$CA,$58,$87,$FE ; $8740
    DB $B0,$C0,$21,$0D,$4E,$C3,$5B,$87,$21,$0C,$4E,$7E,$A7,$C0,$34 ;8750-875E.
    ASSERT $ == $875F
SELECT_STAGE_BONUS:
    LD A,($4E13)               ; overall board, never cycling maze index.
    CP $09
    JP NC,SELECT_ENERGIZER_BONUS
    CP $07
    JR C,BONUS_INDEX_READY
    DEC A                      ; stage8 repeats banana; stage9 selects Galaxian.
    JR BONUS_INDEX_READY
    DS $8770-$,$00
RISK_COLOR_CORNER EQU $0FF1
BONUS_INDEX_READY:
    LD HL,BONUS_TYPE_TABLE
    LD B,A
    ADD A,A
    ADD A,B
    RST $10
    LD ($4C0C),A
    INC HL
    LD A,(HL)
    LD ($4C0D),A
    INC HL
    LD A,(HL)
    LD ($4DD4),A
    CALL $04EA                 ; retire old pickup sound and task05 before new coordinates.
    CALL $87CD                 ; helper returns HL87F8; native route choice remains here.
    INC HL
    LD E,(HL)
    INC HL
    LD D,(HL)
    LD ($4DD2),DE
    RET
    ASSERT $ == $8793
    JP RISK_HISTORY
; The skipped old bonus selector ends here; no script/table enters8796..9C.
; 0A2C ->219E ->enabled21A1 calls only this ActII wrapper.344F retains title,
; numeral, six-channel setup and the FIRST native tick. Never initialize twice.
CHASE_DOUBLE_STEP:
    CALL $344F
    JP $93F1                   ; guard completion before a second349C tick.
    ASSERT $ <= $879D
    DS $879D-$,$00
BONUS_TYPE_TABLE:
    DB $00,$14,$06             ; cherry100.
    DB $01,$0F,$07             ; strawberry200.
    DB $02,$15,$08             ; orange500.
    DB $03,$07,$09             ; pretzel700.
    DB $04,$14,$0A             ; apple1000.
    DB $05,$15,$0B             ; pear2000.
    DB $06,$16,$0C             ; banana5000.
    DB $38,$09,$0D             ; Galaxian7650; separate from sack07/baby0F.
    ASSERT $ == $87B5
    DB $3A,$D3,$4D,$C6,$20,$FE,$40,$38,$52,$2A,$42 ; original movement tail.
    DB $4C,$11,$08,$88,$37,$3F,$ED,$52,$20,$23,$21,$00,$88,$CD,$BD,$94 ; $87C0
    DB $69,$60,$ED,$5F,$E6,$03,$47,$87,$87,$80,$D7,$5F,$23,$56,$ED,$53 ; $87D0
    DB $42,$4C,$23,$7E,$32,$40,$4C,$3E,$1F,$32,$41,$4C,$C9,$21,$08,$88 ; $87E0
    DB $22,$42,$4C,$3E,$1D,$C3,$E4,$87 ; $87F0: original circuit handoff.
    ASSERT $ == $87F8
; 87F8 remains the entrance-table IDENTIFIER, never dereferenced by94BD.
; Source trace and the saved-package read audit cover boot/attract, all54
; starts/scenes, all288 fruit routes, and service. Preserve preceding code.
; BEGIN GENERATED HYBRID 87F8
    DB $01,$03,$04,$07,$06,$0C,$00,$00
; END GENERATED HYBRID 87F8
    ASSERT $ == $8800
