* Color FOG 512K experimental SDC ABI 1. Task0 BASIC calls only.
* Borrow slot1 ($2000-$3FFF), leaving all interrupt ROM and low RAM mapped.
* No BASIC/graphics calls while borrowed. ReadDir may call low-level DSKCON.
* ROM and low-RAM disk/NMI workspace stay mapped. Interrupt masks restored.
STATUS  equ $7fe0
OP      equ $7fe7
ACTIVE  equ $7fee
EXPECT  equ $7ff4
        org $7f00
Read    jmp ReadStub
Fetch   jmp FetchStub
General jmp GeneralStub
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
        tfr s,x
        cmpx #$4100
        lblo BadStack
        tst >ACTIVE
        lbne BadActive
        tst >$0982
        lbne BadBusy
        ldd >$00e3
        lbne BadBusy
        puls a
        sta >OP
        inc >ACTIVE
        lda >$ffa1
        anda #$3f
        pshs a
MapOn   clr >$ffa1
        ldd >$27f0
        cmpd #$5344
        bne BadImage
        ldd >$27f2
        cmpd #$4331
        bne BadImage
        lda 1,s
        tfr a,cc
* IRQs can run during checksum and controller waits: ROM remains mapped.
        lda >OP
        cmpa #1
        beq Invoke
        ldx #$2000
        clra
        clrb
Sum     addb ,x+
        adca #0
        cmpx #$27f0
        bne Sum
        cmpd >EXPECT
        bne BadImage
* Stage C step 2: fixed host operations 8-15, independently checked.
* Native OP 0-7 and unsupported legacy operations keep their old dispatcher.
Invoke  lda >OP
        cmpa #8
        blo Native
        cmpa #15
        bhi Native
        lda >$7ff3
        bita #1
        beq BadImage
        ldx #$2b00
        clra
        clrb
HostSum addb ,x+
        adca #0
        cmpx #$3400
        bne HostSum
        cmpd >$7ff8
        bne BadImage
        jsr $2b10
        bra Cleanup
* Only legacy calls that can reach the controller invalidate its cursor.
* Native Fetch and IOBUF chunk access do not disturb an enumeration.
Native  cmpa #1
        beq NativeCall
        cmpa #6
        bhs NativeCall
        clr >$3b00
NativeCall jsr $2500
Cleanup orcc #$50
        puls a
MapOff  sta >$ffa1
        clr >ACTIVE
Return  puls cc,d,dp,x,y,u,pc
BadImage lda #$e3
        sta >STATUS
        bra Cleanup
BadStack lda #$e0
        bra Fault
BadBusy lda #$e1
        bra Fault
BadActive lda #$e2
Fault   sta >STATUS
        puls a
        bra Return
GateEnd equ *
        ifgt GateEnd-$7fe0
        error "Resident gate overlaps packet"
        endc
        org $7fe0
        zmb 16
        org $7ff0
        fcb 'S,'R,1,0
        fdb 0                   checksum filled by reproducible host build
        fdb $27f0
        zmb 8
        end Read
