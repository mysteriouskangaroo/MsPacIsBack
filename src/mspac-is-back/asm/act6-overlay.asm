; Act6 decoded U7 overlay. Act6 plus stage HUD occupy reviewed legacy text/padding3818-3909.
; Source-built before-change audits: no reads through real attract,54 boards,
; all six scenes,fruit lifecycle and service. Native Ms.Pac-Man text is3Dxx.
; tools/generate_act6_overlay.py emits equivalent physical-byte declarations.
    ORG $3818
ACT6_TEXT:
    DW $0342
    DB $43,$4F,$4E,$47,$52,$41,$54,$53,$40,$4D,$53,$25,$40,$50,$41,$43,$40,$4D,$41,$53,$54,$45,$52,$5B,$2F,$8F ; CONGRATS MS. PAC MASTER!
    DW $0305
    DB $01,$00,$00,$77,$00,$00,$00,$40,$50,$4F,$49,$4E,$54,$40,$42,$4F,$4E,$55,$53,$5B,$2F,$8F ; 100,000 POINT BONUS!
    DW $02B8
    DB $46,$49,$4E,$41,$4C,$40,$53,$43,$4F,$52,$45,$8F,$2F,$8F ; FINAL SCORE:
    DW $033D
    DB $54,$52,$59,$40,$46,$4F,$52,$40,$48,$49,$47,$48,$45,$52,$40,$53,$43,$4F,$52,$45,$5B,$2F,$8F ; TRY FOR HIGHER SCORE!
    DW $035F
    DB $54,$48,$41,$4E,$4B,$40,$59,$4F,$55,$40,$46,$4F,$52,$40,$50,$4C,$41,$59,$49,$4E,$47,$5B,$2F,$8F ; THANK YOU FOR PLAYING!
    DB 0
ACT6_INTRO_TEXT:
    DW $026B
    DB $54,$48,$45,$40,$45,$4E,$44,$2F,$8F ; THE END
    DB 0
; A=jump rows0..3, HL=top of five-row column, DE=upper/lower glyphs,
; C=palette. Clear only this owned column; draw at baseline minus jump rows.
ACT6_TILE:
    PUSH AF
    LD B,5
ACT6_TILE_CLEAR:
    LD (HL),$40
    SET 2,H
    LD (HL),C
    RES 2,H
    INC L
    DJNZ ACT6_TILE_CLEAR
    POP AF
    ADD A,2
    LD B,A
ACT6_TILE_UP:
    DEC L
    DJNZ ACT6_TILE_UP
    LD (HL),E
    INC L
    LD (HL),D
    RET
ACT6_SPIN:
    DB $27,$11,$1F,$2F
    ASSERT $ <= $38BC
    DS $38BC-$,$00
; Post-celebration handoff only: remove actors/old text, then redraw just the
; final label and score. Native0940/0952 subsequently draws GAME OVER/credits.
; Native2400 preserves score-header glyphs used byB3DA and the credit row.
; Adjacent retired text38BC-38DB: zero reads in the source-built predecessor
; across36375 board/all-scene,66919 fruit and3361 startup/service frames.
; No new RAM, timer, hardware I/O or interrupt hook. Return A=0 to clear lives.
ACT6_GAME_OVER:
    XOR A
    LD ($4FCE),A
    LD ($4F00),A              ; stop cutscene copies BEFORE hiding native positions.
    CALL $2675               ; all six actors, including the fruit/second parent slot.
    CALL $2400               ; erase every middle-screen tile, including tile children.
    LD HL,$384C              ; isolated FINAL SCORE record; don't draw following text.
    LD B,0
    CALL $2C62
    CALL $B3DA               ; copy actual winning player's final six score glyphs.
    XOR A
    RET
    ASSERT $ == $38D6
; Decoded U7: six unused finale-padding bytes followed by retired Pac-Man
; text. No fall-through from the finale RET at38D5. Preserve diagnostics390A.
; Source-built predecessor audit: tools/test_fruit_table_allocation.py --stage-hud.
    ASSERT $ == $38D6
HUD_ENERGIZER_REFRESH:
    PUSH BC
    RST $28
    DB $1B,0                  ; refresh the fixed HUD once after an energizer.
    POP BC
    JP $81E8                  ; displaced LD HL,(4DBD), RET; native power setup resumes.
    ASSERT $ == $38DE
HUD_STAGE_ICON_INDEX:
; Keep the original stage identity: first nine fixed icons, then marked
; apple/pear/banana/Galaxian maxima. Energizers affect release, not this icon.
; DE starts at8060. Both tables stay within one address page.
    LD A,($4E13)
    CP 9
    JP C,$803E                ; shared fixed-stage index adjustment, returns to8150.
    DEC A
    AND 3
    LD DE,HUD_QUESTION_PAIRS
    RET
    ASSERT $ == $38ED
HUD_QUESTION_PAIRS:
    DB $7C,$14,$7D,$17,$7E,$16,$7F,$09
    ASSERT $ == $38F5
HUD_STAGE_LABEL:
    LD HL,$4006               ; STAGE at x184..223,y272; fruit is x160..175.
    LD BC,$3CE9               ; reuse STAGE within the existing ALL54STAGES? record.
    LD DE,$050F               ; five native letters, neutral white palette0F.
HUD_STAGE_LETTER:
    LD A,(BC)
    INC BC
    CALL $B668                ; direct native font cell; no meter lookup or register saves.
    DEC D
    JR NZ,HUD_STAGE_LETTER
    JP $81B0                  ; native binary->BCD; two digits below the heading.
    ASSERT $ <= $390A
    DS $390A-$,0
