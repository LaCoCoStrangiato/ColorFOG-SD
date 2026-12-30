* First gate only: restored alias probe and task-register readback experiment.
* Enter from normal task-0 BASIC after accepted Step 3 startup, no pending FDC.
* No allocation, service installation, GUI state or permanent sentinel.
        org $6000
Start   pshs cc,d,dp,x,y,u
        orcc #$50
        clr >$6e00
        tst >$0982
        lbne Busy
        ldd >$00e3
        lbne Busy
        lda >$ffa1
        anda #$3f
        sta OldMap
        ldx #Saved
        clrb
Save    stb >$ffa1
        ldu >$3f20
        stu ,x++
        incb
        cmpb #64
        bne Save
        clrb
Write   stb >$ffa1
        lda #$a5
        std >$3f20
        incb
        cmpb #64
        bne Write
        clrb
Check   stb >$ffa1
        lda #$a5
        cmpd >$3f20
        beq Good
        inc >$6e00
Good    incb
        cmpb #64
        bne Check
        ldx #Saved
        clrb
Restore stb >$ffa1
        ldu ,x++
        stu >$3f20
        incb
        cmpb #64
        bne Restore
        lda OldMap
        sta >$ffa1
* Save all task-1 mappings; make the two tasks identical for a bounded switch.
        ldx #$ffa8
        ldy #TaskSave
        ldb #8
SaveT   lda ,x+
        anda #$3f
        sta ,y+
        decb
        bne SaveT
        ldx #$ffa0
        ldy #$ffa8
        ldb #8
CopyT   lda ,x+
        anda #$3f
        sta ,y+
        decb
        bne CopyT
        lda >$ff91
        sta >$6e01
        lda #1
        sta >$ff91
        lda >$ff91
        sta >$6e02
        clr >$ff91
        lda >$ff91
        sta >$6e03
        ldx #TaskSave
        ldy #$ffa8
        ldb #8
PutT    lda ,x+
        sta ,y+
        decb
        bne PutT
        lda #$a7
        sta >$6e04
        puls cc,d,dp,x,y,u,pc
Busy    lda #$e1
        sta >$6e00
        puls cc,d,dp,x,y,u,pc
OldMap  rmb 1
TaskSave rmb 8
Saved   rmb 128
AuditEnd equ *
        ifgt AuditEnd-$6e00
        error "Ownership probe overlaps results"
        endc
        end Start
