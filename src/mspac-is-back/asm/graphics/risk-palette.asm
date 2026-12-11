; Historical v2.0.1 patch. Stock-PROM builds do not assemble/apply this file.
; Physical82S126.4A palette13: previously black, no writes in93-board baseline audit.
; Only the Galaxian question-mark corner uses this palette. Preserve native
; red/yellow; add the same white0F as the stock fruit highlights. Pen0 transparent.
    ORG $004C
    DB $00,$01,$09,$0F
    ASSERT $ == $0050
