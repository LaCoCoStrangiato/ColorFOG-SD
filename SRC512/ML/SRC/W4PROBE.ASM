* Stage C step 2 diagnostic helpers, outside application RAM reservations.
        org $5000
        jmp CpuTest
        jmp Identity
        jmp NativeRead
        jmp FailedChild
CpuTest pshs cc,d,dp,x,y,u
        ldx #$5600
Zero    clr ,x+
        cmpx #$56c0
        bne Zero
        lda #15
        sta >$7fe7
        ldx #$7f06
        stx Target
        clr ProbeCC
        jsr Probe
        lda #$50
        sta ProbeCC
        jsr Probe
        puls cc,d,dp,x,y,u,pc
Identity pshs cc,d,dp,x,y,u
        lda >$ff7f
        pshs a
        anda #$f0
        ldb >$01c6
        andb #15
        pshs b
        ora ,s+
        sta >$ff7f
        ldu #$5610
        lda #$c0
IdQuery sta >$7fe8
        lda #'I
        sta >$7fe9
        clr >$7fea
        clr >$7feb
        lda #5
        sta >$7fe7
        jsr $7f06
        lda >$7fe0
        sta ,u+
        lda >$7fed
        sta ,u+
        clr >$7fec
        lda #6
        sta >$7fe7
        jsr $7f06
        ldx #$02c0
        ldb #16
IdCopy  lda ,x+
        sta ,u+
        decb
        bne IdCopy
        cmpu #$5622
        bne IdCwd
        lda #$c1
        bra IdQuery
IdCwd   cmpu #$5634
        bne IdDone
        lda #$c0
        sta >$7fe8
        lda #'C
        sta >$7fe9
        lda #5
        sta >$7fe7
        jsr $7f06
        lda >$7fe0
        sta ,u+
        lda >$7fed
        sta ,u+
        clr >$7fec
        lda #6
        sta >$7fe7
        jsr $7f06
        ldx #$02c0
        ldb #16
CwdCopy lda ,x+
        sta ,u+
        decb
        bne CwdCopy
IdDone  puls a
        sta >$ff7f
        puls cc,d,dp,x,y,u,pc
* Native operations do not require changing DRIVE ON/OFF or LUT state.
NativeRead pshs cc,d,dp,x,y,u
        lda >$ff7f
        sta >$56fa
        lda >$56ef
        sta >$7fe4
        clr >$7fe5
        jsr $7f00
        ldd >$7fe0
        std >$56f8
        tst >$7fe0
        bne NativeDone
        tst >$7fe1
        beq NativeDone
        clr >$0236
        jsr $7f03
        ldx #$02c0
        ldy #$5680
        ldb #16
NativeCopy lda ,x+
        sta ,y+
        decb
        bne NativeCopy
NativeDone lda >$ff7f
        sta >$56fb
        puls cc,d,dp,x,y,u,pc
* Inject only a directory bit into a selected real file to test L: failure.
* Restore that raw byte after the gateway call; committed path must survive.
FailedChild pshs cc,d,dp,x,y,u
        lda >$7fec
        cmpa #16
        bhs FailReturn
        ldb #16
        mul
        addd #$360b
        tfr d,x
        lda >$ffa1
        pshs a
        clr >$ffa1
        lda ,x
        pshs a,x
        ora #$10
        sta ,x
        lda 3,s
        sta >$ffa1
        lda #11
        sta >$7fe7
        jsr $7f06
        clr >$ffa1
        puls a,x
        sta ,x
        puls a
        sta >$ffa1
FailReturn puls cc,d,dp,x,y,u,pc
* Byte assertions for CPU/MMU/MPI preservation; no BASIC instrumentation.
Check   pshs d,x
        pshs b
        cmpa ,s+
        beq Pass
        ldx >$5600
        leax 1,x
        stx >$5600
Pass    ldx >$5602
        leax 1,x
        stx >$5602
        puls d,x,pc
Probe   pshs cc,d,dp,x,y,u
        ldx #$ffa0
        ldy #Maps
        ldb #16
SaveMaps lda ,x+
        sta ,y+
        decb
        bne SaveMaps
        lda >$ff7f
        sta MpiSave
        sts BeforeS
        lda #$23
        tfr a,dp
        ldd #$1234
        ldx #$4567
        ldy #$89ab
        ldu #$cdef
        lda ProbeCC
        tfr a,cc
        ldd #$1234
        lda ProbeCC
        pshs a
        ldd #$1234
        puls cc
        pshs cc,d,dp,x,y,u
        leax ,s
        ldy #Before
        ldb #10
CopyBefore lda ,x+
        sta ,y+
        decb
        bne CopyBefore
        puls cc,d,dp,x,y,u
        jsr [Target]
        pshs cc,d,dp,x,y,u
        leax ,s
        ldy #After
        ldb #10
CopyAfter lda ,x+
        sta ,y+
        decb
        bne CopyAfter
        puls cc,d,dp,x,y,u
        sts AfterS
        ldx #Before
        ldy #After
ProbeBytes lda ,x+
        ldb ,y+
        jsr Check
        cmpx #Before+10
        bne ProbeBytes
        ldd BeforeS
        cmpd AfterS
        beq StackOK
        lda #1
        bra StackRecord
StackOK clra
StackRecord ldb #0
        jsr Check
        ldx #$ffa0
        ldy #Maps
MapCompare lda ,x+
        ldb ,y+
        jsr Check
        cmpy #Maps+16
        bne MapCompare
        lda >$ff7f
        ldb MpiSave
        jsr Check
        puls cc,d,dp,x,y,u,pc
Target rmb 2
BeforeS rmb 2
AfterS rmb 2
Before rmb 10
After rmb 10
Maps rmb 16
MpiSave rmb 1
ProbeCC rmb 1
HelperEnd equ *
        ifgt HelperEnd-$5600
        error "Diagnostic overlaps results"
        endc
        end $5000
