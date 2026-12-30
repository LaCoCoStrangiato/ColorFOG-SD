* HGP1 /1.1 browser backend. BASIC retains all drawing and input polling.
* Only the versioned HGA1 composition/cursor vectors call the existing core.
STATUS  equ $7fe0
DRIVE   equ $7fe4
OP      equ $7fe7
COMMAND equ $7fe8
INDEX   equ $7fec
RAWSTAT equ $7fed
RESULTFLAGS equ $7fef
BRIDGE  equ $02c0
FLAGS   equ $5200
ERR     equ $5201
RAWERR  equ $5202
SAVEDCMD equ $5203
SEL     equ $5204
WANT    equ $5208
SHOWN   equ $520c
DSTART  equ $5210
DGEN    equ $5214
IGEN    equ $5218
TOTAL   equ $521c
ISTART  equ $5220
ICOUNT  equ $5224
IFLAGS  equ $5225
LASTSTART equ $5226
BINDMASK equ $522a
CELL    equ $522b
ROW     equ $522c
COL     equ $522d
FTYPE   equ $522e
TEMP    equ $522f
FBASE   equ $5230
FABASE  equ $5232
PTRNEXT equ $5234
INPUTPTR equ $5236
ARGWORD equ $5238
DELTA   equ $523a
KEYCODE equ $523b
PTRS    equ $5240
INFOADDRS equ $5270
NUMADDRS equ $5276
NUM     equ $5284
MATH    equ $5288
REC     equ $5290
DST     equ $52a0
LIMIT   equ $52a2
DIGITS  equ $52a4
EXP     equ $52ae
NDIGITS equ $52af
TMP32   equ $52b0
OLDSEL  equ $52b4
NAMEBUF equ $52b8
NAMELEN equ $52c4
MODEOLD equ $52c5
FADST   equ $52d0
ATTR    equ $52d2
MINSTACK equ $52f0
        include "MEDIAIMPORT.INC"
        org $4000
        fcc "HGP1"
        fcb 1,1
        fdb $1200,$0100,$4010,$5200
        zmb 2
Entry   clr >STATUS
        lda >COMMAND
        sta >SAVEDCMD
* Invalidate every ephemeral destination at each entry, including queries.
        ldx #PTRS
        ldb #68
ClrPtrs clr ,x+
        decb
        bne ClrPtrs
        ifdef ENTRYSTACK
        ldd >MINSTACK
        beq FirstStack
        cmps >MINSTACK
        bhs StackNotLower
FirstStack sts >MINSTACK
StackNotLower
        endc
        ifdef WATERMARK
        jsr MarkStack
        endc
        lda >SAVEDCMD
        cmpa #15
        lbhi BadCommand
        asla
        ldx #Commands
        jsr [a,x]
Return  lda >FLAGS
        bita #1
        bne ReturnFlags
        clra
        sta >FLAGS
ReturnFlags
        sta >RESULTFLAGS
        rts
Commands fdb Query,Tick,Paint,MountedText,Refresh,Cancel,Leave
        fdb Resume,Event,Mouse,Suspend,Activate,Root,Parent,Mouse,GroupMedia
BadCommand lda #$e4
        sta >STATUS
        rts
* Composition is whitelisted by HGA1 and cannot recurse through the gateway.
Core    sta >OP
        jsr $3b93
        lda >STATUS
        beq CoreOK
        sta >ERR
        lda >RAWSTAT
        sta >RAWERR
CoreOK  clr >STATUS
        rts
Info    lda #15
        sta >OP
        jsr $3b93
        tst >STATUS
        lbne BindBad
        ldd >COMMAND
        cmpd #$4853
        lbne BindBad
        ldd >COMMAND+2
        cmpd #$5431
        lbne BindBad
        lda >INDEX
        cmpa #3
        lbne BindBad
        lda >BRIDGE
        sta >IFLAGS
        tst >ERR
        bne KeepError
        lda >BRIDGE+2
        sta >ERR
        lda >BRIDGE+3
        sta >RAWERR
KeepError
        lda >BRIDGE+1
        cmpa #24
        lbhi BindBad
        sta >ICOUNT
        ldx #BRIDGE+4
        ldy #TOTAL
        jsr Copy4
        ldx #BRIDGE+8
        ldy #ISTART
        jsr Copy4
        ldx #BRIDGE+12
        ldy #IGEN
        jsr Copy4
        lda >IFLAGS
        bita #4
        beq NoPublicBounds
        bita #2
        lbeq BindBad
        ldb >ICOUNT
        clra
        addd >ISTART+2
        std >TMP32+2
        ldd >ISTART
        adcb #0
        adca #0
        lbcs BindBad
        std >TMP32
        ldx #TMP32
        ldy #TOTAL
        jsr Cmp4
        lbhi BindBad
NoPublicBounds
        lda >FLAGS
        anda #$fd
        ldb >IFLAGS
        bitb #8
        beq NotPending
        ora #2
NotPending sta >FLAGS
        jsr LastPage
        ldx #IGEN
        ldy #DGEN
        jsr Cmp4
        lbne GridDirty
        rts
Query   lda >FLAGS
        bita #1
        beq QueryId
        jsr Resume
QueryId ldx #BRIDGE
        ldb #16
QueryClear clr ,x+
        decb
        bne QueryClear
        ldd #$4847
        std >BRIDGE
        ldd #$5031
        std >BRIDGE+2
        ldd #$0101
        std >BRIDGE+4
        rts
Suspend lda >FLAGS
        bita #1
        beq NoWork
        jmp $3b96
Resume  jsr Suspend
        lda >FLAGS
        bita #1
        beq NoWork
        ora #$6c
        sta >FLAGS
        jsr Info
        tst >STATUS
        bne NoWork
        ldx #IGEN
        ldy #DGEN
        jsr Cmp4
        beq NoWork
        ldx #ISTART
        ldy #WANT
        jsr Copy4
        ldx #ISTART
        ldy #SEL
        jsr Copy4
        lda #1
        jsr DeltaSel
        rts
NoWork  rts
Tick    lda >FLAGS
        bita #2
        beq NoWork
        lda #1
        sta >INDEX
        lda #9
        jsr Core
        jsr Info
        tst >ERR
        bne HeaderDirty
        ldx #IGEN
        ldy #DGEN
        jsr Cmp4
        beq NoWork
GridDirty lda >FLAGS
        ora #12
        sta >FLAGS
        rts
HeaderDirty lda >FLAGS
        ora #4
        sta >FLAGS
        rts
Root    jsr BindArrays
        lbcs NoWork
        ldd #$4653
        jsr FindVar
        lbcs NoWork
        ldy #NUM
        pshs x
        jsr ZeroNum
        puls y
        jsr PackNum
        lda >FLAGS
        bita #1
        bne RootActive
        lda #$6d
        sta >FLAGS
        jsr ResetHome
RootActive lda >SAVEDCMD
        inca
        bra Navigate
Refresh ldb >FLAGS
        bitb #1
        lbeq BadCommand
        lda #8
        bra Navigate
Parent  ldb >FLAGS
        bitb #1
        lbeq $2630
* Root parent is a true no-op, including helper messages/selection state.
        clr >INDEX
        lda #14
        sta >OP
        jsr $3b93
        tst >STATUS
        bne NoWork
        lda >COMMAND
        cmpa #1
        beq NoWork
        bsr Click
        lda #12
Navigate clr >ERR
        clr >RAWERR
        jsr Core
        tst >ERR
        bne NavInfo
        tst >RESULTFLAGS
        beq NavInfo
        jsr ResetHome
        jsr GridDirty
NavInfo jsr Info
        jmp HeaderDirty
Cancel  lda >FLAGS
        bita #1
        lbeq NoWork
        lda #2
        sta >INDEX
        lda #9
        jsr Core
        ldx #SHOWN
        ldy #SEL
        jsr Copy4
        ldx #DSTART
        ldy #WANT
        jsr Copy4
        lda #$fd
        sta >ERR
        jsr Info
        jmp HeaderDirty
Leave   lda >FLAGS
        bita #1
        beq LeaveDone
        jsr Cancel
LeaveDone
        clr >FLAGS
        clr >ERR
        rts
        include "GUIBIND.ASM"
        include "GUIMATH.ASM"
        include "GUIFMT.ASM"
        include "GUIFLOW.ASM"
MountSaved ldu #MountNames
MountSave pshs u
        ldd ,u
        jsr FindVar
        bcs MountSaveEnd
        pshs x
        ldu 2,s
        ldd 2,u
        jsr FindVar
        bcs MountSavePop
        tfr x,y
        puls x
        ldd ,x
        std ,y
        ldd 2,x
        std 2,y
        lda 4,x
        sta 4,y
        puls u
        leau 4,u
        cmpu #MountNames+12
        blo MountSave
        andcc #$fe
        rts
MountSavePop leas 2,s
MountSaveEnd puls u,pc
MountNames fdb $4458,$5458,$4459,$5459,$444e,$5400
        ifdef WATERMARK
        include "WATERMARK.ASM"
        endc
* T2$ holds the selected path and DRIVE the collection source drive.
* Return 0/1 for an enabled match or successful mount, $ff for an invalid
* or missing image, or $80 when the mount would displace the source.
GroupMedia jsr CheckBasic
        bcs GroupExit
GroupCheck jsr SortMediaPath
        bcs GroupBad
        ldb #1
        lda >$01de
        anda #3
        beq GroupOther
        decb
        deca
        beq GroupOther
        tst >DRIVE
        bne GroupOther
        incb
GroupOther eorb #1
        bsr GroupUsable
        beq GroupReady
        eorb #1
        bsr GroupUsable
        beq GroupReady
        cmpb >DRIVE
        beq GroupProtect
        pshs b
        tfr b,a
        ora #$e0
        clrb
        ldu #$3700
GroupMount jsr HostTrackMount
        puls b
        tst >STATUS
        beq GroupReady
GroupBad ldb #$ff
        bra GroupReady
GroupProtect ldb #$80
GroupReady stb >DRIVE
        clr >STATUS
GroupExit rts
GroupUsable ldx #$014a
        tst b,x
        bmi GroupExit
GroupMatch jmp AdapterMatch
HelperEnd equ *
        ifndef SIZEONLY
        ifgt HelperEnd-$5200
        error "GUI helper exceeds immutable envelope"
        endc
        zmb $5200-*
        endc
        end Entry
