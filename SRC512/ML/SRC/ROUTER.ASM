* Included in checked host code. Only OP16 reaches this dispatcher arm.
        org $3350
PresentRouter lda >$7ff3
        bita #8
        beq RouterBad
        ldx #$3b80
        clra
        clrb
RouterSum addb ,x+
        adca #0
        cmpx #$3c80
        bne RouterSum
        cmpd #ADSUM
        bne RouterBad
        jmp $3b90
RouterBad lda #$e3
        sta >$7fe0
        rts
* New OP16 queries must not clear even the core's transient changed flag.
PrepareChanged lda >$7fe7
        cmpa #16
        beq KeepChanged
        clr >$3b07
KeepChanged rts
RouterEnd equ *
        ifgt RouterEnd-$3380
        error "Checked router exceeds its reservation"
        endc
