* Input interpretation and host requests. No rendering or native dispatch.
ReadN   jsr CheckBasic
        bcs FlowReturn
        ldd #$4e00
        jsr FindVar
        bcs FlowReturn
        stx >INPUTPTR
        jmp Unpack
Consume ldy >INPUTPTR
        jsr ZeroNum
        jmp PackNum
Event   lda >FLAGS
        bita #1
        lbeq BadCommand
        jsr ReadN
        lbcs FlowReturn
        ldd >NUM
        lbne BindBad
        ldd >NUM+2
        tsta
        lbne BindBad
        cmpb #32
        lbhi BindBad
        stb >DELTA
        ldd #$4b00
        jsr FindVar
        lbcs FlowReturn
        jsr Unpack
        lbcs FlowReturn
        ldd >NUM
        lbne BindBad
        ldd >NUM+2
        tsta
        lbne BindBad
        stb >KEYCODE
        cmpb #3
        beq KeyCancel
        cmpb #4
        beq KeyCancel
        lda >DELTA
        cmpa #2
        beq KeyActivate
        cmpa #11
        beq KeyActivate
        cmpa #12
        beq KeyActivate
        cmpa #3
        blo FlowReturn
        cmpa #10
        bhi FlowReturn
        jsr Consume
        jsr Info
        tst >STATUS
        bne FlowReturn
        lda >IFLAGS
        bita #2
        beq FlowReturn
        ldd >TOTAL
        bne MoveKey
        ldd >TOTAL+2
        beq FlowReturn
MoveKey ldx #SEL
        ldy #OLDSEL
        jsr Copy4
        clr >ERR
        lda >DELTA
        cmpa #8
        lbeq HomeKey
        cmpa #10
        lbeq EndKey
        cmpa #7
        lbeq PageUp
        cmpa #9
        lbeq PageDown
        suba #3
        ldx #KeyStep
        lda a,x
        jsr DeltaSel
        bcs RestoreSel
        ldd >SEL
        bne PositiveSel
        ldd >SEL+2
        beq RestoreSel
PositiveSel ldx #SEL
        ldy #TOTAL
        jsr Cmp4
        bls AdjustWindow
RestoreSel ldx #OLDSEL
        ldy #SEL
        jmp Copy4
KeyStep fcb -1,1,3,-3
KeyCancel jsr Consume
        jmp Cancel
KeyActivate jsr Consume
        jmp Activate
FlowReturn rts
* Keep selected item in an overlapping24-cell window, moving by12 only.
AdjustWindow ldx #SEL
        ldy #WANT
        jsr Cmp4
        bls WantBack
        ldd >SEL+2
        subd >WANT+2
        std >NUM+2
        ldd >SEL
        sbcb >WANT+1
        sbca >WANT
        std >NUM
        bne WantForward
        ldd >NUM+2
        cmpd #24
        bls ClampWant
WantForward ldd >WANT+2
        addd #12
        std >WANT+2
        ldd >WANT
        adcb #0
        adca #0
        std >WANT
        bcc ClampWant
        bra WantLast
WantBack ldd >WANT+2
        subd #12
        std >WANT+2
        ldd >WANT
        sbcb #0
        sbca #0
        std >WANT
        bcc ClampWant
        ldx #WANT
        jsr Zero4
ClampWant ldx #WANT
        ldy #LASTSTART
        jsr Cmp4
        bls RequestWindow
WantLast ldx #LASTSTART
        ldy #WANT
        jsr Copy4
RequestWindow clr >ERR
        lda >FLAGS
        bita #10
        bne RequestHost
        lda >IFLAGS
        bita #4
        beq RequestHost
        ldx #WANT
        ldy #DSTART
        jsr Cmp4
        lbeq HeaderDirty
RequestHost ldx #IGEN
        ldy #BRIDGE
        jsr Copy4
        ldx #WANT
        ldy #COMMAND
        jsr Copy4
        clr >INDEX
        lda #9
        jsr Core
        jsr Info
        jmp HeaderDirty
HomeKey bsr ResetHome
        bra RequestWindow
* Home initialization shared with the existing Root/Navigate callers.
ResetHome ldx #SEL
        jsr Zero4
        inc >SEL+3
        ldx #WANT
        jsr Zero4
        rts
* The existing LastPage and publication paths supply position and border.
EndKey  ldx #TOTAL
        ldy #SEL
        jsr Copy4
        bra WantLast
* Compute current row from desired window, whose origins are multiples12.
FindRow ldd >SEL+2
        subd >WANT+2
        subd #1
DivideRow clr >ROW
RowLoop cmpb #3
        blo RowReady
        subb #3
        inc >ROW
        bra RowLoop
RowReady rts
PageUp  jsr FindRow
        tst >ROW
        beq PageUpWindow
        lda >ROW
        ldb #3
        mul
        tfr b,a
        nega
        jsr DeltaSel
        lbra AdjustWindow
PageUpWindow ldd >WANT
        bne PageUpShift
        ldd >WANT+2
        lbeq HeaderDirty
PageUpShift lda #-12
        jsr DeltaSel
        lbra AdjustWindow
PageDown jsr FindRow
        lda >ROW
        cmpa #7
        beq PageDownWindow
        lda #7
        suba >ROW
        ldb #3
        mul
        tfr b,a
        jsr DeltaSel
        bra PageClamp
PageDownWindow lda #12
        jsr DeltaSel
        bcs PageTopOverflow
PageClamp ldx #SEL
        ldy #TOTAL
        jsr Cmp4
        bls PageAdjusted
        lda #-3
        jsr DeltaSel
        bra PageClamp
PageAdjusted lbra AdjustWindow
PageTopOverflow ldx #OLDSEL
        ldy #SEL
        jsr Copy4
        lbra HeaderDirty
* Reject a stale displayed identity BEFORE reading/reclassifying a slot.
CheckDisplay jsr Info
        tst >STATUS
        bne FlowReturn
        ldx #IGEN
        ldy #DGEN
        jsr Cmp4
        bne Stale
        lda >IFLAGS
        bita #4
        beq Stale
        andcc #$fe
        rts
Stale   lda #$2b
        sta >ERR
        jsr GridDirty
        orcc #1
        rts
Mouse   lda >FLAGS
        bita #1
        lbeq BadCommand
        jsr ReadN
        lbcs FlowReturn
        ldx #NUM
        ldy #OLDSEL
        jsr Copy4
        jsr CheckDisplay
        lbcs FlowReturn
        ldx #OLDSEL
        ldy #DSTART
        jsr Cmp4
        lbls HeaderDirty
        ldd >OLDSEL+2
        subd >DSTART+2
        std >NUM+2
        ldd >OLDSEL
        sbcb >DSTART+1
        sbca >DSTART
        lbne HeaderDirty
        ldd >NUM+2
        tsta
        lbne HeaderDirty
        cmpb >ICOUNT
        lbhi HeaderDirty
        decb
        stb >CELL
        lda >SAVEDCMD
        cmpa #14
        beq ActivateCell
        bsr MouseSelect
        bra ActivateCell
MouseSelect ldx #OLDSEL
        ldy #SEL
        jsr Copy4
        ldx #DSTART
        ldy #WANT
        jmp Copy4
Activate lda >FLAGS
        bita #1
        lbeq BadCommand
        jsr CheckDisplay
        lbcs FlowReturn
        ldd >SHOWN
        bne ShownValid
        ldd >SHOWN+2
        lbeq HeaderDirty
ShownValid ldx #SHOWN
        ldy #SEL
        jsr Copy4
        ldx #DSTART
        ldy #WANT
        jsr Copy4
        ldd >SHOWN+2
        subd >DSTART+2
        subd #1
        stb >CELL
ActivateCell lda >CELL
        sta >INDEX
        jsr ReadRecord
        tst >STATUS
        lbne FlowReturn
        lda >BRIDGE+11
        bita #$10
        bne EnterDir
        ldd >BRIDGE+8
        cmpd #$4453
        bne BrowseOnly
        lda >BRIDGE+10
        cmpa #'K
        bne BrowseOnly
        ldb >SAVEDCMD
        cmpb #14
        beq MouseInfo
        jsr Name83
        lbcs FlowReturn
        jsr MountSaved
        lbcs FlowReturn
        clr >ERR
        clr >RAWERR
        lda #17
        jsr Core
        tst >ERR
        lbne HeaderDirty
        lda >FLAGS
        ora #128
        sta >FLAGS
        rts
BrowseOnly ldb >SAVEDCMD
        cmpb #14
        lbeq FlowReturn
        jsr RequestWindow
        lda #$fe
        sta >ERR
        jmp HeaderDirty
* Audible acknowledgment for a deliberate folder entry or successful parent navigation: the same ROM
* click BASIC makes with EXEC43345. SNDTON=0 and B=0 (SNDDUR=0) give one short pulse; both are set explicitly
* because BASIC EXEC supplied them implicitly. Clobbers A,B,X,U and CC; nothing is live at either call site.
Click   clr >$008c
        clrb
        jmp >$a951
EnterDir ldb >SAVEDCMD
        cmpb #14
        lbeq FlowReturn
        bsr Click
        ldx #DGEN
        ldy #BRIDGE
        jsr Copy4
        lda >CELL
        sta >INDEX
        lda #11
        jmp Navigate
* The normal Paint path publishes the clicked entry before BASIC opens INFO.
* CR=2 is a one-shot request. A stale or empty cell never reaches here.
MouseInfo ldd #$4352
        jsr FindVar
        lbcs FlowReturn
        tfr x,y
        ldb #2
        jsr Pack8
        jsr MouseSelect
        clr >ERR
        jmp HeaderDirty
