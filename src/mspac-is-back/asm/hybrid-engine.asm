; Shared helpers execute ONLY through physical6J HIGH B7CB..B909.
; Enabled low37CB is separate U7 text. Native diagnostic390A remains intact.
; Fixed six-entry ABI; constants for packed data come from the source generator.
HYBRID_STAGE EQU $+$8000
    JP HYBRID_STAGE_BODY+$8000
HYBRID_GEOMETRY EQU $+$8000
    JP HYBRID_GEOMETRY_BODY+$8000
HYBRID_WALL EQU $+$8000
    JP HYBRID_WALL_BODY+$8000
HYBRID_DOT EQU $+$8000
    JP HYBRID_DOT_BODY+$8000
HYBRID_MIRROR EQU $+$8000
    JP HYBRID_MIRROR_BODY+$8000
HYBRID_BEGIN_BOARD EQU $+$8000
    JP HYBRID_BEGIN_BOARD_BODY+$8000
; Board byte remains authoritative; modulo18 changes only presentation.
HYBRID_STAGE_BODY:
    LD A,($4E13)
; Bounded binary reduction: at most four subtractions even on board256.
; Sprite/collision callers use this frequently; avoid a level-dependent loop.
    CP 144
    JR C,HYBRID_STAGE_72
    SUB 144
HYBRID_STAGE_72:
    CP 72
    JR C,HYBRID_STAGE_36
    SUB 72
HYBRID_STAGE_36:
    CP 36
    JR C,HYBRID_STAGE_18
    SUB 36
HYBRID_STAGE_18:
    CP 18
    RET C
    SUB 18
    RET
; Nine upright stages, then the same nine rotated: Ms1/2/3/4,Pac,mix1/2/3/4.
; Geometry IDs retain their existing data order: Ms0..3,mix4..7,Pac8.
; Preserve BC/DE/HL for selector94BD and all sprite/collision callers.
HYBRID_GEOMETRY_BODY:
    CALL HYBRID_STAGE
    CP 9
    JR C,HYBRID_GEOMETRY_HALF
    SUB 9
HYBRID_GEOMETRY_HALF:
    CP 4
    RET C                      ; native Ms. mazes0..3.
    JR Z,HYBRID_CLASSIC         ; fifth presentation uses classic geometry8.
    DEC A                      ; presentations5..8 become mixtures4..7.
    RET
HYBRID_CLASSIC:
    LD A,8
    RET
; Compressed wall tokens41..7F expand through a63-pair ROM dictionary.
; Maximum dictionary depth THREE: bounded stack; no decompression RAM.
; BC is the outer stream, HL logical tile; preserve BC across recursive pairs.
HYBRID_WALL_BODY:
    CP $41
    JR C,HYBRID_WALL_SKIP
    CP $80
    JR NC,HYBRID_WALL_TILE
    PUSH BC
    PUSH HL
    SUB $41
    ADD A,A
    LD HL,HYBRID_PAIR_TABLE
    RST $10
    LD C,A
    INC HL
    LD B,(HL)
    POP HL
    PUSH BC
    CALL HYBRID_WALL
    POP AF                     ; second token was saved in B, now A.
    CALL HYBRID_WALL
    POP BC
    RET
HYBRID_WALL_SKIP:
    LD E,A
    LD D,0
    ADD HL,DE
    DEC HL
    RET
HYBRID_WALL_TILE:
    INC HL
    CALL $0F48
    PUSH AF
    PUSH HL
    LD DE,$83E0
    LD A,L
    AND $1F
    ADD A,A
    LD H,0
    LD L,A
    ADD HL,DE
    POP DE
    AND A
    SBC HL,DE
    POP AF
    CALL HYBRID_MIRROR
    CALL $0F48
    EX DE,HL
    RET
HYBRID_MIRROR_BODY:
    PUSH HL
    SUB $C0
    LD HL,HYBRID_MIRROR_TABLE
    RST $10
    POP HL
    RET
; IY is aBIT pointer: ((CPU address-8000)*8)+phase. Packed dot streams
; remain entirely within U6; reconstitute8000+IY/8. Consume exactly240
; offsets in the existing30-byte bitmap loops, including trailing zeroes.
; Return E=offset, preserve AF/BC/HL and D; no persistent RAM allocation.
HYBRID_DOT_BODY:
    PUSH AF
    PUSH BC
    PUSH HL
    PUSH DE
    LD B,3
    CALL HYBRID_BIT_WINDOW+$8000
    RLCA
    RLCA
    RLCA
    AND 7
    CP 7
    JR Z,HYBRID_DOT_LITERAL
    LD HL,HYBRID_DOT_VALUES
    RST $10
    JR HYBRID_DOT_DONE
HYBRID_DOT_LITERAL:
    LD B,8
    CALL HYBRID_BIT_WINDOW+$8000
HYBRID_DOT_DONE:
    POP DE
    LD E,A
    POP HL
    POP BC
    POP AF
    RET
; Return eight bits at the current bit cursor; advance by B(3 or8).
; One sentinel byte per stream makes the two-byte read valid at its tail.
HYBRID_BIT_WINDOW:
    PUSH IY
    POP HL
    LD A,L
    AND 7
    LD C,A
    SRL H
    RR L
    SRL H
    RR L
    SRL H
    RR L
    SET 7,H
    LD D,(HL)
    INC HL
    LD E,(HL)
HYBRID_BITS_ADVANCE:
    INC IY
    DJNZ HYBRID_BITS_ADVANCE
    LD A,C
    OR A
    JR Z,HYBRID_BITS_READY
HYBRID_BITS_SHIFT:
    SLA E
    RL D
    DEC C
    JR NZ,HYBRID_BITS_SHIFT
HYBRID_BITS_READY:
    LD A,D
    RET

; 0988 queues maze clear/color/walls/dots BEFORE actor reset253D.
; Retire the completed scene before ANY queued drawing: otherwise board6/14/18
; draws an upright maze under stale4F00=1, then rotates actors after253D.
; Preserve the original first RST28/task00,param01 and every caller register.
HYBRID_BEGIN_BOARD_BODY:
    PUSH AF
    LD A,($4E00)
    CP 3
    JR NZ,HYBRID_BEGIN_ENQUEUE
    LD A,($4E04)
    CP $23                     ; entry state;0988 increments to24 after enqueue.
    JR NZ,HYBRID_BEGIN_ENQUEUE
    XOR A
    LD ($4F00),A
HYBRID_BEGIN_ENQUEUE:
    JP BOARD_CLEAR_CREDIT+$8000 ; blank the credit digit before any saved-maze redraw.
