PROBE equ $5166
* Standalone executed 6809 diagnostic. Private synthetic cases are RAM only.
* Installed application and host state are backed up, then restored.
        org $6000
Test    pshs cc,d,dp,x,y,u
        ldx #$5700
TestZero clr ,x+
        cmpx #$5800
        bne TestZero
        ldd #$5749
        std >$5700
        ldd #$4e33
        std >$5702
        ldx #$02c0
        ldy #$57c0
        jsr Copy16
        ldx #$7fe0
        ldy #$57d0
        jsr Copy16
        jsr Map
        ldx #$3400
        ldy #$5800
SaveData lda ,x+
        sta ,y+
        cmpx #$3b80
        bne SaveData
        jsr Unmap
        jsr $5000
        ldd >$5600
        jsr ZeroWord
        jsr $5003
        ldx #$5610
        ldy #$5760
        ldb #54
        jsr CopyN
        lda #1
        sta >$5708
        lda #15
        jsr Call
        lda >$7fec
        ldb #3
        jsr Check
        ldu #Fixtures
FixtureLoop stu Fixture
        ldd ,u++
        std Expected
        jsr SetPath
        lda #8
        jsr CallZero
        jsr Complete
        lda >$02c0
        anda #6
        ldb #6
        jsr Check
        ldd >$02c4
        jsr ZeroWord
        ldd >$02c6
        cmpd Expected
        jsr Equal
        clra
        clrb
        std Offset
        jsr VerifyWindow
        ldx #Offsets
PositionLoop stx Position
        ldd ,x++
        cmpd #$ffff
        beq FixtureNext
        cmpd Expected
        bhi PositionNext
        std Offset
        jsr Seek
        jsr Complete
        jsr VerifyWindow
PositionNext ldx Position
        leax 2,x
        bra PositionLoop
FixtureNext inc >$5708
        ldu Fixture
        leau 8,u
        ldd ,u
        cmpd #$ffff
        bne FixtureLoop

* Recount the large fixture; test early pending and rapid replacement.
        lda #20
        sta >$5708
        ldu #Large
        jsr SetPath
        lda #8
        jsr CallZero
        jsr Complete
        ldd #97
        std Expected
        ldd #96
        std Offset
        jsr Seek
        lda #15
        jsr CallZero
        lda >$02c0
        anda #8
        ldb #8
        jsr Check
* Old initial window must remain fully published during this pending seek.
        ldd >$02c8
        jsr ZeroWord
        ldd >$02ca
        jsr ZeroWord
        ldd #12
        std Offset
        jsr Seek
        jsr Complete
        jsr VerifyWindow
* Native physical routing invalidates the cursor. Host must preserve the
* selector chosen by DOS and must not alter native result fields/DIRBUF.
        lda #21
        sta >$5708
        lda #2
        sta >$7fe4
        clr >$7fe5
        clra
        jsr Call
        lda >$ff7f
        sta MpiAfter
        ldx #$7fe1
        ldy #$57a0
        ldb #6
        jsr CopyN
        jsr Map
        ldx #$2a00
        ldy #$5680
        ldb #128
        jsr CopyN
        jsr Unmap
        ldd #80
        std Offset
        jsr Seek
        jsr Complete
        jsr VerifyWindow
        lda >$ff7f
        ldb MpiAfter
        jsr Check
        ldx #$7fe1
        ldy #$57a0
        ldb #6
        jsr CompareN
        jsr Map
        ldx #$2a00
        ldy #$5680
        ldb #128
        jsr CompareN
        jsr Unmap
* Native SDC ReadDir interleaving as well.
        lda >$00eb
        sta >$7fe4
        clr >$7fe5
        clra
        jsr Call
        ldd #0
        std Offset
        jsr Seek
        jsr Complete
        jsr VerifyWindow

* Real failed navigation: modify only the selected RAM record's directory
* bit, then let the real controller reject a file as an absolute directory.
        lda #22
        sta >$5708
        jsr SaveGen
        jsr Map
        lda >$3b24
        jsr PubBase
        lda 11,x
        sta AttrSave
        ora #$10
        sta 11,x
        jsr Unmap
        clr >$7fec
        lda #11
        ldb #1
        jsr OpCheck
        jsr Map
        lda >$3b24
        jsr PubBase
        lda AttrSave
        sta 11,x
        ldx #$3400
        ldy #Large
        ldb #6
        jsr CompareN
        jsr Unmap
* A failed navigation must retain the old public window and generation.
        jsr VerifyWindow
        lda #8
        jsr CallZero
        jsr Complete

* Public child/parent/root navigation using generation-checked window rows.
        lda #28
        sta >$5708
        ldu #Arcade
        jsr SetPath
        lda #8
        jsr CallZero
        jsr Complete
        ldx #Shooters
        jsr FindEntry
        jsr EnterFound
        jsr Complete
        jsr Map
        ldx #$3400
        ldy #DeepPath
        ldb #17
        jsr CompareN
        jsr Unmap
        ldx #EmptyName
        jsr FindEntry
        jsr EnterFound
        jsr Complete
        ldd >$02c6
        jsr ZeroWord
        lda #12
        jsr CallZero
        jsr Complete
        ldd >$02c6
        cmpd #3
        jsr Equal
        lda #13
        jsr CallZero
        jsr Complete
        lda #12
        jsr CallZero
        lda >$7fef
        ldb #0
        jsr Check
        jsr $5003
        ldx #$5610
        ldy #$5760
        ldb #54
        jsr CompareN

* Synthetic page contains actual . and .. directories, a .-prefixed file,
* and a combined-attribute directory with a deliberately large raw size.
        lda #23
        sta >$5708
        lda #8
        jsr CallZero
        jsr Map
        ldx #Synthetic
        ldy #$3600
        ldb #80
        jsr CopyN
        lda #5
        sta >$3b02
        lda #1
        sta >$3b03
        clr >$3b38
        jsr Unmap
        jsr Complete
        ldd >$02c6
        cmpd #3
        jsr Equal
        clr >$7fec
        lda #10
        jsr CallZero
        ldx #Synthetic+32
        ldy #$02c0
        jsr Compare16
        lda #1
        sta >$7fec
        lda #10
        jsr CallZero
        ldx #Synthetic+48
        ldy #$02c0
        jsr Compare16
        lda #2
        sta >$7fec
        lda #10
        jsr CallZero
        ldx #Synthetic+64
        ldy #$02c0
        jsr Compare16

* 32-bit carry and overflow are exercised with synthetic cursor state,
* not claimed as actual 65536/4-billion-entry controller fixtures.
        lda #24
        sta >$5708
        lda #8
        jsr CallZero
        jsr InjectOne
        ldd #$ffff
        std >$3b2e
        jsr Unmap
        jsr Complete
        ldd >$02c4
        cmpd #1
        jsr Equal
        ldd >$02c6
        jsr ZeroWord
        lda #8
        jsr CallZero
        jsr InjectOne
        ldd #$ffff
        std >$3b2c
        std >$3b2e
        jsr Unmap
        lda #1
        sta >$7fec
        lda #9
        ldb #$2a
        jsr OpCheck

* Cancellation, stale generation, request bounds, invalid indices.
        lda #25
        sta >$5708
        lda #8
        jsr CallZero
        lda #2
        sta >$7fec
        lda #9
        jsr CallZero
        lda #15
        jsr CallZero
        lda >$02c0
        anda #14
        ldb #0
        jsr Check
        lda #8
        jsr CallZero
        jsr Complete
        ldd #0
        std Offset
        jsr Seek
        jsr Complete
        jsr SaveGen
        inc >$02c3
        clr >$7fec
        lda #11
        ldb #$2b
        jsr OpCheck
        lda #24
        sta >$7fec
        lda #10
        ldb #$26
        jsr OpCheck
        jsr SaveGen
        ldd #$ffff
        std >$7fe8
        std >$7fea
        clr >$7fec
        lda #9
        ldb #$26
        jsr OpCheck

* Mid-count native invalidation must restart the partial total, without
* double counting its already processed prefix.
        lda #29
        sta >$5708
        ldu #Large
        jsr SetPath
        lda #8
        jsr CallZero
        lda #1
        sta >$7fec
        lda #9
        jsr CallZero
        lda #15
        jsr CallZero
        lda >$02c0
        anda #8
        ldb #8
        jsr Check
        lda #2
        sta >$7fe4
        clr >$7fe5
        clra
        jsr Call
        jsr Complete
        ldd >$02c6
        cmpd #97
        jsr Equal

* 239 unsupported operations must still be rejected by the real gateway.
        lda #26
        sta >$5708
        lda #17
        sta Which
RejectLoop lda Which
        ldb #$e4
        jsr OpCheck
        inc Which
        bne RejectLoop
* Independent checksum and readiness rejections; restore every byte.
        jsr Map
        inc >$2b0f
        jsr Unmap
        lda #15
        ldb #$e3
        jsr OpCheck
        lda #6
        jsr CallZero
        jsr Map
        dec >$2b0f
        inc >$200a
        jsr Unmap
        lda #15
        ldb #$e3
        jsr OpCheck
        jsr Map
        dec >$200a
        jsr Unmap
        lda >$7ff3
        pshs a
        clr >$7ff3
        lda #15
        ldb #$e3
        jsr OpCheck
        puls a
        sta >$7ff3

* Actual host calls use the preserved Step 2 register probe as well.
        lda #27
        sta >$5708
        lda #8
        sta >$7fe7
        jsr PROBE
        lda >$7fe0
        ldb #0
        jsr Check
        lda #1
        sta >$7fec
        lda #9
        sta >$7fe7
        jsr PROBE
        lda >$7fe0
        ldb #0
        jsr Check
        ldd >$5600
        jsr ZeroWord
* Restore application state but revoke the controller cursor, which cannot
* be rolled back by restoring memory. No images or DOS assignments changed.
        jsr Map
        ldx #$5800
        ldy #$3400
RestoreData lda ,x+
        sta ,y+
        cmpy #$3b80
        bne RestoreData
        clr >$3b00
        jsr Unmap
        ldx #$57c0
        ldy #$02c0
        jsr Copy16
        ldx #$57d0
        ldy #$7fe0
        jsr Copy16
        lda #$ff
        sta >$5708
        puls cc,d,dp,x,y,u,pc

* A record that begins with zero but otherwise is nonzero is not EOF.
InjectOne jsr Map
        ldx #Synthetic+32
        ldy #$3600
        jsr Copy16
        lda #1
        sta >$3b02
        sta >$3b03
        clr >$3b38
        rts

SetPath jsr Map
        ldx #$3400
SetPathByte lda ,u+
        sta ,x+
        bne SetPathByte
        jsr Unmap
        rts
Map     pshs a
        lda >$ffa1
        sta Mapping
        clr >$ffa1
        puls a,pc
Unmap   pshs a
        lda Mapping
        sta >$ffa1
        puls a,pc
PubBase tsta
        bne BaseB
        ldx #$3800
        rts
BaseB   ldx #$3980
        rts
FindEntry stx Wanted
        clr Found
FindLoop lda Found
        sta >$7fec
        lda #10
        jsr CallZero
        ldx Wanted
        ldy #$02c0
        ldb #8
FindByte lda ,x+
        cmpa ,y+
        bne FindNext
        decb
        bne FindByte
        rts
FindNext inc Found
        lda Found
        cmpa #24
        blo FindLoop
        lda #1
        ldb #0
        jsr Check
        rts
EnterFound jsr SaveGen
        lda Found
        sta >$7fec
        lda #11
        jmp CallZero
Call    sta >$7fe7
        jsr $7f06
        rts
CallZero ldb #0
OpCheck pshs b
        jsr Call
        lda >$7fe0
        puls b
        jmp Check
Complete ldd #256
        std Guard
CompleteLoop lda #1
        sta >$7fec
        lda #9
        jsr CallZero
        lda #15
        jsr CallZero
        lda >$02c0
        bita #8
        beq CompleteDone
        ldd Guard
        subd #1
        std Guard
        bne CompleteLoop
        lda #1
        ldb #0
        jsr Check
CompleteDone rts
SaveGen lda #15
        jsr CallZero
        ldd >$02cc
        std >$02c0
        ldd >$02ce
        std >$02c2
        rts
Seek    jsr SaveGen
        clr >$7fe8
        clr >$7fe9
        ldd Offset
        std >$7fea
        clr >$7fec
        lda #9
        jmp CallZero
VerifyWindow lda #15
        jsr CallZero
        lda >$02c0
        anda #6
        ldb #6
        jsr Check
        ldd >$02c8
        jsr ZeroWord
        ldd >$02ca
        cmpd Offset
        jsr Equal
        ldd Expected
        subd Offset
        cmpd #24
        bls HaveCount
        ldd #24
HaveCount stb Size
        tfr b,a
        ldb >$02c1
        jsr Check
        lda >$02c0
        anda #$10
        ldb Size
        clrb
        pshs a
        ldd Offset
        addb Size
        adca #0
        cmpd Expected
        puls a
        bne NotLast
        ldb #$10
        bra EndCheck
NotLast ldb #0
EndCheck jsr Check
        clr Which
VerifyLoop lda Which
        cmpa Size
        bhs VerifyDone
        sta >$7fec
        lda #10
        jsr CallZero
        ldd Offset
        addb Which
        adca #0
        std Ordinal
        jsr MakeName
        ldx #Name
        ldy #$02c0
        ldb #11
        jsr CompareN
        ldd >$02cc
        jsr ZeroWord
        ldd Ordinal
        addd #1
        cmpd >$02ce
        jsr Equal
        inc Which
        bra VerifyLoop
VerifyDone rts
MakeName ldd Ordinal
        ldx #Name+7
Digits  pshs x
        ldx #0
Divide10 cmpd #10
        blo Digit
        subd #10
        leax 1,x
        bra Divide10
Digit   addb #'0
        tfr x,y
        puls x
        stb ,x
        leax -1,x
        tfr y,d
        cmpx #Name+3
        bhi Digits
        rts
Copy16  ldb #16
CopyN   lda ,x+
        sta ,y+
        decb
        bne CopyN
        rts
Compare16 ldb #16
CompareN pshs b
        lda ,x+
        ldb ,y+
        jsr Check
        puls b
        decb
        bne CompareN
        rts
ZeroWord cmpd #0
Equal   pshs d
        beq WordOK
        lda #1
        ldb #0
        jsr Check
        puls d,pc
WordOK  clra
        clrb
        jsr Check
        puls d,pc
Check   pshs d,x
        pshs b
        cmpa ,s+
        beq CheckOK
        ldx >$5706
        leax 1,x
        stx >$5706
        tst >$5709
        bne CheckOK
        pshs d
        lda >$5708
        sta >$5709
        puls d
        std >$570a
CheckOK ldx >$5704
        leax 1,x
        stx >$5704
        puls d,x,pc
Fixtures fdb 0
        fcc "/N000"
        fcb 0
        fdb 1
        fcc "/N001"
        fcb 0
        fdb 12
        fcc "/N012"
        fcb 0
        fdb 15
        fcc "/N015"
        fcb 0
        fdb 16
        fcc "/N016"
        fcb 0
        fdb 24
        fcc "/N024"
        fcb 0
        fdb 25
        fcc "/N025"
        fcb 0
        fdb 72
        fcc "/N072"
        fcb 0
        fdb 79
        fcc "/N079"
        fcb 0
        fdb 80
        fcc "/N080"
        fcb 0
        fdb 97
Large   fcc "/N097"
        fcb 0
        fdb $ffff
Offsets fdb 0,12,24,36,48,60,72,84,96,80,72,60,48,36,24,12,0,1,16,23,25,71,79,97,$ffff
Arcade  fcc "/ARCADE"
        fcb 0
DeepPath fcc "/ARCADE/SHOOTERS"
        fcb 0
Shooters fcc "SHOOTERS"
EmptyName fcc "EMPTY   "
Synthetic fcc ".          "
        fcb $10
        fdb 0,0
        fcc "..         "
        fcb $30
        fdb 0,0
        fcc ".FILE   TXT"
        fcb $20
        fdb $ff12,$3456
        fcc "DIR     EXT"
        fcb $30
        fdb $ab12,$cdef
        fcc ".       EXT"
        fcb $10
        fdb $9876,$5432
Name    fcc "ITEM0000TXT"
Fixture rmb 2
Position rmb 2
Expected rmb 2
Offset rmb 2
Ordinal rmb 2
Guard rmb 2
Which rmb 1
Size rmb 1
Mapping rmb 1
MpiAfter rmb 1
AttrSave rmb 1
Wanted rmb 2
Found rmb 1
TestEnd equ *
        ifgt TestEnd-$7f00
        error "Standalone test overlaps gateway"
        endc
        end Test
