* HGP1.1: CPU/rejections only; NMI remains frozen first-gate evidence.
        org $6000
Start   pshs cc,d,dp,x,y,u
        ldx #$6f00
Zero    clr ,x+
        cmpx #$6f80
        bne Zero
        ldx #$7f06
        stx Target
        lda #16
        sta >$7fe7
        clr >$7fe8
        clra
        jsr Expect
        ldd >$02c0
        subd #$4847
        jsr WordZero
        ldd >$02c2
        subd #$5031
        jsr WordZero
        ldd >$02c4
        subd #$0101
        jsr WordZero
        lda #1
        sta >$7fe8
        clra
        jsr Expect
        lda #2
        sta >$7fe8
        lda #$e4
        jsr Expect
        lda #3
        sta >$7fe8
        lda #$e4
        jsr Expect
        clr >$7fe8
        lda #7
        sta >$7ff3
        lda #$e3
        jsr Expect
        lda #15
        sta >$7fe7
        clra
        jsr Expect
        lda >$7fec
        cmpa #3
        jsr FlagZero
        lda #16
        sta >$7fe7
        clr >$7fe8
        lda #15
        sta >$7ff3
        lda #1
        sta >$7ff2
        lda #$e3
        jsr Expect
        lda #2
        sta >$7ff2
        jsr FlipHelper
        lda #$e3
        jsr Expect
        jsr FlipHelper
        jsr FlipAdapter
        lda #$e3
        jsr Expect
        jsr FlipAdapter
        inc >$7fee
        lda #$e2
        jsr Expect
        clr >$7fee
        inc >$0982
        lda #$e1
        jsr Expect
        clr >$0982
        inc >$00e3
        lda #$e1
        jsr Expect
        clr >$00e3
        sts HighS
        lds #$5f00
        lda #$e0
        jsr Expect
        lds HighS
        lds #$3f00
        lda #$e0
        jsr Expect
        lds HighS
* Both tasks temporarily identical. Test task1 native and task1 already00.
        jsr SaveTask
        lda #1
        sta >$ff91
        lda #$e3
        jsr Expect
        lda #0
        sta >$ffa9
        lda #$e3
        jsr Expect
        clr >$ff91
        jsr PutTask
        lda #17
        sta >$7fe7
Unsupported lda #$e4
        jsr Expect
        inc >$7fe7
        bne Unsupported
        lda #16
        sta >$7fe7
        clra
        jsr Expect
        lda #$a7
        sta >$6f7f
        puls cc,d,dp,x,y,u,pc
Expect  sta Wanted
        lda >$7fe8
        sta WantedCmd
        lda #$80
        sta ProbeCC
        jsr Probe
        jsr Result
        lda WantedCmd
        sta >$7fe8
        lda #$50
        sta ProbeCC
        jsr Probe
Result  ldd >$6f12
        addd #1
        std >$6f12
        lda >$7fe0
        cmpa Wanted
        beq Pass
        inc >$6f10
        tst >$6f11
        bne Pass
        lda >$6f13
        sta >$6f11
Pass    rts
WordZero cmpd #0
FlagZero beq Pass
        inc >$6f10
        rts
FlipHelper pshs cc,d
        orcc #$50
        lda >$ffa2
        pshs a
        lda #1
        sta >$ffa2
        lda >$4011
        eora #1
        sta >$4011
        puls a
        sta >$ffa2
        puls cc,d,pc
FlipAdapter pshs cc,d
        orcc #$50
        lda >$ffa1
        pshs a
        clr >$ffa1
        lda >$3b91
        eora #1
        sta >$3b91
        puls a
        sta >$ffa1
        puls cc,d,pc
SaveTask pshs cc,d,x,y,u
        orcc #$50
        ldx #$ffa8
        ldy #TaskSave
        ldu #$ffa0
        ldb #8
SaveT   lda ,x
        anda #$3f
        sta ,y+
        lda ,u+
        anda #$3f
        sta ,x+
        decb
        bne SaveT
* Leave interrupts masked until task0 is restored.
        puls cc,d,x,y,u,pc
PutTask pshs cc,d,x,y
        orcc #$50
        ldx #TaskSave
        ldy #$ffa8
        ldb #8
PutT    lda ,x+
        sta ,y+
        decb
        bne PutT
        puls cc,d,x,y,pc
Wanted  rmb 1
WantedCmd rmb 1
TaskSave rmb 8
HighS   rmb 2
TestEnd equ *
        ifgt TestEnd-$6800
        error "Diagnostic overlaps CPU probe"
        endc
        include "CPUPROBE.ASM"
        end Start
