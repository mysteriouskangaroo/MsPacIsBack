; Variation U6: nine source mazes, shared compression,18-stage cycle, decoded8800-97FF.
; Build source_encoding=u6-decoded scrambles address/data wiring back to
; the 4096-byte physical U6 at loader $9000. No binary inputs are used.
; Generated blocks preserve full U6 capacity, live93DC helpers and all decode traps.
    ORG $8800
CHIP_U6_DECODED_START:
; Retired table CONTENTS: 94BD uses only identifier L=00, never these words.
; The common fruit circuit immediately following8808 remains native.
; BEGIN GENERATED HYBRID 8800
    DB $63,$40,$7C,$40,$83,$43,$9C,$43
; END GENERATED HYBRID 8800
    ASSERT $ == $8808
    DB $FA,$FF,$55,$55,$01,$80,$AA,$02 ; original29-step house circuit.
    LD A,$00                   ;8810: original fruit off-screen exit.
    LD ($4C0D),A
    JP $1000
    ASSERT $ == $8818
COLLECT_MOVING_BONUS:
    PUSH AF
    LD DE,($4DD2)
    LD A,H
    SUB D
    ADD A,$05                 ; 10px pickup window: signed delta -5..+4.
    CP $0A                    ; covers the bounce without full-sprite pickups.
    JR NC,BONUS_NOT_COLLECTED
    LD A,L
    SUB E
    ADD A,$05
    CP $0A
    JR NC,BONUS_NOT_COLLECTED
    LD A,$01
    LD ($4C0D),A
    POP AF
    CALL $8030                 ; A=point sprite,C=score index, including7650.
    LD ($4C0C),A
    LD A,C
    JP $19B2                   ; original award queue, active-fruit clear and timer.
BONUS_NOT_COLLECTED:
    POP AF
    JP $19CD                  ; shared exit consumes tunnel flag before items.
    ASSERT $ == $8841
    DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    DB $FF,$FF,$FF,$00,$00,$FF,$FF,$00,$00,$00,$00,$01,$00,$00,$00,$01 ; $8850
    DB $00,$00,$00,$FF,$FE,$00,$00,$00,$FF,$00,$00,$FF,$FE,$00,$00,$00 ; $8860
    DB $FF,$00,$00,$00,$FF,$00,$00,$00,$FF,$00,$00,$01,$FF,$01,$FF,$00 ; $8870
    DB $00,$00,$00,$00,$00,$FF,$00,$00,$00,$00,$01,$00,$00,$FF,$00,$00 ; $8880
    DB $00,$00,$01,$00,$00,$00,$01,$00,$00,$00,$01,$00,$00,$01,$01,$01 ; $8890
    DB $01,$00,$00,$01,$00,$01,$00,$01,$00,$01,$00,$01,$00,$01,$00,$01 ; $88A0
    DB $00,$01,$00,$01,$00,$01,$00,$01,$00,$FF,$FF,$FF,$FF,$00,$00,$FF ; $88B0
    DB $FF
; BEGIN GENERATED HYBRID 88C1
HYBRID_DIRECTORY EQU $88C1
    DB $74,$4B,$93,$99,$5D,$93,$B5,$6F,$93,$1C,$81,$93,$78,$93,$93,$F8
    DB $A5,$93,$00,$B7,$93,$DF,$C9,$93,$EC,$C0,$00,$08,$03,$85,$80,$E1
    DB $3C,$28,$B8,$48,$00,$00,$00,$05,$90,$01,$66,$32,$4B,$31,$92,$00
    DB $00,$00,$01,$00,$00,$19,$E1,$B0,$B3,$C3,$61,$40,$00,$07,$0D,$20
    DB $02,$8F,$10,$24,$A3,$C4,$00,$04,$A2,$00,$1C,$48,$00,$9F,$15,$4F
    DB $8A,$A2,$00,$1C,$48,$00,$8F,$10,$00,$12,$8F,$10,$24,$A0,$00,$03
    DB $86,$90,$01,$67,$86,$C2,$CF,$0D,$85,$92,$00,$00,$00,$01,$00,$00
    DB $19,$25,$98,$C8,$00,$B3,$1C,$24,$00,$00,$00,$02,$E1,$3C,$28,$F0
    DB $80,$00,$04,$01,$C2,$C0,$00,$EC,$43,$81,$00,$40,$00,$00,$00,$08
    DB $00,$02,$E0,$A7,$85,$92,$57,$05,$3C,$2C,$00,$4A,$20,$00,$38,$5C
    DB $28,$F1,$08,$51,$E2,$00,$00,$00,$01,$10,$00,$E1,$FC,$28,$AE,$1F
    DB $C2,$80,$0B,$00,$08,$01,$AC,$49,$6B,$12,$50,$00,$00,$31,$00,$14
    DB $F8,$AA,$7C,$55,$00,$00,$03,$10,$01,$6B,$12,$5A,$C4,$94,$00,$58
    DB $00,$40,$08,$AE,$1F,$C2,$88,$00,$70,$FE,$14,$78,$80,$00,$00,$00
    DB $47,$88,$42,$88,$00,$0E,$17,$0A,$E0,$A7,$85,$80,$09,$5C,$14,$F0
    DB $B2,$4A,$1C,$08,$02,$00,$00,$00,$00,$40,$00,$2D,$00,$EC,$43,$81
    DB $00,$07,$0F,$00,$70,$20,$9F,$0F,$89,$80,$18,$00,$08,$80,$00,$97
    DB $C1,$48,$01,$22,$5F,$05,$25,$20,$01,$00,$00,$00,$04,$00,$52,$E1
    DB $E6,$25,$C3,$CC,$40,$00,$00,$C0,$00,$01,$4F,$89,$14,$F8,$91,$44
    DB $00,$38,$90,$01,$1E,$2C,$CF,$16,$64,$00,$38,$90,$01,$3E,$24,$53
    DB $E2,$45,$00,$00,$03,$00,$00,$05,$2E,$1E,$62,$5C,$3C,$C4,$80,$04
    DB $00,$00,$00,$10,$01,$48,$97,$C1,$49,$40,$00,$4B,$E0,$A4,$00,$98
    DB $01,$80,$00,$89,$F0,$F8,$87,$02,$00,$0E,$1E,$00,$E0,$42,$DB,$6D
    DB $00,$EC,$5C,$08,$70,$E0,$10,$00,$04,$78,$81,$25,$10,$00,$00,$00
    DB $00,$04,$00,$4A,$3C,$42,$14,$78,$84,$28,$00,$00,$18,$00,$00,$00
    DB $35,$C3,$F8,$6A,$E1,$FC,$28,$00,$B0,$00,$80,$11,$58,$92,$8A,$C4
    DB $94,$40,$03,$10,$01,$47,$8C,$A3,$C6,$51,$00,$0C,$40,$05,$15,$89
    DB $28,$AC,$49,$40,$05,$80,$04,$00,$D7,$0F,$E1,$AB,$87,$F0,$A0,$00
    DB $00,$60,$00,$00,$00,$8F,$10,$85,$1E,$21,$0A,$20,$00,$00,$00,$00
    DB $08,$00,$94,$78,$81,$25,$70,$21,$C3,$80,$40,$00,$2D,$B6,$DB,$6D
    DB $00,$EC,$5C,$08,$71,$30,$07,$02,$08,$F1,$38,$88,$00,$00,$00,$00
    DB $80,$00,$88,$F0,$EE,$0A,$40,$08,$F0,$EE,$0A,$4A,$00,$00,$07,$08
    DB $00,$02,$00,$2D,$63,$1A,$C6,$20,$02,$C0,$00,$01,$45,$71,$22,$8A
    DB $E2,$45,$10,$00,$E2,$40,$04,$78,$B3,$3C,$59,$90,$00,$E2,$40,$04
    DB $57,$12,$28,$AE,$24,$50,$01,$60,$00,$00,$B5,$8C,$6B,$18,$80,$00
    DB $01,$C2,$00,$00,$80,$0A,$3C,$3B,$82,$92,$8F,$0E,$E0,$A4,$00,$88
    DB $00,$00,$00,$00,$80,$00,$88,$F1,$38,$B8,$10,$E2,$60,$0E,$04,$2D
    DB $B6,$DB,$6D,$B6,$DB,$6D,$00,$EC,$C0,$00,$08,$00,$00,$10,$00,$07
    DB $0B,$24,$B8,$58,$00,$96,$40,$05,$C2,$C9,$2E,$16,$48,$00,$0E,$0A
    DB $00,$00,$00,$19,$E2,$1C,$34,$F1,$0E,$14,$00,$00,$70,$D0,$01,$00
    DB $23,$C4,$09,$28,$F1,$02,$4A,$20,$01,$88,$00,$A7,$C5,$53,$E2,$A8
    DB $80,$06,$20,$02,$8F,$10,$24,$A3,$C4,$09,$28,$00,$00,$E1,$A0,$02
    DB $00,$67,$88,$70,$D3,$C4,$38,$69,$20,$00,$38,$28,$00,$00,$00,$64
    DB $97,$0B,$20,$02,$E1,$70,$B0,$01,$2E,$16,$49,$E1,$00,$00,$08,$00
    DB $00,$10,$00,$0B,$6D,$00,$EC,$C0,$00,$08,$1C,$20,$01,$C0,$83,$87
    DB $85,$47,$0F,$05,$00,$01,$19,$00,$1E,$0B,$C1,$48,$01,$92,$78,$2F
    DB $05,$25,$92,$00,$00,$00,$01,$00,$16,$78,$69,$8C,$F0,$D3,$10,$00
    DB $01,$C3,$40,$00,$02,$8F,$16,$28,$F1,$62,$88,$00,$71,$20,$02,$7C
    DB $49,$BE,$24,$C8,$00,$71,$20,$02,$3C,$58,$A3,$C5,$8A,$00,$00,$38
    DB $68,$00,$00,$59,$E1,$A6,$33,$C3,$4C,$64,$80,$00,$00,$00,$40,$05
    DB $92,$78,$2F,$05,$25,$90,$01,$E0,$BC,$14,$80,$1C,$3C,$14,$00,$04
    DB $70,$F0,$A9,$C2,$00,$00,$10,$38,$40,$03,$81,$0B,$6D,$B6,$DB,$6D
    DB $00,$EC,$43,$81,$00,$06,$01,$00,$12,$38,$92,$91,$C4,$00,$52,$3A
    DB $14,$8E,$85,$00,$00,$00,$00,$00,$00,$00,$00,$00,$02,$97,$0F,$31
    DB $2E,$1E,$62,$40,$0C,$40,$05,$23,$89,$29,$1C,$49,$40,$00,$70,$00
    DB $80,$38,$47,$18,$E1,$1C,$61,$00,$01,$C0,$02,$00,$48,$E2,$4A,$47
    DB $12,$52,$00,$62,$00,$29,$70,$F3,$12,$E1,$E6,$20,$00,$00,$00,$00
    DB $00,$00,$00,$00,$00,$52,$3A,$14,$8E,$85,$23,$88,$00,$A4,$71,$25
    DB $0E,$04,$00,$18,$04,$00,$00,$40,$73,$74,$48,$7A,$FC,$48,$54,$73
    DB $63,$7B,$5E,$4B,$7A,$FC,$48,$54,$75,$4B,$50,$E7,$7C,$E7,$63,$47
    DB $E7,$44,$7C,$60,$4B,$41,$15,$5F,$C0,$C0,$4E,$4B,$56,$55,$60,$50
    DB $50,$5F,$C0,$C0,$4E,$4B,$59,$69,$6A,$45,$76,$5A,$6C,$09,$45,$67
    DB $68,$7D,$E6,$6F,$56,$5B,$56,$51,$64,$7E,$78,$4D,$59,$58,$4D,$6A
    DB $DC,$5E,$5F,$E4,$0B,$53,$53,$4B,$50,$78,$50,$71,$72,$61,$61,$4B
    DB $45,$7F,$45,$62,$6D,$6D,$4B,$79,$45,$F0,$4A,$5E,$67,$4B,$56,$E8
    DB $5B,$CE,$65,$6B,$6B,$DC,$00,$40,$48,$DE,$D8,$63,$D2,$D6,$D8,$74
    DB $4A,$FC,$48,$DE,$D8,$74,$48,$68,$53,$54,$FC,$48,$53,$4B,$56,$51
    DB $61,$E7,$4F,$47,$6E,$4B,$45,$6A,$45,$41,$0C,$45,$4B,$45,$67,$66
    DB $42,$51,$50,$6B,$4B,$4D,$61,$59,$57,$76,$5A,$DC,$5E,$45,$41,$0C
    DB $68,$7D,$45,$66,$42,$55,$4C,$46,$66,$55,$50,$64,$7E,$59,$49,$5A
    DB $E7,$69,$6A,$45,$6C,$12,$45,$67,$4B,$50,$4C,$55,$71,$72,$4D,$6E
    DB $45,$4B,$76,$69,$54,$75,$45,$4D,$4B,$79,$45,$F0,$65,$60,$53,$4B
    DB $66,$42,$6F,$CE,$65,$5F,$C0,$C0,$4E,$66,$55,$DC,$00,$40,$73,$63
    DB $D6,$4E,$E7,$4F,$63,$D6,$D8,$63,$7B,$43,$07,$41,$0D,$68,$4B,$4C
    DB $46,$56,$46,$60,$6E,$50,$4B,$5C,$5A,$4D,$E7,$69,$52,$F5,$E4,$05
    DB $45,$45,$4B,$41,$09,$53,$56,$5B,$45,$4B,$56,$55,$6E,$59,$5A,$4D
    DB $4B,$76,$E9,$F5,$E4,$05,$41,$0E,$4B,$79,$56,$5B,$60,$4C,$42,$E8
    DB $F4,$48,$4D,$E6,$51,$59,$5A,$6A,$5C,$49,$49,$F5,$5E,$5F,$E4,$0B
    DB $53,$53,$7D,$78,$50,$71,$72,$61,$61,$64,$7E,$7F,$45,$62,$6D,$6D
    DB $6C,$09,$45,$F0,$4A,$5E,$67,$4B,$4C,$55,$45,$CE,$65,$6B,$6B,$DC
    DB $00,$40,$73,$4F,$74,$FC,$48,$45,$7A,$D0,$63,$7B,$43,$09,$64,$48
    DB $45,$54,$FC,$75,$4B,$4C,$55,$E7,$44,$47,$45,$E7,$4F,$47,$60,$4B
    DB $52,$E9,$F5,$E4,$07,$41,$09,$6A,$6C,$06,$61,$E6,$E8,$F4,$F2,$51
    DB $4C,$46,$53,$4B,$E6,$51,$6D,$52,$57,$E7,$69,$6E,$4B,$5F,$E4,$05
    DB $41,$0B,$67,$4B,$78,$4C,$F4,$F2,$55,$60,$56,$5B,$4B,$7F,$52,$F5
    DB $F3,$57,$52,$58,$59,$58,$6C,$09,$68,$68,$45,$4B,$4C,$55,$45,$71
    DB $72,$56,$6F,$4B,$5C,$49,$5A,$4D,$62,$59,$58,$4D,$4B,$41,$09,$F0
    DB $4A,$75,$53,$4B,$56,$55,$CE,$65,$60,$56,$C7,$00,$40,$73,$74,$48
    DB $7A,$FC,$48,$E7,$44,$D6,$D8,$63,$7B,$5E,$4B,$7A,$FC,$5E,$68,$4B
    DB $50,$E7,$7C,$E7,$63,$47,$50,$6E,$50,$4B,$41,$0F,$DF,$E4,$05,$45
    DB $45,$4B,$56,$55,$60,$DF,$4E,$6B,$45,$4B,$59,$69,$6A,$59,$5A,$4D
    DB $6C,$09,$45,$41,$11,$7D,$E6,$6F,$56,$42,$55,$4C,$42,$E8,$F4,$FC
    DB $7E,$78,$4D,$59,$F5,$F3,$57,$5C,$49,$49,$F5,$5E,$5F,$E4,$0B,$53
    DB $53,$4B,$50,$78,$50,$71,$72,$61,$61,$4B,$45,$7F,$45,$62,$6D,$6D
    DB $4B,$79,$45,$F0,$4A,$5E,$67,$4B,$56,$E8,$5B,$CE,$65,$6B,$6B,$DC
    DB $00,$40,$73,$74,$48,$54,$65,$7A,$D0,$63,$7B,$5E,$4B,$54,$65,$54
    DB $FC,$75,$4B,$50,$E7,$7C,$E7,$4F,$7C,$E7,$4F,$47,$60,$4B,$41,$15
    DB $6A,$4B,$56,$55,$4C,$55,$4C,$46,$53,$4B,$59,$69,$5C,$49,$5A,$E7
    DB $69,$6E,$6C,$09,$45,$68,$67,$7D,$E6,$6F,$56,$51,$56,$5B,$64,$7E
    DB $78,$4D,$59,$58,$59,$58,$DC,$5E,$5F,$E4,$0B,$68,$45,$4B,$50,$78
    DB $50,$71,$72,$56,$6F,$4B,$45,$7F,$45,$62,$59,$58,$4D,$4B,$79,$45
    DB $F0,$4A,$75,$53,$4B,$56,$E8,$5B,$CE,$65,$60,$56,$C7,$00,$40,$48
    DB $DE,$D8,$63,$D2,$D6,$D8,$4F,$4F,$D6,$D8,$63,$7B,$48,$68,$41,$09
    DB $68,$4B,$56,$51,$56,$55,$6E,$50,$4B,$45,$6A,$76,$E9,$F5,$E4,$05
    DB $45,$45,$4B,$45,$53,$79,$56,$5B,$45,$4B,$4D,$61,$4D,$C8,$CA,$CD
    DB $02,$59,$5A,$4D,$DC,$5E,$45,$41,$07,$CB,$0E,$7D,$45,$66,$42,$55
    DB $CB,$02,$60,$4C,$42,$E8,$F4,$FC,$7E,$59,$49,$5A,$F9,$02,$6A,$5C
    DB $49,$49,$F5,$43,$12,$53,$53,$4B,$50,$4C,$55,$71,$72,$61,$61,$4B
    DB $76,$69,$62,$6D,$6D,$4B,$79,$45,$F0,$4A,$5E,$67,$4B,$66,$42,$6F
    DB $CE,$65,$6B,$6B,$DC,$00,$40,$48,$DE,$D8,$63,$D2,$D6,$D8,$44,$47
    DB $7A,$D0,$63,$7B,$48,$68,$53,$54,$FC,$75,$4B,$56,$51,$61,$E7,$4F
    DB $47,$60,$4B,$45,$6A,$45,$41,$09,$6A,$4B,$45,$67,$66,$51,$4C,$46
    DB $53,$4B,$4D,$61,$59,$47,$E7,$69,$6E,$DC,$5E,$45,$41,$0C,$67,$7D
    DB $45,$66,$42,$55,$4C,$46,$56,$5B,$64,$7E,$59,$49,$5A,$E7,$69,$59
    DB $58,$6C,$12,$68,$45,$4B,$50,$4C,$55,$71,$72,$56,$6F,$4B,$76,$69
    DB $62,$59,$58,$4D,$4B,$79,$45,$F0,$4A,$75,$53,$4B,$66,$42,$6F,$CE
    DB $65,$60,$56,$C7,$00,$40,$73,$4F,$74,$65,$54,$73,$4F,$D6,$D8,$74
    DB $43,$09,$62,$54,$5E,$53,$4B,$E6,$51,$50,$62,$62,$50,$6E,$4B,$DE
    DB $FC,$4E,$45,$62,$62,$67,$4B,$DE,$FC,$4E,$45,$62,$62,$66,$55,$45
    DB $4B,$7F,$4D,$E7,$44,$7C,$E7,$44,$7C,$52,$5A,$45,$6C,$1B,$45,$4B
    DB $E6,$51,$4C,$42,$55,$60,$50,$6B,$4B,$DE,$FC,$4E,$52,$F5,$F3,$57
    DB $52,$5A,$76,$58,$4B,$DE,$FC,$E4,$05,$41,$0B,$67,$4B,$DE,$FC,$4E
    DB $50,$45,$71,$72,$50,$61,$45,$4B,$7F,$45,$4D,$62,$45,$6D,$4D,$6C
    DB $06,$53,$F0,$65,$53,$53,$77,$42,$51,$66,$55,$CE,$65,$66,$55,$66
    DB $55,$DC,$00,$80,$0A,$A8,$80,$02,$EA,$FF,$D7,$FF,$AF,$0A,$00,$00
    DB $A8,$0A,$A8,$BF,$FA,$AB,$AA,$EA,$FF,$57,$55,$F5,$57,$FF,$15,$40
    DB $55,$41,$55,$00,$A0,$02,$40,$F5,$57,$BF,$80,$0A,$54,$55,$55,$55
    DB $FF,$5F,$55,$00,$00,$54,$00,$50,$FD,$D5,$2F,$EA,$FF,$57,$55,$05
    DB $54,$55,$15,$50,$01,$00,$00,$2A,$00,$55,$F5,$0B,$00,$50,$FD,$55
    DB $F5,$D5,$57,$55,$55,$F5,$57,$55,$05,$00,$AA,$2A,$EA,$FF,$AB,$FA
    DB $AA,$AA,$80,$AA,$02,$80,$AA,$AA,$BF,$FA,$BF,$AA,$55,$00,$00,$50
    DB $41,$55,$FD,$02,$40,$55,$7F,$55,$15,$50,$05,$55,$00,$00,$00,$55
    DB $55,$FD,$AA,$80,$AA,$02,$80,$AA,$0A,$80,$AA,$BE,$FA,$AA,$AF,$02
    DB $2A,$A0,$AA,$AA,$0A,$A8,$AA,$EA,$FF,$57,$55,$55,$D5,$57,$55,$15
    DB $00,$54,$7F,$F5,$0B,$EA,$FF,$57,$55,$F5,$5F,$15,$50,$FD,$BF,$AA
    DB $7F,$55,$05,$00,$50,$FD,$15,$50,$01,$05,$54,$FF,$AF,$FF,$7F,$15
    DB $EA,$AF,$02,$EA,$FF,$FF,$AA,$A0,$82,$AA,$FE,$AA,$EA,$FF,$FF,$FF
    DB $EA,$AF,$AA,$02,$AA,$AA,$80,$2A,$55,$50,$41,$55,$FD,$AA,$EA,$AF
    DB $02,$AA,$2A,$80,$0A,$54,$55,$55,$01,$55,$FD,$FA,$D7,$5F,$EA,$AB
    DB $FF,$AB,$FA,$FF,$55,$FD,$AA,$2A,$EA,$FF,$57,$55,$F5,$FF,$57,$7F
    DB $55,$05,$80,$0A,$A8,$80,$AA,$7F,$FD,$FA,$2B,$55,$5F,$01,$00,$50
    DB $55,$BF,$55,$50,$41,$55,$FD,$02,$55,$40,$55,$55,$BF,$55,$7F,$55
    DB $D5,$FF,$1D,$22,$1D,$39,$40,$20,$40,$3B,$A7,$BD,$13,$94,$0C,$AB
    DB $90,$22,$94,$F4,$98,$90,$27,$4C,$F4,$41,$91,$1C,$4C,$0C,$99,$91
    DB $14,$00,$00,$A6,$BD,$17,$00,$00,$E2,$90,$1A,$00,$00,$FC,$90,$1D
    DB $00,$00,$49,$09,$17,$09,$17,$09,$0E,$E0,$E0,$E0,$29,$09,$17,$09
    DB $17,$09,$00,$F4,$54,$91,$13,$C4,$0C,$F4,$90,$1E,$C4,$F4,$79,$91
    DB $26,$14,$F4,$4D,$91,$1D,$14,$0C,$9E,$91,$12,$00,$00,$A9,$BD,$1D
    DB $00,$00,$31,$BA,$21,$00,$00,$44,$BA,$2C,$00,$00,$42,$16,$0A,$16
    DB $0A,$16,$0A,$20,$20,$20,$DE,$E0,$22,$20,$20,$20,$20,$16,$0A,$16
    DB $0A,$16,$00,$F2,$40,$2D,$1D,$22,$1D,$39,$40,$20,$DD,$90,$15,$54
    DB $0C,$18,$91,$1E,$54,$F4,$18,$91,$1E,$54,$F4,$E7,$90,$15,$54,$0C
    DB $98,$BD,$22,$00,$00,$8E,$90,$25,$00,$00,$8E,$90,$25,$00,$00,$A1
    DB $90,$28,$00,$00,$00,$EE,$0A,$91,$14,$8C,$0C,$CD,$90,$1D,$8C,$F4
    DB $3A,$BA,$2A,$74,$F4,$A1,$BD,$15,$74,$0C,$59,$91,$15,$00,$00,$47
    DB $91,$18,$00,$00,$0E,$91,$19,$00,$00,$8C,$91,$1C,$00,$00,$EA,$83
    DB $91,$23,$94,$0C,$64,$91,$2C,$94,$F4,$AE,$BD,$27,$4C,$F4,$B8,$BD
    DB $1E,$4C,$0C,$1F,$91,$1A,$00,$00,$5E,$91,$17,$00,$00,$03,$91,$1A
    DB $00,$00,$B3,$90,$23,$00,$00,$E2,$84,$90,$2A,$8C,$0C,$34,$91,$33
    DB $8C,$F4,$AE,$BD,$27,$4C,$F4,$B8,$BD,$1E,$4C,$0C,$93,$91,$15,$00
    DB $00,$47,$91,$18,$00,$00,$03,$91,$1A,$00,$00,$ED,$90,$1D,$00,$00
    DB $F0,$23,$BA,$3F,$14,$0C,$85,$BD,$4E,$14,$F4,$26,$91,$36,$14,$F4
    DB $6F,$91,$27,$14,$0C,$1A,$BA,$2A,$00,$00,$31,$BA,$21,$00,$00,$31
    DB $BA,$21,$00,$00,$1A,$BA,$2A,$00,$00,$E8,$84,$90,$2A,$8C,$0C,$34
    DB $91,$33,$8C,$F4,$26,$91,$36,$14,$F4,$6F,$91,$27,$14,$0C,$93,$91
    DB $15,$00,$00,$47,$91,$18,$00,$00,$31,$BA,$21,$00,$00,$C2,$90,$2A
    DB $00,$00,$DF,$95,$10,$7C,$0C,$BC,$90,$1F,$7C,$F4,$BC,$90,$1F,$7C
    DB $F4,$DF,$95,$10,$7C,$0C,$D4,$90,$23,$00,$00,$13,$91,$14,$00,$00
    DB $13,$91,$14,$00,$00,$D4,$90,$23,$00,$00,$68,$8C,$D8,$8C,$4E,$8D
    DB $C2,$8D,$3D,$8E,$B2,$8E,$1F,$8F,$97,$8F,$06,$90,$C8,$9F,$C8,$46
    DB $40,$4A,$F0,$4D,$90,$51,$10,$55,$C0,$58,$38,$5C,$10,$60,$69,$94
    DB $E4,$91,$24,$92,$56,$92,$7F,$92,$A8,$92,$D1,$92,$FA,$92,$E4,$91
    DB $00,$88,$74,$94,$99,$94,$B5,$94,$1C,$95,$00,$88,$78,$95,$D2,$B9
    DB $99,$94,$A3,$91,$A3,$91,$25,$92,$B5,$94,$A3,$91,$A3,$91,$A3,$91
    DB $A3,$91,$A3,$91,$AB,$91,$E5,$91,$2D,$92,$57,$92,$80,$92,$A9,$92
    DB $D2,$92,$FB,$92,$23,$93,$BF,$91,$F9,$91,$41,$92,$6B,$92,$94,$92
    DB $BD,$92,$E6,$92,$0F,$93,$37,$93,$D3,$91,$0D,$92,$55,$92,$55,$92
    DB $55,$92,$55,$92,$55,$92,$55,$92,$55,$92,$00
; END GENERATED HYBRID 88C1
    ASSERT $ == $93DC
; Generated maze data stops at93DB; preserve this29-byte executable island.
; Retire intermission sprite copying BEFORE the post-intermission actor reset.
; Extra maze-render time can otherwise let vblank 9796 copy stale 4F50 colors
; between task 04 initialization and READY's later 963C flag clear.
BEGIN_BOARD_SPRITES:
    LD IX,$4C00                ; replaced first instruction at 253D.
    LD A,($4E00)
    CP $03
    RET NZ                     ; retain attract and cutscene initialization.
    LD A,($4E04)
    CP $24                     ; post-intermission board setup only.
    RET NZ
    XOR A
    LD ($4F00),A               ; no more 4F50 -> 4C02 script copies this board.
    RET
    ASSERT $ <= $93F1
    DS $93F1-$,$FF
; ActII-only continuation from8796. After344F, state can only be20 (running)
; or21 (2195 has scheduled the finish). Test bit0 without touching RAM; a
; second completion would enqueue the end timer twice and advance state again.
; All six scripts, fractional positions and frame lists stay native. At most
; twelve channel commands run per vblank; sound/timers/I/O still run once.
CHASE_SECOND_TICK:
    LD A,($4E04)
    RRCA
    RET C                      ; original finish2195 already advanced20 ->21.
    JP $349C                   ; second native tick, returning to original caller.
    ASSERT $ == $93F9
    DS $93F9-$,$FF
; BEGIN GENERATED HYBRID 93F9
    DB $EC,$5C,$08,$71,$30,$07,$02,$08,$F1,$38,$88,$00,$00,$00,$00,$00
    DB $00,$02,$23,$C4,$0C,$47,$88,$18,$80,$00,$01,$88,$00,$00,$D6,$31
    DB $AC,$62,$00,$2C,$00,$20,$04,$57,$0F,$25,$15,$C3,$C9,$44,$00,$38
    DB $78,$00,$A3,$C6,$51,$E3,$28,$80,$07,$0F,$00,$14,$57,$0F,$25,$15
    DB $C3,$C9,$40,$05,$80,$04,$00,$D6,$31,$AC,$62,$00,$00,$06,$20,$00
    DB $02,$3C,$40,$C4,$78,$81,$88,$80,$00,$00,$00,$00,$00,$00,$22,$3C
    DB $4E,$2E,$04,$38,$98,$03,$81,$0B,$6D,$B6,$DB,$6D,$B6,$DB,$6D,$00
    DB $E0
; END GENERATED HYBRID 93F9
    DB $21,$74,$94,$CD,$BD,$94
    DB $21,$00,$40,$C9 ; $9470
    ASSERT $ == $9474
; Retired geometry words; preserve identifier9474 and both adjacent routines.
; BEGIN GENERATED HYBRID 9474
    DB $65,$40,$7B,$40,$85,$43,$9B,$43
; END GENERATED HYBRID 9474
    ASSERT $ == $947C
    DB $21,$53,$24,$18
    DB $03,$21,$92,$24,$E5,$21,$99,$94,$CD,$BD,$94,$FD,$21,$00,$00,$FD ; $9480
    DB $09,$21,$00,$40,$DD,$21,$16,$4E,$C9 ; $9490
    ASSERT $ == $9499
; BEGIN GENERATED HYBRID 9499
    DB $64,$40,$78,$40,$84,$43,$98,$43
; END GENERATED HYBRID 9499
    ASSERT $ == $94A1
    DB $C5,$21,$B5,$94,$CD,$BD,$94,$0A,$47,$3A,$0E,$4E,$B8,$C1,$C2
    DB $EB,$08,$C3,$E5,$08 ; $94B0
    ASSERT $ == $94B5
; BEGIN GENERATED HYBRID 94B5
    DB $64,$40,$7C,$40,$84,$43,$9C,$43
; END GENERATED HYBRID 94B5
    ASSERT $ == $94BD
; Input HL: native table identifier; BC returns one of nine generated records.
; Preserve DE; advance HL to the pointer's high byte as the stock routine did.
; The overall level at $4E13 remains authoritative for difficulty and fruit.
MAZE_TABLE_LOOKUP:
    PUSH DE
    LD DE,HYBRID_DIRECTORY ; generated keyed tables; low-byte keys are unique.
MAZE_FIND_TABLE:
    LD A,(DE)
    INC DE
    CP L
    JR Z,MAZE_TABLE_FOUND
    INC DE
    INC DE
    JR MAZE_FIND_TABLE
MAZE_TABLE_FOUND:
    LD A,(DE)
    LD C,A
    INC DE
    LD A,(DE)
    LD B,A
    CALL $B7CE                 ; geometry0..8 for the18-stage cycle; BC retained.
    LD H,B
    LD L,C
    ADD A,A
    LD C,A
    LD B,0
    ADD HL,BC
    LD C,(HL)
    INC HL
    LD B,(HL)
    POP DE
    RET
    ASSERT $ <= $94EC
    ASSERT $ == $94DE
ACT6_DRAW_TEXT:
    LD B,0
    CALL $2C62                 ; native font and constant white palette; draw-only records.
    INC HL
    LD A,(HL)                  ; compact draw-only records omit unused clear suffix.
    OR A
    JR NZ,ACT6_DRAW_TEXT
    RET
    DS $94EC-$,$00
    ASSERT $ == $94EC
    DB $21,$1C,$95,$CD,$BD,$94,$11,$34,$4E,$69,$60,$4E,$23,$46,$23 ; $94EC
    CALL $BE65 ; map the energizer access while retaining logical table pointers.
    DB $3E,$03,$A3,$20,$F4,$C9,$21,$1C,$95,$CD,$BD,$94,$11,$34 ; $94FE
    DB $4E,$69,$60,$4E,$23,$46,$23 ; $950C
    CALL $BE68 ; map the energizer access while retaining logical table pointers.
    DB $3E,$03,$A3,$20,$F4,$C9 ; $9516
    ASSERT $ == $951C
; BEGIN GENERATED HYBRID 951C
    DB $63,$40,$78,$40,$83,$43,$98,$43
; END GENERATED HYBRID 951C
    ASSERT $ == $9524
    DB $C5,$D5,$21,$1C,$95,$CD,$BD,$94
    DB $60,$69,$5E,$23,$56 ; $952C
    CALL $BE6B ; map the energizer access while retaining logical table pointers.
    CALL $BE6E ; map the energizer access while retaining logical table pointers.
    DB $BE,$20,$02,$3E,$00 ; $9537
    DB $77,$EB,$23,$5E,$23,$56 ; $953C
    CALL $BE71 ; map the energizer access while retaining logical table pointers.
    DB $23,$5E,$23,$56 ; $9545
    CALL $BE71 ; map the energizer access while retaining logical table pointers.
    DB $23,$5E,$23,$56 ; $954C
    CALL $BE71 ; map the energizer access while retaining logical table pointers.
    DB $D1,$C1,$3E,$10,$BE,$C9,$3A,$2E,$4D ; $9553
    DB $18,$03,$3A,$2F,$4D,$F5,$C5,$E5,$21,$78,$95,$CD,$BD,$94,$69,$60 ; $955C
    DB $ED,$5F,$E6,$06,$D7,$5F,$23,$56,$E1,$C1,$F1,$C9 ; $956C
    ASSERT $ == $9578
; BEGIN GENERATED HYBRID 9578
    DB $65,$40,$78,$40,$85,$43,$98,$43
; END GENERATED HYBRID 9578
    ASSERT $ == $9580
    DB $CA,$E1,$24,$3A,$02,$4E,$A7,$28,$07,$FE,$10,$3E
    DB $01,$C2,$E1,$24 ; $958C: original attract/logo special-color path.
    ASSERT $ == $9590
; Task01 reaches here from24D7 -> U5 overlay ->9580 after special-color gates.
; E still holds the caller's task parameter; leave it intact for24F3/95C3.
; One palette per overall board from a new game. Six-scheme order:
; first-board orange/peach1D, light-blue16, tan/red-dot14, dark-blue07,
; original Pac-Man10, then18 (native second visit to maze3, boards14..17).
; Reduce modulo48 before modulo6 to bound setup work to13 subtractions.
; All lookups already exist in PROM4A; no graphics/PROM or persistent RAM changes.
MAZE_PALETTE_SELECT:
    LD A,($4E13)
MAZE_PALETTE_MOD48:
    SUB 48
    JR NC,MAZE_PALETTE_MOD48
    ADD A,48
MAZE_PALETTE_MOD6:
    SUB 6
    JR NC,MAZE_PALETTE_MOD6
    ADD A,6                    ; now0..5, one scheme per board.
    LD C,A
    LD B,$00
    LD HL,MAZE_PALETTE_TABLE
    ADD HL,BC
    LD A,(HL)
    JP $24E1                   ; native fill/HUD/door/tunnel path; E retained.
MAZE_PALETTE_TABLE:
    DB $1D,$16,$14,$07,$10,$18
    ASSERT $ == $95B0
ACT6_MUSIC_DURATION:
    PUSH BC
    LD C,A
    LD A,($4FCE)
    OR A
    LD A,C
    JR Z,ACT6_DURATION_STORE
    ADD A,A                    ; Act6 only: restore original Chase note lengths.
ACT6_DURATION_STORE:
    LD (IX+$0C),A              ; original2DC6 duration store, all other notes exact.
    POP BC
    RET
    DS $95C2-$,$FF
    ASSERT $ == $95C2
    DB $FF
    ASSERT $ == $95C3
    DB $3A,$13,$4E,$FE,$03,$D2,$34,$25,$21 ; unsigned early-board tunnel-marker gate.
    DB $DF,$95,$CD,$BD,$94,$21,$00,$44,$0A,$03,$A7,$CA,$34,$25,$D7,$CB ; $95CC
    DB $F6,$18,$F5 ; $95DC
    ASSERT $ == $95DF
; Two native tunnel words are bypassed by keyed selector95DF ->94BD.
; BEGIN GENERATED HYBRID 95DF
    DB $EA,$AF,$AA,$AA
; END GENERATED HYBRID 95DF
    ASSERT $ == $95E3
    DB $78,$FE,$0A,$CC,$0B,$96,$FE,$0B,$CC ; live cutscene dispatch; preserve.
    DB $F6,$95,$FE,$06,$CC,$3C,$96,$C3,$5E,$2C,$C5,$E5,$CD,$42,$96,$E1 ; $95EC
    DB $C1,$3A,$80,$50,$E6,$30,$FE,$30,$78,$C0,$3E,$20,$06,$20,$C9,$C5 ; $95FC
    DB $E5,$21,$16,$96,$CD,$27,$96,$E1,$C1,$C9,$09,$20,$F5,$41,$09,$21 ; $960C
    DB $15,$42,$09,$22,$F6,$41,$09,$23,$16,$42,$FF,$7E,$FE,$FF,$28,$0F ; $961C
    DB $47,$23,$7E,$23,$5E,$23,$56,$12,$78,$CB,$D2,$12,$23,$18,$EC,$C9 ; $962C
    DB $3E,$00,$32,$00,$4F,$C9,$EF,$1C,$13,$EF,$1C,$35,$21,$9A,$42,$3E ; $963C
    DB $BF,$A7,$11,$1D,$00,$01,$00,$04,$77,$09,$36,$01,$ED,$42,$23,$D6 ; $964C
    DB $04,$77,$09,$36,$01,$ED,$42,$23,$D6,$04,$77,$09,$36,$01,$ED,$42 ; $965C
    DB $23,$D6,$04,$77,$09,$36,$01,$ED,$42,$19,$C6,$0B,$FE,$BB,$20,$D8 ; $966C
    DB $C9,$95,$96,$D6,$96,$58,$3C,$4F,$97,$B6,$96,$19,$97,$D4,$3B,$72 ; $967C
    DB $97,$96,$97,$96,$97,$96,$97,$96,$97,$F1,$00,$F2,$02,$F3,$0A,$F4 ; $968C
    DB $00,$41,$43,$45,$86,$8A,$88,$8B,$6A,$6B,$71,$6A,$88,$8B,$6A,$6B ; $969C
    DB $71,$6A,$6B,$71,$73,$75,$96,$95,$96,$FF,$F1,$02,$F2,$03,$F3,$0A ; $96AC
    DB $F4,$02,$50,$70,$86,$90,$81,$90,$86,$90,$68,$6A,$6B,$68,$6A,$68 ; $96BC
    DB $66,$6A,$68,$66,$65,$68,$86,$81,$86,$FF,$F1,$00,$F2,$02,$F3,$0A ; $96CC
    DB $F4,$00,$69,$6B,$69,$86,$61,$64,$65,$86,$86,$64,$66,$64,$61,$69 ; $96DC
    DB $6B,$69,$86,$61,$64,$64,$A1,$70,$71,$74,$75,$35,$76,$30,$50,$35 ; $96EC
    DB $76,$30,$50,$54,$56,$54,$51,$6B,$69,$6B,$69,$6B,$91,$6B,$69,$66 ; $96FC
    DB $F2,$01,$74,$76,$74,$71,$74,$71,$6B,$69,$A6,$A6,$FF,$F1,$03,$F2 ; $970C
    DB $03,$F3,$0A,$F4,$02,$70,$66,$70,$46,$50,$86,$90,$70,$66,$70,$46 ; $971C
    DB $50,$86,$90,$70,$66,$70,$46,$50,$86,$90,$70,$61,$70,$41,$50,$81 ; $972C
    DB $90,$F4,$00,$A6,$A4,$A2,$A1,$F4,$01,$86,$89,$8B,$81,$74,$71,$6B ; $973C
    DB $69,$A6,$FF,$F1,$00,$F2,$02,$F3,$0A,$F4,$00,$65,$64,$65,$88,$67 ; $974C
    DB $88,$61,$63,$64,$85,$64,$85,$6A,$69,$6A,$8C,$75,$93,$90,$91,$90 ; $975C
    DB $91,$70,$8A,$68,$71,$FF,$F1,$02,$F2,$03,$F3,$0A,$F4,$02,$65,$90 ; $976C
    DB $68,$70,$68,$67,$66,$65,$90,$61,$70,$61,$65,$68,$66,$90,$63,$90 ; $977C
    DB $86,$90,$85,$90,$85,$70,$86,$68,$65,$FF,$FF ; $978C
    LD A,($4F00)               ; $9797: original intermission publication gate.
    DB $FE,$00                 ; original CP00; helper returns original A=(4F00).
    DB $28,$0B,$11,$02,$4C,$21,$50,$4F,$01,$0C,$00,$ED,$B0 ; $979C
    CALL $2200 ; after LDIR: custom decorations, then original BE7D/flags.
    DS 4,$00
    DB $28,$0C,$3A,$0A,$4C,$FE,$3F,$20,$05,$3E,$FF,$32 ; $97B0
    DB $0A,$4C,$21,$85,$96,$C3,$C4,$2C ; $97BC: ends with JP $2CC4 at $97C1.
    ASSERT $ == $97C4
; Unreachable trailer: twelve FF padding bytes, then unused credits/greeting.
; No code/address-table reference enters this trailer. Canonical source keeps
; the original text; reuse it here for board-aware ghost scheduling only.
GHOST_PASS:
    CALL $1B36                 ; original living/outside-house speed gates.
    CALL $1C4B
    CALL $1D22
    JP $1DF9
    ASSERT $ == $97D0
GHOST_SPEED_TIER:
    LD A,($4E13)               ; zero-based overall board; maze cycling never resets it.
    LD HL,$4FC2
    CP (HL)
    JR Z,SPEED_BOARD_UNCHANGED
    LD (HL),A
    LD HL,0
    LD ($4FC0),HL              ; reset BOTH phase bytes on each board change.
SPEED_BOARD_UNCHANGED:
    JP $BDC0                   ; complete selector in reviewed HIGH6J helper space.
    ASSERT $ == $97E3
ACT6_ACTOR_FRAMES:
    DB $20,1,$22,3,$24,5,$26,7,$2D,9,$19,9
    DS $97F0-$,$FF
    ASSERT $ == $97F0          ; $97F0-$97F7 are decoder-disable read traps!
    DB "Hello, Nakamura!"      ; original unused greeting; never execute/read as code.
    ASSERT $ == $9800
