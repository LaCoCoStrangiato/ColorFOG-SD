* Step 3 candidate: fixed read-only directory windows; no GUI.
* Runtime $2B00, staging $7000. Native transport is reused at $2600.
RESULT  equ $7fe0
OP      equ $7fe7
INDEX   equ $7fec
BRIDGE  equ $02c0
RSTAT   equ $7fed
PATH    equ $3400
WORK    equ $3500
BUF     equ $3600
CMD     equ $3700
MAXPATH equ 249
CURSOR  equ $3b00
VALID   equ $3b01
COUNT   equ $3b02
EOF     equ $3b03
RAW     equ $3b04
LAST    equ $3b05
CMDLEN  equ $3b06
CHANGED equ $3b07
BASELEN equ $3b08
EXTLEN  equ $3b09
DOT     equ $3b0a
LISTACTIVE equ $3b0b
RECOVER equ $3b0c
BUDGET  equ $3b0d
PAGES   equ $3b10
REMAIN  equ $3b14
        org $2b00
HostId  fcc "HST1"
        fcb 1,3
        fdb $2b10,$3400,$3b80
        zmb 4
HostEntry clr >RESULT
        clr >RSTAT
        lda >OP
        cmpa #15
        lbeq WindowInfo
        cmpa #14
        lbeq PathChunk
        cmpa #10
        lbeq EntryChunk
        jsr PrepareChanged
        cmpa #8
        beq Start
        cmpa #9
        lbeq NextHost
        cmpa #11
        beq Child
        cmpa #12
        beq Parent
        cmpa #13
        beq Root
        jmp PresentRouter
        zmb 4
Start   jsr StartCurrent
        bra Finish
Child   jsr GoChild
        bra Finish
Parent  jsr GoParent
        bra Finish
Root    jsr GoRoot
Finish  lda >RESULT
        sta >LAST
        lda >RSTAT
        sta >RAW
        lda >CHANGED
        sta >$7fef
        rts
* Only these two compile-time call sites can send host controller requests.
Issue   ldx #0
        jsr $2600
        stb >RSTAT
        bcc Issued
        lda #1
        sta >RESULT
Issued  rts
NextHost lbra Window
* Export one whole raw record; not a formatted GUI/native import record.
EntryChunk jsr WindowRecord
        tst >RESULT
        bne QueryReturn
        tfr u,x
        ldy #BRIDGE
        ldb #16
EntryCopy lda ,x+
        sta ,y+
        decb
        bne EntryCopy
        rts
* OP 14: 16-byte zero-padded path chunks, length in $7FE8.
PathChunk jsr CopyPath
        tst >RESULT
        bne QueryReturn
        jsr Validate
        tst >RESULT
        bne QueryReturn
        tfr x,d
        subd #WORK
        stb >$7fe8
        lda >INDEX
        cmpa #16
        lbhs BadIndex
        jsr ClearBridge
        ldb >INDEX
        aslb
        aslb
        aslb
        aslb
        cmpb >$7fe8
        bhs QueryReturn
        clra
        addd #WORK
        tfr d,x
        ldy #BRIDGE
        ldb #16
PathCopy lda ,x+
        beq QueryReturn
        sta ,y+
        decb
        bne PathCopy
QueryReturn rts
ClearBridge ldx #BRIDGE
        ldb #16
BridgeClear clr ,x+
        decb
        bne BridgeClear
        rts
        include "NAVPATH.ASM"
WindowCodeStart equ *
        include "../WINDOW.ASM"
        include "TRACK.ASM"
        include "ROUTER.ASM"
        org $3380
        include "MOUNT.ASM"
HostCodeEnd equ *
        ifndef SIZEONLY
        ifgt HostCodeEnd-$3400
        error "Host code exceeds approved immutable reservation"
        endc
        zmb $3400-*
        endc
HostEnd equ *
        end HostEntry
