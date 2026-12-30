        org $2000

* ============================================================
* SDCMAN - compact resident CoCo SDC services for Color FOG
*
* Entry points:
*   $791B   GetImage
*   $791E   GetCurDir
*   $7921   GetPath
*   $7924   ReadDir       (one DECB directory sector/page)
*
* Memory map:
*   $791B-$7D68  code (1102 bytes)
*   $7D69-$7E68  IOBUF    shared 256-byte SDC I/O/command/path buffer
*   $7E69-$7F68  PATHWK   256-byte reverse path workspace
*   $7F69         STATUS
*   $7F6A         COUNT    records returned by current ReadDir call (0-8)
*   $7F6B         ROOTFLAG
*   $7F6C         PATHLEN
*   $7F6D         DRIVESEL requested logical drive
*   $7F6E         DIRPAGE  DECB directory page 0-8
*   $7F6F         DONE     nonzero when directory end reached
*   $7F70-$7FEF  DIRBUF   eight 16-byte parsed directory records
*   $7FF0-$7FFA  IMAGEREC saved mounted-image 8.3 name
*   $7FFB-$7FFF  working variables
*
* This layout allows BASIC to use memory through $791A.
*
* Current CoCo SDC direct-image commands expose drive 0/1 in
* command bit 0.  BASIC may store the full FOG drive number in
* DRIVESEL; DriveCommand currently masks it to bit 0.  Future
* four-drive hardware support can be isolated there.
* ============================================================

* ============================================================
* SDC hardware
* ============================================================

CTRLATCH equ    $FF40
CMDREG   equ    $FF48
STATREG  equ    $FF48
PREG1    equ    $FF49
PREG2    equ    $FF4A
PREG3    equ    $FF4B

DATREGA  equ    PREG2
DATREGB  equ    PREG3

BUSY     equ    $01
READY    equ    $02
FAILED   equ    $80

CMDMODE  equ    $43
CMDEX    equ    $C0
CMDEXD   equ    $E0
CMDREAD  equ    $82

* ============================================================
* Fixed RAM layout
* ============================================================

IOBUF equ $2800
CMDBUF   equ    IOBUF
PATHBUF  equ    IOBUF
PATHWK equ $2900

STATUS equ $7fe0
COUNT equ $7fe1
ROOTFLAG equ $7fe2
PATHLEN equ $7fe3
DRIVESEL equ $7fe4
DIRPAGE equ $7fe5
DONE equ $7fe6

DIRBUF equ $2a00
IMAGEREC equ $2a80

PATHPTR equ $2a8b
ENTRIES equ $2a8d
NAMELEN equ $2a8e
DISPLAYLEN equ $2a8f

* ============================================================
* Jump table
* ============================================================

        jmp     GetImage        * $791B
        jmp     GetCurDir       * $791E
        jmp     GetPath         * $7921
        jmp     ReadDir         * $7924

* ============================================================
* DriveCommand
*
* Input:  A = base command whose bit 0 selects drive
* Output: A = command adjusted for current hardware
*
* For the present SDC, only drive bit 0 is defined.  Keeping
* this in one routine makes a future 4-drive SDC change local.
* ============================================================

DriveCommand
        pshs    b
        ldb     DRIVESEL
        andb    #1
        pshs    b
        ora     ,s+
        puls    b,pc

* ============================================================
* GetImage
*
* Get information for mounted image selected by DRIVESEL.
* Result: IOBUF contains returned 256-byte block.
* ============================================================

GetImage
        pshs    a,b,x,y,u

        clr     STATUS

        lda     #CMDEX
        jsr     DriveCommand
        ldb     #$49            * "I"
        ldx     #0
        ldu     #IOBUF

        jsr     CommSDC
        bcc     GI_OK

        lda     #1
        sta     STATUS
        bra     GI_Done

GI_OK
        clr     STATUS

GI_Done
        puls    a,b,x,y,u,pc

* ============================================================
* GetCurDir
*
* Get current SD-card directory leaf name.
* Current directory is global to the SD card, not per drive.
* ============================================================

GetCurDir
        pshs    a,b,x,y,u

        clr     STATUS
        clr     ROOTFLAG

        lda     #CMDEX
        ldb     #$43            * "C"
        ldx     #0
        ldu     #IOBUF

        jsr     CommSDC
        bcc     GC_OK

* Root returns failure status with bit 4 set.
        bitb    #$10
        beq     GC_Error

        lda     #1
        sta     ROOTFLAG
        clr     STATUS
        bra     GC_Done

GC_Error
        lda     #2
        sta     STATUS
        bra     GC_Done

GC_OK
        clr     ROOTFLAG
        clr     STATUS

GC_Done
        puls    a,b,x,y,u,pc

* ============================================================
* GetPath
*
* Construct absolute pathname of mounted image selected by
* DRIVESEL.  PATHBUF aliases IOBUF; PATHLEN gives its length.
* ============================================================

GetPath
        pshs    a,b,x,y,u

        clr     STATUS
        clr     PATHLEN
        clr     ROOTFLAG
        clr     PATHBUF

* Get mounted image record for selected drive.
        lda     #CMDEX
        jsr     DriveCommand
        ldb     #$49            * "I"
        ldx     #0
        ldu     #IOBUF

        jsr     CommSDC
        bcc     GP_SaveImage

        lda     #1
        sta     STATUS
        lbra    GP_Exit

* Save 8.3 name because IOBUF will be reused.
GP_SaveImage
        ldx     #IOBUF
        ldy     #IMAGEREC
        ldb     #11

GP_SaveLoop
        lda     ,x+
        sta     ,y+
        decb
        bne     GP_SaveLoop

* Initialize backwards path workspace.
        ldx     #PATHWK+$FF
        clr     ,x
        stx     PATHPTR

* Walk current directory toward root.
GP_Walk
        lda     #CMDEX
        ldb     #$43            * "C"
        ldx     #0
        ldu     #IOBUF

        jsr     CommSDC
        bcc     GP_GotDir

        bitb    #$10
        lbne    GP_AtRoot

        lda     #2
        sta     STATUS
        lbra    GP_Exit

GP_GotDir
        jsr     PrependDir
        bcc     GP_MoveUp

        lda     #4
        sta     STATUS
        lbra    GP_Exit

* Set current directory to ".." using shared IOBUF.
GP_MoveUp
        lda     #'D
        sta     CMDBUF
        lda     #':
        sta     CMDBUF+1
        lda     #'.
        sta     CMDBUF+2
        sta     CMDBUF+3
        clr     CMDBUF+4

        lda     #CMDEXD
        clrb
        ldx     #0
        ldu     #CMDBUF

        jsr     CommSDC
        bcc     GP_Walk

        lda     #2
        sta     STATUS
        lbra    GP_Exit

* Root reached. Restore original current directory.
GP_AtRoot
        ldx     #CMDBUF

        lda     #'D
        sta     ,x+
        lda     #':
        sta     ,x+

        ldy     PATHPTR
        lda     ,y
        bne     GP_RestoreCopy

* Original directory was root.
        lda     #'/
        sta     ,x+
        bra     GP_RestoreDone

GP_RestoreCopy
        lda     ,y+
        beq     GP_RestoreDone
        sta     ,x+
        bra     GP_RestoreCopy

GP_RestoreDone
        clr     ,x

        lda     #CMDEXD
        clrb
        ldx     #0
        ldu     #CMDBUF

        jsr     CommSDC
        bcc     GP_Build

        lda     #3
        sta     STATUS
        lbra    GP_Exit

* Build final path into IOBUF/PATHBUF.
GP_Build
        ldx     #PATHBUF
        ldy     PATHPTR

        lda     ,y
        bne     GP_CopyPath

* Root directory begins with one slash.
        lda     #'/
        sta     ,x+
        bra     GP_AddFile

GP_CopyPath
        lda     ,y+
        beq     GP_PathCopied
        sta     ,x+
        bra     GP_CopyPath

GP_PathCopied
        lda     #'/
        sta     ,x+

* Append mounted filename.
GP_AddFile
        ldy     #IMAGEREC
        ldb     #8

GP_NameLoop
        lda     ,y+
        cmpa    #' 
        beq     GP_NameSkip
        sta     ,x+

GP_NameSkip
        decb
        bne     GP_NameLoop

* Extension present?
        lda     IMAGEREC+8
        cmpa    #' 
        bne     GP_Extension
        lda     IMAGEREC+9
        cmpa    #' 
        bne     GP_Extension
        lda     IMAGEREC+10
        cmpa    #' 
        beq     GP_Finish

GP_Extension
        lda     #'.
        sta     ,x+

        ldy     #IMAGEREC+8
        ldb     #3

GP_ExtLoop
        lda     ,y+
        cmpa    #' 
        beq     GP_ExtSkip
        sta     ,x+

GP_ExtSkip
        decb
        bne     GP_ExtLoop

GP_Finish
        clr     ,x

        tfr     x,d
        subd    #PATHBUF
        stb     PATHLEN
        clr     STATUS

GP_Exit
        puls    a,b,x,y,u,pc

* ============================================================
* PrependDir
*
* IOBUF contains a FAT 8.3 directory entry.  PATHWK is built
* backwards. Carry is set if workspace is exhausted.
* ============================================================

PrependDir
        pshs    a,b,x,y,u

        ldu     PATHPTR

* Extension.
        ldx     #IOBUF+10
        ldb     #3

PD_ExtFind
        lda     ,x
        cmpa    #' 
        bne     PD_ExtCopy
        leax    -1,x
        decb
        bne     PD_ExtFind
        bra     PD_NameFind

PD_ExtCopy
        lda     ,x
        cmpa    #' 
        beq     PD_ExtNext
        cmpu    #PATHWK
        beq     PD_Error
        leau    -1,u
        sta     ,u

PD_ExtNext
        cmpx    #IOBUF+8
        beq     PD_ExtDot
        leax    -1,x
        bra     PD_ExtCopy

PD_ExtDot
        cmpu    #PATHWK
        beq     PD_Error
        leau    -1,u
        lda     #'.
        sta     ,u

* Filename.
PD_NameFind
        ldx     #IOBUF+7

PD_NameSeek
        lda     ,x
        cmpa    #' 
        bne     PD_NameCopy
        cmpx    #IOBUF
        beq     PD_Slash
        leax    -1,x
        bra     PD_NameSeek

PD_NameCopy
        lda     ,x
        cmpa    #' 
        beq     PD_NameNext
        cmpu    #PATHWK
        beq     PD_Error
        leau    -1,u
        sta     ,u

PD_NameNext
        cmpx    #IOBUF
        beq     PD_Slash
        leax    -1,x
        bra     PD_NameCopy

PD_Slash
        cmpu    #PATHWK
        beq     PD_Error
        leau    -1,u
        lda     #'/
        sta     ,u
        stu     PATHPTR
        andcc   #$FE
        puls    a,b,x,y,u,pc

PD_Error
        orcc    #$01
        puls    a,b,x,y,u,pc

* ============================================================
* ReadDir
*
* Read and parse one DECB directory sector.
*
* Input:
*   DRIVESEL = FOG drive number (present hardware uses bit 0)
*   DIRPAGE  = 0..8 corresponding to Track 17 sectors 3..11
*
* Output:
*   DIRBUF   = up to eight 16-byte parsed records
*   COUNT    = number of records returned (0..8)
*   DONE     = 1 when $FF end marker is seen or page 8 completes
*   STATUS   = 0 success, 1 read error, 5 invalid DIRPAGE
*
* Record format:
*   +0..11   trimmed NAME.EXT
*   +12      displayed filename length
*   +13      FOG display/color attribute
*   +14      DECB file type
*   +15      FOG ASCII/Binary attribute
* ============================================================

ReadDir
        pshs    a,b,x,y,u

        clr     STATUS
        clr     COUNT
        clr     DONE

        ldb     DIRPAGE
        cmpb    #9
        blo     RD_PageOK

        lda     #5
        sta     STATUS
        lda     #1
        sta     DONE
        lbra    RD_Exit

RD_PageOK
* LSN = $0134 + DIRPAGE (Track 17, sectors 3-11).
        clra
        addd    #$0134
        tfr     d,x

        lda     #CMDREAD
        jsr     DriveCommand
        clrb
        ldu     #IOBUF

        jsr     RouteReadDir
        bcc     RD_SectorOK

        lda     #1
        sta     STATUS
        lda     #1
        sta     DONE
        lbra    RD_Exit

RD_SectorOK
        ldy     #IOBUF
        lda     #8
        sta     ENTRIES

* Parse one 32-byte directory entry.
RD_EntryLoop
        lda     ,y
        cmpa    #$FF
        bne     RD_NotEnd

        lda     #1
        sta     DONE
        lbra    RD_Exit

RD_NotEnd
* X = DIRBUF + COUNT*16.
        ldb     COUNT
        clra
        aslb
        rola
        aslb
        rola
        aslb
        rola
        aslb
        rola
        addd    #DIRBUF
        tfr     d,x

* Clear 12-byte filename field.
        pshs    y
        leau    ,x
        ldb     #12

RD_ClearName
        clr     ,u+
        decb
        bne     RD_ClearName
        puls    y

* Find last non-space filename character.
        leau    7,y

RD_FindNameEnd
        pshs    y
        cmpu    ,s
        puls    y
        beq     RD_NameFound

        lda     ,u
        cmpa    #' 
        bne     RD_NameFound
        leau    -1,u
        bra     RD_FindNameEnd

RD_NameFound
* NAMELEN = U-Y+1.
        pshs    y
        tfr     u,d
        subd    ,s++
        incb
        stb     NAMELEN

* Copy filename. Deleted-file first byte $00 becomes '?'.
        pshs    y
        ldb     NAMELEN

RD_CopyName
        lda     ,y+
        cmpb    NAMELEN
        bne     RD_NormalChar
        tsta
        bne     RD_NormalChar
        lda     #'?

RD_NormalChar
        sta     ,x+
        decb
        bne     RD_CopyName
        puls    y

* Append ".EXT".
        lda     #'.
        sta     ,x+
        lda     8,y
        sta     ,x+
        lda     9,y
        sta     ,x+
        lda     10,y
        sta     ,x+

* Save displayed filename length.
        lda     NAMELEN
        adda    #4
        sta     DISPLAYLEN

* Recalculate beginning of record.
        ldb     COUNT
        clra
        aslb
        rola
        aslb
        rola
        aslb
        rola
        aslb
        rola
        addd    #DIRBUF
        tfr     d,x

        lda     DISPLAYLEN
        sta     12,x

* ============================================================
* FOG display/color classification
* ============================================================

        lda     ,y
        lbeq    RD_KilledColor

        lda     #15

* BAS / BIN
        ldb     8,y
        cmpb    #'B
        bne     RD_CheckF

        ldb     9,y
        cmpb    #'A
        bne     RD_CheckBIN
        ldb     10,y
        cmpb    #'S
        bne     RD_CheckBIN
        lda     #6
        bra     RD_StoreColor

RD_CheckBIN
        ldb     9,y
        cmpb    #'I
        bne     RD_CheckF
        ldb     10,y
        cmpb    #'N
        bne     RD_CheckF
        lda     #7
        bra     RD_StoreColor

* FOG / FNT
RD_CheckF
        ldb     8,y
        cmpb    #'F
        bne     RD_CheckP

        ldb     9,y
        cmpb    #'O
        beq     RD_CheckFOG
        cmpb    #'N
        beq     RD_CheckFNT
        bra     RD_CheckP

RD_CheckFOG
        ldb     10,y
        cmpb    #'G
        bne     RD_CheckP
        lda     #4
        bra     RD_StoreColor

RD_CheckFNT
        ldb     10,y
        cmpb    #'T
        bne     RD_CheckP
        lda     #3
        bra     RD_StoreColor

* PM3 / PM4
RD_CheckP
        ldb     8,y
        cmpb    #'P
        bne     RD_CheckM
        ldb     9,y
        cmpb    #'M
        bne     RD_CheckM
        ldb     10,y
        cmpb    #'3
        beq     RD_GraphicColor
        cmpb    #'4
        beq     RD_GraphicColor
        bra     RD_CheckM

* MAX
RD_CheckM
        ldb     8,y
        cmpb    #'M
        bne     RD_CheckOS
        ldb     9,y
        cmpb    #'A
        bne     RD_CheckOS
        ldb     10,y
        cmpb    #'X
        beq     RD_GraphicColor
        bra     RD_CheckOS

* OS*
RD_CheckOS
        ldb     8,y
        cmpb    #'O
        bne     RD_StoreColor
        ldb     9,y
        cmpb    #'S
        bne     RD_StoreColor
        lda     #5
        bra     RD_StoreColor

RD_GraphicColor
        lda     #5
        bra     RD_StoreColor

RD_KilledColor
        lda     #1

RD_StoreColor
        sta     13,x

* File type.
        lda     11,y
        anda    #7
        sta     14,x

* ASCII/Binary attribute: 4=ASCII, 5=Binary.
        lda     12,y
        anda    #1
        nega
        adda    #5
        sta     15,x

* Count record and advance to next raw directory entry.
        inc     COUNT
        leay    32,y
        dec     ENTRIES
        lbne    RD_EntryLoop

* A complete final directory sector also means done.
        lda     DIRPAGE
        cmpa    #8
        bne     RD_Exit
        lda     #1
        sta     DONE

RD_Exit
        puls    a,b,x,y,u,pc

* ============================================================
* CommSDC
*
* Entry:
*   A = command
*   B = first parameter
*   X = parameter word
*   U = 256-byte I/O buffer
*
* Exit:
*   Carry set on error
*   B = status
* ============================================================

CommSDC
        pshs    u,y,x,a,cc

        lsr     ,s

        ldy     #DATREGA

        lda     #CMDMODE
        sta     -10,y

        stb     -1,y
        stx     ,y

        bsr     waitForIt
        bcs     cmdExit

        lda     1,s
        sta     -2,y

        bita    #$20
        beq     rxBlock

* Send 256-byte block.
        bsr     waitForIt
        bcs     cmdExit

        leax    ,u
        ldd     #$2008

txChunk
        ldu     ,x
        stu     ,y
        ldu     2,x
        stu     ,y
        ldu     4,x
        stu     ,y
        ldu     6,x
        stu     ,y
        abx
        deca
        bne     txChunk

        lda     #5

waitCmplt
        bsr     waitForIt
        bitb    #BUSY
        beq     cmdExit
        deca
        bne     waitCmplt
        coma
        bra     cmdExit

* Receive 256-byte block.
rxBlock
        bsr     longWait
        bls     cmdExit

        leax    1,u
        beq     cmdExit
        leax    ,u

        ldd     #$2008

rxChunk
        ldu     ,y
        stu     ,x
        ldu     ,y
        stu     2,x
        ldu     ,y
        stu     4,x
        ldu     ,y
        stu     6,x
        abx
        deca
        bne     rxChunk

        clrb

cmdExit
        rol     ,s
        clr     -10,y
        puls    cc,a,x,y,u,pc

* Wait helpers.
longWait
        bsr     waitForIt
        bcc     waitRet

waitForIt
        ldx     #0

waitLp
        comb
        ldb     -2,y
        bmi     waitRet
        lsrb
        bcc     waitDone
        bitb    #READY/2
        bne     waitRdy
        bsr     waitRet
        ldb     #$81
        leax    -1,x
        beq     waitRet
        bra     waitLp

waitDone
        clrb

waitRdy
        rolb

waitRet
        rts

* Appended to the relocated, matched SDCMAN source; no browser UI.
* ReadDir/GetImage/GetCurDir/GetPath retain their existing implementations.
OP      equ $7fe7
RCMD    equ $7fe8
RPARAM  equ $7fe9
RX      equ $7fea
CHUNK   equ $7fec
RSTAT   equ $7fed
        org $2500
Dispatch clr STATUS
        lda OP
        beq DoRead
        cmpa #1
        beq DoFetch
        cmpa #2
        beq DoImage
        cmpa #3
        beq DoCwd
        cmpa #4
        beq DoPath
        cmpa #5
        lbeq Query
        cmpa #6
        lbeq GetChunk
        cmpa #7
        lbeq PutChunk
        ifdef TESTING
        cmpa #$7f
        lbeq NmiTest
        endc
Unsupported lda #$e4
        sta STATUS
        rts
DoRead  jmp ReadDir
DoImage jmp GetImage
DoCwd   jmp GetCurDir
DoPath  jmp GetPath
DoFetch ldb >$0236
        cmpb COUNT
        bhs BadRecord
        clra
        aslb
        rola
        aslb
        rola
        aslb
        rola
        aslb
        rola
        addd #DIRBUF
        tfr d,x
        ldb 12,x
        cmpb #12
        bhi BadRecord
* Preserve the original native importer's space padding and metadata.
        ldy #$02c0
        lda #32
        ldb #12
Blank   sta ,y+
        decb
        bne Blank
        ldd 12,x
        std ,y
        ldd 14,x
        std 2,y
        ldy #$02c0
        ldb 12,x
        beq FetchDone
Name    lda ,x+
        sta ,y+
        decb
        bne Name
FetchDone rts
BadRecord lda #$e5
        sta STATUS
        rts
GetChunk bsr ChunkAddr
        bcs BadRecord
        ldy #$02c0
        bra CopyChunk
PutChunk bsr ChunkAddr
        bcs BadRecord
        tfr x,y
        ldx #$02c0
CopyChunk ldb #16
Copy16  lda ,x+
        sta ,y+
        decb
        bne Copy16
        rts
ChunkAddr ldb CHUNK
        cmpb #16
        bhs ChunkBad
        clra
        aslb
        rola
        aslb
        rola
        aslb
        rola
        aslb
        rola
        addd #IOBUF
        tfr d,x
        andcc #$fe
        rts
ChunkBad orcc #1
        rts
* Reusable read-only command broker. Mount/change-directory/write stay disabled.
Query   lda RCMD
        cmpa #$c0
        lblo Unsupported
        cmpa #$c1
        lbhi Unsupported
        ldb RPARAM
        cmpb #'I
        beq Issue
        cmpb #'C
        beq Issue
        cmpb #'>
        beq Issue
        cmpb #'V
        lbne Unsupported
Issue   ldx RX
        ldu #IOBUF
        jsr CommSDC
        stb RSTAT
        bcc QueryOK
        lda #1
        sta STATUS
QueryOK ldx >$ff4a
        stx RX
        rts
        ifdef TESTING
NmiTest jsr FakeNmi
        rts
FakeNmi orcc #$80
        pshs cc,d,dp,x,y,u
        jmp >$0109
        endc
DispatchEnd equ *
        ifgt DispatchEnd-$27f0
        error "Service code exceeds checksummed region"
        endc
        org $27f0
        fcc "SDC1"
        zmb 12
        org $2800
        zmb 256                 IOBUF
        zmb 256                 PATHWK
        zmb 128                 DIRBUF
        zmb 11                  IMAGEREC
        zmb 5                   working variables
BankEnd equ *
* RI261025.1 - bounded ReadDir MPI ownership, SDCDOS 1.75 slot descriptor.
        org $2600
MpiComm pshs a,b
        lda >$ff7f
        pshs a
        anda #$f0
        ldb >$01c6
        andb #$0f
        pshs b
        ora ,s+
        sta >$ff7f
        ldd 1,s
        jsr CommSDC
        pshs cc,b
        lda 2,s
        sta >$ff7f
        puls cc,b
        leas 1,s
        puls a
        leas 1,s
        rts
WrapperEnd equ *

* ReadDir route correction. Other API calls are unchanged.
 org $2700
RouteReadDir pshs d,x
 ldx #$014a
 ldb DRIVESEL
 andb #3
 lda b,x
 bita #$80
 puls d,x
 bne PhysicalRead
 jmp MpiComm
* ST512025: negative descriptor means no physical controller detected.
* Do not let the SDC floppy-emulation interface answer a physical read.
PhysicalRead pshs a
 lda >$01c6
 bmi NoController
 puls a
 bra NativeRead
NoController puls a
 ldb #$80
 orcc #1
 rts
NativeRead pshs cc,a,dp,x,y,u
 lsr ,s
 clra
 tfr a,dp
 ldd <$ea
 pshs d
 ldd <$ec
 pshs d
 ldd <$ee
 pshs d
 lda <$f0
 pshs a
 lda #2
 sta <$ea
 lda DRIVESEL
 anda #3
 sta <$eb
 lda #17
 sta <$ec
 lda DIRPAGE
 adda #3
 sta <$ed
 ldx #IOBUF
 stx <$ee
 jsr [$c004]
 ldb <$f0
 puls a
 sta <$f0
 puls x
 stx <$ee
 puls x
 stx <$ec
 puls x
 stx <$ea
 tstb
 beq DiskReadOK
 orcc #1
 bra DiskReadExit
DiskReadOK andcc #$fe
DiskReadExit rol ,s
 puls cc,a,dp,x,y,u,pc
RouteEnd equ *
        org $2630
        include "EJECT.ASM"
        end
