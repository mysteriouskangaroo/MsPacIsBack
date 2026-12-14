; Stock Ms. Pac-Man physical chip: u7
; Raw loader origin $B000; 4096 bytes. Z80; SjASMPlus.
; U5/U6/U7 are scrambled storage, not direct CPU addresses.
; Initial reconstruction: byte declarations with verified reference hints.
; Hints are present only where the flat reference bytes match this region.
; No claim is made that the complete game has been analyzed.
; Variation attract title: "MS. PAC IS BACK!" in the native uppercase font.
; Native trace: mode1 dispatcher3E5C/3E68 ->045F,3E8B,3EB7 enqueue1C/0C.
; Renderer2C5E indexes pointer table36A5: entry36BD -> record37FD.
; Header at37FD changes0365->0325: subtract0040 from tile offset to move
; the21-cell record16px right, starting x32,y56. Three blanks put the18-cell
; title at x56..199, centered x128 over the marquee x60..195 (not screen x112).
; Separate yellow starring text33 now selects mirroredB630 via370B: MS. PAC-MAN.
; Its native ten-cell3D95 record stays intact; B630 adds one cell with a period
; while retaining the space, native yellow89, x80/y128 and clear terminators.
; Manufacturer task9642 enqueues1C/13; pointer36CB selects record3D3C.
; Replace blank3D4D with native W57: "MIDWAY MFG CO" -> "MIDWAY MFG COW".
; Retain header025B, nineteen cells, color81 and remaining three blanks.
; Only these two data bytes change from the preceding title build. Text code,
; copy lengths, animation timing and graphics stay exact. Glyph25='.',5B='!'.
; U7 address/data pins are scrambled. Emit each annotated title glyph through
; the inverse of the canonical data permutation (0,4,5,7,6,3,2,1).
; Attract challenge (mode1 stage0F only): table3E86 now selects3B1A.
; Native Ms.Pac-Man script3497 still runs exactly once/frame. Before her final
; step from logical X113 to114, CALL3497 then draw two centered white records.
; 3B08..3B19: DW0275 / CAN YOU BEAT / native draw-clear terminators.
; 3B1A: LD A,(4D09) / CP113 / JP NZ,3497 / CALL3497 / JP3CF4 / NOP,NOP.
; 3CE0..3CF3: DW0297 / ALL 54 STAGES? / native terminators (glyph26='?').
; 3CF4: LD HL,3B08 / CALL2C62 / LD HL,3CE0 / JP2C62.
; Lines occupy x80..175,y184..191 and x72..183,y200..207, centered under
; her x128 stop. No new persistent RAM or recurring redraw, and no sprite,
; animation, music, palette, timer or hardware-I/O change. Native help/start
; screen clears own cleanup. The replaced LOW U7 history3B08..29 is bypassed
; by variation2BF4->8793; physical HIGH6J remains unchanged. Sound-padding
; 3CE0..3CFF is beyond the preserved live empty terminators3CDE/3CDF. Bounded
; predecessor allocation audits and live controls are stored under build/.
    MACRO U7_DECODED_BYTE tile
    DB ((tile & $18) << 3) | (tile & $20) | ((tile & $40) >> 2) | ((tile & $07) << 1) | ((tile & $80) >> 7)
    ENDM
; Chase-only music: 364E selects song2 on completed board5. Voice pointers
; 9689 ->3BD4 and9681 ->3C58 select two exclusive streams. Native2DA5..2DC6
; reads high3 note bits as a power-of-two duration via3BB0; low5 encode pitch
; or a rest. Subtract20 halves every duration exactly; all native lengths>=4.
; Keep F1 waveform/F2 octave/F3 volume/F4 envelope and FF termination intact.
; Each declaration retains its native note for readable review. The macro
; emits physical U7 pin order, with CPU/physical addresses at every edited byte.
; No parser/IRQ/hardware-write change, extra ticks, new RAM or decode-trap access.
    MACRO CHASE_NOTE native_note
    ASSERT native_note >= $20 && native_note < $F0
    U7_DECODED_BYTE native_note-$20
    ENDM
    ORG $B000
CHIP_U7_START:
    DB $22,$00,$00,$02,$00,$80,$A4,$11,$FD,$04,$95,$42,$A0,$28,$80,$7D ; $B000
    DB $FD,$A0,$15,$06,$A0,$2C,$00,$68,$A0,$2A,$F8,$3D,$B1,$A4,$0E,$90 ; $B010
    DB $EB,$A0,$A2,$98,$A2,$0C,$FF,$33,$1D,$A6,$5E,$68,$FA,$3D,$4E,$15 ; $B020
    DB $5E,$FA,$2F,$15,$5A,$A0,$28,$8A,$93,$50,$A4,$11,$90,$F2,$27,$5E ; $B030
    DB $12,$1B,$3B,$0C,$28,$5B,$DC,$68,$82,$FD,$58,$64,$7C,$A2,$A0,$44 ; $B040
    DB $B4,$A2,$FA,$A4,$08,$14,$F8,$A4,$90,$A1,$3D,$02,$20,$82,$13,$F2 ; $B050
    DB $4E,$4E,$5E,$7B,$16,$0B,$12,$A4,$BD,$17,$46,$26,$00,$58,$4E,$08 ; $B060
    DB $00,$10,$B1,$08,$00,$18,$4E,$08,$12,$9C,$12,$16,$22,$0C,$90,$EC ; $B070
    DB $0A,$40,$0E,$E1,$46,$39,$48,$FD,$74,$9B,$74,$AD,$7A,$7A,$D7,$7A ; $B080
    DB $28,$24,$83,$85,$28,$85,$28,$68,$48,$FD,$FF,$FF,$FF,$E4,$00,$5E ; $B090
    DB $EC,$02,$A4,$69,$14,$EC,$8C,$A4,$00,$5E,$FD,$02,$55,$C9,$A8,$7F ; $B0A0
    DB $8C,$A4,$69,$1C,$4C,$48,$17,$C9,$A8,$7F,$C8,$8A,$EC,$06,$A4,$69 ; $B0B0
    DB $5B,$9C,$AA,$C6,$84,$5B,$12,$AC,$F0,$9F,$3B,$E8,$5E,$22,$EC,$5E ; $B0C0
    DB $2C,$AA,$4C,$00,$C0,$7F,$33,$B2,$5C,$5E,$DF,$33,$77,$B4,$66,$E4 ; $B0D0
    DB $08,$EC,$11,$67,$DE,$B6,$22,$8E,$20,$34,$CC,$08,$C0,$DC,$5E,$57 ; $B0E0
    DB $B5,$70,$AA,$BD,$B1,$48,$C0,$04,$9B,$26,$9C,$26,$DC,$C0,$86,$77 ; $B0F0
    DB $DE,$9B,$0C,$66,$5B,$DC,$68,$0C,$F3,$A4,$C2,$FC,$A4,$64,$14,$26 ; $B100
    DB $4E,$3D,$06,$1D,$A2,$FD,$A8,$20,$DC,$68,$E4,$10,$90,$0E,$3D,$02 ; $B110
    DB $90,$3D,$80,$55,$41,$A2,$6F,$A4,$6A,$20,$F9,$A2,$35,$E4,$0C,$06 ; $B120
    DB $E8,$BE,$26,$B4,$26,$80,$F1,$E6,$80,$F1,$E6,$E6,$CA,$15,$D6,$A4 ; $B130
    DB $FF,$02,$00,$00,$02,$FF,$00,$00,$64,$9A,$64,$9A,$9A,$9A,$9A,$9A ; $B140
    DB $2A,$2A,$2A,$24,$24,$24,$24,$02,$42,$80,$4C,$70,$80,$B0,$8E,$88 ; $B150
    DB $9A,$9A,$64,$9A,$64,$94,$54,$2B,$83,$02,$02,$02,$02,$00,$00,$00 ; $B160
    DB $00,$00,$00,$9A,$64,$9A,$64,$9A,$64,$9A,$64,$94,$54,$2B,$89,$50 ; $B170
    DB $69,$14,$82,$02,$00,$C0,$6B,$26,$27,$E4,$04,$5C,$2F,$20,$40,$EC ; $B180
    DB $B1,$03,$0C,$00,$42,$82,$04,$5E,$00,$5E,$A4,$29,$5A,$22,$CE,$5E ; $B190
    DB $53,$F0,$FD,$0C,$20,$08,$22,$1D,$F0,$FD,$02,$60,$08,$0C,$00,$C0 ; $B1A0
    DB $60,$40,$0C,$04,$FD,$08,$60,$04,$BE,$55,$3C,$20,$EC,$02,$04,$53 ; $B1B0
    DB $E2,$55,$E2,$2B,$EA,$22,$EC,$1D,$EA,$A0,$EC,$99,$07,$50,$52,$1E ; $B1C0
    DB $4F,$6E,$01,$E6,$01,$16,$94,$1A,$6E,$01,$E6,$01,$1C,$94,$1A,$1A ; $B1D0
    DB $01,$49,$04,$90,$58,$12,$D2,$1A,$80,$80,$C4,$C4,$C4,$C4,$C4,$C4 ; $B1E0
    DB $1A,$94,$10,$98,$9E,$5E,$6E,$0B,$10,$10,$5E,$9C,$1A,$94,$6E,$03 ; $B1F0
    DB $5E,$68,$FA,$3D,$4E,$15,$BA,$A0,$2F,$15,$BA,$A0,$28,$8A,$15,$B4 ; $B200
    DB $1E,$80,$29,$B3,$93,$FD,$18,$15,$0C,$02,$17,$EB,$A0,$F6,$3D,$02 ; $B210
    DB $D3,$22,$00,$58,$0C,$08,$A4,$11,$BB,$22,$00,$10,$0C,$08,$A4,$11 ; $B220
    DB $80,$B9,$0C,$08,$A4,$11,$90,$EC,$D3,$80,$40,$0C,$26,$5B,$DC,$68 ; $B230
    DB $90,$9D,$08,$97,$00,$A2,$11,$5E,$A4,$02,$5C,$A4,$00,$90,$F7,$E4 ; $B240
    DB $EC,$04,$A4,$C9,$5C,$E4,$10,$90,$A4,$C9,$5C,$F0,$A3,$3D,$02,$60 ; $B250
    DB $3D,$04,$60,$0A,$EC,$08,$A4,$E9,$80,$A4,$E9,$5C,$F0,$A3,$3D,$40 ; $B260
    DB $01,$90,$3D,$06,$1D,$2A,$1E,$5B,$4E,$3D,$06,$FD,$06,$20,$40,$0C ; $B270
    DB $17,$C9,$A8,$4C,$28,$17,$C9,$A8,$C9,$A8,$4C,$50,$17,$C9,$A8,$4C ; $B280
    DB $59,$82,$AC,$0C,$0C,$DB,$22,$48,$FD,$B1,$55,$DD,$A8,$FD,$B3,$55 ; $B290
    DB $B7,$55,$BE,$AA,$FD,$BB,$55,$0E,$55,$B7,$AA,$FD,$F1,$55,$FB,$AA ; $B2A0
    DB $02,$9F,$5E,$22,$6C,$5E,$DF,$F2,$DF,$F8,$03,$84,$33,$3B,$EC,$04 ; $B2B0
    DB $82,$EC,$5E,$9B,$26,$DC,$26,$9C,$66,$B6,$82,$06,$00,$C0,$CA,$26 ; $B2C0
    DB $04,$00,$C0,$80,$22,$8E,$5E,$F0,$CC,$02,$C0,$00,$DB,$7C,$00,$DB ; $B2D0
    DB $02,$DB,$66,$DB,$66,$80,$02,$53,$AC,$02,$22,$20,$5E,$FC,$26,$2D ; $B2E0
    DB $82,$00,$00,$60,$5F,$E4,$04,$5C,$17,$4D,$0A,$F0,$7F,$C8,$A0,$1E ; $B2F0
    DB $40,$5B,$7B,$A4,$80,$F7,$A4,$11,$E4,$10,$90,$3D,$30,$15,$56,$26 ; $B300
    DB $10,$90,$3D,$80,$15,$56,$26,$CC,$A4,$E4,$00,$90,$27,$20,$B9,$5B ; $B310
    DB $7D,$FF,$20,$B7,$80,$3B,$57,$06,$10,$0C,$08,$EC,$10,$BE,$68,$20 ; $B320
    DB $11,$90,$E4,$10,$90,$3D,$80,$55,$22,$00,$60,$66,$F8,$AB,$20,$F7 ; $B330
    DB $04,$A8,$40,$D1,$42,$A9,$4E,$D0,$9A,$9B,$74,$9B,$74,$65,$74,$9A ; $B340
    DB $9A,$85,$28,$85,$28,$24,$24,$24,$48,$99,$4A,$09,$84,$A1,$86,$9B ; $B350
    DB $D4,$6B,$AB,$9B,$74,$9B,$74,$65,$28,$24,$83,$29,$02,$98,$0C,$F1 ; $B360
    DB $FF,$7A,$7A,$7A,$7A,$7A,$7A,$7A,$7A,$9D,$D4,$6B,$AB,$2A,$2A,$2A ; $B370
    DB $40,$5A,$3D,$4E,$57,$EE,$57,$EE,$EC,$AC,$A4,$44,$58,$53,$06,$08 ; $B380
    DB $02,$08,$02,$02,$02,$86,$AE,$26,$AE,$F4,$AE,$0D,$AE,$CB,$AE,$A3 ; $B390
    DB $EA,$37,$EA,$0D,$EA,$04,$EC,$58,$EA,$BC,$EA,$B5,$EA,$02,$00,$04 ; $B3A0
    DB $E0,$D1,$E0,$35,$E0,$79,$E0,$BD,$E2,$64,$E2,$D0,$E2,$12,$E2,$82 ; $B3B0
    DB $D2,$D6,$6E,$43,$6E,$81,$7B,$04,$94,$98,$10,$14,$9A,$98,$98,$5E ; $B3C0
    DB $10,$90,$58,$12,$D2,$1A,$94,$10,$01,$6F,$04,$A2,$10,$5E,$94,$10 ; $B3D0
    DB $96,$6E,$0F,$00,$6E,$00,$01,$3D,$6E,$3D,$42,$5E,$22,$D1,$5E,$ED ; HSS generated physical u7+3E0; high-scores.asm.
    DB $87,$0A,$0C,$0C,$17,$B8,$08,$5B,$E4,$10,$90,$1E,$22,$D9,$5E,$6E ; HSS generated physical u7+3F0; high-scores.asm.
    DB $90,$F2,$0D,$5E,$FA,$1D,$04,$7E,$F2,$2F,$20,$8A,$A4,$0E,$90,$F8 ; $B400
    DB $FA,$FD,$04,$D5,$06,$A0,$17,$14,$4E,$4E,$4E,$4E,$DE,$0C,$00,$17 ; $B410
    DB $93,$50,$A4,$11,$90,$F2,$27,$BE,$5A,$A0,$F2,$0F,$0F,$03,$1D,$A2 ; $B420
    DB $15,$54,$A0,$E6,$E6,$E6,$E6,$33,$FC,$27,$E3,$15,$AB,$A0,$1D,$A6 ; $B430
    DB $33,$F8,$FD,$10,$64,$78,$A2,$E0,$FD,$18,$64,$B0,$A2,$E0,$06,$64 ; $B440
    DB $38,$14,$E4,$00,$90,$1E,$E4,$10,$3D,$4E,$1E,$F2,$3D,$B1,$4E,$4E ; $B450
    DB $11,$90,$E4,$10,$90,$3D,$80,$60,$00,$58,$B1,$08,$00,$10,$4E,$08 ; $B460
    DB $00,$18,$B1,$08,$5E,$10,$12,$9E,$02,$BE,$6A,$20,$F9,$6F,$A4,$06 ; $B470
    DB $FF,$FF,$FF,$9B,$74,$9B,$74,$9B,$7A,$7A,$7A,$9D,$D4,$6B,$AB,$50 ; $B480
    DB $02,$D9,$0A,$40,$0E,$E1,$46,$39,$FD,$02,$55,$C9,$A8,$7F,$C8,$A4 ; $B490
    DB $69,$1C,$4C,$00,$17,$C9,$A8,$E4,$C8,$8E,$EC,$04,$A4,$69,$14,$EC ; $B4A0
    DB $A8,$E4,$00,$5E,$FD,$02,$55,$C9,$14,$EC,$8C,$A4,$69,$1C,$4C,$C0 ; $B4B0
    DB $DF,$FA,$03,$C6,$84,$22,$4E,$5E,$DF,$F2,$57,$6E,$9F,$FD,$FF,$15 ; $B4C0
    DB $DE,$33,$EC,$06,$9F,$9E,$9B,$22,$42,$5C,$5E,$E4,$B4,$5C,$23,$60 ; $B4D0
    DB $5E,$F0,$9F,$EA,$BE,$82,$00,$00,$62,$57,$62,$57,$62,$57,$62,$2F ; $B4E0
    DB $3D,$4E,$53,$77,$5B,$12,$AC,$77,$22,$4E,$5E,$F0,$9F,$AC,$00,$77 ; $B4F0
    DB $6C,$5B,$DC,$68,$93,$8C,$00,$22,$FC,$A4,$54,$14,$E4,$01,$90,$4E ; $B500
    DB $02,$E8,$A4,$69,$12,$0C,$62,$5B,$1D,$68,$1E,$5B,$DC,$68,$E4,$10 ; $B510
    DB $00,$90,$B7,$22,$0E,$90,$6F,$BE,$D3,$33,$93,$A4,$11,$90,$13,$EC ; $B520
    DB $E6,$13,$B2,$26,$EC,$EE,$BE,$26,$B3,$D3,$80,$D9,$A2,$11,$5E,$0C ; $B530
    DB $FF,$02,$00,$00,$02,$FF,$00,$9A,$64,$9A,$64,$94,$54,$2B,$89,$2A ; $B540
    DB $02,$02,$02,$D0,$04,$40,$0E,$30,$C2,$94,$54,$2B,$89,$65,$64,$9A ; $B550
    DB $89,$85,$28,$2A,$52,$50,$28,$24,$00,$00,$00,$00,$00,$00,$00,$00 ; $B560
    DB $9A,$9A,$9A,$65,$64,$9A,$9A,$9A,$28,$24,$83,$22,$18,$18,$40,$D0 ; $B570
    DB $FC,$A4,$E9,$5C,$82,$04,$00,$C0,$04,$A4,$59,$5C,$A4,$D9,$5C,$22 ; $B580
    DB $02,$48,$00,$7B,$A1,$EC,$02,$A4,$EC,$00,$A4,$2B,$5A,$0C,$88,$5F ; $B590
    DB $5A,$53,$22,$FD,$58,$53,$0A,$1B,$82,$E4,$86,$5C,$0C,$02,$FD,$02 ; $B5A0
    DB $0C,$06,$DF,$13,$17,$B4,$6A,$57,$22,$00,$00,$24,$95,$5A,$53,$E4 ; $B5B0
    DB $EA,$10,$EC ; $B5C0
    U7_DECODED_BYTE $30 ; physicalB5C3: enabled370B, text33 ->B630.
    U7_DECODED_BYTE $B6 ; physicalB5C4: enabled370C, pointer high byte.
    DB $82,$EC,$A9,$50,$10,$96,$16,$5E,$94,$1A,$6E ; $B5C5
    DB $18,$52,$98,$10,$10,$10,$6E,$4F,$10,$90,$58,$12,$D2,$6E,$4F,$6E ; $B5D0
    DB $94,$10,$5E,$5C,$1A,$6E,$0B,$6E,$80,$80,$49,$04,$90,$58,$12,$D2 ; $B5E0
    DB $6E,$01,$85,$04,$1E,$12,$5A,$1A,$6E,$01,$94,$04,$94,$1A,$12,$18 ; $B5F0
    DB $F2,$0F,$0F,$03,$1D,$A2,$5E,$FA,$A0,$E6,$E6,$E6,$E6,$F0,$9D,$80 ; $B600
    DB $1A,$A0,$F6,$7D,$B1,$15,$1A,$A0,$7D,$02,$DE,$0C,$00,$A2,$11,$5E ; $B610
    DB $90,$AC,$00,$68,$20,$F7,$28,$80,$90,$EC,$10,$BE,$68,$20,$F9,$28 ; $B620
    DB $4E,$BE,$68,$20,$F9,$28,$80,$B9,$17,$B8,$A2,$F6,$1D,$A0,$A4,$09 ; $B630
    DB $A4,$11,$90,$6F,$A4,$00,$5C,$E8,$00,$90,$6E,$1E,$3D,$31,$60,$0A ; $B640
    DB $6E,$5E,$3D,$30,$60,$0A,$EC,$02,$0A,$EC,$40,$A4,$E9,$5C,$F0,$A3 ; $B650
    DB $5C,$F0,$A3,$3D,$08,$60,$0A,$EC,$60,$0A,$EC,$20,$A4,$E9,$5C,$E4 ; $B660
    DB $DC,$68,$E4,$01,$90,$4E,$4E,$4E,$64,$5B,$DC,$68,$17,$C8,$A4,$0E ; $B670
    DB $4C,$A0,$17,$C9,$A8,$4C,$E8,$17,$98,$17,$C9,$A8,$E4,$00,$5E,$2F ; $B680
    DB $5E,$DB,$7C,$00,$DB,$3C,$02,$FC,$76,$AA,$FD,$B5,$55,$8F,$AA,$FD ; $B690
    DB $AC,$FD,$BD,$55,$29,$AA,$FD,$BF,$FD,$FF,$55,$57,$AA,$BC,$3B,$EC ; $B6A0
    DB $09,$5B,$9C,$AA,$84,$5B,$12,$AC,$9F,$5E,$22,$6C,$5E,$DF,$F2,$0B ; $B6B0
    DB $C0,$00,$33,$9B,$DF,$77,$93,$B4,$5C,$22,$8E,$5E,$F0,$9F,$B2,$82 ; $B6C0
    DB $9F,$EA,$BE,$82,$00,$00,$20,$08,$3C,$02,$C2,$DB,$BA,$00,$DB,$B8 ; $B6D0
    DB $17,$63,$A8,$22,$CE,$5E,$F0,$9F,$26,$2D,$26,$2D,$26,$2D,$26,$2D ; $B6E0
    DB $2F,$55,$8B,$22,$6F,$A4,$00,$5E,$82,$02,$00,$C0,$AF,$EC,$10,$A4 ; $B6F0
    DB $90,$E4,$10,$90,$3D,$80,$60,$BD,$0C,$40,$5B,$7B,$A4,$80,$F7,$E4 ; $B700
    DB $02,$0C,$08,$A4,$11,$90,$5B,$7B,$7B,$A4,$A4,$11,$90,$E4,$00,$90 ; $B710
    DB $F6,$FD,$80,$D5,$63,$A4,$22,$00,$F9,$28,$80,$BF,$5B,$B9,$E4,$A4 ; $B720
    DB $DF,$A4,$17,$56,$26,$A4,$11,$90,$53,$A0,$A2,$AA,$A2,$A0,$A4,$00 ; $B730
    DB $82,$40,$8C,$A8,$8E,$9A,$9A,$9A,$9B,$9A,$9A,$9A,$9A,$65,$64,$9A ; $B740
    DB $24,$29,$02,$98,$0C,$F1,$0E,$61,$74,$9B,$74,$9D,$D4,$6B,$AB,$9D ; $B750
    DB $74,$9A,$9B,$85,$28,$2A,$52,$50,$0E,$61,$48,$99,$4A,$FD,$FF,$FF ; $B760
    DB $7A,$AD,$7A,$7A,$D7,$7A,$7A,$7A,$2A,$85,$28,$85,$28,$68,$02,$D9 ; $B770
    DB $6E,$CC,$C8,$07,$FD,$C0,$20,$04,$02,$04,$02,$02,$02,$02,$48,$02 ; $B780
    DB $AE,$A4,$AE,$12,$AE,$D4,$AE,$74,$AE,$22,$EA,$00,$EA,$FB,$AE,$3E ; $B790
    DB $E0,$D4,$E0,$E8,$EA,$9E,$EA,$97,$00,$06,$00,$E9,$E0,$19,$E0,$5D ; $B7A0
    DB $E0,$00,$E2,$44,$E2,$C4,$E2,$7E,$EC,$0D,$E2,$8F,$E2,$A1,$E2,$EB ; $B7B0
    DB $90,$9A,$96,$50,$10,$96,$98,$12,$5C,$6E,$0F,$6E,$01,$6F,$04,$A2 ; $B7C0
    DB $5E,$5C,$58,$D2,$10,$6E,$0F,$6E,$A4,$10,$90,$58,$12,$D2,$1A,$94 ; $B7D0
    DB $30,$15,$CD,$06,$5B,$EF,$E5,$FC,$B2,$26,$0C,$C0,$20,$0C,$AA,$15 ; HSS generated physical u7+7E0; high-scores.asm.
    DB $17,$8C,$55,$A0,$E7,$5B,$99,$0A,$2D,$B0,$17,$1F,$AE ; HSS generated physical u7+7F0; high-scores.asm.
    U7_DECODED_BYTE $05 ; physical $B7FD: CPU $37FD, title offset low byte ($0305).
    DB $06 ; $B7FE: title offset high byte03 in scrambled storage.
    U7_DECODED_BYTE $40 ; physical $B7FF: CPU $37FF, title cell 0
    U7_DECODED_BYTE $40 ; physical $B800: CPU $3800, title cell 1
    U7_DECODED_BYTE $40 ; physical $B801: CPU $3801, title cell 2
    U7_DECODED_BYTE $4D ; physical $B802: CPU $3802, title cell 3
    U7_DECODED_BYTE $53 ; physical $B803: CPU $3803, title cell 4
    U7_DECODED_BYTE $25 ; physical $B804: CPU $3804, title cell 5
    U7_DECODED_BYTE $40 ; physical $B805: CPU $3805, title cell 6
    U7_DECODED_BYTE $50 ; physical $B806: CPU $3806, title cell 7
    U7_DECODED_BYTE $41 ; physical $B807: CPU $3807, title cell 8
    U7_DECODED_BYTE $4B ; physical $B808: CPU $3810, title cell 17
    U7_DECODED_BYTE $5B ; physical $B809: CPU $3811, title cell 18
    U7_DECODED_BYTE $40 ; physical $B80A: CPU $3812, title cell 19
    U7_DECODED_BYTE $40 ; physical $B80B: CPU $3813, title cell 20
    DB $6E,$0F,$6E,$01 ; $B80C
    U7_DECODED_BYTE $54 ; Act6 CPU 3820; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $53 ; Act6 CPU 3821; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 3822; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4D ; Act6 CPU 3823; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $53 ; Act6 CPU 3824; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $25 ; Act6 CPU 3825; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 3826; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $50 ; Act6 CPU 3827; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $52 ; Act6 CPU 3830; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $5B ; Act6 CPU 3831; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2F ; Act6 CPU 3832; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $8F ; Act6 CPU 3833; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $05 ; Act6 CPU 3834; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $03 ; Act6 CPU 3835; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $01 ; Act6 CPU 3836; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 3837; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $49 ; Act6 CPU 3840; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4E ; Act6 CPU 3841; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $54 ; Act6 CPU 3842; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 3843; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $42 ; Act6 CPU 3844; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 3845; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4E ; Act6 CPU 3846; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $55 ; Act6 CPU 3847; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4E ; Act6 CPU 3850; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $41 ; Act6 CPU 3851; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4C ; Act6 CPU 3852; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 3853; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $53 ; Act6 CPU 3854; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $43 ; Act6 CPU 3855; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 3856; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $52 ; Act6 CPU 3857; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $59 ; Act6 CPU 3860; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 3861; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $46 ; Act6 CPU 3862; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 3863; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $52 ; Act6 CPU 3864; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 3865; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $48 ; Act6 CPU 3866; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $49 ; Act6 CPU 3867; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $52 ; Act6 CPU 3870; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $45 ; Act6 CPU 3871; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $5B ; Act6 CPU 3872; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2F ; Act6 CPU 3873; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $8F ; Act6 CPU 3874; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $5F ; Act6 CPU 3875; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $03 ; Act6 CPU 3876; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $54 ; Act6 CPU 3877; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $CD ; Act6 CPU 3900; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $68 ; Act6 CPU 3901; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $B6 ; Act6 CPU 3902; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $15 ; Act6 CPU 3903; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $20 ; Act6 CPU 3904; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $F8 ; Act6 CPU 3905; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $C3 ; Act6 CPU 3906; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $B0 ; Act6 CPU 3907; decoded source act6-overlay.asm.
    DB $94
    DB $D2
    DB $10
    DB $10
    DB $5E
    DB $56
    DB $6E
    DB $4F
    DB $10,$10,$10,$94,$10,$5A,$6E,$4F,$52,$5C,$10,$10,$A2,$10,$16,$94 ; $B850
    DB $01,$40,$06,$A4,$10,$16,$5E,$52,$18,$52,$98,$10,$6E,$4F,$6E,$01 ; $B860
    DB $10,$10,$A4,$10,$16,$94,$1A,$18,$06,$1C,$94,$1A,$1A,$10,$10,$90 ; $B870
    CHASE_NOTE $93 ; CPU $3C00, physical $B880: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C01, physical $B881: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3C02, physical $B882: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C03, physical $B883: 16 -> 8 ticks
    CHASE_NOTE $93 ; CPU $3C04, physical $B884: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C05, physical $B885: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3C06, physical $B886: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C07, physical $B887: 16 -> 8 ticks
    CHASE_NOTE $77 ; CPU $3C10, physical $B888: 8 -> 4 ticks
    CHASE_NOTE $78 ; CPU $3C11, physical $B889: 8 -> 4 ticks
    CHASE_NOTE $78 ; CPU $3C12, physical $B88A: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3C13, physical $B88B: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3C14, physical $B88C: 8 -> 4 ticks
    CHASE_NOTE $68 ; CPU $3C15, physical $B88D: 8 -> 4 ticks
    CHASE_NOTE $91 ; CPU $3C16, physical $B88E: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3C17, physical $B88F: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3C20, physical $B890: 16 -> 8 ticks
    CHASE_NOTE $92 ; CPU $3C21, physical $B891: 16 -> 8 ticks
    CHASE_NOTE $93 ; CPU $3C22, physical $B892: 16 -> 8 ticks
    CHASE_NOTE $8C ; CPU $3C23, physical $B893: 16 -> 8 ticks
    CHASE_NOTE $8A ; CPU $3C24, physical $B894: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3C25, physical $B895: 16 -> 8 ticks
    CHASE_NOTE $86 ; CPU $3C26, physical $B896: 16 -> 8 ticks
    CHASE_NOTE $90 ; CPU $3C27, physical $B897: 16 -> 8 ticks
    CHASE_NOTE $90 ; CPU $3C30, physical $B898: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C31, physical $B899: 16 -> 8 ticks
    CHASE_NOTE $91 ; CPU $3C32, physical $B89A: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3C33, physical $B89B: 16 -> 8 ticks
    CHASE_NOTE $81 ; CPU $3C34, physical $B89C: 16 -> 8 ticks
    DB $FF,$1E,$A0 ; $B89D
    DB $BE,$20,$5C,$80,$5A,$80,$58,$80,$3C,$A0,$3E,$10,$B0,$B1,$F7,$E6 ; $B8A0
    CHASE_NOTE $88 ; CPU $3C60, physical $B8B0: 16 -> 8 ticks
    CHASE_NOTE $6C ; CPU $3C61, physical $B8B1: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3C62, physical $B8B2: 8 -> 4 ticks
    CHASE_NOTE $72 ; CPU $3C63, physical $B8B3: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3C64, physical $B8B4: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3C65, physical $B8B5: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3C66, physical $B8B6: 8 -> 4 ticks
    CHASE_NOTE $93 ; CPU $3C67, physical $B8B7: 16 -> 8 ticks
    CHASE_NOTE $7A ; CPU $3C70, physical $B8B8: 8 -> 4 ticks
    CHASE_NOTE $78 ; CPU $3C71, physical $B8B9: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3C72, physical $B8BA: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3C73, physical $B8BB: 8 -> 4 ticks
    CHASE_NOTE $96 ; CPU $3C74, physical $B8BC: 16 -> 8 ticks
    CHASE_NOTE $6C ; CPU $3C75, physical $B8BD: 8 -> 4 ticks
    CHASE_NOTE $91 ; CPU $3C76, physical $B8BE: 16 -> 8 ticks
    CHASE_NOTE $A0 ; CPU $3C77, physical $B8BF: 32 -> 16 ticks
    DB $8D,$06,$10,$12,$18,$18,$52,$98,$10,$12,$98,$10,$10,$10,$A0,$A0 ; $B8C0
    DB $01,$D4,$04,$10,$10,$10,$10,$10,$02,$02,$6E,$01,$0C,$26,$0D,$26 ; HSS generated physical u7+8D0; high-scores.asm.
    DB $5A,$52,$18,$9E,$12,$D2,$10,$5A,$10,$6E,$03,$6E,$01,$1B,$04,$AA ; HSS generated physical u7+8E0; high-scores.asm.
    DB $12,$D2,$1A,$94,$96,$6E,$4F,$7C,$56,$D2,$6E,$03,$6E,$01,$5E,$4E ; HSS generated physical u7+8F0; high-scores.asm.
    DB $19,$AF,$DB,$3B,$13,$06,$06,$06,$E7,$06,$8A,$20,$BD,$DB,$72,$33 ; HSS generated physical u7+900; high-scores.asm.
    DB $53,$DA,$06,$9A,$90,$E4,$18,$5E,$1E,$1A,$10,$58,$1A,$98,$98,$1A ; HSS generated physical u7+910; high-scores.asm.
    DB $7E,$2C,$5E,$53,$12,$18,$18,$10,$02,$06,$02,$02,$02,$06,$04,$04 ; HSS generated physical u7+920; high-scores.asm.
    DB $08,$0C,$04,$04,$04,$04,$08,$04,$02,$02,$02,$02,$04,$08,$08,$08 ; $B930
    DB $0B ; physicalB940, retained.
    DB $7E ; physicalB941, retained.
    DB $95 ; physicalB942, retained.
    DB $F5 ; physicalB943, retained.
    DB $E4 ; physicalB944, retained.
    DB $28 ; physicalB945, retained.
    DB $C0 ; physicalB946, retained.
    DB $B5 ; physicalB947, retained.
    U7_DECODED_BYTE $55 ; physicalB948: challenge CPU3B10.
    U7_DECODED_BYTE $40 ; physicalB949: challenge CPU3B11.
    U7_DECODED_BYTE $42 ; physicalB94A: challenge CPU3B12.
    U7_DECODED_BYTE $45 ; physicalB94B: challenge CPU3B13.
    U7_DECODED_BYTE $41 ; physicalB94C: challenge CPU3B14.
    U7_DECODED_BYTE $54 ; physicalB94D: challenge CPU3B15.
    U7_DECODED_BYTE $2F ; physicalB94E: challenge CPU3B16.
    U7_DECODED_BYTE $8F ; physicalB94F: challenge CPU3B17.
    U7_DECODED_BYTE $97 ; physicalB950: challenge CPU3B20.
    U7_DECODED_BYTE $34 ; physicalB951: challenge CPU3B21.
    U7_DECODED_BYTE $CD ; physicalB952: challenge CPU3B22.
    U7_DECODED_BYTE $97 ; physicalB953: challenge CPU3B23.
    U7_DECODED_BYTE $34 ; physicalB954: challenge CPU3B24.
    U7_DECODED_BYTE $C3 ; physicalB955: challenge CPU3B25.
    U7_DECODED_BYTE $F4 ; physicalB956: challenge CPU3B26.
    U7_DECODED_BYTE $3C ; physicalB957: challenge CPU3B27.
    DB $B6 ; physicalB958, retained.
    DB $20 ; physicalB959, retained.
    DB $00 ; physicalB95A, retained.
    DB $48 ; physicalB95B, retained.
    DB $00 ; physicalB95C, retained.
    DB $44 ; physicalB95D, retained.
    DB $CE ; physicalB95E, retained.
    DB $00 ; physicalB95F, retained.
    DB $D2,$02,$0C,$40,$00,$00,$04,$00,$D2,$04,$0C,$44,$00,$00,$04,$00 ; $B960
    DB $D2,$08,$0C,$48,$00,$0C,$04,$00,$AC,$0E,$0F,$7E,$00,$00,$08,$00 ; $B970
    DB $6E,$01,$76,$04,$96,$98,$12,$94,$01,$48,$06,$5A,$96,$10,$90,$12 ; $B980
    DB $01,$76,$04,$10,$10,$10,$10,$10,$76,$04,$12,$16,$98,$10,$52,$52 ; $B990
    DB $76,$04,$98,$50,$1A,$D2,$10,$5A,$EF,$E5,$57,$1C,$15,$C9,$E5,$33 ; HSS generated physical u7+9A0; high-scores.asm.
    DB $80,$19,$91,$EC,$E4,$04,$5C,$3F,$EB,$EC,$C9,$EC,$07,$A8,$25,$EC ; $B9B0
    DB $DB,$7C,$A0,$DB,$3C,$A2,$AC,$03,$DB,$7C,$90,$DB,$3C,$92,$AC,$09 ; $B9C0
    DB $FF,$4A,$DB,$42,$DB,$7C,$00,$DB,$06,$AC,$41,$DB,$7C,$80,$DB,$3C ; $B9D0
    DB $AC,$41,$DB,$7C,$20,$DB,$3C,$22,$47,$DB,$7C,$A0,$DB,$3C,$A2,$AA ; $B9E0
    DB $DB,$7C,$10,$DB,$3C,$12,$AA,$DB,$7C,$90,$DB,$3C,$92,$AA,$DB,$7C ; $B9F0
    U7_DECODED_BYTE $40 ; Act6 CPU 3880; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $46 ; Act6 CPU 3881; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 3882; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $52 ; Act6 CPU 3883; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 3884; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $50 ; Act6 CPU 3885; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4C ; Act6 CPU 3886; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $41 ; Act6 CPU 3887; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $6B ; Act6 CPU 3890; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $02 ; Act6 CPU 3891; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $54 ; Act6 CPU 3892; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $48 ; Act6 CPU 3893; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $45 ; Act6 CPU 3894; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 3895; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $45 ; Act6 CPU 3896; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4E ; Act6 CPU 3897; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 38A0; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $CB ; Act6 CPU 38A1; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $D4 ; Act6 CPU 38A2; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $71 ; Act6 CPU 38A3; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $CB ; Act6 CPU 38A4; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $94 ; Act6 CPU 38A5; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2C ; Act6 CPU 38A6; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $10 ; Act6 CPU 38A7; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $73 ; Act6 CPU 38B0; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2C ; Act6 CPU 38B1; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $72 ; Act6 CPU 38B2; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $C9 ; Act6 CPU 38B3; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $27 ; Act6 CPU 38B4; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $11 ; Act6 CPU 38B5; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $1F ; Act6 CPU 38B6; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2F ; Act6 CPU 38B7; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $32 ; Act6 CPU 38C0; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 38C1; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 38C2; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $CD ; Act6 CPU 38C3; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $75 ; Act6 CPU 38C4; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $26 ; Act6 CPU 38C5; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $CD ; Act6 CPU 38C6; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 38C7; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2C ; Act6 CPU 38D0; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $CD ; Act6 CPU 38D1; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $DA ; Act6 CPU 38D2; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $B3 ; Act6 CPU 38D3; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $AF ; Act6 CPU 38D4; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $C9 ; Act6 CPU 38D5; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $C5 ; Act6 CPU 38D6; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $EF ; Act6 CPU 38D7; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4E ; Act6 CPU 38E0; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $FE ; Act6 CPU 38E1; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $09 ; Act6 CPU 38E2; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $DA ; Act6 CPU 38E3; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $3E ; Act6 CPU 38E4; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $80 ; Act6 CPU 38E5; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $3D ; Act6 CPU 38E6; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $E6 ; Act6 CPU 38E7; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $17 ; Act6 CPU 38F0; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $7E ; Act6 CPU 38F1; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $16 ; Act6 CPU 38F2; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $7F ; Act6 CPU 38F3; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $09 ; Act6 CPU 38F4; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $21 ; Act6 CPU 38F5; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $06 ; Act6 CPU 38F6; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 38F7; decoded source act6-overlay.asm.
    DB $10,$10,$6E,$4F,$6E,$01,$44,$06,$5E,$5C,$1A,$6E,$4F,$6E,$01,$44 ; $BA40
    DB $4F,$6E,$01,$64,$99,$5E,$FC,$FD,$4C,$06,$98,$12,$14,$58,$1A,$10 ; HSS generated physical u7+A50; high-scores.asm.
    DB $90,$94,$52,$1E,$50,$98,$6E,$4F,$4F,$6E,$1B,$3B,$F2,$0F,$EA,$DE ; HSS generated physical u7+A60; high-scores.asm.
    DB $3B,$DB,$3B,$93,$86,$86,$86,$02,$33,$93,$02,$7C,$58,$8C,$40,$44 ; HSS generated physical u7+A70; high-scores.asm.
    CHASE_NOTE $75 ; CPU $3C80, physical $BA80: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3C81, physical $BA81: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3C82, physical $BA82: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3C83, physical $BA83: 8 -> 4 ticks
    CHASE_NOTE $68 ; CPU $3C84, physical $BA84: 8 -> 4 ticks
    CHASE_NOTE $68 ; CPU $3C85, physical $BA85: 8 -> 4 ticks
    CHASE_NOTE $65 ; CPU $3C86, physical $BA86: 8 -> 4 ticks
    CHASE_NOTE $66 ; CPU $3C87, physical $BA87: 8 -> 4 ticks
    CHASE_NOTE $6C ; CPU $3C90, physical $BA88: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3C91, physical $BA89: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3C92, physical $BA8A: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3C93, physical $BA8B: 8 -> 4 ticks
    CHASE_NOTE $6B ; CPU $3C94, physical $BA8C: 8 -> 4 ticks
    CHASE_NOTE $6C ; CPU $3C95, physical $BA8D: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3C96, physical $BA8E: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3C97, physical $BA8F: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3CA0, physical $BA90: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3CA1, physical $BA91: 8 -> 4 ticks
    CHASE_NOTE $74 ; CPU $3CA2, physical $BA92: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3CA3, physical $BA93: 8 -> 4 ticks
    CHASE_NOTE $6A ; CPU $3CA4, physical $BA94: 8 -> 4 ticks
    CHASE_NOTE $6B ; CPU $3CA5, physical $BA95: 8 -> 4 ticks
    CHASE_NOTE $6C ; CPU $3CA6, physical $BA96: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3CA7, physical $BA97: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3CB0, physical $BA98: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3CB1, physical $BA99: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3CB2, physical $BA9A: 8 -> 4 ticks
    CHASE_NOTE $68 ; CPU $3CB3, physical $BA9B: 8 -> 4 ticks
    CHASE_NOTE $48 ; CPU $3CB4, physical $BA9C: 4 -> 2 ticks
    CHASE_NOTE $40 ; CPU $3CB5, physical $BA9D: 4 -> 2 ticks
    CHASE_NOTE $68 ; CPU $3CB6, physical $BA9E: 8 -> 4 ticks
    CHASE_NOTE $67 ; CPU $3CB7, physical $BA9F: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3CC0, physical $BAA0: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3CC1, physical $BAA1: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3CC2, physical $BAA2: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3CC3, physical $BAA3: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3CC4, physical $BAA4: 8 -> 4 ticks
    CHASE_NOTE $95 ; CPU $3CC5, physical $BAA5: 16 -> 8 ticks
    CHASE_NOTE $75 ; CPU $3CC6, physical $BAA6: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3CC7, physical $BAA7: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3CD0, physical $BAA8: 8 -> 4 ticks
    CHASE_NOTE $6A ; CPU $3CD1, physical $BAA9: 8 -> 4 ticks
    CHASE_NOTE $6C ; CPU $3CD2, physical $BAAA: 8 -> 4 ticks
    CHASE_NOTE $91 ; CPU $3CD3, physical $BAAB: 16 -> 8 ticks
    CHASE_NOTE $90 ; CPU $3CD4, physical $BAAC: 16 -> 8 ticks
    CHASE_NOTE $91 ; CPU $3CD5, physical $BAAD: 16 -> 8 ticks
    DB $FF,$10 ; $BAAE
    U7_DECODED_BYTE $97 ; physicalBAB0: challenge CPU3CE0.
    U7_DECODED_BYTE $02 ; physicalBAB1: challenge CPU3CE1.
    U7_DECODED_BYTE $41 ; physicalBAB2: challenge CPU3CE2.
    U7_DECODED_BYTE $4C ; physicalBAB3: challenge CPU3CE3.
    U7_DECODED_BYTE $4C ; physicalBAB4: challenge CPU3CE4.
    U7_DECODED_BYTE $40 ; physicalBAB5: challenge CPU3CE5.
    U7_DECODED_BYTE $35 ; physicalBAB6: challenge CPU3CE6.
    U7_DECODED_BYTE $34 ; physicalBAB7: challenge CPU3CE7.
    U7_DECODED_BYTE $2F ; physicalBAB8: challenge CPU3CF0.
    U7_DECODED_BYTE $8F ; physicalBAB9: challenge CPU3CF1.
    U7_DECODED_BYTE $2F ; physicalBABA: challenge CPU3CF2.
    U7_DECODED_BYTE $80 ; physicalBABB: challenge CPU3CF3.
    U7_DECODED_BYTE $21 ; physicalBABC: challenge CPU3CF4.
    U7_DECODED_BYTE $08 ; physicalBABD: challenge CPU3CF5.
    U7_DECODED_BYTE $3B ; physicalBABE: challenge CPU3CF6.
    U7_DECODED_BYTE $CD ; physicalBABF: challenge CPU3CF7.
    DB $F2,$3D,$4E,$17,$EB,$AF,$7C,$04,$10,$6E,$07,$6E,$01,$9A,$90,$10 ; HSS generated physical u7+AC0; high-scores.asm.
    DB $98,$12,$94,$98,$00,$7C,$04,$10,$6E,$0B,$6E,$01,$EA,$04,$10,$10 ; HSS generated physical u7+AD0; high-scores.asm.
    DB $A2,$10,$6E,$03,$6E,$01,$7C,$04,$0F,$6E,$01,$76,$04,$54,$9A,$5C ; $BAE0
    DB $4F,$6E,$01,$76,$04,$9E,$52,$98,$6E,$01,$76,$04,$98,$50,$1A,$10 ; $BAF0
    DB $02,$02,$06,$02,$02,$02,$08,$02,$02,$78,$0A,$02,$02,$02,$C0,$08 ; $BB00
    DB $06,$08,$8C,$08,$06,$02,$02,$02,$02,$04,$08,$04,$08,$4C,$04,$08 ; $BB10
    DB $04,$08,$04,$02,$02,$02,$02,$04,$02,$04,$02,$44,$02,$02,$02,$02 ; $BB20
    DB $08,$00,$04,$10,$02,$EC,$EA,$80,$02,$EC,$EA,$80,$22,$25,$10,$82 ; $BB30
    DB $C8,$B0,$47,$40,$00,$02,$0C,$00,$9C,$48,$FF,$49,$00,$04,$40,$00 ; $BB40
    DB $AC,$E0,$FD,$84,$F1,$08,$4E,$F9,$02,$04,$08,$40,$80,$20,$10,$01 ; $BB50
    DB $05,$45,$85,$C5,$27,$6B,$E1,$17,$DD,$E8,$DF,$E8,$B3,$06,$B5,$06 ; $BB60
    CHASE_NOTE $79 ; CPU $3BE0, physical $BB70: 8 -> 4 ticks
    CHASE_NOTE $79 ; CPU $3BE1, physical $BB71: 8 -> 4 ticks
    CHASE_NOTE $78 ; CPU $3BE2, physical $BB72: 8 -> 4 ticks
    CHASE_NOTE $97 ; CPU $3BE3, physical $BB73: 16 -> 8 ticks
    CHASE_NOTE $76 ; CPU $3BE4, physical $BB74: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3BE5, physical $BB75: 8 -> 4 ticks
    CHASE_NOTE $74 ; CPU $3BE6, physical $BB76: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3BE7, physical $BB77: 8 -> 4 ticks
    CHASE_NOTE $91 ; CPU $3BF0, physical $BB78: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3BF1, physical $BB79: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3BF2, physical $BB7A: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3BF3, physical $BB7B: 16 -> 8 ticks
    CHASE_NOTE $91 ; CPU $3BF4, physical $BB7C: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3BF5, physical $BB7D: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3BF6, physical $BB7E: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3BF7, physical $BB7F: 16 -> 8 ticks
    DB $85 ; physicalBB80, retained.
    DB $A8 ; physicalBB81, retained.
    DB $17 ; physicalBB82, retained.
    DB $EC ; physicalBB83, retained.
    DB $AF ; physicalBB84, retained.
    DB $EC ; physicalBB85, retained.
    U7_DECODED_BYTE $1A ; physicalBB86: challenge CPU3E86.
    U7_DECODED_BYTE $3B ; physicalBB87: challenge CPU3E87.
    DB $A4 ; physicalBB88, retained.
    DB $02 ; physicalBB89, retained.
    DB $5E ; physicalBB8A, retained.
    DB $17 ; physicalBB8B, retained.
    DB $4D ; physicalBB8C, retained.
    DB $0A ; physicalBB8D, retained.
    DB $5B ; physicalBB8E, retained.
    DB $14 ; physicalBB8F, retained.
    DB $4D,$0A,$7F,$C8,$A0,$7F,$C8,$4E,$0A,$7F,$C8,$A2,$17,$4D,$0A,$7F ; $BB90
    DB $17,$4D,$0A,$7F,$C8,$80,$17,$4D,$E4,$02,$5E,$E8,$3D,$4E,$A4,$02 ; $BBA0
    DB $03,$EE,$57,$1E,$60,$A6,$DB,$42,$DB,$7C,$80,$DB,$3C,$82,$AC,$0F ; $BBB0
    DB $14,$A1,$14,$81,$14,$B0,$14,$90,$12,$A1,$12,$81,$12,$B0,$12,$90 ; $BBC0
    DB $10,$A1,$10,$6F,$10,$6D,$10,$6B,$10,$53,$10,$73,$10,$42,$12,$62 ; $BBD0
    DB $12,$53,$12,$73,$12,$42,$14,$62,$14,$53,$14,$55,$14,$57,$14,$59 ; $BBE0
    DB $14,$53,$14,$55,$14,$57,$14,$59,$14,$14,$5F,$14,$91,$14,$00,$5E ; $BBF0
    U7_DECODED_BYTE $43 ; physical $BC00: CPU $3808, title cell 9
    U7_DECODED_BYTE $40 ; physical $BC01: CPU $3809, title cell 10
    U7_DECODED_BYTE $49 ; physical $BC02: CPU $380A, title cell 11
    U7_DECODED_BYTE $53 ; physical $BC03: CPU $380B, title cell 12
    U7_DECODED_BYTE $40 ; physical $BC04: CPU $380C, title cell 13
    U7_DECODED_BYTE $42 ; physical $BC05: CPU $380D, title cell 14
    U7_DECODED_BYTE $41 ; physical $BC06: CPU $380E, title cell 15
    U7_DECODED_BYTE $43 ; physical $BC07: CPU $380F, title cell 16
    U7_DECODED_BYTE $42 ; Act6 CPU 3818; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $03 ; Act6 CPU 3819; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $43 ; Act6 CPU 381A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 381B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4E ; Act6 CPU 381C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $47 ; Act6 CPU 381D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $52 ; Act6 CPU 381E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $41 ; Act6 CPU 381F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $41 ; Act6 CPU 3828; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $43 ; Act6 CPU 3829; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 382A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4D ; Act6 CPU 382B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $41 ; Act6 CPU 382C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $53 ; Act6 CPU 382D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $54 ; Act6 CPU 382E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $45 ; Act6 CPU 382F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 3838; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $77 ; Act6 CPU 3839; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 383A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 383B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 383C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 383D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $50 ; Act6 CPU 383E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 383F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $53 ; Act6 CPU 3848; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $5B ; Act6 CPU 3849; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2F ; Act6 CPU 384A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $8F ; Act6 CPU 384B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $B8 ; Act6 CPU 384C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $02 ; Act6 CPU 384D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $46 ; Act6 CPU 384E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $49 ; Act6 CPU 384F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $45 ; Act6 CPU 3858; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $8F ; Act6 CPU 3859; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2F ; Act6 CPU 385A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $8F ; Act6 CPU 385B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $3D ; Act6 CPU 385C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $03 ; Act6 CPU 385D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $54 ; Act6 CPU 385E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $52 ; Act6 CPU 385F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $47 ; Act6 CPU 3868; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $48 ; Act6 CPU 3869; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $45 ; Act6 CPU 386A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $52 ; Act6 CPU 386B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 386C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $53 ; Act6 CPU 386D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $43 ; Act6 CPU 386E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 386F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $48 ; Act6 CPU 3878; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $41 ; Act6 CPU 3879; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4E ; Act6 CPU 387A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4B ; Act6 CPU 387B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $40 ; Act6 CPU 387C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $59 ; Act6 CPU 387D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 387E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $55 ; Act6 CPU 387F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $81 ; Act6 CPU 3908; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 3909; decoded source act6-overlay.asm.
    DB $08
    DB $06
    DB $5A
    DB $1A
    DB $5A
    DB $5E
    DB $6E
    DB $01
    DB $08
    DB $06
    DB $14
    DB $12
    DB $18
    DB $10
    DB $6E,$01,$40,$06,$A2,$10,$16,$5E,$1A,$18,$52,$98,$10,$6E,$4F,$6E ; $BC50
    DB $5C,$96,$10,$A2,$10,$16,$94,$1A,$40,$06,$A2,$10,$16,$5E,$52,$5C ; $BC60
    DB $52,$98,$96,$6E,$4F,$6E,$01,$40,$58,$12,$D2,$10,$10,$10,$10,$10 ; $BC70
    CHASE_NOTE $93 ; CPU $3C08, physical $BC80: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C09, physical $BC81: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3C0A, physical $BC82: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C0B, physical $BC83: 16 -> 8 ticks
    CHASE_NOTE $B6 ; CPU $3C0C, physical $BC84: 32 -> 16 ticks
    CHASE_NOTE $B3 ; CPU $3C0D, physical $BC85: 32 -> 16 ticks
    CHASE_NOTE $75 ; CPU $3C0E, physical $BC86: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3C0F, physical $BC87: 8 -> 4 ticks
    CHASE_NOTE $88 ; CPU $3C18, physical $BC88: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3C19, physical $BC89: 16 -> 8 ticks
    CHASE_NOTE $91 ; CPU $3C1A, physical $BC8A: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3C1B, physical $BC8B: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3C1C, physical $BC8C: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3C1D, physical $BC8D: 16 -> 8 ticks
    CHASE_NOTE $86 ; CPU $3C1E, physical $BC8E: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C1F, physical $BC8F: 16 -> 8 ticks
    CHASE_NOTE $90 ; CPU $3C28, physical $BC90: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C29, physical $BC91: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3C2A, physical $BC92: 16 -> 8 ticks
    CHASE_NOTE $90 ; CPU $3C2B, physical $BC93: 16 -> 8 ticks
    CHASE_NOTE $90 ; CPU $3C2C, physical $BC94: 16 -> 8 ticks
    CHASE_NOTE $86 ; CPU $3C2D, physical $BC95: 16 -> 8 ticks
    CHASE_NOTE $90 ; CPU $3C2E, physical $BC96: 16 -> 8 ticks
    CHASE_NOTE $96 ; CPU $3C2F, physical $BC97: 16 -> 8 ticks
    DB $56,$80,$58,$80,$5A,$80,$5C,$80 ; $BC98
    DB $54,$80,$1E,$80,$1C,$80,$3A,$A0,$B3,$00,$B5,$04,$B7,$44,$B9,$00 ; $BCA0
    CHASE_NOTE $6C ; CPU $3C68, physical $BCB0: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3C69, physical $BCB1: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3C6A, physical $BCB2: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3C6B, physical $BCB3: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3C6C, physical $BCB4: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3C6D, physical $BCB5: 8 -> 4 ticks
    CHASE_NOTE $96 ; CPU $3C6E, physical $BCB6: 16 -> 8 ticks
    CHASE_NOTE $7C ; CPU $3C6F, physical $BCB7: 8 -> 4 ticks
    CHASE_NOTE $88 ; CPU $3C78, physical $BCB8: 16 -> 8 ticks
    CHASE_NOTE $75 ; CPU $3C79, physical $BCB9: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3C7A, physical $BCBA: 8 -> 4 ticks
    CHASE_NOTE $77 ; CPU $3C7B, physical $BCBB: 8 -> 4 ticks
    CHASE_NOTE $78 ; CPU $3C7C, physical $BCBC: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3C7D, physical $BCBD: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3C7E, physical $BCBE: 8 -> 4 ticks
    CHASE_NOTE $74 ; CPU $3C7F, physical $BCBF: 8 -> 4 ticks
    DB $52,$5E,$5C,$12,$58,$10,$10,$10,$A0,$10,$DA,$DC,$DE,$6E,$8B,$6E ; $BCC0
    DB $10,$10,$6E,$0E,$0E,$0E,$02,$02,$80,$F9,$5E,$53,$D6,$04,$D8,$10 ; HSS generated physical u7+CD0; high-scores.asm.
    DB $1C,$1E,$10,$16,$5E ; $BCE0
    U7_DECODED_BYTE $57 ; physical $BCE5: CPU $3D4D, manufacturer W (formerly blank).
    DB $10,$10,$10,$14,$1A,$96,$98,$10,$90,$58 ; HSS generated physical u7+CE6; high-scores.asm.
    DB $04,$10,$10,$10,$14,$58,$52,$5C,$4E,$4E,$4E,$3D,$4E,$5B,$EB,$AF ; HSS generated physical u7+CF0; high-scores.asm.
    DB $06,$8C,$06,$5B,$3A,$E7,$5B,$7D,$82,$08,$00,$C2,$13,$48,$80,$A5 ; HSS generated physical u7+D00; high-scores.asm.
    DB $9E,$5C,$4F,$10,$16,$50,$12,$5C,$94,$6E,$4F,$E4,$42,$5C,$1D,$D5 ; HSS generated physical u7+D10; high-scores.asm.
    DB $16,$5E,$52,$5C,$00,$00,$00,$02,$04,$02,$02,$02,$02,$04,$08,$08 ; HSS generated physical u7+D20; high-scores.asm.
    DB $08,$08,$08,$0C,$04,$04,$04,$04,$0C,$04,$04,$04,$04,$0C,$08,$0A ; $BD30
    U7_DECODED_BYTE $75 ; physicalBD40: challenge CPU3B08.
    U7_DECODED_BYTE $02 ; physicalBD41: challenge CPU3B09.
    U7_DECODED_BYTE $43 ; physicalBD42: challenge CPU3B0A.
    U7_DECODED_BYTE $41 ; physicalBD43: challenge CPU3B0B.
    U7_DECODED_BYTE $4E ; physicalBD44: challenge CPU3B0C.
    U7_DECODED_BYTE $40 ; physicalBD45: challenge CPU3B0D.
    U7_DECODED_BYTE $59 ; physicalBD46: challenge CPU3B0E.
    U7_DECODED_BYTE $4F ; physicalBD47: challenge CPU3B0F.
    U7_DECODED_BYTE $2F ; physicalBD48: challenge CPU3B18.
    U7_DECODED_BYTE $80 ; physicalBD49: challenge CPU3B19.
    U7_DECODED_BYTE $3A ; physicalBD4A: challenge CPU3B1A.
    U7_DECODED_BYTE $09 ; physicalBD4B: challenge CPU3B1B.
    U7_DECODED_BYTE $4D ; physicalBD4C: challenge CPU3B1C.
    U7_DECODED_BYTE $FE ; physicalBD4D: challenge CPU3B1D.
    U7_DECODED_BYTE $71 ; physicalBD4E: challenge CPU3B1E.
    U7_DECODED_BYTE $C2 ; physicalBD4F: challenge CPU3B1F.
    U7_DECODED_BYTE $00 ; physicalBD50: challenge CPU3B28.
    U7_DECODED_BYTE $00 ; physicalBD51: challenge CPU3B29.
    DB $C9 ; physicalBD52, retained.
    DB $8C ; physicalBD53, retained.
    DB $C9 ; physicalBD54, retained.
    DB $8C ; physicalBD55, retained.
    DB $C9 ; physicalBD56, retained.
    DB $8C ; physicalBD57, retained.
    DB $B4 ; physicalBD58, retained.
    DB $20 ; physicalBD59, retained.
    DB $F7 ; physicalBD5A, retained.
    DB $0F ; physicalBD5B, retained.
    DB $00 ; physicalBD5C, retained.
    DB $04 ; physicalBD5D, retained.
    DB $4E ; physicalBD5E, retained.
    DB $00 ; physicalBD5F, retained.
    DB $D2,$02,$0C,$42,$00,$00,$04,$00,$D2,$06,$0C,$46,$00,$00,$04,$00 ; $BD60
    DB $28,$00,$0C,$40,$04,$00,$44,$00,$B0,$08,$00,$00,$00,$00,$40,$00 ; $BD70
    DB $94,$52,$5C,$1E,$10,$6E,$4F,$6E,$16,$E6,$5A,$1A,$5C,$6E,$4F,$6E ; $BD80
    DB $10,$10,$10,$10,$6E,$0B,$6E,$01,$52,$2C,$10,$10,$6E,$0F,$6E,$01 ; $BD90
    DB $1A,$1A,$98,$6E,$4F,$6E,$01,$5B,$17,$66,$42,$00,$E4,$04,$5C,$FD ; HSS generated physical u7+DA0; high-scores.asm.
    DB $DE,$08,$8D,$EC,$47,$EC,$48,$00,$41,$A8,$67,$EC,$4B,$A8,$A3,$EC ; $BDB0
    DB $DB,$7C,$10,$DB,$3C,$12,$AC,$03,$53,$4A,$6F,$E3,$F5,$22,$EE,$0C ; $BDC0
    DB $3C,$02,$AA,$DB,$7C,$04,$DB,$3C,$82,$AA,$DB,$7C,$84,$DB,$3C,$86 ; $BDD0
    DB $AA,$DB,$7C,$24,$DB,$3C,$26,$AC,$DB,$7C,$A4,$DB,$3C,$A6,$AC,$05 ; $BDE0
    DB $7C,$14,$DB,$3C,$16,$AC,$05,$DB,$94,$DB,$3C,$96,$AC,$07,$53,$91 ; $BDF0
    U7_DECODED_BYTE $59 ; Act6 CPU 3888; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $49 ; Act6 CPU 3889; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4E ; Act6 CPU 388A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $47 ; Act6 CPU 388B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $5B ; Act6 CPU 388C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2F ; Act6 CPU 388D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $8F ; Act6 CPU 388E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 388F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $44 ; Act6 CPU 3898; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2F ; Act6 CPU 3899; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $8F ; Act6 CPU 389A; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 389B; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $F5 ; Act6 CPU 389C; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $06 ; Act6 CPU 389D; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $05 ; Act6 CPU 389E; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $36 ; Act6 CPU 389F; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $F6 ; Act6 CPU 38A8; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $F1 ; Act6 CPU 38A9; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $C6 ; Act6 CPU 38AA; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $02 ; Act6 CPU 38AB; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $47 ; Act6 CPU 38AC; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $2D ; Act6 CPU 38AD; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $10 ; Act6 CPU 38AE; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $FD ; Act6 CPU 38AF; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 38B8; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 38B9; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 38BA; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 38BB; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $AF ; Act6 CPU 38BC; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $32 ; Act6 CPU 38BD; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $CE ; Act6 CPU 38BE; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4F ; Act6 CPU 38BF; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $24 ; Act6 CPU 38C8; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $21 ; Act6 CPU 38C9; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $4C ; Act6 CPU 38CA; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $38 ; Act6 CPU 38CB; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $06 ; Act6 CPU 38CC; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 38CD; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $CD ; Act6 CPU 38CE; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $62 ; Act6 CPU 38CF; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $1B ; Act6 CPU 38D8; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $00 ; Act6 CPU 38D9; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $C1 ; Act6 CPU 38DA; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $C3 ; Act6 CPU 38DB; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $E8 ; Act6 CPU 38DC; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $81 ; Act6 CPU 38DD; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $3A ; Act6 CPU 38DE; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $13 ; Act6 CPU 38DF; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $03 ; Act6 CPU 38E8; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $11 ; Act6 CPU 38E9; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $ED ; Act6 CPU 38EA; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $38 ; Act6 CPU 38EB; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $C9 ; Act6 CPU 38EC; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $7C ; Act6 CPU 38ED; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $14 ; Act6 CPU 38EE; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $7D ; Act6 CPU 38EF; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $01 ; Act6 CPU 38F8; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $E9 ; Act6 CPU 38F9; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $3C ; Act6 CPU 38FA; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $11 ; Act6 CPU 38FB; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $0F ; Act6 CPU 38FC; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $05 ; Act6 CPU 38FD; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $0A ; Act6 CPU 38FE; decoded source act6-overlay.asm.
    U7_DECODED_BYTE $03 ; Act6 CPU 38FF; decoded source act6-overlay.asm.
    DB $14,$5E,$5C,$9A,$96,$10,$10,$5C,$06,$14,$5E,$5C,$9A,$96,$10,$6E ; $BE40
    DB $D6,$11,$AC,$10,$53,$17,$23,$66,$10,$6E,$4F,$6E,$01,$4C,$06,$9A ; HSS generated physical u7+E50; high-scores.asm.
    DB $6E,$01,$44,$04,$A0,$A0,$A0,$6E,$F2,$5B,$7D,$E7,$5B,$19,$AF,$9B ; HSS generated physical u7+E60; high-scores.asm.
    DB $0E,$08,$22,$7C,$58,$5B,$ED,$64,$5B,$7D,$E7,$46,$8A,$20,$F1,$5B ; HSS generated physical u7+E70; high-scores.asm.
    CHASE_NOTE $67 ; CPU $3C88, physical $BE80: 8 -> 4 ticks
    CHASE_NOTE $A8 ; CPU $3C89, physical $BE81: 32 -> 16 ticks
    CHASE_NOTE $AB ; CPU $3C8A, physical $BE82: 32 -> 16 ticks
    CHASE_NOTE $AC ; CPU $3C8B, physical $BE83: 32 -> 16 ticks
    CHASE_NOTE $8C ; CPU $3C8C, physical $BE84: 16 -> 8 ticks
    CHASE_NOTE $86 ; CPU $3C8D, physical $BE85: 16 -> 8 ticks
    CHASE_NOTE $76 ; CPU $3C8E, physical $BE86: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3C8F, physical $BE87: 8 -> 4 ticks
    CHASE_NOTE $7A ; CPU $3C98, physical $BE88: 8 -> 4 ticks
    CHASE_NOTE $78 ; CPU $3C99, physical $BE89: 8 -> 4 ticks
    CHASE_NOTE $78 ; CPU $3C9A, physical $BE8A: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3C9B, physical $BE8B: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3C9C, physical $BE8C: 8 -> 4 ticks
    CHASE_NOTE $6C ; CPU $3C9D, physical $BE8D: 8 -> 4 ticks
    CHASE_NOTE $AA ; CPU $3C9E, physical $BE8E: 32 -> 16 ticks
    CHASE_NOTE $A8 ; CPU $3C9F, physical $BE8F: 32 -> 16 ticks
    CHASE_NOTE $75 ; CPU $3CA8, physical $BE90: 8 -> 4 ticks
    CHASE_NOTE $76 ; CPU $3CA9, physical $BE91: 8 -> 4 ticks
    CHASE_NOTE $77 ; CPU $3CAA, physical $BE92: 8 -> 4 ticks
    CHASE_NOTE $78 ; CPU $3CAB, physical $BE93: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3CAC, physical $BE94: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3CAD, physical $BE95: 8 -> 4 ticks
    CHASE_NOTE $74 ; CPU $3CAE, physical $BE96: 8 -> 4 ticks
    CHASE_NOTE $75 ; CPU $3CAF, physical $BE97: 8 -> 4 ticks
    CHASE_NOTE $68 ; CPU $3CB8, physical $BE98: 8 -> 4 ticks
    CHASE_NOTE $AA ; CPU $3CB9, physical $BE99: 32 -> 16 ticks
    CHASE_NOTE $A9 ; CPU $3CBA, physical $BE9A: 32 -> 16 ticks
    CHASE_NOTE $AA ; CPU $3CBB, physical $BE9B: 32 -> 16 ticks
    CHASE_NOTE $6A ; CPU $3CBC, physical $BE9C: 8 -> 4 ticks
    CHASE_NOTE $60 ; CPU $3CBD, physical $BE9D: 8 -> 4 ticks
    CHASE_NOTE $8A ; CPU $3CBE, physical $BE9E: 16 -> 8 ticks
    CHASE_NOTE $76 ; CPU $3CBF, physical $BE9F: 8 -> 4 ticks
    CHASE_NOTE $71 ; CPU $3CC8, physical $BEA0: 8 -> 4 ticks
    CHASE_NOTE $68 ; CPU $3CC9, physical $BEA1: 8 -> 4 ticks
    CHASE_NOTE $68 ; CPU $3CCA, physical $BEA2: 8 -> 4 ticks
    CHASE_NOTE $61 ; CPU $3CCB, physical $BEA3: 8 -> 4 ticks
    CHASE_NOTE $63 ; CPU $3CCC, physical $BEA4: 8 -> 4 ticks
    CHASE_NOTE $6A ; CPU $3CCD, physical $BEA5: 8 -> 4 ticks
    CHASE_NOTE $A8 ; CPU $3CCE, physical $BEA6: 32 -> 16 ticks
    CHASE_NOTE $6C ; CPU $3CCF, physical $BEA7: 8 -> 4 ticks
    DB $2C,$0F,$B0,$B1,$CB,$E8,$00,$00 ; $BEA8
    U7_DECODED_BYTE $40 ; physicalBEB0: challenge CPU3CE8.
    U7_DECODED_BYTE $53 ; physicalBEB1: challenge CPU3CE9.
    U7_DECODED_BYTE $54 ; physicalBEB2: challenge CPU3CEA.
    U7_DECODED_BYTE $41 ; physicalBEB3: challenge CPU3CEB.
    U7_DECODED_BYTE $47 ; physicalBEB4: challenge CPU3CEC.
    U7_DECODED_BYTE $45 ; physicalBEB5: challenge CPU3CED.
    U7_DECODED_BYTE $53 ; physicalBEB6: challenge CPU3CEE.
    U7_DECODED_BYTE $26 ; physicalBEB7: challenge CPU3CEF.
    U7_DECODED_BYTE $62 ; physicalBEB8: challenge CPU3CF8.
    U7_DECODED_BYTE $2C ; physicalBEB9: challenge CPU3CF9.
    U7_DECODED_BYTE $21 ; physicalBEBA: challenge CPU3CFA.
    U7_DECODED_BYTE $E0 ; physicalBEBB: challenge CPU3CFB.
    U7_DECODED_BYTE $3C ; physicalBEBC: challenge CPU3CFC.
    U7_DECODED_BYTE $C3 ; physicalBEBD: challenge CPU3CFD.
    U7_DECODED_BYTE $62 ; physicalBEBE: challenge CPU3CFE.
    U7_DECODED_BYTE $2C ; physicalBEBF: challenge CPU3CFF.
    DB $10,$10,$10,$90,$52,$5C,$56,$D2,$12,$5C,$18,$10,$A2,$90,$10,$96 ; HSS generated physical u7+EC0; high-scores.asm.
    DB $10,$10,$52,$5C,$56,$D2,$10,$10,$A2,$E2,$E0,$A0,$E4,$A2,$E2,$E0 ; $BED0
    DB $10,$10,$10,$10,$96,$9A,$1A,$6E,$52,$5E,$94,$10,$10,$10,$10,$6E ; $BEE0
    DB $50,$10,$10,$10,$10,$10,$6E,$4F,$16,$50,$12,$96,$1A,$10,$6E,$4F ; $BEF0
    DB $02,$02,$06,$02,$02,$08,$02,$02,$08,$C0,$0A,$02,$02,$02,$8E,$04 ; $BF00
    DB $BC,$02,$02,$02,$02,$06,$02,$02,$04,$08,$04,$08,$46,$02,$02,$02 ; $BF10
    DB $04,$04,$4C,$04,$08,$04,$08,$04,$06,$02,$02,$02,$06,$02,$02,$06 ; $BF20
    DB $10,$10,$4C,$EA,$EC,$80,$15,$16,$5E,$E4,$AC,$88,$C4,$2F,$51,$86 ; $BF30
    DB $C8,$B0,$47,$40,$00,$02,$0C,$00,$9C,$00,$04,$44,$0E,$06,$48,$00 ; $BF40
    DB $24,$02,$02,$0C,$00,$02,$0E,$00,$00,$9E,$D8,$32,$3E,$7A,$B8,$F6 ; $BF50
    DB $99,$E6,$B7,$E6,$D0,$E8,$8B,$E8,$B7,$44,$B9,$04 ; $BF60
    CHASE_NOTE $90 ; CPU $3BDC, physical $BF6C: 16 -> 8 ticks
    CHASE_NOTE $7C ; CPU $3BDD, physical $BF6D: 8 -> 4 ticks
    CHASE_NOTE $7B ; CPU $3BDE, physical $BF6E: 8 -> 4 ticks
    CHASE_NOTE $7A ; CPU $3BDF, physical $BF6F: 8 -> 4 ticks
    CHASE_NOTE $73 ; CPU $3BE8, physical $BF70: 8 -> 4 ticks
    CHASE_NOTE $72 ; CPU $3BE9, physical $BF71: 8 -> 4 ticks
    CHASE_NOTE $91 ; CPU $3BEA, physical $BF72: 16 -> 8 ticks
    CHASE_NOTE $A8 ; CPU $3BEB, physical $BF73: 32 -> 16 ticks
    CHASE_NOTE $88 ; CPU $3BEC, physical $BF74: 16 -> 8 ticks
    CHASE_NOTE $60 ; CPU $3BED, physical $BF75: 8 -> 4 ticks
    CHASE_NOTE $4A ; CPU $3BEE, physical $BF76: 4 -> 2 ticks
    CHASE_NOTE $4C ; CPU $3BEF, physical $BF77: 4 -> 2 ticks
    CHASE_NOTE $91 ; CPU $3BF8, physical $BF78: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3BF9, physical $BF79: 16 -> 8 ticks
    CHASE_NOTE $88 ; CPU $3BFA, physical $BF7A: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3BFB, physical $BF7B: 16 -> 8 ticks
    CHASE_NOTE $95 ; CPU $3BFC, physical $BF7C: 16 -> 8 ticks
    CHASE_NOTE $98 ; CPU $3BFD, physical $BF7D: 16 -> 8 ticks
    CHASE_NOTE $94 ; CPU $3BFE, physical $BF7E: 16 -> 8 ticks
    CHASE_NOTE $97 ; CPU $3BFF, physical $BF7F: 16 -> 8 ticks
    U7_DECODED_BYTE $71 ; physical BF80: enabled3E88, stage10 ->0471 help gate.
    U7_DECODED_BYTE $04 ; physical BF81: enabled3E89, pointer high byte.
    DB $53,$7F,$C8,$48,$EC,$30,$8D,$17,$4D,$0A,$7F,$C8,$4A,$17 ; $BF82
    DB $17,$4D,$0A,$7F,$C8,$6E,$17,$4D,$C8,$A6,$17,$4D,$0A,$7F,$C8,$4C ; $BF90
    DB $0A,$6F,$A4,$88,$5C,$17,$F8,$0A,$5E,$5E,$57,$03,$0C,$00,$DB,$22 ; $BFA0
    DB $DB,$7C,$00,$DB,$3C,$02,$AC,$0F,$DB,$7C,$20,$DB,$3C,$22,$AC,$45 ; $BFB0
    DB $14,$A0,$14,$80,$14,$B1,$12,$91,$12,$A0,$12,$80,$12,$B1,$10,$91 ; $BFC0
    DB $10,$69,$10,$67,$10,$65,$10,$63,$12,$52,$12,$72,$12,$43,$12,$63 ; $BFD0
    DB $14,$52,$14,$72,$14,$43,$14,$63,$14,$5B,$14,$5D,$14,$5F,$14,$91 ; $BFE0
    DB $14,$5B,$14,$5D,$14,$5F,$14,$91,$53,$00,$00,$A0,$4B,$00,$BA,$B6 ; $BFF0
    ASSERT $ == $C000
