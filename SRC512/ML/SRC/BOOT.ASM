* Temporary cold bootstrap, loaded only under CLEAR ...,&H6000.
* Four-bank alias check uses ROM-reserved HBUFF scratch at offset $1F20.
* Every probed word and the original MMU mapping are restored on success/fail.
        org $6c00
Boot    pshs cc,d,dp,x,y,u
        orcc #$50
        clr >$7ff3             readiness is revoked even on early failure
        clr >$7fe0
        tst >$0982
        lbne Busy
        tfr s,x
        cmpx #$4100
        lblo Busy
        lda >$ffa1
        anda #$3f
        pshs a
        ldx #Banks
        ldy #Saved
        ldb #4
Save    lda ,x+
        sta >$ffa1
        ldu >$3f20
        stu ,y++
        decb
        bne Save
        ldd Saved+6
        coma
        comb
        std Values
        coma
        std Values+2
        coma
        comb
        std Values+4
        ldd Saved+6
        std Values+6
        ldx #Banks
        ldy #Values
        ldb #3
Write   lda ,x+
        sta >$ffa1
        ldu ,y++
        stu >$3f20
        decb
        bne Write
        ldx #Banks
        ldy #Values
        clr Failed
        ldb #4
Check   lda ,x+
        sta >$ffa1
        ldu ,y++
        cmpu >$3f20
        beq Next
        inc Failed
Next    decb
        bne Check
        ldx #Banks
        ldy #Saved
        ldb #4
Restore lda ,x+
        sta >$ffa1
        ldu ,y++
        stu >$3f20
        decb
        bne Restore
        tst Failed
        lbne NoRam
        clr >$ffa1
        ldx #$6000
        ldy #$2000
        ldu #BANKLEN
Copy    lda ,x+
        sta ,y+
        leau -1,u
        cmpu #0
        bne Copy
* Copy the independently staged extension; never grow BANKLEN.
        ldx #$7000
        ldy #$2b00
        ldu #$0900
CopyHost lda ,x+
        sta ,y+
        leau -1,u
        cmpu #0
        bne CopyHost
* Verify BOTH installed immutable ranges before initializing/publishing.
        ldx #$2000
        ldy #$27f0
        bsr Sum
        cmpd >$7ff4
        bne BadLegacy
        ldx #$2b00
        ldy #$3400
        bsr Sum
        cmpd >$7ff8
        bne BadHost
        ldd >$2b00
        cmpd #$4853            HS
        bne BadHost
        ldd >$2b02
        cmpd #$5431            T1
        bne BadHost
        ldx #$3400
ClearHost clr ,x+
        cmpx #$3b80
        bne ClearHost
        lda #'/
        sta >$3400
        lda #7
        sta >$7ff3             READY LAST, after both checks and initialization
        bra Done
BadLegacy lda #$f2
        bra InstallFault
BadHost lda #$f3
InstallFault sta >$7fe0
        bra Done
NoRam   lda #$f0
        sta >$7fe0
Done    puls a
        sta >$ffa1
        puls cc,d,dp,x,y,u,pc
Busy    lda #$f1
        sta >$7fe0
        puls cc,d,dp,x,y,u,pc
* Unsigned byte sum modulo 65536 over [X,Y), interrupts still masked.
Sum     clra
        clrb
SumByte addb ,x+
        adca #0
        pshs x
        cmpy ,s++
        bne SumByte
        rts
Banks   fcb $04,$14,$24,$34
Saved   rmb 8
Values  rmb 8
Failed  rmb 1
BootEnd equ *
        ifgt BootEnd-$6e00
        error "Bootstrap exceeds staging reservation"
        endc
        end Boot
