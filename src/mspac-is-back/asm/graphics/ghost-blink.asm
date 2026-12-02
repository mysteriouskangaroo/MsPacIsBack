; Physical5F39/3A: hollow warning bodies, native silhouette/feet and3x2 eye bars.
; Closed frames keep a one-pixel outline (diagonal corners reinforced) and
; exact native bottom three foot rows. Empty interiors make each pulse visibly dark.
; L=contrasting eye bar,G=deeper body outline. Open sprites20/21 stay untouched.
; Foot phase0
; ................
; ......GGGG......
; ....GGG..GGG....
; ...GG......GG...
; ..GG........GG..
; ..G..........G..
; ..G.LLL..LLL.G..
; .GG.LLL..LLL.GG.
; .G............G.
; .G............G.
; .G............G.
; .G............G.
; .GGGGGGGGGGGGGG.
; .GG.GGG..GGG.GG.
; .G...GG..GG...G.
; ................
; Foot phase1
; ................
; ......GGGG......
; ....GGG..GGG....
; ...GG......GG...
; ..GG........GG..
; ..G..........G..
; ..G.LLL..LLL.G..
; .GG.LLL..LLL.GG.
; .G............G.
; .G............G.
; .G............G.
; .G............G.
; .GGGGGGGGGGGGGG.
; .GGGG.GGGG.GGGG.
; ..GG...GG...GG..
; ................
    ORG $0E40
    DB $00,$EE,$CC,$88,$CC,$EE,$EE,$88,$00,$00,$00,$11,$33,$22,$66,$44
    DB $00,$11,$FF,$88,$03,$03,$03,$00,$00,$FF,$00,$00,$00,$00,$00,$00
    DB $88,$EE,$EE,$CC,$88,$CC,$EE,$00,$44,$66,$22,$33,$11,$00,$00,$00
    DB $00,$03,$03,$03,$88,$FF,$11,$00,$00,$00,$00,$00,$00,$00,$FF,$00
    DB $00,$CC,$EE,$EE,$CC,$88,$CC,$EE,$00,$00,$00,$11,$33,$22,$66,$44
    DB $00,$11,$FF,$88,$03,$03,$03,$00,$00,$FF,$00,$00,$00,$00,$00,$00
    DB $EE,$CC,$88,$CC,$EE,$EE,$CC,$00,$44,$66,$22,$33,$11,$00,$00,$00
    DB $00,$03,$03,$03,$88,$FF,$11,$00,$00,$00,$00,$00,$00,$00,$FF,$00
    ASSERT $ == $0EC0
