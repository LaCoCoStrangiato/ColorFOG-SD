* HGP1 first-gate stub, deliberately no presentation/browser implementation.
* CPU $4000 is physical bank $01. No BASIC or graphics ROM calls.
        org $4000
        fcc "HGP1"
        fcb 1,0
        fdb $0c00,$0100,$4010,$4c00
        zmb 2
Entry   clr >$7fe0
        lda >$7fe8
        beq Identity
        cmpa #1
        beq NmiProbe
        cmpa #2
        beq InfoProbe
        cmpa #3
        bne Unsupported
        lda #16
        bra Compose
InfoProbe lda #15
Compose sta >$7fe7
        jmp $3b93
NmiProbe jsr FakeNmi
Identity ldd #$4847
        std >$02c0
        ldd #$5031
        std >$02c2
        lda >$ffa1
        anda #$3f
        sta >$02c4
        lda >$ffa2
        anda #$3f
        sta >$02c5
        sts >$02c6
        rts
Unsupported lda #$e4
        sta >$7fe0
        rts
* Controlled full-frame NMI-handler simulation, not electrical NMI delivery.
FakeNmi orcc #$80
        pshs cc,d,dp,x,y,u
        jmp >$0109
HelperEnd equ *
        ifgt HelperEnd-$4c00
        error "Helper exceeds immutable envelope"
        endc
        zmb $4c00-*
        end Entry
