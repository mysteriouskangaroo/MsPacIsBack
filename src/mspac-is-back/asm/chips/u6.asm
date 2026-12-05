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
    DB $74,$D9,$88,$99,$EB,$88,$B5,$FD,$88,$1C,$0F,$89,$78,$21,$89,$F8
    DB $33,$89,$00,$45,$89,$DF,$57,$89,$D2,$B9,$55,$8E,$C6,$8E,$3B,$8F
    DB $B3,$8F,$23,$90,$9E,$90,$17,$91,$89,$91,$C8,$9F,$88,$56,$00,$5A
    DB $B0,$5D,$50,$61,$00,$65,$80,$68,$F8,$6B,$78,$6F,$4B,$8B,$34,$BD
    DB $41,$BD,$3D,$8C,$5D,$8B,$34,$BD,$38,$8B,$34,$BD,$34,$BD,$00,$88
    DB $74,$94,$99,$94,$B5,$94,$00,$88,$1C,$95,$78,$95,$99,$94,$99,$94
    DB $9C,$93,$9C,$93,$CC,$93,$B5,$94,$9C,$93,$9C,$93,$9C,$93,$9C,$93
    DB $9C,$93,$69,$89,$91,$89,$B9,$89,$E1,$89,$09,$8A,$31,$8A,$59,$8A
    DB $81,$8A,$A9,$8A,$7D,$89,$A5,$89,$CD,$89,$F5,$89,$1D,$8A,$45,$8A
    DB $6D,$8A,$95,$8A,$BD,$8A,$A4,$93,$B5,$93,$04,$94,$04,$94,$04,$94
    DB $04,$94,$04,$94,$04,$94,$04,$94,$3C,$92,$13,$94,$0C,$7F,$93,$22
    DB $94,$F4,$A4,$92,$27,$4C,$F4,$95,$93,$1C,$4C,$0C,$4D,$93,$14,$00
    DB $00,$3B,$92,$17,$00,$00,$05,$93,$1A,$00,$00,$20,$92,$1D,$00,$00
    DB $39,$92,$13,$C4,$0C,$47,$BA,$1E,$C4,$F4,$0B,$93,$26,$14,$F4,$2C
    DB $93,$1D,$14,$0C,$56,$BE,$12,$00,$00,$3E,$92,$1D,$00,$00,$66,$92
    DB $21,$00,$00,$64,$93,$2C,$00,$00,$92,$92,$15,$54,$0C,$8D,$93,$1E
    DB $54,$F4,$8D,$93,$1E,$54,$F4,$72,$92,$15,$54,$0C,$D9,$92,$22,$00
    DB $00,$B2,$92,$25,$00,$00,$B2,$92,$25,$00,$00,$88,$92,$28,$00,$00
    DB $01,$93,$14,$8C,$0C,$4F,$BE,$1D,$8C,$F4,$BB,$92,$2A,$74,$F4,$97
    DB $92,$15,$74,$0C,$AD,$92,$15,$00,$00,$33,$93,$18,$00,$00,$33,$92
    DB $19,$00,$00,$78,$93,$1C,$00,$00,$FF,$91,$2A,$8C,$0C,$E2,$92,$33
    DB $8C,$F4,$44,$93,$27,$4C,$F4,$3D,$93,$1E,$4C,$0C,$AD,$92,$15,$00
    DB $00,$33,$93,$18,$00,$00,$05,$93,$1A,$00,$00,$C5,$92,$1D,$00,$00
    DB $9C,$92,$23,$C4,$0C,$6F,$93,$28,$C4,$F4,$CC,$92,$36,$74,$F4,$F6
    DB $92,$33,$74,$0C,$56,$BE,$12,$00,$00,$38,$93,$17,$00,$00,$33,$92
    DB $19,$00,$00,$87,$93,$16,$00,$00,$58,$92,$3F,$14,$0C,$52,$93,$4E
    DB $14,$F4,$43,$92,$36,$14,$F4,$27,$92,$27,$14,$0C,$4F,$92,$2A,$00
    DB $00,$66,$92,$21,$00,$00,$66,$92,$21,$00,$00,$4F,$92,$2A,$00,$00
    DB $1B,$93,$43,$54,$0C,$77,$92,$46,$54,$F4,$14,$92,$34,$54,$F4,$09
    DB $92,$2F,$54,$0C,$EE,$92,$22,$00,$00,$6D,$92,$19,$00,$00,$6D,$92
    DB $19,$00,$00,$EE,$92,$22,$00,$00,$30,$93,$10,$7C,$0C,$F8,$97,$1F
    DB $7C,$F4,$F8,$97,$1F,$7C,$F4,$30,$93,$10,$7C,$0C,$13,$93,$23,$00
    DB $00,$2F,$92,$14,$00,$00,$2F,$92,$14,$00,$00,$13,$93,$23,$00,$00
    DB $EC,$C0,$00,$08,$03,$85,$80,$E1,$3C,$28,$B8,$48,$00,$00,$00,$05
    DB $90,$01,$66,$32,$4B,$31,$92,$00,$00,$00,$01,$00,$00,$19,$E1,$B0
    DB $B3,$C3,$61,$40,$00,$07,$0D,$20,$02,$8F,$10,$24,$A3,$C4,$00,$04
    DB $A2,$00,$1C,$48,$00,$9F,$15,$4F,$8A,$A2,$00,$1C,$48,$00,$8F,$10
    DB $00,$12,$8F,$10,$24,$A0,$00,$03,$86,$90,$01,$67,$86,$C2,$CF,$0D
    DB $85,$92,$00,$00,$00,$01,$00,$00,$19,$25,$98,$C8,$00,$B3,$1C,$24
    DB $00,$00,$00,$02,$E1,$3C,$28,$F0,$80,$00,$04,$01,$C2,$C0,$00,$EC
    DB $43,$81,$00,$40,$00,$00,$00,$08,$00,$02,$E0,$A7,$85,$92,$57,$05
    DB $3C,$2C,$00,$4A,$20,$00,$38,$5C,$28,$F1,$08,$51,$E2,$00,$00,$00
    DB $01,$10,$00,$E1,$FC,$28,$AE,$1F,$C2,$80,$0A,$80,$08,$01,$AA,$49
    DB $6A,$92,$50,$00,$00,$29,$00,$14,$F8,$AA,$7C,$55,$00,$00,$02,$90
    DB $01,$6A,$92,$5A,$A4,$94,$00,$54,$00,$40,$08,$AE,$1F,$C2,$88,$00
    DB $70,$FE,$14,$78,$80,$00,$00,$00,$47,$88,$42,$88,$00,$0E,$17,$0A
    DB $E0,$A7,$85,$80,$09,$5C,$14,$F0,$B2,$4A,$1C,$08,$02,$00,$00,$00
    DB $00,$40,$00,$36,$00,$EC,$43,$81,$00,$07,$0F,$00,$70,$20,$9F,$0F
    DB $89,$80,$18,$00,$08,$80,$00,$97,$C1,$48,$01,$22,$5F,$05,$25,$20
    DB $01,$00,$00,$00,$04,$00,$52,$E1,$E6,$25,$C3,$CC,$40,$00,$00,$A0
    DB $00,$01,$4F,$89,$14,$F8,$91,$44,$00,$38,$90,$01,$1E,$2C,$CF,$16
    DB $64,$00,$38,$90,$01,$3E,$24,$53,$E2,$45,$00,$00,$02,$80,$00,$05
    DB $2E,$1E,$62,$5C,$3C,$C4,$80,$04,$00,$00,$00,$10,$01,$48,$97,$C1
    DB $49,$40,$00,$4B,$E0,$A4,$00,$98,$01,$80,$00,$89,$F0,$F8,$87,$02
    DB $00,$0E,$1E,$00,$E0,$43,$6D,$B6,$00,$EC,$5C,$08,$71,$30,$07,$02
    DB $08,$F1,$38,$88,$00,$00,$00,$00,$80,$00,$88,$F0,$EE,$0A,$40,$08
    DB $F0,$EE,$0A,$4A,$00,$00,$07,$08,$00,$02,$00,$2D,$53,$1A,$A6,$20
    DB $02,$A0,$00,$01,$45,$71,$22,$8A,$E2,$45,$10,$00,$E2,$40,$04,$78
    DB $B3,$3C,$59,$90,$00,$E2,$40,$04,$57,$12,$28,$AE,$24,$50,$01,$50
    DB $00,$00,$B5,$4C,$6A,$98,$80,$00,$01,$C2,$00,$00,$80,$0A,$3C,$3B
    DB $82,$92,$8F,$0E,$E0,$A4,$00,$88,$00,$00,$00,$00,$80,$00,$88,$F1
    DB $38,$B8,$10,$E2,$60,$0E,$04,$36,$DB,$6D,$B6,$DB,$6D,$B6,$00,$EC
    DB $43,$81,$00,$07,$08,$E1,$60,$27,$C2,$38,$51,$4C,$01,$C1,$40,$00
    DB $00,$00,$28,$00,$0D,$31,$23,$4C,$48,$00,$80,$00,$00,$08,$00,$00
    DB $97,$0F,$85,$2E,$1F,$0A,$00,$00,$05,$20,$02,$9D,$24,$A7,$40,$04
    DB $A2,$00,$1C,$48,$00,$8F,$19,$47,$8C,$A2,$00,$1C,$48,$00,$9D,$00
    DB $12,$9D,$24,$A0,$00,$00,$52,$00,$29,$70,$F8,$52,$E1,$F0,$A4,$00
    DB $40,$00,$00,$04,$00,$00,$48,$D3,$10,$00,$1A,$62,$60,$0E,$0A,$00
    DB $00,$00,$01,$4F,$84,$70,$A2,$87,$02,$00,$0E,$11,$C2,$C0,$00,$EC
    DB $C0,$00,$08,$00,$00,$10,$00,$07,$0B,$24,$B8,$58,$00,$96,$40,$05
    DB $C2,$C9,$2E,$16,$48,$00,$0E,$0A,$00,$00,$00,$19,$E2,$1C,$34,$F1
    DB $0E,$14,$00,$00,$70,$D0,$01,$00,$23,$C4,$09,$28,$F1,$02,$4A,$20
    DB $01,$48,$00,$A7,$C5,$53,$E2,$A8,$80,$05,$20,$02,$8F,$10,$24,$A3
    DB $C4,$09,$28,$00,$00,$E1,$A0,$02,$00,$67,$88,$70,$D3,$C4,$38,$69
    DB $20,$00,$38,$28,$00,$00,$00,$64,$97,$0B,$20,$02,$E1,$70,$B0,$01
    DB $2E,$16,$49,$E1,$00,$00,$08,$00,$00,$10,$00,$0D,$B6,$00,$EC,$43
    DB $81,$00,$40,$00,$40,$10,$01,$70,$53,$C2,$C9,$2B,$82,$9E,$16,$40
    DB $05,$10,$00,$1C,$2E,$14,$78,$84,$28,$F0,$B1,$C0,$80,$00,$00,$0A
    DB $20,$01,$4C,$45,$53,$10,$01,$52,$00,$2D,$52,$4B,$54,$92,$80,$00
    DB $01,$40,$04,$00,$9F,$15,$4F,$8A,$A0,$00,$00,$50,$01,$00,$35,$49
    DB $2D,$52,$4A,$00,$2A,$40,$05,$15,$4C,$44,$00,$29,$88,$F0,$B1,$C0
    DB $80,$00,$00,$0A,$3C,$42,$14,$40,$00,$70,$B8,$57,$05,$3C,$2C,$80
    DB $0A,$E0,$A7,$85,$92,$50,$E0,$40,$10,$00,$10,$04,$00,$00,$EC,$43
    DB $81,$00,$05,$01,$00,$12,$34,$92,$91,$A4,$00,$52,$36,$14,$8D,$85
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$02,$97,$0F,$31,$2E,$1E,$62
    DB $40,$0A,$40,$05,$23,$49,$29,$1A,$49,$40,$00,$68,$00,$80,$38,$47
    DB $18,$E1,$1C,$61,$00,$01,$A0,$02,$00,$48,$D2,$4A,$46,$92,$52,$00
    DB $52,$00,$29,$70,$F3,$12,$E1,$E6,$20,$00,$00,$00,$00,$00,$00,$00
    DB $00,$00,$52,$36,$14,$8D,$85,$23,$48,$00,$A4,$69,$25,$0E,$04,$00
    DB $14,$04,$00,$00,$40,$47,$DE,$70,$6A,$D6,$70,$D4,$4A,$77,$DE,$70
    DB $D4,$47,$69,$53,$54,$77,$53,$4B,$56,$55,$66,$78,$48,$6B,$4B,$45
    DB $6D,$45,$41,$0C,$45,$4B,$45,$65,$61,$42,$55,$50,$6F,$4B,$4D,$66
    DB $62,$58,$68,$57,$5F,$05,$45,$41,$0C,$69,$7E,$51,$45,$61,$42,$51
    DB $4C,$46,$6C,$50,$64,$FB,$58,$62,$49,$57,$E7,$72,$6D,$45,$5F,$12
    DB $45,$65,$4B,$50,$76,$74,$75,$4D,$6B,$45,$4B,$68,$72,$54,$7D,$6E
    DB $4B,$7F,$45,$F0,$60,$63,$53,$4B,$61,$42,$55,$45,$CE,$60,$5A,$C0
    DB $C0,$4E,$6C,$DC,$00,$7C,$67,$44,$D6,$4E,$78,$4F,$44,$D6,$70,$6A
    DB $D4,$43,$07,$41,$0D,$69,$4B,$4C,$46,$56,$46,$63,$6B,$50,$4B,$5D
    DB $57,$4D,$E7,$72,$52,$F5,$E4,$05,$45,$45,$4B,$41,$09,$53,$56,$5B
    DB $45,$4B,$56,$51,$6B,$62,$57,$4D,$4B,$68,$E9,$F5,$E4,$05,$41,$0E
    DB $4B,$7F,$56,$5B,$63,$4C,$42,$E8,$F4,$47,$4D,$79,$62,$57,$6D,$5D
    DB $49,$49,$F5,$71,$5A,$E4,$0B,$53,$53,$7E,$51,$7A,$50,$74,$75,$66
    DB $66,$64,$FB,$58,$7B,$45,$5E,$4D,$6E,$45,$5F,$09,$45,$F0,$4A,$71
    DB $65,$4B,$76,$45,$CE,$60,$6F,$6F,$DC,$00,$7C,$67,$4F,$D4,$77,$45
    DB $54,$4A,$67,$6A,$D4,$43,$09,$64,$47,$45,$54,$FC,$7D,$4B,$76,$E7
    DB $44,$48,$45,$78,$48,$63,$4B,$52,$E9,$F5,$E4,$07,$41,$09,$6D,$5F
    DB $06,$66,$E6,$E8,$F4,$F2,$55,$4C,$46,$53,$4B,$79,$4D,$68,$58,$E7
    DB $72,$6B,$4B,$5A,$E4,$05,$41,$0B,$65,$4B,$7A,$4C,$F4,$F2,$51,$63
    DB $56,$5B,$4B,$7B,$52,$F5,$F3,$58,$52,$59,$62,$59,$5F,$09,$69,$69
    DB $45,$4B,$76,$45,$74,$75,$56,$55,$45,$4B,$5D,$49,$57,$4D,$5E,$62
    DB $59,$4D,$4B,$41,$09,$F0,$4A,$7D,$53,$4B,$56,$51,$CE,$60,$63,$56
    DB $C7,$00,$7C,$67,$D4,$47,$54,$60,$54,$4A,$67,$6A,$D4,$71,$4B,$54
    DB $60,$54,$FC,$7D,$4B,$50,$E7,$D2,$48,$78,$D2,$48,$78,$48,$63,$4B
    DB $41,$15,$6D,$4B,$56,$51,$76,$4C,$46,$53,$4B,$62,$72,$5D,$49,$57
    DB $E7,$72,$6B,$5F,$09,$45,$69,$65,$7E,$51,$79,$45,$56,$55,$56,$5B
    DB $64,$FB,$58,$7A,$4D,$62,$59,$62,$59,$5F,$05,$5A,$E4,$0B,$69,$45
    DB $4B,$50,$7A,$50,$74,$75,$56,$55,$45,$4B,$45,$7B,$45,$5E,$62,$59
    DB $4D,$4B,$7F,$45,$F0,$4A,$7D,$53,$4B,$56,$E8,$5B,$CE,$60,$63,$56
    DB $C7,$00,$7C,$67,$4F,$D4,$77,$E7,$44,$D4,$4A,$77,$DE,$70,$D4,$43
    DB $09,$64,$71,$54,$77,$53,$4B,$76,$E7,$44,$48,$50,$78,$48,$6B,$4B
    DB $52,$E9,$F5,$E4,$07,$41,$0C,$45,$5F,$06,$66,$E6,$E8,$F4,$F2,$42
    DB $55,$50,$6F,$4B,$79,$4D,$68,$49,$58,$68,$57,$4B,$5A,$E4,$05,$41
    DB $0B,$69,$4B,$7A,$4C,$F4,$F2,$51,$63,$6C,$50,$4B,$7B,$52,$F5,$F3
    DB $58,$52,$59,$6D,$45,$5F,$09,$69,$45,$65,$4B,$76,$45,$74,$75,$4D
    DB $6B,$45,$4B,$5D,$49,$57,$4D,$54,$7D,$6E,$4B,$41,$09,$F0,$60,$63
    DB $53,$4B,$56,$51,$CE,$60,$5A,$C0,$C0,$4E,$6C,$DC,$00,$40,$47,$DE
    DB $70,$6A,$D6,$70,$4F,$D6,$70,$6A,$D4,$47,$69,$41,$09,$69,$4B,$56
    DB $55,$56,$51,$6B,$50,$4B,$45,$6D,$68,$E9,$F5,$E4,$05,$45,$45,$4B
    DB $45,$53,$7F,$56,$5B,$45,$4B,$4D,$66,$4D,$C8,$CA,$CD,$02,$62,$57
    DB $4D,$5F,$05,$45,$41,$07,$CB,$0E,$7E,$51,$45,$61,$42,$51,$CB,$02
    DB $63,$4C,$42,$E8,$F4,$FC,$FB,$58,$62,$49,$57,$F9,$02,$6D,$5D,$49
    DB $49,$F5,$43,$12,$53,$53,$4B,$50,$76,$74,$75,$66,$66,$4B,$68,$72
    DB $5E,$4D,$6E,$45,$4B,$7F,$45,$F0,$4A,$71,$65,$4B,$61,$42,$55,$45
    DB $CE,$60,$6F,$6F,$DC,$00,$7C,$67,$44,$D6,$4E,$78,$D4,$4A,$FC,$67
    DB $D6,$70,$D4,$43,$07,$41,$07,$54,$71,$53,$4B,$4C,$46,$56,$46,$5E
    DB $50,$6B,$4B,$5D,$57,$4D,$E7,$72,$5E,$65,$4B,$41,$09,$45,$5E,$6C
    DB $45,$4B,$56,$51,$4D,$E7,$6A,$48,$52,$57,$45,$4B,$68,$E9,$F5,$E4
    DB $11,$45,$4B,$7F,$56,$42,$51,$50,$6F,$4B,$4D,$79,$62,$49,$58,$68
    DB $59,$5F,$05,$5A,$E4,$0E,$65,$7E,$51,$7A,$50,$74,$75,$50,$66,$45
    DB $64,$FB,$58,$7B,$45,$5E,$6E,$6E,$5F,$09,$45,$F0,$60,$53,$53,$4B
    DB $76,$45,$CE,$60,$6C,$6C,$DC,$00,$7C,$67,$4F,$D4,$60,$54,$FC,$67
    DB $D6,$70,$D4,$43,$09,$5E,$54,$71,$53,$4B,$79,$50,$5E,$5E,$50,$6B
    DB $4B,$DE,$FC,$4E,$45,$5E,$5E,$65,$4B,$DE,$FC,$4E,$45,$5E,$5E,$6C
    DB $45,$4B,$7B,$4D,$E7,$6A,$48,$E7,$6A,$48,$52,$57,$45,$5F,$1B,$45
    DB $4B,$79,$4C,$42,$51,$63,$50,$6F,$4B,$DE,$FC,$4E,$52,$F5,$F3,$58
    DB $52,$57,$68,$59,$4B,$DE,$FC,$E4,$05,$41,$0B,$65,$4B,$DE,$FC,$4E
    DB $50,$45,$74,$75,$50,$66,$45,$4B,$7B,$6E,$5E,$6E,$6E,$5F,$06,$53
    DB $F0,$60,$53,$53,$7E,$42,$55,$6C,$CE,$60,$6C,$6C,$DC,$00,$80,$0A
    DB $A8,$80,$02,$EA,$FF,$D7,$FF,$AF,$EA,$FF,$FF,$FA,$5F,$BF,$AA,$2A
    DB $00,$15,$A0,$EA,$FF,$FF,$55,$F5,$5F,$FD,$55,$55,$00,$A8,$40,$55
    DB $00,$00,$00,$55,$55,$FD,$EA,$AB,$FF,$AB,$FA,$FF,$55,$FD,$AA,$AA
    DB $0A,$A8,$AA,$AF,$02,$2A,$A0,$AA,$02,$AA,$AA,$80,$AA,$AA,$BF,$AA
    DB $2A,$A0,$EA,$FF,$57,$55,$F5,$5F,$15,$50,$FD,$BF,$AA,$7F,$55,$15
    DB $50,$01,$00,$55,$55,$01,$80,$AA,$0A,$00,$80,$AA,$7F,$FD,$D5,$5F
    DB $FD,$FF,$FF,$AF,$FE,$AA,$2A,$A0,$02,$00,$00,$A0,$AA,$82,$AA,$00
    DB $A0,$AA,$AA,$BF,$FA,$BF,$2A,$50,$01,$55,$05,$A8,$40,$55,$55,$F5
    DB $AB,$FA,$FF,$FF,$FF,$D7,$57,$55,$41,$55,$00,$A0,$02,$40,$F5,$57
    DB $BF,$EA,$FF,$AB,$FA,$AA,$EA,$AF,$FE,$2A,$A8,$02,$80,$02,$2A,$A0
    DB $EA,$5F,$BF,$EA,$FF,$57,$55,$F5,$57,$FF,$15,$40,$55,$50,$41,$55
    DB $FD,$0A,$00,$00,$A8,$0A,$A8,$BF,$FA,$AB,$EA,$FF,$57,$D5,$5F,$FD
    DB $15,$50,$01,$50,$55,$00,$00,$50,$41,$55,$FD,$EA,$FF,$57,$D5,$5F
    DB $FD,$FF,$55,$55,$00,$80,$02,$50,$05,$00,$00,$54,$05,$54,$7F,$F5
    DB $0B,$00,$50,$FD,$15,$50,$01,$05,$54,$FF,$AF,$FF,$7F,$55,$41,$55
    DB $55,$55,$01,$80,$AA,$EA,$AF,$FE,$EA,$5F,$FD,$FA,$AF,$02,$00,$05
    DB $80,$AA,$BE,$FA,$AA,$80,$AA,$02,$80,$AA,$EA,$FF,$57,$55,$F5,$FF
    DB $57,$7F,$55,$55,$F5,$57,$55,$05,$00,$AA,$2A,$A0,$02,$15,$50,$01
    DB $AA,$AA,$EA,$5F,$D5,$FF,$FF,$BF,$AA,$FF,$2B,$EA,$FF,$FF,$FF,$EA
    DB $AF,$AA,$AA,$A0,$82,$AA,$FE,$AA,$BF,$AA,$EA,$AF,$EA,$FF,$FF,$EA
    DB $BF,$0A,$A0,$EA,$FF,$FF,$D5,$7F,$55,$55,$15,$40,$55,$40,$55,$55
    DB $BF,$80,$0A,$54,$55,$55,$FD,$15,$50,$80,$AA,$FF,$FF,$AB,$FF,$FF
    DB $FF,$57,$7F,$55,$15,$A0,$2A,$00,$54,$05,$00,$00,$55,$FD,$02,$40
    DB $55,$05,$54,$40,$55,$BF,$FE,$55,$5F,$01,$00,$50,$55,$BF,$80,$0A
    DB $54,$55,$55,$55,$FF,$5F,$05,$14,$40,$55,$D5,$0F,$EA,$FF,$57,$55
    DB $55,$D5,$57,$55,$EA,$AF,$02,$EA,$FF,$FF,$AA,$1D,$22,$1D,$39,$40
    DB $20,$40,$3B,$49,$09,$17,$09,$17,$09,$0E,$E0,$E0,$E0,$29,$09,$17
    DB $09,$17,$09,$00,$42,$16,$0A,$16,$0A,$16,$0A,$20,$20,$20,$DE,$E0
    DB $22,$20,$20,$20,$20,$16,$0A,$16,$0A,$16,$00,$40,$2D,$1D,$22,$1D
    DB $39,$40,$20,$00,$00,$00,$00,$00,$00,$00,$00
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
    DB $00,$02,$23,$C4,$0C,$47,$88,$18,$80,$00,$01,$48,$00,$00,$D5,$31
    DB $AA,$62,$00,$2A,$00,$20,$04,$57,$0F,$25,$15,$C3,$C9,$44,$00,$38
    DB $78,$00,$A3,$C6,$51,$E3,$28,$80,$07,$0F,$00,$14,$57,$0F,$25,$15
    DB $C3,$C9,$40,$05,$40,$04,$00,$D5,$31,$AA,$62,$00,$00,$05,$20,$00
    DB $02,$3C,$40,$C4,$78,$81,$88,$80,$00,$00,$00,$00,$00,$00,$22,$3C
    DB $4E,$2E,$04,$38,$98,$03,$81,$0D,$B6,$DB,$6D,$B6,$DB,$6D,$B6,$00
    DB $00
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
    DB $64,$40,$7B,$40,$84,$43,$9B,$43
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
    DB $00,$00,$00,$00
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
    DB "Hello, N"             ; retain ALL eight97F0-97F7 decoder-trap bytes.
    ASSERT $ == $97F8
; Only the final eight bytes of the unused greeting are reclaimed. This is
; AFTER the decode trap, with no source references; pre-change read audit
; covers cold boot/attract,54 starts/scenes,288 fruit routes and service.
; BEGIN GENERATED HYBRID 97F8
    DB $EA,$FF,$57,$55,$05,$54,$55,$15
; END GENERATED HYBRID 97F8
    ASSERT $ == $9800
