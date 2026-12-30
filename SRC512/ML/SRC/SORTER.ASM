* Checked bank1 extension. Full raw16-byte records, bounded144-record heap.
* MODE0 retains smallest records in a max heap; MODE1 largest in a min heap.
        include "CACHEDEF.ASM"
        include "HOSTIMPORT.INC"
        include "HGPIMPORT.INC"
DESC equ $3b18
CURSOR equ $3b00
TOTAL equ $3b28
TARGET equ $3b30
FILLED equ $3b39
        org $5300
OfferEntry jmp Offer
SortEntry jmp Sort
ProjectEntry jmp Project
AnchorEntry jmp SaveAnchor
ContainsEntry jmp Contains
PlanEntry jmp Plan
Offer   ldu >SSRC
        tst >FILTER
        beq HeapOffer
        lda >FILTER
        cmpa #1
        bne BeforeKey
        ldu >SSRC
        ldx #ANCHOR
        jsr Compare
        bls Done
        bra HeapOffer
BeforeKey ldu >SSRC
        ldx #ANCHOR
        jsr Compare
        bhs Done
HeapOffer lda >USED
        cmpa #CAP
        blo Append
        ldx #CACHE
        ldu >SSRC
        jsr Priority
        bhs Done
        jsr Put
        clr >HROOT
        lda >USED
        sta >HLIMIT
        jmp Sift
Append  sta >HINDEX
        jsr Address
        ldu >SSRC
        jsr Put
        inc >USED
Bubble  lda >HINDEX
        beq Done
        deca
        lsra
        sta >HROOT
        jsr Address
        pshs x
        lda >HINDEX
        jsr Address
        tfr x,u
        puls x
        jsr Priority
        bls Done
        jsr Exchange
        lda >HROOT
        sta >HINDEX
        bra Bubble
Done    rts
* U record versus X record, fold name, then raw bytes for a total order.
Compare pshs x,y,u
        lda 11,u
        eora #16
        anda #16
        ldb 11,x
        eorb #16
        andb #16
        pshs b
        cmpa ,s+
        bne CmpDone
        ldy #11
CmpName lda ,u+
        cmpa ,x+
        beq CharEqual
        bsr Fold
        tfr a,b
        lda -1,x
        bsr Fold
        pshs a
        tfr b,a
        cmpa ,s+
        bne CmpDone
CharEqual leay -1,y
        bne CmpName
        ldx ,s
        ldu 4,s
        ldy #16
CmpRaw  lda ,u+
        cmpa ,x+
        bne CmpDone
        leay -1,y
        bne CmpRaw
CmpDone puls x,y,u,pc
Fold    cmpa #'a
        blo FoldDone
        cmpa #'z
        bhi FoldDone
        anda #$df
FoldDone rts
Priority pshs x,u
        tst >MODE
        beq PriGo
        exg x,u
PriGo   bsr Compare
        puls x,u,pc
Address ldb #16
        mul
        addd #CACHE
        tfr d,x
        rts
Put     ldy #16
PutLoop lda ,u+
        sta ,x+
        leay -1,y
        bne PutLoop
        rts
Exchange pshs x,u
        ldy #16
XLoop   lda ,x
        ldb ,u
        stb ,x+
        sta ,u+
        leay -1,y
        bne XLoop
        puls x,u,pc
Sift    lda >HROOT
        lsla
        bcs Done
        inca
        cmpa >HLIMIT
        bhs Done
        sta >HCHILD
        jsr Address
        pshs x
        lda >HCHILD
        inca
        cmpa >HLIMIT
        bhs LeftOnly
        jsr Address
        tfr x,u
        puls x
        jsr Priority
        bls Chosen
        inc >HCHILD
        bra Chosen
LeftOnly puls x
Chosen  lda >HCHILD
        jsr Address
        tfr x,u
        lda >HROOT
        jsr Address
        jsr Priority
        bls Done
        jsr Exchange
        lda >HCHILD
        sta >HROOT
        bra Sift
Sort    lda >USED
        sta >HLIMIT
Extract lda >HLIMIT
        cmpa #2
        blo Sorted
        deca
        sta >HLIMIT
        jsr Address
        tfr x,u
        ldx #CACHE
        jsr Exchange
        clr >HROOT
        jsr Sift
        bra Extract
Sorted  tst >MODE
        beq Done
        ldx #CACHE
        lda >USED
        beq Done
        deca
        pshs x
        jsr Address
        tfr x,u
        puls x
Reverse pshs x
        cmpu ,s++
        bls Done
        jsr Exchange
        leax 16,x
        leau -16,u
        bra Reverse
Project ldd >STARGET+2
        subd >ORIGIN+2
        tfr b,a
        jsr Address
        tfr x,u
        ldy >SDEST
        lda >SFILLED
        beq Done
        ldb #16
        mul
        addd >SDEST
        std >NEED
ProjectByte lda ,u+
        sta ,y+
        cmpy >NEED
        blo ProjectByte
        rts
SaveAnchor lda >HINDEX
        jsr Address
        tfr x,u
        ldx #ANCHOR
        jmp Put
* Check complete coverage of the requested24-cell window, clamped at EOF.
Contains ldx #TARGET
        ldy #ORIGIN
CompareLast jsr HostCmp32
        blo Outside
        ldd >TOTAL+2
        subd >TARGET+2
        std >NEED+2
        ldd >TOTAL
        sbcb >TARGET+1
        sbca >TARGET
        std >NEED
        bne FullWindow
        ldd >NEED+2
        cmpd #24
        bls ShortWindow
FullWindow ldb #24
ShortWindow stb >FILLED
        ldd >TARGET+2
        addb >FILLED
        adca #0
        std >NEED+2
        ldd >TARGET
        adcb #0
        adca #0
        std >NEED
        ldd >ORIGIN+2
        addb >USED
        adca #0
        std >SCANBASE+2
        ldd >ORIGIN
        adcb #0
        adca #0
        std >SCANBASE
        ldx #NEED
        ldy #SCANBASE
CompareTarget jsr HostCmp32
        bhi Outside
        andcc #$fe
        rts
Outside orcc #1
ContainsDone rts
* A refill overlaps24 records; reverse selection scans once for predecessors.
Plan    ldd >TARGET
        bne PlanAway
        ldd >TARGET+2
        cmpd #120
        blo FreshPlan
PlanAway tst >CV
        beq FreshPlan
        ldx #TARGET
        ldy #ORIGIN
CompareEnd jsr HostCmp32
        blo BackPlan
        jsr NearEnd
        bcc EndPlan
        lda >USED
        suba #25
        sta >HINDEX
        jsr $5309
        lda >USED
        suba #24
        tfr a,b
        clra
        addd >ORIGIN+2
        std >ORIGIN+2
        ldd >ORIGIN
        adcb #0
        adca #0
        std >ORIGIN
        clr >MODE
        lda #1
        sta >FILTER
        bra BeginPlan
BackPlan lda #24
        sta >HINDEX
        jsr $5309
        ldd >ORIGIN+2
        addd #24
        std >SCANBASE+2
        ldd >ORIGIN
        adcb #0
        adca #0
        std >SCANBASE
        lda #2
        sta >FILTER
        lda #1
        sta >MODE
        bra BeginPlan
FreshPlan clr >DESC+5
        clr >DESC+11
        clr >ORIGIN
        clr >ORIGIN+1
        clr >ORIGIN+2
        clr >ORIGIN+3
        clr >MODE
        clr >FILTER
        jsr NearEnd
        bcs BeginPlan
EndPlan ldx #TOTAL
        ldy #SCANBASE
CopyOrigin jsr HostCopy32
        clr >FILTER
        lda #1
        sta >MODE
BeginPlan clr >CV
        clr >USED
        clr >CURSOR
        lda #1
        sta >SCANNING
        rts
NearEnd ldd >TOTAL
        cmpd >TARGET
        bne NotEnd
        ldd >TOTAL+2
        subd >TARGET+2
        cmpd #24
        bhi NotEnd
        andcc #$fe
        rts
NotEnd  orcc #1
        rts
* Copy the BASIC string to WORK and check its exact DSK suffix. The host validator
* then checks the absolute path with the suffix omitted, so a full
* 253-byte image path fits its 249-byte validation bound.
MediaPath ldd #$54b2
MediaFindPath jsr HgpFindVar
        bcs MediaBad
        ldb ,x
        cmpb #6
        blo MediaBad
        cmpb #253
        bhi MediaBad
        ldy 2,x
        cmpy >$23
        bls MediaBad
        ldx #$3500
MediaStage cmpy #$7f00
        bhs MediaBad
        lda ,y+
        sta ,x+
        decb
        bne MediaStage
        clr ,x
        ldd -2,x
        cmpd #$534b
        bne MediaBad
        ldd -4,x
        cmpd #$2e44
        bne MediaBad
        leax -4,x
        clr ,x
        pshs x
MediaValidate jsr HostValidate
        cmpx ,s
        puls x
        bne MediaBad
        lda >$7fe0
        ora >$3b0a
        bne MediaBad
        lda #'.
        sta ,x
        ldd #$4d3a
        std >$3700
        ldx #$3500
        ldy #$3702
MediaCopy lda ,x+
        sta ,y+
        bne MediaCopy
        andcc #$fe
        rts
MediaBad orcc #1
        rts
SortEnd equ *
        ifgt SortEnd-$5700
        error "Sorter overlaps raw cache"
        endc
        zmb $5700-*
        end $5300
