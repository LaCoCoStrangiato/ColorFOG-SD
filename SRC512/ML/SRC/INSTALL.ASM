* Second cold phase. Staged helper6000..6BFF and adapter7000..70FF.
* Core phase must already have succeeded; revoke presentation-ready first.
        ifdef PACKED
        org $6e00
        else
        org $6c00
        endc
Install pshs cc,d,dp,x,y,u
        orcc #$50
        lda >$7ff3
        anda #7
        sta >$7ff3
        clr >$7fe0
        cmps #$4100
        lblo EarlyBad
        tst >$7fee
        lbne EarlyBad
        tst >$0982
        lbne EarlyBad
        ldd >$00e3
        lbne EarlyBad
        ldd >$7ff2
        subd #$0207
        lbne EarlyBad
        lda >$ffa1
        anda #$3f
        pshs a
        clr >$ffa1
        ldd >$27f0
        subd #$5344
        lbne Bad
        lda ,s
        sta >$ffa1
        ldd >$27f0
        subd #$5344
        lbeq Bad
        clr >$ffa1
* Save and challenge each distinct low-nibble-1 bank without leaving writes.
        ldx #Banks
        ldy #Saved
        ldb #4
Save    lda ,x+
        sta >$ffa1
        ldu >$3f20
        stu ,y++
        decb
        bne Save
        ldx #Banks
        ldy #Values
        ldb #4
Write   lda ,x+
        sta >$ffa1
        ldu ,y++
        stu >$3f20
        decb
        bne Write
        clr Failed
        ldx #Banks
        ldy #Values
        ldb #4
Compare lda ,x+
        sta >$ffa1
        ldu ,y++
        cmpu >$3f20
        beq Next
        inc Failed
Next    decb
        bne Compare
        ldx #Banks
        ldy #Saved
        ldb #4
PutBack lda ,x+
        sta >$ffa1
        ldu ,y++
        stu >$3f20
        decb
        bne PutBack
        tst Failed
        bne Bad
* Verify staged immutable bytes before copying either extension.
        ldx #$6000
        ldu #$0c00
        bsr Sum
        ifgt HGLEN-$0c00
        ldx #$7100
        ldu #CODELEN-$0c00
        jsr Add
        endc
        cmpd #HGSUM
        bne Bad
        ldx #ADSOURCE
        ldu #$0100
        bsr Sum
        cmpd #ADSUM
        bne Bad
* This disjoint immutable extension uses only bank1's previously unused tail.
        ldx #$7a00
        ldu #$0400
        bsr Sum
        cmpd #SORTSUM
        bne Bad
        lda #1
        sta >$ffa1
        ldx #$7a00
        ldy #$3300
        ldu #$0400
        bsr Copy
        ldx #$6000
        ldy #$2000
        ldu #$0c00
        bsr Copy
        ifgt HGLEN-$0c00
        ldx #$7100
        ldy #$2c00
        ldu #CODELEN-$0c00
        jsr Copy
        endc
        ldx #$2000+CODELEN
PadCode cmpx #$2000+HGLEN
        bhs PadDone
        clr ,x+
        bra PadCode
PadDone ldx #$2000
        ldu #HGLEN
        bsr Sum
        cmpd #HGSUM
        bne Bad
        ldx #$2000+HGLEN
Clear   clr ,x+
        cmpx #$2100+HGLEN
        bne Clear
        ldx #$3300
        ldu #$0400
        bsr Sum
        cmpd #SORTSUM
        bne Bad
        clr >$ffa1
        ldx #ADSOURCE
        ldy #$3b80
        ldu #$0100
        bsr Copy
        ldx #$3b80
        ldu #$0100
        bsr Sum
        cmpd #ADSUM
        bne Bad
        lda #15
        sta >$7ff3
        bra Done
Bad     lda #$f4
        sta >$7fe0
Done    puls a
        sta >$ffa1
        puls cc,d,dp,x,y,u,pc
EarlyBad lda #$f1
        sta >$7fe0
        puls cc,d,dp,x,y,u,pc
Sum     clra
        clrb
Add     addb ,x+
        adca #0
        leau -1,u
        cmpu #0
        bne Add
        rts
Copy    lda ,x+
        sta ,y+
        leau -1,u
        cmpu #0
        bne Copy
        rts
Banks   fcb $01,$11,$21,$31
Values  fdb $a501,$a511,$a521,$a531
Saved   rmb 8
Failed  rmb 1
InstallEnd equ *
        ifdef PACKED
        ifgt InstallEnd-$7000
        error "Packed installer exceeds cold staging"
        endc
        else
        ifgt InstallEnd-$6e00
        error "Installer exceeds cold staging"
        endc
        endc
        end Install
