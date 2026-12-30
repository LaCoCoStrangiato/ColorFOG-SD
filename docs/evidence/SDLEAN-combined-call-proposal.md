# SDLEAN combined guarded call proposal

This is a review proposal for Claude. The control is the hardware-accepted
SDLEAN.DSK, FOG-261208.3, source 08264b2. VCC ran the accepted control.
The proposals below were tokenized, assembled and linked in scratch.
Timing and stack changes for the proposed code are estimates.
[SDLEAN verification](../../VCCTEST/SDLEAN/VERIFY.md)

## What the trace shows

On a settled SD root folder move, the accepted program took 580.350 ms
from key recognition at $B68F to resumed polling after $A566. The earlier
matched SDLEAN result was 581.1 ms. There were two guarded calls and
one string byte allocated, for the key.

| Phase | Existing entry | Elapsed in fresh trace |
| --- | --- | ---: |
| First guard through return | BASIC 123/175, native Event | 88.521 ms |
| First guard through HGP1 entry | $7F06 to $4010 | 82.771 ms |
| Second guard through return | BASIC 131/176–178/175, native Paint | 105.410 ms |
| Second guard through HGP1 entry | $7F06 to $4010 | 82.719 ms |
| Old bevel erase and cursor restoration | BASIC 8, from line entry to GOSUB return | 52.4 ms |
| Name and footer HPRINT | BASIC 125 | 22.255 ms and 58.802 ms |

The settled move preserves the displayed window. Its Event performs
no host request after it has obtained a valid window snapshot.
The old path dispatches back through BASIC, erases the bevel and
makes another guarded call to publish the selected entry.
[BASIC](../../SRC512/FOG.BAZ) [Event](../../SRC512/ML/SRC/GUIFLOW.ASM)

## Proposed control flow

Keep BASIC polling and OP16 command 8 at line 123. Inside Event,
reuse the existing `RequestWindow` branch reached only after the
public window is valid, there is no pending or grid-dirty flag,
and WANT matches DSTART. This route checks KEYCODE for real
keyboard input and requires a nonempty ICOUNT. Reuse `PaintSelection`
at that point and return to BASIC through the original guard.
The existing HGP1 `Info` already checked the host signature and
version, generation, public bounds and window state in this guarded
transaction. The same-window branch issues no intervening controller
request and returns to no BASIC code before publication. The second
Info read is redundant on that branch.

```asm
        ; RequestWindow, after matching WANT with DSTART
        jsr Cmp4
        beq SameWindow
RequestHost
        ; existing request, Info and HeaderDirty path
SameWindow tst >KEYCODE
        lbeq HeaderDirty
        tst >ICOUNT
        lbeq HeaderDirty
        jsr PaintSelection
        tst >STATUS
        lbne NoWork
        ldy >INPUTPTR
        ldb #33
        jmp Pack8
```

The only non-Event caller of `RequestWindow` is mouse `BrowseOnly`.
Clear its existing KEYCODE scratch before it calls `RequestWindow`
so it takes the previous header route even after a keyboard move.
The BASIC up/down scrollbar buttons at 160 and 165 already submit
command 8 with K=0. They also take the previous header route and
have no new completion handling.

```asm
BrowseOnly ldb >SAVEDCMD
        cmpb #14
        lbeq FlowReturn
        clr >KEYCODE
        jsr RequestWindow
        ; existing browsing-only footer status
```

Preserve selection ordinal, count, origin, thumb, path, selected
record, image flag, footer and generation publication. Preserve the
old BX/BY through publication so BASIC can erase the correct bevel.
After `Thumb`, command 8 returns without native coordinate math.
Regular command 2 enters `PublishCoords` as before.

```asm
        jsr Thumb
        lda >SAVEDCMD
        cmpa #8
        bne PublishCoords
        rts
PublishCoords ldd >SHOWN
        ; existing native coordinate routine
```

Use the existing numeric input N as the synchronous completion result.
`ReadN` has validated its live scalar location, and command 8 accepts
input only through 32. Successful fused publication returns 33.
A failed publication leaves STATUS to the original BASIC line 175
error route. No acknowledgement is packed on that path.

```basic
123 K=INSTR(C$,K$):IFHM THENN=K:K=ASC(K$):M=8:GOSUB175:K=N:IFK=33THENGOSUB8:GOSUB173:GOTO125
```

Line 8 restores the cursor background and erases the previous bevel.
Line 173 with 36 computes the new coordinates from the published F and
OF. Line 125 then renders the name, footer, bevel and cursor as usual.
This geometry calculation replaces native coordinate publication for
this route. BASIC and native each retain the same full-page paths.

## Integrity, sizing and timing

The complete `GATE16 → checked host router → HGA1 adapter → HGP1`
chain still runs at the outer entry. Preserve the active-call,
busy and stack checks, the MMU mapping checks, signature/version and
checksum checks, and interrupt/register restoration. The 256-byte
adapter clearance check still runs. No BASIC ROM graphics, interpreter
return or second outer gateway entry occurs during the fused native
work. `Entry` still clears transient destination slots. `ReadN`
validates N, and `BindHeader` independently resolves the live BASIC
outputs and checks their heap ranges and overlap. `PathText` and the
selected-record lookup remain on the existing checked compose path.
[GATE16](../../SRC512/ML/SRC/GATE16.ASM)
[Router](../../SRC512/ML/SRC/ROUTER.ASM)
[Adapter](../../SRC512/ML/SRC/ADAPTER.ASM)
[Binding](../../SRC512/ML/SRC/GUIBIND.ASM)

| Scratch layout | BASIC tokens | HGP1 bytes | Native room | Result |
| --- | ---: | ---: | ---: | --- |
| Accepted SDLEAN | 17,751 | 4,557 | 51 | Control |
| Reuse BASIC geometry | 17,773 (+22) | 4,604 (+47) | 4 | Full scratch link passed |
| Keep native geometry and save/restore BX/BY with existing BASIC scalars | 17,815 (+64) | 4,594 (+37) | 14 | Full scratch link passed |
| Earlier layout with a second explicit Info query before fused paint | 17,773 (+22) | 4,633 (+76) | 25 over | Exceeds reservation |

The passing layouts used the existing 4,608-byte HGP1 reservation,
adapter reservation and host code range, and passed the existing native
link checks. The source delta shown here leaves the 3,000-byte BASIC
string reservation intact. The geometry-saving alternative uses X/Y
for the old coordinates and R/L for the new coordinates while calling
line 8. It increases BASIC residency and introduces extra assignments
to keep native geometry. The mounted copy removal proposed separately
would recover 12 BASIC bytes independently.

The predicted steady SD-folder time with BASIC geometry is **475–495 ms**
on this fixture. The trace accounts for 82.7 ms from one eliminated
guard, about 27 ms in pre-erase dispatch and 31 ms between erase return
and the second gateway. It also avoids that second BASIC return and
repeat Info slice. Existing BASIC geometry consumed 49.3 ms on the
mounted control. Include that cost, the completion test and the
remaining jumps in the forecast. One byte of ordinary key allocation
should remain. No proposed timing has been measured in execution.

The fresh control's minimum native clearance was 768 bytes in Event
and 747 in Paint. The earlier accepted matched traces recorded
733 bytes for steady native work and 719 for full refresh. The
combined branch adds a 2-byte JSR return address inside Event. The
22 BASIC bytes raise the array end. RO and CO already exist in source
and could first be allocated on this route, costing up to 14 bytes
if they were both absent. Applying those deductions to the earlier
733-byte sample gives a conservative projection of about 695 bytes.
Measure the actual minimum during verification. Keep the 256-byte
guard and test the old separate full-refresh route with the larger
resident program. [SDLEAN stack measurements](../../VCCTEST/SDLEAN/VERIFY.md)

## Review and regression checks

- Confirm `Info` has established IGEN, ICOUNT and ISTART immediately
  before the successful same-window branch. Confirm no IRQ-side owner
  mutates native directory metadata between Event and publication.
  Validate that both record and path queries keep their current checks.
- Test ordinary arrows and same-window Home/End/Page keys, both page
  crossings, cached and uncached pages, pending seeks, Break and
  cancellation recovery. Test edges that should do nothing, including
  empty directories and the last selectable item. Mouse clicks,
  scrollbar buttons, image mounts and INFO should preserve their
  existing routes.
- Compare settled desktop pixels and selection facts through both
  modes, Uplevel, HELP and INFO returns. Include a very large directory
  and a nonzero window origin to exercise BASIC geometry on large
  ordinals.
- Confirm actual gate counts, byte and stack limits, and status routes
  in disposable VCC tests after implementation approval. Include the
  established bad-state cases for the outer guard and invalid binding.
  Keep BASIC `1090` as the same terminal error path. On a publication
  failure the old route has already erased the bevel, while the fused
  route reaches `1090` before erasing it. Both switch to the existing
  text diagnostic.
- Retain this proposal for Claude's independent review before any
  implementation. SDLEAN remains the hardware reference and no
  candidate was produced by the investigation.
