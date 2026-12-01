; Variation U6, expressed at decoded CPU addresses $8800-$97FF.
; Build source_encoding=u6-decoded scrambles address/data wiring back to
; the 4096-byte physical U6 at loader $9000. No binary inputs are used.
; Unanalyzed regions retain byte declarations. Only $94BD-$94DE changes.
    ORG $8800
CHIP_U6_DECODED_START:
    DB $82,$8B,$73,$8E,$42,$91,$3C,$94,$FA,$FF,$55,$55,$01,$80,$AA,$02 ; $8800
    LD A,$00                   ;8810: original fruit off-screen exit.
    LD ($4C0D),A
    JP $1000
    ASSERT $ == $8818
COLLECT_MOVING_BONUS:
    PUSH AF
    LD DE,($4DD2)
    LD A,H
    SUB D
    ADD A,$03
    CP $06
    JR NC,BONUS_NOT_COLLECTED
    LD A,L
    SUB E
    ADD A,$03
    CP $06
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
    JP $19CD
    ASSERT $ == $8841
    DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    DB $FF,$FF,$FF,$00,$00,$FF,$FF,$00,$00,$00,$00,$01,$00,$00,$00,$01 ; $8850
    DB $00,$00,$00,$FF,$FE,$00,$00,$00,$FF,$00,$00,$FF,$FE,$00,$00,$00 ; $8860
    DB $FF,$00,$00,$00,$FF,$00,$00,$00,$FF,$00,$00,$01,$FF,$01,$FF,$00 ; $8870
    DB $00,$00,$00,$00,$00,$FF,$00,$00,$00,$00,$01,$00,$00,$FF,$00,$00 ; $8880
    DB $00,$00,$01,$00,$00,$00,$01,$00,$00,$00,$01,$00,$00,$01,$01,$01 ; $8890
    DB $01,$00,$00,$01,$00,$01,$00,$01,$00,$01,$00,$01,$00,$01,$00,$01 ; $88A0
    DB $00,$01,$00,$01,$00,$01,$00,$01,$00,$FF,$FF,$FF,$FF,$00,$00,$FF ; $88B0
    DB $FF,$40,$FC,$D0,$D2,$D2,$D2,$D2,$D4,$FC,$DA,$02,$DC,$FC,$FC,$FC ; $88C0
    DB $FC,$FC,$FC,$DA,$02,$DC,$FC,$FC,$FC,$D0,$D2,$D2,$D2,$D2,$D2,$D2 ; $88D0
    DB $D2,$D4,$FC,$DA,$05,$DC,$FC,$DA,$02,$DC,$FC,$FC,$FC,$FC,$FC,$FC ; $88E0
    DB $DA,$02,$DC,$FC,$FC,$FC,$DA,$08,$DC,$FC,$DA,$02,$E6,$EA,$02,$E7 ; $88F0
    DB $D2,$EB,$02,$E7,$D2,$D2,$D2,$D2,$D2,$D2,$EB,$02,$E7,$D2,$D2,$D2 ; $8900
    DB $EB,$02,$E6,$E8,$E8,$E8,$EA,$02,$DC,$FC,$DA,$02,$DE,$E4,$15,$DE ; $8910
    DB $C0,$C0,$C0,$E4,$02,$DC,$FC,$DA,$02,$DE,$E4,$02,$E6,$E8,$E8,$E8 ; $8920
    DB $E8,$EA,$02,$E6,$E8,$E8,$E8,$EA,$02,$E6,$EA,$02,$E6,$EA,$02,$DE ; $8930
    DB $C0,$C0,$C0,$E4,$02,$DC,$FC,$DA,$02,$E7,$EB,$02,$E7,$E9,$E9,$E9 ; $8940
    DB $F5,$E4,$02,$DE,$F3,$E9,$E9,$EB,$02,$DE,$E4,$02,$DE,$E4,$02,$E7 ; $8950
    DB $E9,$E9,$E9,$EB,$02,$DC,$FC,$DA,$09,$DE,$E4,$02,$DE,$E4,$05,$DE ; $8960
    DB $E4,$02,$DE,$E4,$08,$DC,$FC,$FA,$E8,$E8,$EA,$02,$E6,$E8,$EA,$02 ; $8970
    DB $DE,$E4,$02,$DE,$E4,$02,$E6,$E8,$E8,$F4,$E4,$02,$DE,$E4,$02,$E6 ; $8980
    DB $E8,$E8,$E8,$EA,$02,$DC,$FC,$FB,$E9,$E9,$EB,$02,$DE,$C0,$E4,$02 ; $8990
    DB $E7,$EB,$02,$E7,$EB,$02,$E7,$E9,$E9,$F5,$E4,$02,$E7,$EB,$02,$DE ; $89A0
    DB $F3,$E9,$E9,$EB,$02,$DC,$FC,$DA,$05,$DE,$C0,$E4,$0B,$DE,$E4,$05 ; $89B0
    DB $DE,$E4,$05,$DC,$FC,$DA,$02,$E6,$EA,$02,$DE,$C0,$E4,$02,$E6,$EA ; $89C0
    DB $02,$EC,$D3,$D3,$D3,$EE,$02,$DE,$E4,$02,$E6,$EA,$02,$DE,$E4,$02 ; $89D0
    DB $E6,$EA,$02,$DC,$FC,$DA,$02,$DE,$E4,$02,$E7,$E9,$EB,$02,$DE,$E4 ; $89E0
    DB $02,$DC,$FC,$FC,$FC,$DA,$02,$E7,$EB,$02,$DE,$E4,$02,$E7,$EB,$02 ; $89F0
    DB $DE,$E4,$02,$DC,$FC,$DA,$02,$DE,$E4,$06,$DE,$E4,$02,$F0,$FC,$FC ; $8A00
    DB $FC,$DA,$05,$DE,$E4,$05,$DE,$E4,$02,$DC,$FC,$DA,$02,$DE,$E4,$02 ; $8A10
    DB $E6,$E8,$E8,$E8,$F4,$E4,$02,$CE,$FC,$FC,$FC,$DA,$02,$E6,$E8,$E8 ; $8A20
    DB $F4,$E4,$02,$E6,$E8,$E8,$F4,$E4,$02,$DC,$00,$62,$02,$01,$13,$01 ; $8A30
    DB $01,$01,$02,$01,$04,$03,$13,$06,$04,$03,$01,$01,$01,$01,$01,$01 ; $8A40
    DB $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$06,$04,$03 ; $8A50
    DB $10,$03,$06,$04,$03,$10,$03,$06,$04,$01,$01,$01,$01,$01,$01,$01 ; $8A60
    DB $0C,$03,$01,$01,$01,$01,$01,$01,$07,$04,$0C,$03,$06,$07,$04,$0C ; $8A70
    DB $03,$06,$04,$01,$01,$01,$04,$0C,$01,$01,$01,$03,$01,$01,$01,$04 ; $8A80
    DB $03,$04,$0F,$03,$03,$04,$03,$04,$0F,$03,$03,$04,$03,$01,$01,$01 ; $8A90
    DB $01,$0F,$01,$01,$01,$03,$04,$03,$19,$04,$03,$19,$04,$03,$01,$01 ; $8AA0
    DB $01,$01,$0F,$01,$01,$01,$03,$04,$03,$04,$0F,$03,$03,$04,$03,$04 ; $8AB0
    DB $0F,$03,$03,$04,$01,$01,$01,$04,$0C,$01,$01,$01,$03,$01,$01,$01 ; $8AC0
    DB $07,$04,$0C,$03,$06,$07,$04,$0C,$03,$06,$04,$01,$01,$01,$01,$01 ; $8AD0
    DB $01,$01,$0C,$03,$01,$01,$01,$01,$01,$01,$04,$03,$10,$03,$06,$04 ; $8AE0
    DB $03,$10,$03,$06,$04,$03,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; $8AF0
    DB $01,$01,$01,$01,$01,$01,$01,$01,$01,$06,$04,$03,$13,$06,$04,$02 ; $8B00
    DB $01,$13,$01,$01,$01,$02,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; $8B10
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$E0,$1D,$22,$1D ; $8B20
    DB $39,$40,$20,$40,$3B,$63,$40,$7C,$40,$83,$43,$9C,$43,$49,$09,$17 ; $8B30
    DB $09,$17,$09,$0E,$E0,$E0,$E0,$29,$09,$17,$09,$17,$09,$00,$00,$63 ; $8B40
    DB $8B,$13,$94,$0C,$68,$8B,$22,$94,$F4,$71,$8B,$27,$4C,$F4,$7B,$8B ; $8B50
    DB $1C,$4C,$0C,$80,$AA,$AA,$BF,$AA,$80,$0A,$54,$55,$55,$55,$FF,$5F ; $8B60
    DB $55,$EA,$FF,$57,$55,$F5,$57,$FF,$15,$40,$55,$EA,$AF,$02,$EA,$FF ; $8B70
    DB $FF,$AA,$94,$8B,$14,$00,$00,$99,$8B,$17,$00,$00,$9F,$8B,$1A,$00 ; $8B80
    DB $00,$A6,$8B,$1D,$55,$40,$55,$55,$BF,$AA,$80,$AA,$AA,$BF,$AA,$AA ; $8B90
    DB $80,$AA,$02,$80,$AA,$AA,$55,$00,$00,$00,$55,$55,$FD,$AA,$40,$FC ; $8BA0
    DB $DA,$02,$DE,$D8,$D2,$D2,$D2,$D2,$D2,$D2,$D2,$D6,$D8,$D2,$D2,$D2 ; $8BB0
    DB $D2,$D4,$FC,$FC,$FC,$FC,$DA,$02,$DE,$D8,$D2,$D2,$D2,$D2,$D4,$FC ; $8BC0
    DB $DA,$02,$DE,$E4,$08,$DE,$E4,$05,$DC,$FC,$FC,$FC,$FC,$DA,$02,$DE ; $8BD0
    DB $E4,$05,$DC,$FC,$DA,$02,$DE,$E4,$02,$E6,$E8,$E8,$E8,$EA,$02,$DE ; $8BE0
    DB $E4,$02,$E6,$EA,$02,$E7,$D2,$D2,$D2,$D2,$EB,$02,$E7,$EB,$02,$E6 ; $8BF0
    DB $EA,$02,$DC,$FC,$DA,$02,$DE,$E4,$02,$DE,$F3,$E9,$E9,$EB,$02,$DE ; $8C00
    DB $E4,$02,$DE,$E4,$0C,$DE,$E4,$02,$DC,$FC,$DA,$02,$DE,$E4,$02,$DE ; $8C10
    DB $E4,$05,$DE,$E4,$02,$DE,$F2,$E8,$E8,$E8,$EA,$02,$E6,$EA,$02,$E6 ; $8C20
    DB $E8,$E8,$F4,$E4,$02,$DC,$FC,$DA,$02,$E7,$EB,$02,$DE,$E4,$02,$E6 ; $8C30
    DB $EA,$02,$E7,$EB,$02,$E7,$E9,$E9,$E9,$E9,$EB,$02,$DE,$E4,$02,$E7 ; $8C40
    DB $E9,$E9,$E9,$EB,$02,$DC,$FC,$DA,$05,$DE,$E4,$02,$DE,$E4,$0C,$DE ; $8C50
    DB $E4,$08,$DC,$FC,$FA,$E8,$E8,$EA,$02,$DE,$E4,$02,$DE,$F2,$E8,$E8 ; $8C60
    DB $E8,$E8,$EA,$02,$E6,$E8,$E8,$EA,$02,$DE,$F2,$E8,$E8,$EA,$02,$E6 ; $8C70
    DB $EA,$02,$DC,$FC,$FB,$E9,$E9,$EB,$02,$E7,$EB,$02,$E7,$E9,$E9,$E9 ; $8C80
    DB $E9,$E9,$EB,$02,$E7,$E9,$F5,$E4,$02,$DE,$F3,$E9,$E9,$EB,$02,$DE ; $8C90
    DB $E4,$02,$DC,$FC,$DA,$12,$DE,$E4,$02,$DE,$E4,$05,$DE,$E4,$02,$DC ; $8CA0
    DB $FC,$DA,$02,$E6,$EA,$02,$E6,$E8,$E8,$E8,$E8,$EA,$02,$EC,$D3,$D3 ; $8CB0
    DB $D3,$EE,$02,$E7,$EB,$02,$E7,$EB,$02,$E6,$EA,$02,$DE,$E4,$02,$DC ; $8CC0
    DB $FC,$DA,$02,$DE,$E4,$02,$E7,$E9,$E9,$E9,$F5,$E4,$02,$DC,$FC,$FC ; $8CD0
    DB $FC,$DA,$08,$DE,$E4,$02,$E7,$EB,$02,$DC,$FC,$DA,$02,$DE,$E4,$06 ; $8CE0
    DB $DE,$E4,$02,$F0,$FC,$FC,$FC,$DA,$02,$E6,$E8,$E8,$E8,$EA,$02,$DE ; $8CF0
    DB $E4,$05,$DC,$FC,$DA,$02,$DE,$F2,$E8,$E8,$E8,$EA,$02,$DE,$E4,$02 ; $8D00
    DB $CE,$FC,$FC,$FC,$DA,$02,$DE,$C0,$C0,$C0,$E4,$02,$DE,$F2,$E8,$E8 ; $8D10
    DB $EA,$02,$DC,$00,$00,$00,$00,$66,$01,$01,$01,$01,$01,$03,$01,$01 ; $8D20
    DB $01,$0B,$01,$01,$07,$06,$03,$03,$0A,$03,$07,$06,$03,$03,$01,$01 ; $8D30
    DB $01,$01,$01,$01,$01,$01,$01,$01,$03,$07,$03,$01,$01,$01,$03,$07 ; $8D40
    DB $03,$06,$07,$03,$03,$03,$07,$03,$06,$07,$03,$03,$01,$01,$01,$01 ; $8D50
    DB $01,$01,$01,$01,$01,$01,$03,$01,$01,$01,$01,$01,$01,$07,$03,$0D ; $8D60
    DB $06,$03,$07,$03,$0D,$06,$03,$04,$01,$01,$01,$01,$01,$01,$0D,$03 ; $8D70
    DB $01,$01,$01,$03,$04,$03,$10,$03,$03,$03,$04,$03,$10,$01,$01,$01 ; $8D80
    DB $03,$03,$04,$03,$01,$01,$01,$01,$12,$01,$01,$01,$04,$07,$15,$04 ; $8D90
    DB $07,$15,$04,$03,$01,$01,$01,$01,$12,$01,$01,$01,$04,$03,$10,$01 ; $8DA0
    DB $01,$01,$03,$03,$04,$03,$10,$03,$03,$03,$04,$01,$01,$01,$01,$01 ; $8DB0
    DB $01,$0D,$03,$01,$01,$01,$03,$07,$03,$0D,$06,$03,$07,$03,$0D,$06 ; $8DC0
    DB $03,$07,$03,$03,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$03,$01 ; $8DD0
    DB $01,$01,$01,$01,$01,$07,$03,$03,$03,$07,$03,$06,$07,$03,$01,$01 ; $8DE0
    DB $01,$03,$07,$03,$06,$07,$06,$03,$03,$01,$01,$01,$01,$01,$01,$01 ; $8DF0
    DB $01,$01,$01,$03,$07,$06,$03,$03,$0A,$03,$08,$01,$01,$01,$01,$01 ; $8E00
    DB $03,$01,$01,$01,$0B,$01,$01,$F4,$1D,$22,$1D,$39,$40,$20,$40,$3B ; $8E10
    DB $65,$40,$7B,$40,$85,$43,$9B,$43,$42,$16,$0A,$16,$0A,$16,$0A,$20 ; $8E20
    DB $20,$20,$DE,$E0,$22,$20,$20,$20,$20,$16,$0A,$16,$0A,$16,$00,$00 ; $8E30
    DB $54,$8E,$13,$C4,$0C,$59,$8E,$1E,$C4,$F4,$61,$8E,$26,$14,$F4,$6B ; $8E40
    DB $8E,$1D,$14,$0C,$02,$AA,$AA,$80,$2A,$02,$40,$55,$7F,$55,$15,$50 ; $8E50
    DB $05,$EA,$FF,$57,$55,$F5,$FF,$57,$7F,$55,$05,$EA,$FF,$FF,$FF,$EA ; $8E60
    DB $AF,$AA,$02,$87,$8E,$12,$00,$00,$8C,$8E,$1D,$00,$00,$94,$8E,$21 ; $8E70
    DB $00,$00,$9D,$8E,$2C,$00,$00,$55,$7F,$55,$D5,$FF,$AA,$BF,$AA,$2A ; $8E80
    DB $A0,$EA,$FF,$FF,$AA,$2A,$A0,$02,$00,$00,$A0,$AA,$02,$55,$15,$A0 ; $8E90
    DB $2A,$00,$54,$05,$00,$00,$55,$FD,$40,$FC,$D0,$D2,$D2,$D2,$D2,$D2 ; $8EA0
    DB $D2,$D6,$E4,$02,$E7,$D2,$D2,$D2,$D2,$D2,$D2,$D2,$D2,$D2,$D2,$D6 ; $8EB0
    DB $D8,$D2,$D2,$D2,$D2,$D2,$D2,$D2,$D4,$FC,$DA,$07,$DE,$E4,$0D,$DE ; $8EC0
    DB $E4,$08,$DC,$FC,$DA,$02,$E6,$E8,$E8,$EA,$02,$DE,$E4,$02,$E6,$E8 ; $8ED0
    DB $E8,$EA,$02,$E6,$E8,$E8,$E8,$EA,$02,$E7,$EB,$02,$E6,$EA,$02,$E6 ; $8EE0
    DB $EA,$02,$DC,$FC,$DA,$02,$DE,$F3,$E9,$EB,$02,$E7,$EB,$02,$E7,$E9 ; $8EF0
    DB $F5,$E4,$02,$E7,$E9,$E9,$F5,$E4,$05,$DE,$E4,$02,$DE,$E4,$02,$DC ; $8F00
    DB $FC,$DA,$02,$DE,$E4,$09,$DE,$E4,$05,$DE,$E4,$02,$E6,$E8,$E8,$F4 ; $8F10
    DB $E4,$02,$DE,$E4,$02,$DC,$FC,$DA,$02,$DE,$E4,$02,$E6,$E8,$E8,$E8 ; $8F20
    DB $E8,$EA,$02,$E7,$EB,$02,$E6,$EA,$02,$E7,$EB,$02,$E7,$E9,$E9,$E9 ; $8F30
    DB $EB,$02,$E7,$EB,$02,$DC,$FC,$DA,$02,$DE,$E4,$02,$E7,$E9,$E9,$E9 ; $8F40
    DB $F5,$E4,$05,$DE,$E4,$0E,$DC,$FC,$DA,$02,$DE,$E4,$06,$DE,$E4,$02 ; $8F50
    DB $E6,$E8,$E8,$F4,$E4,$02,$E6,$E8,$E8,$E8,$EA,$02,$E6,$E8,$E8,$E8 ; $8F60
    DB $E8,$E8,$F4,$FC,$DA,$02,$E7,$EB,$02,$E6,$E8,$EA,$02,$E7,$EB,$02 ; $8F70
    DB $E7,$E9,$E9,$E9,$EB,$02,$DE,$F3,$E9,$E9,$EB,$02,$DE,$F3,$E9,$E9 ; $8F80
    DB $E9,$E9,$F5,$FC,$DA,$05,$DE,$C0,$E4,$0B,$DE,$E4,$05,$DE,$E4,$05 ; $8F90
    DB $DC,$FC,$FA,$E8,$E8,$EA,$02,$DE,$C0,$E4,$02,$E6,$EA,$02,$EC,$D3 ; $8FA0
    DB $D3,$D3,$EE,$02,$DE,$E4,$02,$E6,$EA,$02,$DE,$E4,$02,$E6,$EA,$02 ; $8FB0
    DB $DC,$FC,$FB,$E9,$E9,$EB,$02,$E7,$E9,$EB,$02,$DE,$E4,$02,$DC,$FC ; $8FC0
    DB $FC,$FC,$DA,$02,$E7,$EB,$02,$DE,$E4,$02,$E7,$EB,$02,$DE,$E4,$02 ; $8FD0
    DB $DC,$FC,$DA,$09,$DE,$E4,$02,$F0,$FC,$FC,$FC,$DA,$05,$DE,$E4,$05 ; $8FE0
    DB $DE,$E4,$02,$DC,$FC,$DA,$02,$E6,$E8,$E8,$E8,$E8,$EA,$02,$DE,$E4 ; $8FF0
    DB $02,$CE,$FC,$FC,$FC,$DA,$02,$E6,$E8,$E8,$F4,$E4,$02,$E6,$E8,$E8 ; $9000
    DB $F4,$E4,$02,$DC,$00,$00,$00,$00,$62,$01,$02,$01,$01,$03,$01,$01 ; $9010
    DB $01,$01,$01,$01,$01,$01,$01,$01,$01,$04,$01,$01,$01,$01,$01,$04 ; $9020
    DB $05,$03,$0B,$03,$03,$03,$04,$05,$03,$0B,$01,$01,$01,$03,$03,$04 ; $9030
    DB $03,$01,$01,$01,$01,$01,$0B,$06,$03,$04,$03,$10,$06,$03,$04,$03 ; $9040
    DB $10,$01,$01,$01,$01,$01,$01,$01,$01,$01,$04,$03,$01,$01,$01,$01 ; $9050
    DB $0F,$0A,$03,$04,$0F,$0A,$01,$01,$01,$04,$0C,$01,$01,$01,$03,$01 ; $9060
    DB $01,$01,$07,$04,$0C,$03,$03,$03,$07,$04,$0C,$03,$03,$03,$04,$01 ; $9070
    DB $01,$01,$01,$01,$01,$01,$0C,$03,$01,$01,$01,$03,$04,$07,$15,$04 ; $9080
    DB $07,$15,$04,$01,$01,$01,$01,$01,$01,$01,$0C,$03,$01,$01,$01,$03 ; $9090
    DB $07,$04,$0C,$03,$03,$03,$07,$04,$0C,$03,$03,$03,$04,$01,$01,$01 ; $90A0
    DB $04,$0C,$01,$01,$01,$03,$01,$01,$01,$04,$03,$04,$0F,$0A,$03,$01 ; $90B0
    DB $01,$01,$01,$0F,$0A,$03,$10,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; $90C0
    DB $04,$03,$10,$06,$03,$04,$03,$01,$01,$01,$01,$01,$0B,$06,$03,$04 ; $90D0
    DB $05,$03,$0B,$01,$01,$01,$03,$03,$04,$05,$03,$0B,$03,$03,$03,$04 ; $90E0
    DB $01,$02,$01,$01,$03,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; $90F0
    DB $04,$01,$01,$01,$01,$01,$00,$00,$00,$F2,$40,$2D,$1D,$22,$1D,$39 ; $9100
    DB $40,$20,$64,$40,$78,$40,$84,$43,$98,$43,$2E,$91,$15,$54,$0C,$34 ; $9110
    DB $91,$1E,$54,$F4,$34,$91,$1E,$54,$F4,$3C,$91,$15,$54,$0C,$EA,$FF ; $9120
    DB $AB,$FA,$AA,$AA,$EA,$FF,$57,$55,$55,$D5,$57,$55,$AA,$AA,$BF,$FA ; $9130
    DB $BF,$AA,$56,$91,$22,$00,$00,$5F,$91,$25,$00,$00,$5F,$91,$25,$00 ; $9140
    DB $00,$6F,$91,$28,$00,$00,$05,$00,$00,$54,$05,$54,$7F,$F5,$0B,$0A ; $9150
    DB $00,$00,$A8,$0A,$A8,$BF,$FA,$AB,$AA,$AA,$82,$AA,$00,$A0,$AA,$55 ; $9160
    DB $41,$55,$00,$A0,$02,$40,$F5,$57,$BF,$40,$FC,$D0,$D2,$D2,$D2,$D2 ; $9170
    DB $D2,$D2,$D2,$D2,$D4,$FC,$FC,$DA,$02,$DE,$E4,$02,$DC,$FC,$FC,$FC ; $9180
    DB $FC,$D0,$D2,$D2,$D2,$D2,$D2,$D2,$D2,$D4,$FC,$DA,$09,$DC,$FC,$FC ; $9190
    DB $DA,$02,$DE,$E4,$02,$DC,$FC,$FC,$FC,$FC,$DA,$08,$DC,$FC,$DA,$02 ; $91A0
    DB $E6,$E8,$E8,$E8,$E8,$EA,$02,$E7,$D2,$D2,$EB,$02,$DE,$E4,$02,$E7 ; $91B0
    DB $D2,$D2,$D2,$D2,$EB,$02,$E6,$E8,$E8,$E8,$EA,$02,$DC,$FC,$DA,$02 ; $91C0
    DB $E7,$E9,$E9,$E9,$F5,$E4,$07,$DE,$E4,$09,$DE,$F3,$E9,$E9,$EB,$02 ; $91D0
    DB $DC,$FC,$DA,$06,$DE,$E4,$02,$E6,$EA,$02,$E6,$E8,$F4,$F2,$E8,$EA ; $91E0
    DB $02,$E6,$E8,$E8,$EA,$02,$DE,$E4,$05,$DC,$FC,$DA,$02,$E6,$E8,$EA ; $91F0
    DB $02,$E7,$EB,$02,$DE,$E4,$02,$E7,$E9,$E9,$E9,$E9,$EB,$02,$E7,$E9 ; $9200
    DB $F5,$E4,$02,$E7,$EB,$02,$E6,$EA,$02,$DC,$FC,$DA,$02,$DE,$C0,$E4 ; $9210
    DB $05,$DE,$E4,$0B,$DE,$E4,$05,$DE,$E4,$02,$DC,$FC,$DA,$02,$DE,$C0 ; $9220
    DB $E4,$02,$E6,$E8,$E8,$F4,$F2,$E8,$E8,$EA,$02,$E6,$E8,$E8,$E8,$EA ; $9230
    DB $02,$DE,$E4,$02,$E6,$E8,$E8,$F4,$E4,$02,$DC,$FC,$DA,$02,$E7,$E9 ; $9240
    DB $EB,$02,$E7,$E9,$E9,$F5,$F3,$E9,$E9,$EB,$02,$E7,$E9,$E9,$F5,$E4 ; $9250
    DB $02,$E7,$EB,$02,$E7,$E9,$E9,$F5,$E4,$02,$DC,$FC,$DA,$09,$DE,$E4 ; $9260
    DB $08,$DE,$E4,$08,$DE,$E4,$02,$DC,$FC,$DA,$02,$E6,$E8,$E8,$E8,$E8 ; $9270
    DB $EA,$02,$DE,$E4,$02,$EC,$D3,$D3,$D3,$EE,$02,$DE,$E4,$02,$E6,$E8 ; $9280
    DB $E8,$E8,$EA,$02,$DE,$E4,$02,$DC,$FC,$DA,$02,$DE,$F3,$E9,$E9,$E9 ; $9290
    DB $EB,$02,$E7,$EB,$02,$DC,$FC,$FC,$FC,$DA,$02,$E7,$EB,$02,$E7,$E9 ; $92A0
    DB $E9,$F5,$E4,$02,$E7,$EB,$02,$DC,$FC,$DA,$02,$DE,$E4,$09,$F0,$FC ; $92B0
    DB $FC,$FC,$DA,$08,$DE,$E4,$05,$DC,$FC,$DA,$02,$DE,$E4,$02,$E6,$E8 ; $92C0
    DB $E8,$E8,$E8,$EA,$02,$CE,$FC,$FC,$FC,$DA,$02,$E6,$E8,$E8,$E8,$EA ; $92D0
    DB $02,$DE,$E4,$02,$E6,$E8,$E8 ; $92E0
; Layout4 bottom-center junction: original F4/mirrored F5 omit the outer
; outline at upright Y271, X104..119. Existing C7/C6 are exactly those tiles
; plus the missing eight border pixels each (rotated copies of FB/FA).
; The stock renderer at242D writes C7 and2440 XOR01 mirrors it to C6.
; Existing rotation table maps them back to FB/FA at the top on inverted boards.
; Stream length/offsets, wall occupancy, collision geometry and dots stay exact.
MAZE4_BORDER_JUNCTION:
    DB $C7 ; $92E7: closed outer border; replaces F4 only at this junction.
    DB $00,$00,$00,$00,$62,$01,$02,$01 ; $92E8
    DB $01,$01,$01,$0F,$01,$01,$01,$02,$01,$04,$07,$0F,$06,$04,$07,$01 ; $92F0
    DB $01,$01,$07,$01,$01,$01,$01,$01,$06,$04,$01,$01,$01,$01,$03,$03 ; $9300
    DB $07,$05,$03,$01,$01,$01,$04,$04,$03,$03,$07,$05,$03,$03,$04,$04 ; $9310
    DB $01,$01,$01,$03,$01,$01,$01,$01,$01,$01,$01,$01,$01,$03,$01,$01 ; $9320
    DB $01,$03,$04,$04,$0F,$03,$06,$04,$04,$0F,$03,$06,$04,$01,$01,$01 ; $9330
    DB $01,$01,$01,$01,$0C,$01,$01,$01,$01,$01,$01,$03,$04,$07,$12,$03 ; $9340
    DB $04,$07,$12,$03,$04,$03,$01,$01,$01,$01,$12,$01,$01,$01,$04,$03 ; $9350
    DB $16,$07,$03,$16,$07,$03,$01,$01,$01,$01,$12,$01,$01,$01,$04,$07 ; $9360
    DB $12,$03,$04,$07,$12,$03,$04,$01,$01,$01,$01,$01,$01,$01,$0C,$01 ; $9370
    DB $01,$01,$01,$01,$01,$03,$04,$04,$0F,$03,$06,$04,$04,$0F,$03,$06 ; $9380
    DB $04,$04,$01,$01,$01,$03,$01,$01,$01,$01,$01,$01,$01,$01,$01,$03 ; $9390
    DB $01,$01,$01,$03,$04,$04,$03,$03,$07,$05,$03,$03,$04,$01,$01,$01 ; $93A0
    DB $01,$03,$03,$07,$05,$03,$01,$01,$01,$04,$07,$01,$01,$01,$07,$01 ; $93B0
    DB $01,$01,$01,$01,$06,$04,$07,$0F,$06,$04,$01,$02,$01,$01,$01,$01 ; $93C0
    DB $0F,$01,$01,$01,$02,$01,$00,$00,$00,$00,$00,$00 ; $93D0
    ASSERT $ == $93DC
; The 240-entry final dot stream ends at 93DB; this 29-byte gap is unused.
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
    DB $EE,$64,$40,$7C,$40,$84,$43 ; $93F9
    DB $9C,$43,$1D,$22,$40,$20,$1D,$39,$40,$3B,$1E,$94,$14,$8C,$0C,$23 ; $9400
    DB $94,$1D,$8C,$F4,$2B,$94,$2A,$74,$F4,$36,$94,$15,$74,$0C,$80,$AA ; $9410
    DB $BE,$FA,$AA,$00,$50,$FD,$55,$F5,$D5,$57,$55,$EA,$FF,$57,$D5,$5F ; $9420
    DB $FD,$15,$50,$01,$50,$55,$EA,$AF,$FE,$2A,$A8,$AA,$50,$94,$15,$00 ; $9430
    DB $00,$56,$94,$18,$00,$00,$5C,$94,$19,$00,$00,$63,$94,$1C,$00,$00 ; $9440
    DB $55,$50,$41,$55,$FD,$AA,$AA,$A0,$82,$AA,$FE,$AA,$AA,$AF,$02,$2A ; $9450
    DB $A0,$AA,$AA,$55,$5F,$01,$00,$50,$55,$BF,$21,$74,$94,$CD,$BD,$94 ; $9460
    DB $21,$00,$40,$C9,$C1,$88,$AE,$8B,$A8,$8E,$79,$91,$21,$53,$24,$18 ; $9470
    DB $03,$21,$92,$24,$E5,$21,$99,$94,$CD,$BD,$94,$FD,$21,$00,$00,$FD ; $9480
    DB $09,$21,$00,$40,$DD,$21,$16,$4E,$C9,$3B,$8A,$27,$8D,$18,$90,$EC ; $9490
    DB $92,$C5,$21,$B5,$94,$CD,$BD,$94,$0A,$47,$3A,$0E,$4E,$B8,$C1,$C2 ; $94A0
    DB $EB,$08,$C3,$E5,$08,$2C,$8B,$17,$8E,$09,$91,$F9,$93 ; $94B0
    ASSERT $ == $94BD
; Input HL: four-word maze-specific table. Output BC: selected pointer.
; Preserve DE; advance HL to the pointer's high byte as the stock routine did.
; The overall level at $4E13 remains authoritative for difficulty and fruit.
MAZE_TABLE_LOOKUP:
    LD A,($4E13)               ; current player's zero-based overall level.
    PUSH HL
    CP $0D                     ; first thirteen boards use the stock opening.
    JR C,MAZE_OPENING
    SUB $0D                    ; board 14 begins the first four-of-each cycle.
    AND $0F                    ; repeat every sixteen boards.
    SRL A
    SRL A                      ; index 0,1,2,3, each held for four boards.
    JR MAZE_POINTER
MAZE_OPENING:
    LD HL,OPENING_MAZE_ORDER
    RST $10                    ; A=(HL+A), HL=HL+A.
MAZE_POINTER:
    POP HL
    ADD A,A                    ; byte offset into caller's four-word table.
    LD C,A
    LD B,$00
    ADD HL,BC
    LD C,(HL)
    INC HL
    LD B,(HL)
    RET
    ASSERT $ <= $94DF
    DS $94DF-$,$00
OPENING_MAZE_ORDER:
    DB 0,0,1,1,1,2,2,2,2,3,3,3,3
    ASSERT $ == $94EC
    DB $21,$1C,$95,$CD,$BD,$94,$11,$34,$4E,$69,$60,$4E,$23,$46,$23 ; $94EC
    CALL $BE65 ; map the energizer access while retaining logical table pointers.
    DB $3E,$03,$A3,$20,$F4,$C9,$21,$1C,$95,$CD,$BD,$94,$11,$34 ; $94FE
    DB $4E,$69,$60,$4E,$23,$46,$23 ; $950C
    CALL $BE68 ; map the energizer access while retaining logical table pointers.
    DB $3E,$03,$A3,$20,$F4,$C9 ; $9516
    DB $35,$8B,$20,$8E,$12,$91,$FA,$93,$C5,$D5,$21,$1C,$95,$CD,$BD,$94 ; $951C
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
    DB $ED,$5F,$E6,$06,$D7,$5F,$23,$56,$E1,$C1,$F1,$C9,$2D,$8B,$18,$8E ; $956C
    DB $0A,$91,$02,$94,$CA,$E1,$24,$3A,$02,$4E,$A7,$28,$07,$FE,$10,$3E ; $957C
    DB $01,$C2,$E1,$24 ; $958C: original attract/logo special-color path.
    ASSERT $ == $9590
; Task01 reaches here from24D7 -> U5 overlay ->9580 after special-color gates.
; E still holds the caller's task parameter; leave it intact for24F3/95C3.
; Native opening stays exact. From board14, five four-board color bands repeat:
; 18,1D,16,14,07. Thus board22 follows orange/first-board1D with the original
; light-blue/yellow16, instead of dropping16 from the later four-color loop.
; Read overall4E13 (never the maze index/rotation), no new RAM or PROM changes.
MAZE_PALETTE_SELECT:
    LD A,($4E13)
    CP $0D
    JR C,MAZE_PALETTE_LOOKUP
    SUB $0D
MAZE_PALETTE_MOD20:
    SUB $14
    JR NC,MAZE_PALETTE_MOD20    ; unsigned, bounded for every byte-valued board.
    ADD A,$14                  ; undo the last subtract: now0..19.
    SRL A
    SRL A                      ; one palette for four boards.
    ADD A,$0D                  ; five band entries follow13 opening entries.
MAZE_PALETTE_LOOKUP:
    LD C,A
    LD B,$00
    LD HL,MAZE_PALETTE_TABLE
    ADD HL,BC
    LD A,(HL)
    JP $24E1                   ; existing color fill/HUD/door/tunnel handling.
MAZE_PALETTE_TABLE:
    DB $1D,$1D,$16,$16,$16,$14,$14,$14,$14,$07,$07,$07,$07
    DB $18,$1D,$16,$14,$07
    ASSERT $ == $95C2
    DB $FF                     ; one unused byte, not an executable path.
    ASSERT $ == $95C3
    DB $3A,$13,$4E,$FE,$03,$F2,$34,$25,$21 ; original tunnel-marker gate.
    DB $DF,$95,$CD,$BD,$94,$21,$00,$44,$0A,$03,$A7,$CA,$34,$25,$D7,$CB ; $95CC
    DB $F6,$18,$F5,$3D,$8B,$28,$8E,$78,$FE,$0A,$CC,$0B,$96,$FE,$0B,$CC ; $95DC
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
    LD HL,$4FC1
    CP (HL)
    JR Z,SPEED_BOARD_UNCHANGED
    LD (HL),A
    LD HL,$4FC0
    LD (HL),$00                ; new denominator begins with a bounded phase.
SPEED_BOARD_UNCHANGED:
    LD BC,$6421                ; board 1: 33/100 extra passes, exactly +33%.
    OR A
    RET Z
    LD BC,$220B                ; boards 2-4: 45/34 total, cancels stock 17/15 rise.
    CP $04
    RET C
    LD BC,$2607                ; boards 5-13: 45/38 total, cancels stock 19/15 rise.
    JP $1FE6                   ; finish tier selection in fixed ROM BEFORE $97F0.
    ASSERT $ == $97F0          ; $97F0-$97F7 are decoder-disable read traps!
    DB "Hello, Nakamura!"      ; original unused greeting; never execute/read as code.
    ASSERT $ == $9800
