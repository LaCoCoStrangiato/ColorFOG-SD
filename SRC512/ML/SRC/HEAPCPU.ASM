        org 0
        bra Probe
Check   pshs d
        pshs b
        cmpa ,s+
        beq CpuPass
        ldd Differences,pcr
        addd #1
        std Differences,pcr
CpuPass puls d,pc
Probe   pshs cc,d,dp,x,y,u
        ldx #$ffa0
        leay Maps,pcr
        ldb #16
SaveMaps lda ,x+
        sta ,y+
        decb
        bne SaveMaps
        lda >$ff7f
        sta MpiSave,pcr
        sts BeforeS,pcr
        lda #$23
        tfr a,dp
        ldx #$4567
        ldy #$89ab
        ldu #$cdef
        lda ProbeCC,pcr
        pshs a
        ldd #$1234
        puls cc
        pshs cc,d,dp,x,y,u
        leax ,s
        leay Before,pcr
        ldb #10
CopyBefore lda ,x+
        sta ,y+
        decb
        bne CopyBefore
        puls cc,d,dp,x,y,u
        jsr $7f06
        pshs cc,d,dp,x,y,u
        leax ,s
        leay After,pcr
        ldb #10
CopyAfter lda ,x+
        sta ,y+
        decb
        bne CopyAfter
        puls cc,d,dp,x,y,u
        leax Before,pcr
        leay After,pcr
ProbeBytes lda ,x+
        ldb ,y+
        jsr Check,pcr
        leau Before+10,pcr
        pshs u
        cmpx ,s++
        bne ProbeBytes
        cmps BeforeS,pcr
        beq StackOK
        lda #1
        bra StackRecord
StackOK clra
StackRecord ldb #0
        jsr Check,pcr
        ldx #$ffa0
        leay Maps,pcr
MapCompare lda ,x+
        ldb ,y+
        jsr Check,pcr
        leau Maps+16,pcr
        pshs u
        cmpy ,s++
        bne MapCompare
        lda >$ff7f
        ldb MpiSave,pcr
        jsr Check,pcr
        puls cc,d,dp,x,y,u,pc
BeforeS rmb 2
Before rmb 10
After rmb 10
Maps rmb 16
MpiSave rmb 1
ProbeCC fcb $80
Differences zmb 2
ProbeEnd equ *
        end Probe
