* SR2 candidate: OP0-15 retain packets; OP16 is HGP1 presentation ABI.
* Task detection observes mapping effects; FF91 is not readable task state.
STATUS  equ $7fe0
OP      equ $7fe7
ACTIVE  equ $7fee
EXPECT  equ $7ff4
        org $7f00
Read    jmp ReadStub
Fetch   jmp FetchStub
General jmp GeneralStub
BadStack lda #$e0
        bra Fault
BadBusy lda #$e1
        bra Fault
BadActive lda #$e2
Fault   sta >STATUS
        puls a
Return  puls cc,d,dp,x,y,u,pc
ReadStub pshs cc,d,dp,x,y,u
        clra
        bra Enter
FetchStub pshs cc,d,dp,x,y,u
        lda #1
        bra Enter
GeneralStub pshs cc,d,dp,x,y,u
        lda >OP
Enter   orcc #$50
        pshs a
        cmps #$4100
        blo BadStack
        tst >ACTIVE
        bne BadActive
        tst >$0982
        bne BadBusy
        ldd >$00e3
        bne BadBusy
        puls a
        sta >OP
        inc >ACTIVE
        lda >$ffa1
        anda #$3f
        pshs a
MapOn   clr >$ffa1
        bsr MatchSDC1
        bne BadImage
* Reject a restored view only if the full SDC1 marker is still visible.
        lda ,s
        sta >$ffa1
        bsr MatchSDC1
        beq BadImage
        clr >$ffa1
        lda 1,s
        tfr a,cc
        lda >OP
        cmpa #1
        beq Invoke
        ldx #$2000
        ldy #$07f0
        bsr Sum
        cmpd >EXPECT
        bne BadImage
Invoke  lda >OP
        cmpa #8
        blo Native
        cmpa #16
        bhi Native
        lda >$7ff3
        bita #1
        beq BadImage
        ldx #$2b00
        ldy #$0900
        bsr Sum
        cmpd >$7ff8
        bne BadImage
        jsr $2b10
        bra Cleanup
Native  cmpa #6
        bhs NativeCall
        deca
        beq NativeCall
        clr >$3b00
NativeCall jsr $2500
Cleanup orcc #$50
        puls a
MapOff  sta >$ffa1
        clr >ACTIVE
        puls cc,d,dp,x,y,u,pc
BadImage lda #$e3
        sta >STATUS
        bra Cleanup
Sum     clra
        clrb
SumByte addb ,x+
        adca #0
        leay -1,y
        bne SumByte
        rts
MatchSDC1 ldd >$27f0
        subd #$5344
        bne MatchDone
        ldd >$27f2
        subd #$4331
MatchDone rts
GateEnd equ *
        ifndef SIZEONLY
        ifgt GateEnd-$7fe0
        error "Resident gate overlaps packet"
        endc
        endc
        zmb $7fe0-*
        zmb 16
        org $7ff0
        fcb 'S,'R,2,0
        fdb 0
        fdb $27f0
        zmb 8
        end Read
