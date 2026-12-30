* Record the exact successful absolute mount request for each SD slot.
* Slot buffers at bank-00 $1C80/$1D80, count of group rows at $1E80.
TrackMount ldy #$3c80
        bita #1
        beq TrackSlot
        leay $100,y
TrackSlot clr ,y
        jsr Issue
        tst >RESULT
        bne TrackReturn
        ldx #CMD+2
TrackCopy lda ,x+
        sta ,y+
        bne TrackCopy
TrackReturn rts
        ifgt *-$3350
        error "Mount tracking overlaps presentation router"
        endc
