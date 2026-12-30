* Pure 6809 unsigned arithmetic; all BASIC numerics are exact 5-byte values.
Copy4   ldd ,x
        std ,y
        ldd 2,x
        std 2,y
        rts
Cmp4    ldd ,x
        cmpd ,y
        bne CmpRet
        ldd 2,x
        cmpd 2,y
CmpRet  rts
Zero4   clr ,x
        clr 1,x
        clr 2,x
        clr 3,x
        rts
* X=BASIC numeric descriptor; NUM=U32. Reject signs/fractions/overflow.
Unpack  jsr ZeroNum
        lda ,x
        beq MathOK
        suba #129
        lblo BindBad
        cmpa #31
        lbhi BindBad
        sta >EXP
        lda 1,x
        lbmi BindBad
        ora #$80
        sta >NUM
        lda 2,x
        sta >NUM+1
        ldd 3,x
        std >NUM+2
        ldb #31
        subb >EXP
        beq MathOK
ShiftR  lsr >NUM
        ror >NUM+1
        ror >NUM+2
        ror >NUM+3
        lbcs BindBad
        decb
        bne ShiftR
MathOK  andcc #$fe
        rts
ZeroNum pshs x
        ldx #NUM
        jsr Zero4
        puls x,pc
* X=input U32, Y=existing numeric destination. No ROM/FPA use.
Pack4   ldd ,x
        std >NUM
        ldd 2,x
        std >NUM+2
PackNum ldd >NUM
        bne Normalize
        ldd >NUM+2
        bne Normalize
        clr ,y
        clr 1,y
        clr 2,y
        clr 3,y
        clr 4,y
        rts
Normalize ldb #160
NormLoop tst >NUM
        bmi NormReady
        asl >NUM+3
        rol >NUM+2
        rol >NUM+1
        rol >NUM
        decb
        bra NormLoop
NormReady stb ,y
        lda >NUM
        anda #$7f
        sta 1,y
        lda >NUM+1
        sta 2,y
        ldd >NUM+2
        std 3,y
        rts
Pack16  std >NUM+2
        clr >NUM
        clr >NUM+1
        bra PackNum
Pack8   clra
        bra Pack16
* +/- signed byte delta to SEL. Carry detects 32-bit over/underflow.
DeltaSel tsta
        bmi MinusSel
        tfr a,b
        clra
        addd >SEL+2
        std >SEL+2
        ldd >SEL
        adcb #0
        adca #0
        std >SEL
        rts
MinusSel nega
        tfr a,b
        clra
        std >ARGWORD
        ldd >SEL+2
        subd >ARGWORD
        std >SEL+2
        ldd >SEL
        sbcb #0
        sbca #0
        std >SEL
        rts
* Last GUI start = max(0, floor((total-1)/12)*12-12).
LastPage ldx #LASTSTART
        jsr Zero4
        ldd >TOTAL
        bne HaveTotal
        ldd >TOTAL+2
        beq MathOK
HaveTotal ldd >TOTAL+2
        subd #1
        std >LASTSTART+2
        ldd >TOTAL
        sbcb #0
        sbca #0
        std >LASTSTART
        ldx #LASTSTART
        ldy #NUM
        jsr Copy4
        clrb
        lda #32
Mod12   asl >NUM+3
        rol >NUM+2
        rol >NUM+1
        rol >NUM
        rolb
        cmpb #12
        blo ModNext
        subb #12
ModNext deca
        bne Mod12
        clra
        addd #12
        std >ARGWORD
        ldd >LASTSTART+2
        subd >ARGWORD
        std >LASTSTART+2
        ldd >LASTSTART
        sbcb #0
        sbca #0
        std >LASTSTART
        bcc MathOK
        ldx #LASTSTART
        jmp Zero4
* Scrollbar: exact original small-directory scale; large directories use
* the native 72-entry thumb height11 and normalize offset to0..48.
Thumb   ldd >LASTSTART
        bne LargeThumb
        ldd >LASTSTART+2
        cmpd #48
        bhi LargeThumb
        stb >TEMP
        ldb #59
        subb >TEMP
        ldy >NUMADDRS+10
        jsr Pack8
        ldx #ISTART
        ldy >NUMADDRS+12
        jmp Pack4
LargeThumb ldb #11
        ldy >NUMADDRS+10
        jsr Pack8
        ldx #ISTART
        ldy #LASTSTART
        jsr Cmp4
        bls NumeratorOK
        ldx #LASTSTART
NumeratorOK ldy #TMP32
        jsr Copy4
        ldx #MATH
        ldb #8
ClrMath clr ,x+
        decb
        bne ClrMath
        lda #48
ScaleAdd ldd >MATH+3
        addd >TMP32+2
        std >MATH+3
        ldd >MATH+1
        adcb >TMP32+1
        adca >TMP32
        std >MATH+1
        bcc ScaleNext
        inc >MATH
ScaleNext inc >MATH+5
        lda >MATH+5
        cmpa #48
        blo ScaleAdd
Divide48 tst >MATH
        bne SubLast
        ldx #MATH+1
        ldy #LASTSTART
        jsr Cmp4
        blo Quotient
SubLast ldd >MATH+3
        subd >LASTSTART+2
        std >MATH+3
        ldd >MATH+1
        sbcb >LASTSTART+1
        sbca >LASTSTART
        std >MATH+1
        lda >MATH
        sbca #0
        sta >MATH
        inc >MATH+6
        bra Divide48
Quotient ldb >MATH+6
        ldy >NUMADDRS+12
        jmp Pack8
