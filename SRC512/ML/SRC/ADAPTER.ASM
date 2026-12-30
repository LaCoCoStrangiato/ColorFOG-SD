* HGP1 bank-$00 adapter; checked before execution by host-code router.
        pragma noautobranchlength
COMMAND equ $7fe8
        org $3b80
        fcc "HGA1"
        fcb 1,1
        fdb $3b90,$3b93,$3b96
        zmb 4
Run     jmp Check
Compose jmp HostV3
Invalidate clr >$3b00
        rts
Check   pshs cc
        orcc #$50
        cmps #$6100
        lblo StackBad
* Require room beyond BASIC's current arrays for this extended call path.
        tfr s,d
        subd >$001f
        lbcs StackBad
        cmpd #256
        lblo StackBad
        ldd >$ffa2
        anda #$3f
        andb #$3f
        subd #$3a3b
        lbne LayoutBad
        ldd >$7ff0
        subd #$5352
        lbne LayoutBad
        ldd >$7ff2
        subd #$020f
        lbne LayoutBad
        lda >$ffa2
        anda #$3f
        pshs a
        lda #1
        sta >$ffa2
* M=2 only repaints the browser after its checked action or resume.
        lda >COMMAND
        cmpa #2
        beq ImageTag
        ldx #$4000
        ldy #HGLEN
        clra
        clrb
Sum     addb ,x+
        adca #0
        leay -1,y
        bne Sum
        cmpd #HGSUM
        bne ImageBad
ImageTag ldd >$4000
        subd #$4847
        bne ImageBad
        ldd >$4002
        subd #$5031
        bne ImageBad
        lda >$4004
        cmpa #1
        bne ImageBad
        lda 1,s
        tfr a,cc
        jsr $4010
        bra Restore
ImageBad lda #$e3
        sta >$7fe0
Restore orcc #$50
        puls a
        sta >$ffa2
        lda #16
        sta >$7fe7
        puls cc,pc
StackBad lda #$e0
        bra Fault
LayoutBad lda #$e3
Fault   sta >$7fe0
        puls cc,pc
* Explicit HGP1 composition vector, not recursive gateway entry.
* Input OP8..15 and their unchanged packet. Invalid operations fail closed.
HostV3  lda >$7fe7
        cmpa #17
        beq MountImage

        suba #8
        cmpa #7
        bhi Unsupported
        jmp $2b10
MountImage jmp $3380
Unsupported lda #$e4
        sta >$7fe0
        rts
* Compare the full staged mount path against the enabled slot in B.
Match   ldy #$3c80
        tstb
        beq MatchPath
        leay $100,y
MatchPath ldx #$3702
MatchByte lda ,x+
        cmpa ,y+
        bne MatchDone
        tsta
        bne MatchByte
MatchDone rts
AdapterEnd equ *
        ifgt AdapterEnd-$3c80
        error "Presentation adapter exceeds 256 bytes"
        endc
        zmb $3c80-*
        end Run
