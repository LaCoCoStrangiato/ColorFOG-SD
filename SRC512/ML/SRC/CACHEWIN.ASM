        include "CACHEDEF.ASM"
NewListing jsr AdvanceGen
        ldx #DESC
NewClear clr ,x+
        cmpx #GEN
        blo NewClear
        ldx #CV
CInit   clr ,x+
        cmpx #SCANNING+1
        blo CInit
        clr >FILLED
        clr >COUNT
        clr >EOF
        clr >VALID
        lda #16
        sta >SLOT
        lda #1
        sta >STATE
        sta >SCANNING
        clr >BUILD
        ldu #WA
        stu >DEST
        rts
WindowRecord jsr Published
        tst 5,y
        lbeq BadIndex
        lda >INDEX
        cmpa 4,y
        lbhs BadIndex
        ldb #16
        mul
        leau d,u
        rts
Window  lda >INDEX
        cmpa #3
        lbeq RequestInfo
        cmpa #2
        lbeq CancelWindow
        tst >LISTACTIVE
        lbeq NoListing
        cmpa #1
        lbeq ContinueWindow
        tsta
        lbne BadIndex
        jsr GenCheck
        tst >RESULT
        lbne Finish
        tst >KNOWN
        lbeq CountBusy
        ldx #$7fe8
        ldy #TOTAL
        jsr Cmp32
        lbhi BadIndex
        jsr CancelWork
        ldx #$7fe8
        ldy #TARGET
        jsr Copy32
        tst >CURSOR
        beq NoWindowHit
        tst >CV
        beq NoWindowHit
        clra
TryWindow pshs a
        jsr Descriptor
        tst 5,y
        beq MissWindow
        ldx #TARGET
        jsr Cmp32
        beq HitWindow
MissWindow puls a
        inca
        cmpa #2
        blo TryWindow
NoWindowHit lda >PUB
        eora #1
        sta >BUILD
        jsr Candidate
        clr 5,y
        stu >DEST
        clr >FILLED
        lda #2
        sta >STATE
        lbra ContinueWindow
HitWindow puls a
        cmpa >PUB
        lbeq Finish
        pshs a
        jsr AdvanceGen
        puls a
        sta >PUB
        lbra Finish
CountBusy lda #$2c
        sta >RESULT
        lbra Finish
NoListing lda #$20
        sta >RESULT
        lbra Finish
CancelWork tst >STATE
        lbeq WorkDone
        jsr Candidate
        clr 5,y
        tst >SCANNING
        beq CancelState
        clr >CV
        clr >SCANNING
CancelState clr >STATE
        rts
CancelWindow jsr CancelWork
        lbra Finish
ContinueWindow tst >STATE
        lbeq Finish
        jsr CacheEnter
        lbcs Finish
        pshs a
        jsr Work
        puls a
        pshs cc
        orcc #$50
        sta >$ffa2
        puls cc
        lbra Finish
Work    tst >CURSOR
        bne WorkBudget
        clr >CV
WorkBudget lda #4
        sta >BUDGET
WorkLoop tst >CV
        beq NeedCache
        jsr $530c
        bcs NeedCache
        jsr Candidate
        stu >DEST
        jsr $5306
        lbra Publish
NeedCache tst >SCANNING
        bne ScanLoop
        jsr $530f
        tst >RESULT
        lbne WorkDone
ScanLoop tst >CURSOR
        bne HaveCursor
        clr >USED
        jsr RestartScan
        tst >RESULT
        lbne SeekFault
HaveCursor lda >SLOT
        cmpa >COUNT
        blo ScanRecord
        tst >EOF
        lbne ScanEnd
        tst >BUDGET
        lbeq WorkDone
        jsr PageRead
        dec >BUDGET
        tst >RESULT
        lbne SeekFault
        clr >SLOT
        bra HaveCursor
ScanRecord ldb #16
        mul
        addd #BUF
        tfr d,u
        stu >SRC
        inc >SLOT
        jsr IsDot
        bcs ScanLoop
        jsr $5300
        ldx #POS
        jsr Inc32
        bra ScanLoop
ScanEnd tst >KNOWN
        bne CheckTotal
        ldx #POS
        ldy #TOTAL
        jsr Copy32
        inc >KNOWN
CheckTotal ldx #POS
        ldy #TOTAL
        jsr Cmp32
        lbne ChangedDirectory
        jsr $5303
        tst >MODE
        beq CacheReady
        ldd >SCANBASE+2
        subb >USED
        sbca #0
        std >ORIGIN+2
        ldd >SCANBASE
        sbcb #0
        sbca #0
        std >ORIGIN
CacheReady lda #1
        sta >CV
        clr >SCANNING
        lbra WorkLoop
WorkDone rts
Publish jsr AdvanceGen
        jsr Candidate
        ldx #TARGET
        jsr Copy32
        lda >FILLED
        sta 4,y
        lda #1
        sta 5,y
        lda >BUILD
        sta >PUB
        clr >STATE
        rts
ChangedDirectory lda #$29
        sta >RESULT
SeekFault clr >CURSOR
        clr >CV
        jsr CancelWork
        rts
RestartScan jsr CopyPath
        tst >RESULT
        bne ScanReturn
        jsr ListOnly
        tst >RESULT
        bne ScanReturn
        clr >POS
        clr >POS+1
        clr >POS+2
        clr >POS+3
        clr >EOF
        clr >COUNT
        lda #16
        sta >SLOT
        lda #1
        sta >CURSOR
ScanReturn rts
* Mapping bank1 cannot cover a live low stack or run before phase2 install.
CacheEnter cmps #$6100
        blo StackBad
        tfr s,d
        subd >$001f
        bcs StackBad
        cmpd #256
        blo StackBad
        lda >$7ff3
        bita #8
        beq CacheBadEarly
        pshs cc
        orcc #$50
        lda >$ffa2
        anda #$3f
        pshs a
        lda #1
        sta >$ffa2
        ldx #$5300
        clra
        clrb
CacheSum addb ,x+
        adca #0
        cmpx #$5700
        bne CacheSum
        cmpd #SORTSUM
        bne CacheBad
        puls a
        puls cc
        andcc #$fe
        rts
CacheBad puls a
        sta >$ffa2
        puls cc
CacheBadEarly lda #$e3
        bra CacheFault
StackBad lda #$e0
CacheFault sta >RESULT
        orcc #1
        rts
