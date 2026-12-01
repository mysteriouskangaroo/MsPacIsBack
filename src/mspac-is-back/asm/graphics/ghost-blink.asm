; Physical5F frames39/3A: native ghost20/21 bodies and feet, closed white eyes.
; Replaces only verified duplicate aliases of35/36; death selectors remapped. Pen1 is the original
; white eye outline, pen3 is the existing per-ghost body color; no PROM changes.
; Foot phase0
; ................
; ......GGGG......
; ....GGGGGGGG....
; ...GGGGGGGGGG...
; ..GGGGGGGGGGGG..
; ..GGGGGGGGGGGG..
; ..GGWWWGGWWWGG..
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GG.GGG..GGG.GG.
; .G...GG..GG...G.
; ................
; Foot phase1
; ................
; ......GGGG......
; ....GGGGGGGG....
; ...GGGGGGGGGG...
; ..GGGGGGGGGGGG..
; ..GGGGGGGGGGGG..
; ..GGWWWGGWWWGG..
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGGGGGGGGGGGG.
; .GGGG.GGGG.GGGG.
; ..GG...GG...GG..
; ................
    ORG $0E40
    DB $00,$EE,$CC,$88,$CC,$EE,$EE,$88,$00,$00,$00,$11,$33,$33,$77,$77
    DB $00,$11,$FF,$FF,$DF,$DF,$DF,$FF,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    DB $88,$EE,$EE,$CC,$88,$CC,$EE,$00,$77,$77,$33,$33,$11,$00,$00,$00
    DB $FF,$DF,$DF,$DF,$FF,$FF,$11,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00
    DB $00,$CC,$EE,$EE,$CC,$88,$CC,$EE,$00,$00,$00,$11,$33,$33,$77,$77
    DB $00,$11,$FF,$FF,$DF,$DF,$DF,$FF,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    DB $EE,$CC,$88,$CC,$EE,$EE,$CC,$00,$77,$77,$33,$33,$11,$00,$00,$00
    DB $FF,$DF,$DF,$DF,$FF,$FF,$11,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00
    ASSERT $ == $0EC0
