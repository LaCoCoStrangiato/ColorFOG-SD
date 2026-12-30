* Invoked only through checked HGP1 Parent while native mode is active.
* Uses existing BASIC binding, SDC transport and retained-path navigation.
        pragma noautobranchlength
        include "HGPIMPORT.INC"
        include "HOSTIMPORT.INC"
Eject   jsr HgpCheckBasic
        bcs EjectReturn
        ldd #$4646
EjectFindFF jsr HgpFindVar
        bcs EjectReturn
        tst ,x
        bne EjectReturn
        ldd #$4452
EjectFindDR jsr HgpFindVar
        bcs EjectReturn
EjectDecodeDR jsr HgpUnpack
        bcs EjectReturn
        ldd >$5284
        bne EjectReturn
        ldd >$5286
        tsta
        bne EjectReturn
        cmpb #1
        bhi EjectReturn
        stb >DRIVESEL
        lda >$01de
        anda #3
        cmpa >DRIVESEL
        beq EjectReturn
        ldx #$014a
        lda b,x
        anda #$c0
        cmpa #$40
        bne EjectReturn
* Preflight the same bindings Root needs before ejecting.
EjectBind jsr HgpBindArrays
        bcs EjectReturn
        ldd #$4653
EjectFindFS jsr HgpFindVar
        bcs EjectReturn
        ldd #$4d3a
        std >IOBUF
        clr >IOBUF+2
        lda >DRIVESEL
        ora #$e0
        clrb
        ldu #IOBUF
EjectSend jsr HostIssue
        tst >STATUS
        beq EjectMountParent
EjectReturn rts
* The record is still available after a successful eject. Scan to its last
* separator, then update only the parent bytes that differ from retained PATH.
EjectMountParent ldx #$3c80
        tst >DRIVESEL
        beq EjectRecord
        leax $100,x
EjectRecord pshs x
        lda ,x+
        cmpa #'/
        bne EjectStart
        leay ,x
        ldb #253
EjectScan lda ,x+
        beq EjectParent
        cmpa #'/
        bne EjectMore
        leay -1,x
EjectMore decb
        bne EjectScan
        bra EjectStart
EjectParent ldx ,s
        ldu #$3400
        pshs y
EjectPrefix cmpx ,s
        beq EjectStop
        lda ,x+
        cmpa ,u+
        beq EjectPrefix
        sta -1,u
        bra EjectPrefix
EjectStop tst ,u
        beq EjectReady
        clr ,u
EjectReady
        leas 2,s
* Existing Root initialization; 7+1 selects StartCurrent, 12+1 selects root.
EjectStart puls x
        clr ,x
        lda #7
        sta >$5203
EjectBrowse jmp HgpRoot
EjectEnd equ *
        ifgt EjectEnd-$2700
        error "Eject exceeds existing native padding"
        endc
