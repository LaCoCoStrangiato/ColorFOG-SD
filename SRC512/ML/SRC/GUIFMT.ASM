* Display projection only. Controller records/identities remain core-owned.
* BRIDGE input -> single NAMEBUF scratch; trailing spaces only are trimmed.
Name83  ldx #BRIDGE+7
        ldb #8
TrimBase lda ,x
        cmpa #32
        bne BaseFound
        leax -1,x
        decb
        bne TrimBase
        jmp BindBad
BaseFound stb >NAMELEN
        ldx #BRIDGE
        ldy #NAMEBUF
CopyBase lda ,x+
        sta ,y+
        decb
        bne CopyBase
        ldx #BRIDGE+10
        ldb #3
TrimExt lda ,x
        cmpa #32
        bne ExtFound
        leax -1,x
        decb
        bne TrimExt
        andcc #$fe
        rts
ExtFound lda #'.
        sta ,y+
        inc >NAMELEN
        ldx #BRIDGE+8
CopyExt lda ,x+
        sta ,y+
        inc >NAMELEN
        decb
        bne CopyExt
        andcc #$fe
        rts
* DST..LIMIT is an already validated heap output span. Never grow a string.
BlankText ldy >DST
        lda #32
BlankOne sta ,y+
        cmpy >LIMIT
        blo BlankOne
        ldy >DST
        rts
PutChar cmpy >LIMIT
        bhs TextFull
        sta ,y+
TextFull rts
PutZ    lda ,x+
        beq TextFull
        jsr PutChar
        bra PutZ
* Name83 emits at most12 bytes into a visible grid label.
PutName ldx #NAMEBUF
        ldb >NAMELEN
NameCopy lda ,x+
        sta ,y+
        decb
        bne NameCopy
        rts
* NUM U32 -> decimal, at most10 digits; no signed BASIC conversion.
Decimal pshs x,u
        clr >NDIGITS
DigitLoop clrb
        lda #32
Divide10 asl >NUM+3
        rol >NUM+2
        rol >NUM+1
        rol >NUM
        rolb
        cmpb #10
        blo DigitBit
        subb #10
        inc >NUM+3
DigitBit deca
        bne Divide10
        ldu #DIGITS
        lda >NDIGITS
        addb #'0
        stb a,u
        inc >NDIGITS
        ldd >NUM
        bne DigitLoop
        ldd >NUM+2
        bne DigitLoop
        ldb >NDIGITS
DecimalOut decb
        lda b,u
        jsr PutChar
        tstb
        bne DecimalOut
        puls x,u,pc
TotalText ldx #TOTAL
        pshs y
        ldy #NUM
        jsr Copy4
        puls y
        jmp Decimal
* OP14 validates the whole path and leaves its length and a copy in WORK.
* Only Paint needs the browser path. Mount labels are independent of FLAGS.
PathText clr >INDEX
        lda #14
        sta >OP
        jsr $3b93
        tst >STATUS
        lbne BindBad
        ldb >COMMAND
        cmpb #249
        lbhi BindBad
        ldx #$3500
        ldy >INFOADDRS
        lda #38
        bra PathTail
* Subcommand 3: slot in DRIVE, destination N$ owns a 25-byte disk label.
* An empty mount record leaves that label in place.
MountedText jsr CheckBasic
        lbcs NoWork
        ldx #PTRS
        stx >PTRNEXT
        ldd #$4e80
        jsr FindVar
        lbcs NoWork
        lda #25
        jsr StringPtr
        lbcs NoWork
        ldb >DRIVE
        ldx #$3c80
        cmpb #1
        lbhi BindBad
        blo MountLength
        leax $100,x
MountLength leau ,x
        clrb
MountByte tst ,u+
        beq PathTail
        incb
        cmpb #253
        blo MountByte
* X=source, B=length, A=width (25 or 38), Y=validated destination.
* Clip from the left and leave the unused part of the display field blank.
PathTail tstb
        beq TailDone
        sty >DST
        pshs a,b
        leay a,y
        sty >LIMIT
        jsr BlankText
        ldb 1,s
        cmpb ,s
        bls TailCopy
        subb ,s
        abx
        ldb ,s
TailCopy leas 2,s
TailByte lda ,x+
        sta ,y+
        decb
        bne TailByte
TailDone rts
* Export one record. Errors are never substituted with fabricated labels.
ReadRecord lda #10
        sta >OP
        jsr $3b93
        tst >STATUS
        lbne BindBad
        rts
Paint   lda >FLAGS
        bita #1
        lbeq BadCommand
        jsr Info
        tst >STATUS
        lbne NoWork
        lda >FLAGS
        bita #8
        lbeq PaintSelection
        jsr BindOutputs
        lbcs NoWork
* TC is the default for SD files. Directories share the .FOG palette slot.
        ldd #$5443
        jsr FindVar
        lbcs NoWork
        jsr Unpack
        lbcs NoWork
        lda >NUM+3
        cmpa #15
        lbhi BindBad
        sta >FTYPE
        clr >CELL
CellLoop ldb >CELL
        aslb
        ldx #PTRS
        ldy b,x
        sty >DST
        leay 12,y
        sty >LIMIT
        jsr BlankText
        ldb >CELL
        incb
        lda #5
        mul
        addd >FABASE
        std >FADST
        clr >ATTR
        lda >IFLAGS
        bita #4
        beq BlankFA
        lda >CELL
        cmpa >ICOUNT
        bhs BlankFA
        sta >INDEX
        jsr ReadRecord
        tst >STATUS
        lbne NoWork
        lda >BRIDGE+11
        sta >ATTR
        jsr Name83
        lbcs NoWork
        ldy >DST
        jsr PutName
BlankFA ldy >FADST
        ldb >FTYPE
        lda >ATTR
        bita #$10
        beq CellColor
        ldb #4
CellColor jsr Pack8
        ldy >FADST
        leay 125,y
        ldb >ATTR
        jsr Pack8
        ldy >FADST
        leay 250,y
        clrb
        jsr Pack8
        inc >CELL
        lda >CELL
        cmpa #24
        blo CellLoop
        bra ClampSelection
PaintSelection jsr BindHeader
        lbcs NoWork
ClampSelection
* Clamp the displayed selection to the ACTUAL published window. Desired
* selection remains separate while a different window is pending.
        ldx #SHOWN
        jsr Zero4
        lda >IFLAGS
        bita #4
        beq NoShown
        tst >ICOUNT
        beq NoShown
        ldx #SEL
        ldy #SHOWN
        jsr Copy4
        ldx #SHOWN
        ldy #ISTART
        jsr Cmp4
        bhi CheckShownEnd
        ldx #ISTART
        ldy #SHOWN
        jsr Copy4
        ldd >SHOWN+2
        addd #1
        std >SHOWN+2
        ldd >SHOWN
        adcb #0
        adca #0
        std >SHOWN
CheckShownEnd ldd >SHOWN+2
        subd >ISTART+2
        std >TMP32+2
        ldd >SHOWN
        sbcb >ISTART+1
        sbca >ISTART
        std >TMP32
        bne ClampEnd
        ldd >TMP32+2
        tsta
        bne ClampEnd
        cmpb >ICOUNT
        bls NoShown
ClampEnd ldb >ICOUNT
        clra
        addd >ISTART+2
        std >SHOWN+2
        ldd >ISTART
        adcb #0
        adca #0
        std >SHOWN
NoShown jsr PublishNums
        jsr PathText
        tst >STATUS
        lbne NoWork
        jsr SelectedText
        tst >STATUS
        lbne NoWork
* Generation changes become displayed identities only after complete output.
        ldx #IGEN
        ldy #DGEN
        jsr Copy4
        ldx #ISTART
        ldy #DSTART
        jsr Copy4
        lda >FLAGS
        anda #$13
        sta >FLAGS
        rts
PublishNums ldy >NUMADDRS
        lda >IFLAGS
        bita #2
        beq UnknownCount
        ldx #TOTAL
        jsr Pack4
        bra CountPacked
UnknownCount clrb
        jsr Pack8
CountPacked ldx #SHOWN
        ldy >NUMADDRS+2
        jsr Pack4
        ldx #ISTART
        ldy >NUMADDRS+4
        jsr Pack4
        jsr Thumb
        ldd >SHOWN
        bne HaveShown
        ldd >SHOWN+2
        beq DivideShown
HaveShown ldd >SHOWN+2
        subd >ISTART+2
        subd #1
DivideShown jsr DivideRow
        stb >COL
Coords  ldb >COL
        lda #104
        mul
        addd #6
        ldy >NUMADDRS+6
        jsr Pack16
        ldb >ROW
        lda #16
        mul
        addd #62
        ldy >NUMADDRS+8
        jmp Pack16
SelectedText lda >FLAGS
        anda #$ef
        sta >FLAGS
        ldd >SHOWN
        bne HaveSelected
        ldd >SHOWN+2
        beq Footer
HaveSelected ldd >SHOWN+2
        subd >ISTART+2
        subd #1
        stb >INDEX
        jsr ReadRecord
        tst >STATUS
        lbne NoWork
* SD INFO reads this displayed entry at physical $3290 after the module load.
        ldx #BRIDGE
        ldy #REC
        ldb #16
SaveRec lda ,x+
        sta ,y+
        decb
        bne SaveRec
        lda >REC+11
        bita #$10
        bne Footer
        lda >FLAGS
        ora #16
        sta >FLAGS
Footer  ldy >INFOADDRS+2
        sty >DST
        leay 38,y
        sty >LIMIT
        jsr BlankText
        tst >ERR
        bne ErrorFooter
        lda >IFLAGS
        bita #8
        bne PendingFooter
        bita #2
        beq NeedsRefresh
        ldx #SDText
        jsr PutZ
        lda >FLAGS
        bita #16
        beq DirectoryFooter
        ldx #REC+12
        pshs y
        ldy #NUM
        jsr Copy4
        puls y
        jsr Decimal
        ldx #BytesText
        jsr PutZ
        bra CountFooter
DirectoryFooter ldd >SHOWN
        bne DirHasItem
        ldd >SHOWN+2
        beq CountFooter
DirHasItem ldx #DirText
        jsr PutZ
CountFooter jsr TotalText
        ldx #EntriesText
        jmp PutZ
PendingFooter ldx #CountingText
        bita #2
        beq PendingWord
        ldx #SeekingText
PendingWord jmp PutZ
NeedsRefresh ldx #RestartText
        jmp PutZ
ErrorFooter lda >ERR
        cmpa #$fd
        beq CancelFooter
        cmpa #$fe
        beq BrowseFooter
        ldx #StatusText
        jsr PutZ
        lda >ERR
        jsr HexByte
        ldx #RawText
        jsr PutZ
        lda >RAWERR
        jmp HexByte
CancelFooter ldx #CancelledText
        jmp PutZ
BrowseFooter ldx #BrowsingText
        jmp PutZ
HexByte pshs a
        lsra
        lsra
        lsra
        lsra
        jsr HexDigit
        puls a
        anda #15
HexDigit adda #'0
        cmpa #'9
        bls HexPut
        adda #7
HexPut  jmp PutChar
BytesText fcc " bytes; "
        fcb 0
DirText fcc "Directory; "
        fcb 0
EntriesText fcc " items"
        fcb 0
SDText  fcc "SD "
        fcb 0
CountingText fcc "Reading SD directory... "
        fcb 0
SeekingText fcc "Reading SD window..."
        fcb 0
RestartText fcc "Count unknown; 8 restarts at root"
        fcb 0
StatusText fcc "SD status "
        fcb 0
RawText fcc "; raw "
        fcb 0
CancelledText fcc "Cancelled"
        fcb 0
BrowsingText fcc "Host files are browsing only"
        fcb 0
