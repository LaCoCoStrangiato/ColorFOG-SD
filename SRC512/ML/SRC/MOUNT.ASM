* Private HGA1 composition17 only. Ordinary gateway OP17 stays unsupported.
* Uses the validated browser PATH and Name83's full (unshortened) alias.
* No D:, GetPath, image creation, or change to browser/listing generations.
        include "HGPIMPORT.INC"
Mount   clr >CURSOR
        clr >$3b40
        lda >$01de
        anda #3
        cmpa #1
        bls MountSdcHome
        lda #1
MountSdcHome eora #1
        sta >CMDLEN
        jsr CopyPath
        tst >RESULT
        bne MountReturn
        jsr Validate
        tst >RESULT
        bne MountReturn
* Q already belongs to BASIC/native directory reading. Bind before M:.
        ldd #$5100
MountFindQ jsr HgpFindVar
        bcs MountReturn
        tfr x,y
        ldb >CMDLEN
MountSetQ jsr HgpPack8
        ldx #CMD
        ldd #$4d3a
        std ,x++
        ldy #PATH
MountPath lda ,y+
        beq MountSlash
        sta ,x+
        bra MountPath
MountSlash lda -1,x
        cmpa #'/
        beq MountName
        lda #'/
        sta ,x+
MountName ldy #$52b8
        ldb >$52c4
MountCopy cmpx #CMD+255
        bhs MountLong
        lda ,y+
        sta ,x+
        decb
        bne MountCopy
        clr ,x
        lda >CMDLEN
        ora #$e0
        clrb
        ldu #CMD
        jmp TrackMount
MountLong lda #$23
MountFail sta >RESULT
MountReturn rts
MountEnd equ *
        ifgt MountEnd-$3400
        error "Mount exceeds existing host reservation"
        endc
