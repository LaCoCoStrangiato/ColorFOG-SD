* BASIC structure binding. No ROM allocation, FPA changes or cached pointers.
* CoCo tables: 7-byte scalars; arrays name/size/dims/reversed lengths/data5.
CheckBasic ldd >$0027
        cmpd #$7eff
        lbne BindBad
        ldd >$0021
        cmpd #$7347
        lbne BindBad
        ldx >$0023
        cmpx >$0021
        lblo BindBad
        cmpx >$0027
        lbhi BindBad
        ldx >$001b
        cmpx #$6000
        lblo BindBad
        cmpx >$001d
        lbhi BindBad
        ldx >$001d
        cmpx >$001f
        lbhi BindBad
        ldx >$001f
        cmpx >$0021
        lbhi BindBad
        andcc #$fe
        rts
* D=name including type bits; returns X=5-byte value, C=missing/invalid.
FindVar pshs d
        ldx >$001b
FindNext cmpx >$001d
        bhs FindEnd
        leau 7,x
        cmpu >$001d
        bhi FindEnd
        ldd ,x
        cmpd ,s
        beq FoundVar
        leax 7,x
        bra FindNext
FoundVar leax 2,x
        leas 2,s
        andcc #$fe
        rts
FindEnd leas 2,s
BindBad lda #$e5
        sta >STATUS
        orcc #1
        rts
* Structural validation before ROOT or PRESENT. Leaves array bases only.
BindArrays jsr CheckBasic
        bcs BindReturn
        clr >BINDMASK
        ldx >$001d
ArrayNext cmpx >$001f
        bhs ArraysDone
        tfr x,d
        addd #7
        bcs BindBad
        cmpd >$001f
        bhi BindBad
        ldd 2,x
        cmpd #7
        blo BindBad
        leau d,x
        pshs x
        cmpu ,s++
        bls BindBad
        cmpu >$001f
        bhi BindBad
        lda 4,x
        beq BindBad
        cmpa #3
        bhi BindBad
        ldd ,x
        cmpd #$4680
        beq BindF
        cmpd #$4641
        beq BindFA
ArraySkip tfr u,x
        bra ArrayNext
BindF   ldd 2,x
        cmpd #132
        bne BindBad
        lda 4,x
        cmpa #1
        bne BindBad
        ldd 5,x
        cmpd #25
        bne BindBad
        leay 7,x
        sty >FBASE
        lda >BINDMASK
        bita #1
        bne BindBad
        ora #1
        sta >BINDMASK
        bra ArraySkip
BindFA  ldd 2,x
        cmpd #384
        bne BindBad
        lda 4,x
        cmpa #2
        bne BindBad
        ldd 5,x
        cmpd #3
        bne BindBad
        ldd 7,x
        cmpd #25
        bne BindBad
        leay 9,x
        sty >FABASE
        lda >BINDMASK
        bita #2
        bne BindBad
        ora #2
        sta >BINDMASK
        bra ArraySkip
ArraysDone cmpx >$001f
        bne BindBad
        lda >BINDMASK
        cmpa #3
        bne BindBad
        andcc #$fe
BindReturn rts
* X=descriptor, A=required length. All writes are to BASIC-owned heap chars.
StringPtr cmpa ,x
        bne BindBad
        ldy 2,x
        cmpy >$0021
        bls BindBad
* STRTAB is one byte below the lowest allocated character (CB ROM B57B-B581).
* The reserved string region alone does not establish an allocated buffer.
        cmpy >$0023
        bls BindBad
        cmpy #$7f00
        bhs BindBad
        pshs d
        tfr a,b
        clra
        leau d,y
        cmpu #$7f00
        puls d
        bhi BindBad
        cmpy #$6000
        blo BindBad
* Compare with every preceding output span: buffers must not overlap.
        pshs x,d
        ldx #PTRS
Overlap cmpx >PTRNEXT
        beq SpanOK
        ldu ,x
        leax 2,x
        pshs y
        cmpu ,s++
        bhs AtOrAfter
        pshs d
        ldb #12
        cmpx #INFOADDRS+2
        blo HaveOtherLen
        ldb #38
HaveOtherLen leau b,u
        pshs y
        cmpu ,s++
        puls d
        bhi OverlapBad
        bra Overlap
AtOrAfter pshs d
        tfr a,b
        leau b,y
        pshs u
        ldu -2,x
        cmpu ,s++
        puls d
        blo OverlapBad
        bra Overlap
SpanOK  sty ,x
        leax 2,x
        stx >PTRNEXT
        puls d,x
        andcc #$fe
        rts
OverlapBad puls d,x
        lbra BindBad
* Bind all 24 visible labels, N$/H$, and existing numeric output scalars.
BindOutputs jsr BindArrays
        lbcs BindReturn
        ldx #PTRS
        stx >PTRNEXT
        ldx >FBASE
        leax 5,x
        ldb #24
BindLabels pshs b
        lda #12
        jsr StringPtr
        puls b
        bcs BindReturn
        leax 5,x
        decb
        bne BindLabels
        bra BindTextOutputs
BindHeader jsr CheckBasic
        bcs BindReturn
        ldx #INFOADDRS
        stx >PTRNEXT
BindTextOutputs ldu #TextNames
        ldb #2
BindTexts pshs b,u
        ldd ,u
        jsr FindVar
        bcs TextFail
        lda #38
        jsr StringPtr
TextFail puls b,u
        bcs BindReturn
        leau 2,u
        decb
        bne BindTexts
        ldu #NumNames
        ldy #NUMADDRS
        ldb #7
BindNums pshs b,u,y
        ldd ,u
        jsr FindVar
        puls b,u,y
        bcs BindReturn
        stx ,y++
        leau 2,u
        decb
        bne BindNums
        andcc #$fe
        rts
TextNames fdb $4e80,$4880
NumNames fdb $4643,$4600,$4f46,$4258,$4259,$5348,$534f
