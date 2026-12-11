; Historical v2.0.1 patch. Stock-PROM builds do not assemble/apply this file.
; Four entries of previously black palette02, physical 82S126.4A byte order.
; Keep transparent pen0, use existing primary cyan05/orange07/yellow09.
; Requires replacing color lookup PROM4A on physical hardware; palette7F unchanged.
    ORG $0008
SURPRISE_COLOR_LOOKUP:
    DB $00,$05,$07,$09
    ASSERT $ == $000C
