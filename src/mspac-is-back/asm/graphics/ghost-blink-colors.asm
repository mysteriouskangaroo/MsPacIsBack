; Historical v2.0.1 patch. Stock-PROM builds do not assemble/apply this file.
; Four closed-eye-only palettes packed in order04/06/08/0A.
; Pens: transparent, eyelid, unused native pupil blue, deeper ghost body.
; Sprite-copy helper selects these only for blink frames39/3A; game colors
; remain in their native shadows. Open frames restore normal colors automatically.
; The final three bytes define originally unreferenced RGB04/08/0A:
; violet(71,0,255), deep red(184,0,0), deep pink(184,71,174).
; Existing RGB0D teal(71,184,174) and02 amber(222,151,81) deepen cyan/orange.
    ORG $0000
    DB $00,$05,$0B,$08 ; deep red ghost: cyan eyelids
    DB $00,$01,$0B,$0A ; deep pink ghost: red eyelids
    DB $00,$0B,$0B,$0D ; teal ghost: blue eyelids
    DB $00,$04,$0B,$02 ; amber ghost: violet eyelids
    DB $C2,$05,$95
    ASSERT $ == 19
