        org $6800
Check   pshs d,x
        pshs b
        cmpa ,s+
        beq CpuPass
        sta >$6f21
        stb >$6f22
        ldd >$6f02
        std >$6f23
        ldd >$6f12
        std >$6f25
        ldx >$6f00
        leax 1,x
        stx >$6f00
CpuPass    ldx >$6f02
        leax 1,x
        stx >$6f02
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
ProbeEnd equ *
