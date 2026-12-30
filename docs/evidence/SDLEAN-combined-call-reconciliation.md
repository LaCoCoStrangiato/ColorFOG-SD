# SDLEAN combined guarded call review reconciliation

**Physical CoCo follow-up.** The two VCC fault fixtures modified the
Windows-backed SD directory while FOG was running. The follow-up
classifies their physical applicability and recommends preserving the
existing footer policy.
[Directory consistency audit](SDLEAN-directory-consistency-audit.md)

SDLEAN.DSK, FOG-261208.3, source `08264b2`, remains the hardware-accepted
control. MNTNAME.DSK, FOG-261208.4, source `fe56239`, is VCC verified and
awaits physical acceptance. MNTNAME recovers 12 BASIC bytes and has the
same native code. This review used unmodified SDLEAN in VCC. Proposal
variants were tokenized and assembled in scratch. Their timings and stack
clearance are projections.
[Original proposal](SDLEAN-combined-call-proposal.md) ·
[SDLEAN record](../../VCCTEST/SDLEAN/VERIFY.md) ·
[MNTNAME record](../../VCCTEST/MNTNAME/VERIFY.md)

## 1. Sticky host status and the footer

SDLEAN reproduced the reported difference. At the root of a private VCC
card, Enter on the visible folder `A+BAD` reported `SD status 27; raw 00`.
Right moved the highlight to `BGOOD`, with the same path, window, cursor
and generation, while the footer kept the error. Enter on `BGOOD` then
opened the directory and cleared the status. `NAVPATH.GoChild` rejected
the plus sign before `StartCandidate` or any controller access. The error
correctly described the rejected Enter. It was obsolete once the new
selection was shown.

VCC also reproduced two continuing faults. Removing a visible empty
folder from the disposable host card before pressing Enter produced
`SD status 01; raw 84`. Right moved from F=1 to F=2 in the same valid
window. The footer retained `$01/$84`, and the scan cursor stayed closed.
Entering the next valid folder cleared the pair and reestablished the
cursor. A frozen page can still contain an entry whose on-card directory
no longer exists, so local highlight movement cannot clear this fault.

In the second control, a folder was added while HELP was open, changing
the host directory total from 162 to 163. Returning from HELP invalidated
the scan cursor. An attempted page crossing then reported
`SD status 29; raw 00`. The generation stayed at 2 and the old label pixels
remained, but F was 0, IFLAGS went from `$07` to `$03` and the published
descriptor's valid byte was cleared. `SORTER.FreshPlan` clears both
descriptor-valid bytes on this refill route, and
`CACHEWIN.ScanEnd → ChangedDirectory → SeekFault` cancels the failed build.
That window is ineligible for fusion. An arrow cannot reconcile the
changed directory. The `$01/$84` case shows why a valid window alone
is insufficient evidence that every old error is resolved.

Claude's report correctly traces the double Info effect.
`GUIFLOW.Event` obtains `LAST/RAW`, then `MoveKey` and `RequestWindow`
clear presenter ERR. The separate `GUIFMT.Paint → PRESENT.Info` reloads the
sticky status before `Footer`. The fused Event would otherwise display
normal status for that move. One correction is that OP9 request, seek
and cancellation paths can write or clear LAST through `HOST16.Finish`.
The read-only OP9/INDEX=3 progress query and OP10/14/15 bypass Finish.

**Recommendation for approval.** Keep the immediate error on the failed
action. After successful same-window keyboard publication, show the
normal footer for the verified pre-I/O rejection `$27`. Forward every
other status/raw pair unchanged from Event's checked Info packet before
`PathText` or `SelectedText` reuses BRIDGE. Leave host LAST alone, so it
may appear again on a separate legacy repaint before the next host
operation clears it. Keys that return without requesting a repaint retain
the visible error. If identical footer behavior is preferred, use the
scratch variant that forwards `$27` too. The original footer refresh and
error paths remain available under either policy.
[GUIFLOW](../../SRC512/ML/SRC/GUIFLOW.ASM) ·
[HOST16](../../SRC512/ML/SRC/HOST16.ASM) ·
[NAVPATH](../../SRC512/ML/SRC/NAVPATH.ASM) ·
[CACHEWIN](../../SRC512/ML/SRC/CACHEWIN.ASM) ·
[SORTER](../../SRC512/ML/SRC/SORTER.ASM)

## 2. Geometry, exact sizing and performance

Today, lines 123/175 dispatch Event, and 130/131, 8, and 176–178/175
dispatch a separate Paint after erasing the old bevel. Native
`GUIFMT.PublishNums → Coords` then packs the new BX/BY and BASIC 125–129
draws the selection and resumes polling. The proposal moves publication
into the first guard, with the old bevel still available to line 8.
The unchanged first-window, restoration and page paths retain their
existing grid, heading and scrollbar rendering.

BASIC geometry leaves BX/BY alone during fused publication. Line 123
adds the completion branch below. Lines 173/36 calculate the new
coordinates. Ordinary M=2 Paint still computes geometry in native code.

```basic
123 K=INSTR(C$,K$):IFHM THENN=K:K=ASC(K$):M=8:GOSUB175:K=N:IFK=33THENGOSUB8:GOSUB173:GOTO125
```

The native save/restore layout retains the existing `Coords` and
eraser. X/Y take the old coordinates before Event. R/L hold the new
coordinates only while line 8 uses BX/BY. Line 125 recomputes R and
line 132 reads the mouse button into L before using it. X/Y already exist
at cold SD entry, and R/L already exist at the input loop. The new
assignments before Event also run on SD keys that fall back.

```basic
123 K=INSTR(C$,K$):IFHM THENX=BX:Y=BY:N=K:K=ASC(K$):M=8:GOSUB175:K=N:IFK=33THEN139
139 R=BX:L=BY:BX=X:BY=Y:GOSUB8:BX=R:BY=L:GOTO125
```

Two shorter native-geometry arrangements were sized. In the shared eraser
layout line 8 does `X=BX:Y=BY:GOTO22`. Line 22 uses the original HPUT and
HDRAW with X/Y. Fused callers save X/Y before Event and enter 22 directly.
This changes X/Y and adds assignments and a branch for ordinary callers
of line 8, so its smaller token count comes with a broader restoration
audit. In the other arrangement, binding directs only fused geometry to
already allocated X/Y. BASIC uses the unchanged line 8 before copying X/Y
to BX/BY. It keeps the BASIC change small and leaves ordinary erasure
alone, but the additional descriptor routing exceeds the native limit.

These are actual DECB token lengths and assembled HGP1 lengths with the
`$27` policy and success-only acknowledgement. The four like-for-like
layouts use the existing two-byte INPUTPTR in the cleared pointer area.
The last row keeps INPUTPTR at its original address and checks SAVEDCMD
in the success epilogue, avoiding the scratch-layout change.

| Scratch layout | BASIC from SDLEAN | BASIC from MNTNAME | HGP1 bytes / 4,608 | Native room | Projected steady folder move |
| --- | ---: | ---: | ---: | ---: | ---: |
| SDLEAN control | 17,751 | — | 4,557 | 51 | **580.350 ms measured** |
| MNTNAME control | — | 17,739 | 4,557 | 51 | Same native SD path |
| BASIC geometry | 17,773 | 17,761 | 4,604 | 4 | 475–495 ms |
| Native geometry, BX/BY save and restore | 17,815 | 17,803 | 4,594 | 14 | 455–485 ms |
| Native geometry, shared eraser | 17,795 | 17,783 | 4,594 | 14 | 440–470 ms |
| Native geometry, redirect publication | 17,777 | 17,765 | 4,617 | 9 over | 435–460 ms if it fit |
| Native geometry, save/restore and original INPUTPTR | 17,815 | 17,803 | 4,599 | 9 | 455–485 ms |

For exact footer parity the equivalent scratch sizes are 4,598 for BASIC
geometry, 4,588 for either native save/restore or shared eraser, and
4,611 for redirected publication. The native save/restore variant with
original INPUTPTR is 4,593. BASIC sizes are the same. Passing scratch
links kept HGA1 at 253 of 256 bytes, the sorter at 1,022 of 1,024,
and the host code end at `$33FB`. They used the existing 3,000-byte
string reservation. Per-move string allocation should remain one byte
for the key.

SDLEAN's measured second guard cost 82.719 ms from `$7F06` to `$4010`.
The old dispatch consumed roughly another 27 ms before erasure and
31 ms between erasure and the second guard. Line 8's measured 52.4 ms
stays. A matched mounted trace measured 49.3 ms for lines 173/36.
The saved repeated Info and new BASIC completion work are small compared
with these costs. The native save/restore estimate allows roughly
20–35 ms for coordinate copies plus dispatch. The smaller native variants
make fewer copies. These ranges use the SDLEAN path timings and are
estimates through resumed polling. No fused layout ran in VCC or on
hardware.

VCC found RO and CO both absent at cold SD root, while X and Y were
already present. The BASIC-geometry layout can allocate two existing
seven-byte BASIC scalars after the call and shift the arrays. Each
subsequent guard binds afresh. Native layouts use existing scalars and
need no first-time allocations. The success tail replaces the proposed
JSR with a JMP, so it adds no publication return address. These
projected margins use the SDLEAN measured 792 bytes of general BASIC
headroom, 733 bytes steady native clearance and 719 bytes on a full
refresh, subtracting the prospective resident increase after MNTNAME
and 14 bytes for the two possible scalar allocations where applicable.

| Geometry after MNTNAME | BASIC increase vs. SDLEAN | Estimated general BASIC headroom | Estimated minimum native clearance, steady / full | Headroom over 256-byte guard, steady / full |
| --- | ---: | ---: | ---: | ---: |
| BASIC | 10 B | 768 B | 709 / 695 B | 453 / 439 B |
| Native save/restore | 52 B | 740 B | 681 / 667 B | 425 / 411 B |
| Shared eraser | 32 B | 760 B | 701 / 687 B | 445 / 431 B |
| Redirected, over native limit | 14 B | 778 B | 719 / 705 B | 463 / 449 B |

Use the save/restore layout with INPUTPTR at its existing address if
native geometry takes priority. It preserves the existing common eraser
and avoids RO/CO allocation, with nine native bytes spare. The tradeoff
is 42 more BASIC bytes than the BASIC-geometry layout, and the timing
ranges overlap. BASIC geometry remains the lower resident-cost option.
[FOG.BAZ](../../SRC512/FOG.BAZ) ·
[GUIFMT](../../SRC512/ML/SRC/GUIFMT.ASM) ·
[GUIBIND](../../SRC512/ML/SRC/GUIBIND.ASM)

## 3. STATUS and success acknowledgement

Claude is right that `tst >STATUS / lbne NoWork` after the proposed JSR
duplicates the BASIC error dispatch. Line 175 reads STATUS before
returning or allowing line 123 to read N. A nonzero STATUS takes the
existing 1090/999 fatal path, restoring BREAK and reporting the same
error and drive.

An unconditional `Pack8` is observable in interpreter state because it
would change N from 0 to 33 even after a failed bind, path query or
record query. It does not alter STATUS, perform I/O, or allocate a
BASIC variable. No recovery routine reads N, but keeping the consumed
value costs no extra STATUS check. Tail-enter `PaintSelection` and pack
33 only after the existing success epilogue commits DGEN/DSTART and
normalizes FLAGS. Preserve all checks inside PaintSelection, including
the ones following PathText and SelectedText. The old path erases before
a fatal paint and the fused path stops before erasure. Both go to the
same existing text diagnostic.

Sketch of the original-INPUTPTR layout, using the existing post-check
`RequestWindow` branch when WANT equals DSTART. Two existing bytewise
copies in Info can use one `ldd/std` pair because ERR and RAWERR are
consecutive. Event's Consume can use `clrb; jmp Pack8` in place of
`jsr ZeroNum; jmp PackNum` after loading INPUTPTR. Both routes zero NUM
and the same five bytes of N while keeping X and Y intact.

```asm
SameWindow tst >KEYCODE
        beq HeaderDirty
        tst >ICOUNT
        beq HeaderDirty
        ldd >BRIDGE+2
        cmpa #$27
        beq EventReady
        std >ERR
EventReady jmp PaintSelection
        ; existing HeaderDirty follows

        ; only after successful PaintSelection publication
        lda >SAVEDCMD
        cmpa #8
        bne PaintDone
        ldy >INPUTPTR
        ldb #33
        jmp Pack8
PaintDone rts
```

The smaller pointer-area variants substitute `ldy >INPUTPTR; beq PaintDone`
for the command test. INPUTPTR moves to the unused `$5274–$5275` slot
between the two text-output pointers and NUMADDRS, inside Entry's existing
zeroed span. The only callers that reach the paint completion are Paint, which starts
with that slot clear, and Event, which obtained a live N pointer from
ReadN. Bound text outputs occupy `$5270–$5273`; they cannot fill the slot.
No pointer survives an interpreter return. The recommended native layout
does not require this relocation.
[PRESENT](../../SRC512/ML/SRC/PRESENT.ASM) ·
[GUIMATH](../../SRC512/ML/SRC/GUIMATH.ASM)

## 4. Invariants and fallback

- Keep ICOUNT nonzero and KEYCODE nonzero. Nonzero ICOUNT gives a real
  1–24 slot after ClampSelection. With no displayed entry, BASIC and
  native geometry differ. Keep BrowseOnly's explicit KEYCODE clear,
  including Enter on an ordinary host file from inside Event. Keep K=0
  for the BASIC 160/165 scrollbar calls. SAVEDCMD alone cannot distinguish
  these inputs. Keep N=33 outside ReadN's accepted input values of 0–32.
- Use Event's full Info validation: HST1 revision 3, valid/count-known
  relationship, window count and bounds, and generation. An IGEN/DGEN
  mismatch sets grid dirty before RequestWindow. With the same
  generation, DSTART is from the same publication as ISTART.
  WindowRecord still verifies its valid descriptor and record index
  before SelectedText copies the exact record to REC for INFO.
- Retain the `FLAGS & $0A` pending or grid-dirty exclusion. Label
  initialization and clear (bits `$20/$40`) are armed with grid dirty
  (`$08`) and handled by lines 176–179. Mount (`$80`) is consumed by
  BASIC 130/249 before normal polling resumes. Normal completion can
  therefore skip 130/131 on this branch. Pending seeks, different
  windows, invalid or empty windows, activation, mount, restoration
  and cancellation keep their existing routes.
- Keep every outer guard and adapter check, including ACTIVE, floppy
  NMI/PLAY busy, MMU identity and restoration, checksum/ABI, and the
  256-byte stack check. One guarded operation covers Event and publication
  without BASIC, ROM or garbage collection in between. The faster route
  removes the second sample, with descriptor lookup, string span checks,
  selected-record bounds and path validation still executing. The
  controller never receives a command on this route.
- `BANK.ASM` has no asynchronous writer of the host directory metadata.
  Its FakeNmi path is under TESTING. `CACHEWIN` publishes a descriptor
  or changes GEN/PUB only from synchronous listing/request code.
  CacheEnter and the return mapping protect the MMU change with IRQ/FIRQ
  masking. OP15/14/10 query the already published snapshot. They change
  packet and working storage but do not publish, commit a path, issue a
  controller command or advance a window. This establishes snapshot
  stability within the guarded operation. It says nothing about remote
  changes on the card before the next actual scan.
[BANK](../../SRC512/ML/SRC/BANK.ASM) ·
[CACHEWIN](../../SRC512/ML/SRC/CACHEWIN.ASM) ·
[WINDOW](../../SRC512/ML/WINDOW.ASM) ·
[GATE16](../../SRC512/ML/SRC/GATE16.ASM) ·
[ROUTER](../../SRC512/ML/SRC/ROUTER.ASM) ·
[ADAPTER](../../SRC512/ML/SRC/ADAPTER.ASM)

## 5. Verification after approval

1. Compare SDLEAN, MNTNAME and the approved implementation on identical
   folder, image and mounted-disk fixtures, using accepted SDLEAN as the
   reference and MNTNAME as the exact source control for the 12-byte delta.
   Compare settled framebuffer pixels, F/OF/BX/BY, N$/H$, selected record,
   SHOWN, DSTART, and DGEN. Place the mouse cursor over the old bevel and
   run the comparison on a nonzero window origin and a long path.
2. Measure from key recognition through resumed input polling, recording
   guarded calls at `$7F06`, HGP entries at `$4010`, compose operations and
   controller calls. Expect one guarded entry and zero controller calls
   on the successful same-window route. Verify the old Event/Paint count
   on an immediate cached crossing, with additional Tick entries allowed
   on a pending seek. Compare equivalent mouse and scrollbar inputs.
3. Reproduce `$27` on Enter and the next arrow. Repeat the HELP + changed
   total sequence, plus a controller failure with a still-valid window.
   Compare footer, raw status, no-op behavior, and subsequent successful
   host recovery. Exercise malformed path or output bindings only through
   the existing verification fixtures. Confirm a failed fused publication
   reaches 175/1090, leaves N consumed, preserves its status, and never
   acknowledges completion.
4. Trace stack high-water with the existing watermark method, both inside
   the helper and across BASIC, using fresh cold keyboard-only runs and
   a large directory. For BASIC geometry, verify creation and array
   relocation with RO/CO initially absent and a second successful bind.
   For native geometry, verify X/Y/R/L exist on cold entry and no scalar
   allocation occurs. Track actual resident bytes, available BASIC memory,
   allocations and worst case over a long navigation sequence.
5. Verify arrows, Home/End/Page, no-move edges, empty folders, both
   crossing directions, cached and uncached windows, slow pending seeks,
   BREAK and Ctrl+C, BrowseOnly, mouse and scroll buttons, HELP and INFO
   reopening, directory entry/parent, mounted image transitions and a
   logical SD drive with no image mounted. Verify HOME protection and the
   existing rejected gateway cases. Run physical acceptance separately
   after VCC passes and identify the test disk by filename and source
   commit. Keep SDLEAN and MNTNAME at their current checkpoints.
