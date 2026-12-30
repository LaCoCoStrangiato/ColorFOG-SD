* Diagnostic only. No BASIC growth or new allocation. Free general RAM only.
* Reset when ARYEND moves: table movement is not mistaken for stack use.
WMBASE  equ $52f2
WMTOP   equ $52f4
WMMIN   equ $52f6
WMSEED  equ $52f8
MarkStack pshs cc,d,x,y
        jsr CheckBasic
        bcc WMValid
* An incompatible caller is not profiled; do not change QUERY semantics.
        clr >STATUS
        bra WMDone
WMValid
        ldx >$001f
        ldd >WMSEED
        cmpd #$574d
        bne WMInit
        cmpx >WMBASE
        bne WMInit
WMScan  cmpx >WMTOP
        bhs WMDone
        lda ,x+
        cmpa #$a5
        beq WMScan
        leax -1,x
        cmpx >WMMIN
        bhs WMDone
        stx >WMMIN
WMDone  puls cc,d,x,y,pc
WMInit  cmpx >$0021
        bhs WMDone
        stx >WMBASE
        leay -1,s
        sty >WMTOP
        sts >WMMIN
        ldd #$574d
        std >WMSEED
        lda #$a5
WMFill  cmpx >WMTOP
        bhs WMDone
        sta ,x+
        bra WMFill
