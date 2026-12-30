* Ported from hardware-reviewed Stage B PATHS.ASM; no transport copy.
StartCurrent bsr CopyPath
        tst >RESULT
        lbne NavReturn
        lbra StartCandidate
GoRoot  lda #'/
        sta >WORK
        clr >WORK+1
        lbra StartCandidate
GoParent bsr CopyPath
        tst >RESULT
        lbne NavReturn
        lbsr Validate
        tst >RESULT
        lbne NavReturn
* X points to the existing terminator. Root has no parent operation.
        cmpx #WORK+1
        beq NavReturn
ParentBack lda ,-x
        cmpa #'/
        bne ParentBack
        cmpx #WORK
        bne ParentCut
        leax 1,x
ParentCut clr ,x
        lbra StartCandidate
CopyPath ldx #PATH
        ldy #WORK
CopyPathLoop lda ,x+
        sta ,y+
        beq NavReturn
        cmpy #WORK+256
        blo CopyPathLoop
TooLong lda #$23
        sta >RESULT
NavReturn rts
BadPath lda #$22
        sta >RESULT
        rts
BadName lda #$27
        sta >RESULT
        rts
BadIndex lda #$26
        sta >RESULT
        rts
NotDir  lda #$25
        sta >RESULT
        rts
GoChild jsr GenCheck
        tst >RESULT
        lbne NavReturn
        jsr WindowRecord
        tst >RESULT
        lbne NavReturn
        lda 11,u
        bita #$10
        beq NotDir
        bsr CopyPath
        tst >RESULT
        lbne NavReturn
        lbsr Validate
        tst >RESULT
        lbne NavReturn
        tfr x,y
        lda -1,y
        cmpa #'/
        beq ChildName
        lda #'/
        lbsr Append
        tst >RESULT
        lbne NavReturn
ChildName lda #8
        leax 8,u
TrimBase cmpa #0
        lbeq BadName
        ldb ,-x
        cmpb #' 
        bne BaseReady
        deca
        bra TrimBase
BaseReady sta >BASELEN
        lda #3
        leax 11,u
TrimExt cmpa #0
        beq ExtReady
        ldb ,-x
        cmpb #' 
        bne ExtReady
        deca
        bra TrimExt
ExtReady sta >EXTLEN
        tfr u,x
BaseCopy lda ,x+
        cmpa #'.
        lbeq BadName
        lbsr Allowed
        lbcs BadName
        lbsr Append
        tst >RESULT
        lbne NavReturn
        dec >BASELEN
        bne BaseCopy
        tst >EXTLEN
        beq ChildDone
        lda #'.
        lbsr Append
        tst >RESULT
        lbne NavReturn
        leax 8,u
ExtCopy lda ,x+
        cmpa #'.
        lbeq BadName
        lbsr Allowed
        lbcs BadName
        lbsr Append
        tst >RESULT
        lbne NavReturn
        dec >EXTLEN
        bne ExtCopy
ChildDone clr ,y
        lbra StartCandidate
Append  cmpy #WORK+MAXPATH
        lbhs TooLong
        sta ,y+
        rts
* Conservative short-name grammar: printable ASCII; no spaces, controls,
* separators, wildcard or DOS/FAT punctuation with command/path meaning.
Allowed cmpa #33
        blo Disallowed
        cmpa #127
        bhs Disallowed
        pshs x
        ldx #Forbidden
CheckChar cmpa ,x+
        beq FoundBad
        tst ,x
        bne CheckChar
        puls x
        andcc #$fe
        rts
FoundBad puls x
Disallowed orcc #1
        rts
Forbidden fcb 34,42,43,44,47,58,59,60,61,62,63,91,92,93,124,0
* Validate canonical /base[.ext]/... paths, with no trailing separator.
* Root / is valid. X returns pointing at the terminator on success.
Validate ldx #WORK
        lda ,x+
        cmpa #'/
        lbne BadPath
        tst ,x
        beq ValidEnd
NewPart clr >BASELEN
        clr >EXTLEN
        clr >DOT
PathChar cmpx #WORK+MAXPATH
        bhi PathLong
        lda ,x
        beq ComponentEnd
        cmpx #WORK+MAXPATH
        beq PathLong
        cmpa #'/
        beq ComponentEnd
        cmpa #'.
        beq PathDot
        bsr Allowed
        lbcs BadPath
        tst >DOT
        bne Extension
        inc >BASELEN
        lda >BASELEN
        cmpa #8
        lbhi BadPath
        bra PathAdvance
Extension inc >EXTLEN
        lda >EXTLEN
        cmpa #3
        lbhi BadPath
PathAdvance leax 1,x
        bra PathChar
PathDot tst >BASELEN
        lbeq BadPath
        tst >DOT
        lbne BadPath
        inc >DOT
        bra PathAdvance
ComponentEnd tst >BASELEN
        lbeq BadPath
        tst >DOT
        beq ComponentValid
        tst >EXTLEN
        lbeq BadPath
ComponentValid tst ,x
        beq ValidEnd
        leax 1,x
        tst ,x
        lbeq BadPath
        bra NewPart
PathLong lbra TooLong
ValidEnd rts
StartCandidate jsr ListOnly
        tst >RESULT
        lbne NavReturn
        ldx #WORK
        ldy #PATH
Commit3 lda ,x+
        sta ,y+
        bne Commit3
        inc >CHANGED
        lda #1
        sta >CURSOR
        sta >LISTACTIVE
        jmp NewListing
ListOnly lbsr Validate
        tst >RESULT
        lbne NavReturn
* Zero all 256 outgoing bytes; only this fixed L: builder can transmit.
        ldx #CMD
ClearCmd clr ,x+
        cmpx #CMD+256
        blo ClearCmd
        ldx #CMD
        lda #'L
        sta ,x+
        lda #':
        sta ,x+
        ldy #WORK
CmdCopy lda ,y+
        beq CmdSuffix
        sta ,x+
        bra CmdCopy
CmdSuffix lda -1,x
        cmpa #'/
        beq Wildcard
        lda #'/
        sta ,x+
Wildcard lda #'*
        sta ,x+
        lda #'.
        sta ,x+
        lda #'*
        sta ,x+
        clr ,x
        tfr x,d
        subd #CMD
        stb >CMDLEN
        clr >CURSOR
        clr >RECOVER
        lda #$e0
        clrb
        ldu #CMD
        jsr Issue
        tst >RESULT
        lbne NavReturn
        rts
PageRead clr >VALID
        clr >COUNT
        clr >EOF
        ifdef TESTIO
        lda #$80
        sta >RAW
        inc >RESULT
        inc >CARRY
        rts
        endc
        lda #$c0
        ldb #'>
        ldu #BUF
        jsr Issue
        tst >RESULT
        lbne NavReturn
        ldx #BUF
CountRecord tst ,x
        beq ZeroRecord
        inc >COUNT
        leax 16,x
        cmpx #BUF+256
        blo CountRecord
        inc >VALID
        rts
ZeroRecord clra
ZeroByte ora ,x+
        cmpx #BUF+256
        bne ZeroByte
        tsta
        bne BadPage
        inc >EOF
        inc >VALID
        rts
BadPage lda #$28
        sta >RESULT
        rts
