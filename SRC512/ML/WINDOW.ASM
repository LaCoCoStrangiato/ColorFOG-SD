* Stage C Step 3 candidate. Fixed $3400 ceiling still applies.
* OP9 INDEX=0 request (packet target, bridge generation),
* INDEX=1 continue, INDEX=2 cancel. OP10/11 use published slots.
* INDEX=3 exports request/progress without changing work.
* No new gateway operations. Native operations and transport are unchanged.
* Descriptor layout: start[4], count[1], valid[1]. Physical buffers fixed.
WA      equ $3800
WB      equ $3980
DESC    equ $3b18
PUB     equ $3b24
BUILD   equ $3b25
STATE   equ $3b26         1=count; 2=seek; 0=idle
KNOWN   equ $3b27
TOTAL   equ $3b28
POS     equ $3b2c         next visible record ordinal
TARGET  equ $3b30
GEN     equ $3b34
SLOT    equ $3b38         consumed raw slots in BUF
FILLED  equ $3b39
SRC     equ $3b3a         record pointer, transient
DEST    equ $3b3c         candidate next write pointer
DOTEND  equ $3b3e         transient
METAEND equ $3b40

* Helpers accept pointers, so all counters stay in banked storage.
Copy32  ldd ,x
        std ,y
        ldd 2,x
        std 2,y
        rts
Cmp32   ldd ,x
        cmpd ,y
        bne CmpDone
        ldd 2,x
        cmpd 2,y
CmpDone rts
* Increment the scan position or generation, carrying into the high word.
Inc32   ldd 2,x
        addd #1
        std 2,x
        bcc IncDone
        ldd ,x
        addd #1
        std ,x
IncDone rts
GenCheck ldx #GEN
        ldy #BRIDGE
        bsr Cmp32
        beq GenOK
        lda #$2b
        sta >RESULT
GenOK   rts
AdvanceGen ldx #GEN
        bra Inc32
* Descriptor and physical record base corresponding to A=0/1.
Descriptor ldb #6
        mul
        addd #DESC
        tfr d,y
        rts
BufferBase tsta
        bne BufferB
        ldu #WA
        rts
BufferB ldu #WB
        rts
Published lda >PUB
        bsr Descriptor
        lda >PUB
        bra BufferBase
Candidate lda >BUILD
        bsr Descriptor
        lda >BUILD
        bra BufferBase

* Called only after L: succeeds and PATH commits. The generation remains
* outside the cleared metadata. New-location old windows are invalidated.
        include "CACHEWIN.ASM"
* Exact dot filtering: directory bit and all eleven padded name bytes.
* Dot-prefixed ordinary names or dot bytes with an extension stay visible.
IsDot   lda 11,u
        bita #$10
        beq NotDot
        lda ,u
        cmpa #'.
        bne NotDot
        leax 1,u
        lda ,x
        cmpa #'.
        bne DotPad
        leax 1,x
DotPad  leay 11,u
DotByte lda ,x+
        cmpa #' 
        bne NotDot
        pshs x
        cmpy ,s++
        bne DotByte
        orcc #1
        rts
NotDot  andcc #$fe
        rts

RequestInfo jsr ClearBridge
        ldx #TARGET
        ldy #BRIDGE
        jsr Copy32
        ldx #POS
        ldy #BRIDGE+4
        jsr Copy32
        lda >STATE
        ldb >FILLED
        std >BRIDGE+8
        lda >SLOT
        sta >BRIDGE+10
        rts
* INFO revision 3: flags, public count, last statuses, exact total,
* published start, generation. OP9/INDEX=3 returns request/progress.
WindowInfo jsr ClearBridge
        lda >LISTACTIVE
        tst >KNOWN
        beq InfoNoKnown
        ora #2
InfoNoKnown tst >STATE
        beq InfoNoWork
        ora #8
InfoNoWork tst >CURSOR
        beq InfoNoCursor
        ora #$20
InfoNoCursor pshs a
        jsr Published
        tst 5,y
        beq InfoNoWindow
        lda ,s
        ora #4
        sta ,s
        lda 4,y
        sta >BRIDGE+1
        ldd 2,y
        addb 4,y
        adca #0
        std >REMAIN+2
        ldd ,y
        adcb #0
        adca #0
        std >REMAIN
        pshs y
        ldx #REMAIN
        ldy #TOTAL
        jsr Cmp32
        puls y
        bne InfoNotEnd
        tst >KNOWN
        beq InfoNotEnd
        lda ,s
        ora #$10
        sta ,s
InfoNotEnd
        tfr y,x
        ldy #BRIDGE+8
        jsr Copy32
InfoNoWindow puls a
        sta >BRIDGE
        lda >LAST
        ldb >RAW
        std >BRIDGE+2
        ldx #TOTAL
        ldy #BRIDGE+4
        jsr Copy32
        ldx #GEN
        ldy #BRIDGE+12
        jsr Copy32
        ldd #$4853
        std >$7fe8
        ldd #$5431
        std >$7fea
        lda #3
        sta >INDEX
        lda >RAW
        sta >RSTAT
        lda >CHANGED
        sta >$7fef
        rts
WindowCodeEnd equ *
