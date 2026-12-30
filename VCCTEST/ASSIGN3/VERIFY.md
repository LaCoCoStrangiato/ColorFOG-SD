# ASSIGN3 assign-floppy revision (after the ASSIGN2 audit)

Revision of ASSIGN2 after Codex's final audit. ASSIGN2 (VCCTEST/ASSIGN2), ASSIGN,
OPSRET (hardware accepted) and every earlier checkpoint are unchanged and
preserved. RENAME, error translation, checksum policy and performance code are
not touched. Unpromoted.

| Item | Value |
| --- | --- |
| HOME image | VCCTEST/ASSIGN3/ASSIGN3.DSK |
| Paired Utilities image | VCCTEST/ASSIGN3/CFUTILS.DSK (byte-identical to OPSRET's and ASSIGN's) |
| Embedded build | FOG-261212.3 (FOGOPS.BAZ is still FOGOPS-261211.1) |
| Source | the commit that adds this directory (see `git log -- VCCTEST/ASSIGN2`) |
| Previous | VCCTEST/ASSIGN2 (FOG-261212.2, 5c461b8); physical acceptance held for the regression below |
| HOME SHA-256 | dda0aed4ba25e85ce58dc67e4befe640200b9dc4e2d4a38f904575e1687b69c0 |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. Physical CoCo 3 acceptance pending. Independent Codex review pending. |

Two builds from the same source and pinned inputs (`node SRC512/build.cjs
--candidate ASSIGN3 VCCTEST/POLISH <dir>`, two directories) gave one HOME hash.
[Manifest](BUILD.json)

## Final audit regression (this revision)

Line 192 of ASSIGN2 evaluated `B$(D)` inside its modifier condition even when
`K<8` was false (Color BASIC does not short-circuit AND). After a handled
collection-media error `D` can be 128 or 255, so clicking SD Root (K=8) indexed
`B$` out of bounds. Reproduced on ASSIGN2 by setting `D=128` in RAM and clicking
SD Root: FOG left its input loop (error path) and the harness timed out. The fix
is one line:

    192 GOSUB8:IFK<2ORK>7THEN194ELSEIF(PEEK(342)AND64)=0ANDB$(D)<>STR$(HD)+" "THENV=D:GOTO230ELSE194

The range test now decides whether `B$(D)` is looked at at all. Cost +6
tokenized bytes (17,680 to 17,686), no extra initialisation. Only FOG.BAZ
differs from ASSIGN2 (payload 17,683 to 17,689); the other 25 files, including
the native payloads, are identical. Two builds gave one hash.

| Focused check (FogBytes 17686) | Result |
| --- | --- |
| `D=128`, click SD Root, nothing else | pass: SD Root opens (HM set), no error |
| Then click Up-level | pass: stays in the SD presentation |
| Ctrl+2 while browsing button 4, Cancel (normal speed) | pass, state unchanged |
| Ctrl+4 while browsing button 2, Cancel | pass |
| Ordinary digit selection (none-active scenario: keys 2, 3, 4, HOME) | pass |
| SD context, None on an inactive button | pass |

The collection media error itself was not driven (no missing-image fixture); the
state it leaves (`D` out of range) was set directly (harness part `rootd`).

## What ASSIGN2 changed (FOG.BAZ only)

| Finding | Cause in ASSIGN | Revision |
| --- | --- | --- |
| 1. Physical HOME | Line 243 set `K=HD` and went to 192. For HD 2 or 3 that reaches 195 with a stale `D` (the menu loop leaves it past the last item), so None on the active button landed on a blank button | 243 goes to **191**, the existing lookup that finds the button mapped to logical drive 2 or 3. HD 0 and 1 still fall through 191 to 192 and 250 |
| 2. Keyboard order | The key route reached the dialog at line 228, after 225-227 had already switched `DN`, `DR` and the listing | The dispatch moved to line 192, before any state changes |
| 2b. CTRL matrix | `PEEK(342)=191` is a whole-byte test. CTRL and digit 4 share keyboard column 4 (CTRL is row 6, digit 4 is row 4), so Ctrl+4 reads 175 | The keyboard test is `(PEEK(342)AND64)=0`. Ctrl+4 now opens the dialog (verified). The mouse test at 221 and 222 keeps the whole-byte compare; it only runs on a click and no digit key is down |
| 3. SD context | Line 230 ran native mode 6 on entry, destroying the SD listing before any choice | The mode 6 call is gone from 230. The committed transition already leaves the SD presentation at line 229 (`M=6-6*(K=8)`), so the existing Leave is reused. Cancel and None on an inactive button return through 791, whose HM branch refreshes the SD presentation (the path every other popup uses) |
| 4. Simplify | `K=9` marker, second cursor erase, stale cursor pixels | Below |

    192 GOSUB8:IFK>1ANDK<8AND(PEEK(342)AND64)=0ANDB$(D)<>STR$(HD)+" "THENV=D:GOTO230ELSE194
    194 TX=DX:TY=DY:T=DN:IFK=8THENQ=-(HD=0):GOTO249ELSEIFK<2THEN250ELSE195
    220 ...ELSEK=2:D=INT((CX-80)/24)*2+INT(CY/8)-2:...
    222 GOSUB8:IFK=1THENV=D:GOTO230ELSE194
    228 ...:IFDN<2THENDRIVEDR,ONELSEIFDR<>HD THENDRIVEDR,OFF
    230 T1$="Assign floppy":...                      (no M=6:GOSUB174)
    242 NEXTI:B$(V)=STR$(NV)+" ":GOSUB95:K=2:D=V:GOTO194
    243 B$(V)="   ":IFV=DN THENK=HD:GOTO191ELSEGOSUB270:S=0:GOTO790

- Both routes now decide "assign or select" before touching `DN`, `DR`, the
  highlight or the listing. The keyboard route does it in 192 (after the single
  cursor erase), the mouse route in 222. A choice re-enters at 194, the shared
  committed transition, which is also what an ordinary selection uses.
- The mouse route's ordinary click now also goes through 194 (`K=2` at 220 is
  only a routing value), which removed the duplicated `DN=D:GOSUB193:DR=...`
  from 222.
- The modifier test is gone from 228, so nothing can reopen the dialog after a
  result. That removes the `K=9`/`K<9` marker, and the "modifier still held"
  case needs no guard (checked with the modifier held through the choice).
- Second cursor erase: a successful assignment no longer re-enters 192, so the
  cursor is erased once (before the dialog), the labels are redrawn by 95, and
  the cursor is re-captured by the existing 120/128 path afterwards. None on the
  active button still passes 192's `GOSUB8` once more through 191. It runs
  before the transition's label redraws at 225, which write over that cursor
  patch, so no stale pixels survive. If you see a cursor remnant on the cleared
  button after None-on-active, tell me.
- Line 191 is entered with `K=HD`. When HD is 0 or 1 it behaves as before (HOME
  key route); when HD is 2 or 3 the existing lookup finds the HOME button.

| | OPSRET | ASSIGN | ASSIGN2 |
| --- | ---: | ---: | ---: | ---: |
| Resident FOG.BAZ, tokenized | 17,691 | 17,718 (+27) | 17,680 (-11 vs OPSRET) | **17,686** (+6 vs ASSIGN2) |
| FOG.BAZ file payload | 17,694 | 17,721 | 17,683 | 17,689 |

Checked file by file with decb, 25 of 26 files are byte-identical to OPSRET and
to ASSIGN; only FOG.BAZ differs. SDCX.BIN, SDCGUI.BIN and FOGOPS.BAZ are
unchanged, so the native payloads and reservations are unchanged.

## Verification (VCC 2.1.9.3, disposable media, factory mapping)

Run unthrottled (`OPS_FAST=1`), with normal speed for the right-click cancel
parts (the 250 ms right-click press is still down when FOG has finished
cancelling, so unthrottled the release opens the file popup; harness artifact,
recorded separately as the audit asked). Controls are the ASSIGN build
(FogBytes 17718), failing as the audit said.

| Scenario | ASSIGN control | ASSIGN2 |
| --- | --- | --- |
| Active None, HOME = logical 2 (button 2) | fail: lands on blank button 5, DR=0 | pass: DN 2, DR 2, consistent |
| Active None, HOME = logical 3 (button 4) | fail: lands on blank button 5, DR=0 | pass: DN 4, DR 3, consistent |
| Keyboard Ctrl+2 while browsing button 4: dialog open, then Cancel | fail: DR, DN, DX, default drive and lit button already changed when the dialog opened | pass: nothing changes when it opens or after Cancel |
| Keyboard Ctrl+2 while browsing button 4, then None | not run | pass: state unchanged, only label 2 cleared |
| Keyboard Ctrl+4 (shared column) while browsing button 2, then Cancel | not run | pass |
| SD root presentation (key 8), Shift+arrows, then a Ctrl-clicked file; Ctrl-click inactive button 2 and choose None | fail: HM 1 to 0 and the listing array changed (SD presentation destroyed) | pass: same listing pixels, HM and selection state |
| Same, Cancel (normal speed) | not run | pass |
| None on active (SD HOME slot 1), none-active-2 | | pass |
| None inactive, move 4 to 3 and back, swap, assign to blank button 5 | | pass |
| Move and swap with the modifier held through the choice | | pass (no second dialog) |
| Cancel on inactive and active buttons (normal speed) | | pass |
| DRVSEL regression: mouse | | pass |
| DRVSEL regression: key, unmapped, sd | | pass (0 failures each) |

HD 2 and 3 are set in the running VCC (harness `Poke.cs` writes the BASIC
variable `HD` after FOG has started from an SD slot). A genuine floppy boot
(`DRIVE2:RUN"FOG"` with the home image as FD-502 drive 0) was tried first but
FOG did not start in that fixture, so it is not used; the logic exercised is
identical because HD is only read from that variable.

Marked files and later page: the SD fixture has 30 filler `.DSK` entries
(`ASG_FILES=30`); Shift+arrows move the listing (hash changes), a Ctrl-click
changes it again (the mark/selection), and the listing region is compared pixel
for pixel (excluding the pointer) after the dialog. Native paging beyond what
the hash shows, and the exact page number, are not read out; that part is
checked by eye on hardware (checklist 5 and 6).

Run counts (ASSIGN2, FogBytes 17680; ASSIGN3 focused runs 17686): one run per distinct scenario above; no
scenario needed more than one run except `move` and `diff`, which hung once in
the harness shell (VCC left running) and passed when rerun, and DRVSEL `mouse`,
which needs about 5 minutes unthrottled.

The SD fixture checks native SD selection and marks, not marks on a mounted-disk
page; checklist 4b covers that on hardware, with the physical HOME boot (7) and
the remapped-floppy COPY and KILL write test (10).

Not covered in VCC: the physical-floppy write path after a remap, real floppy
timing, a real floppy boot with HOME on logical 2 or 3, and the unthrottled
right-click-release artifact (documented, not part of this change).

## Harness

harness (retained privately) is the ASSIGN harness plus: `scenario-assign.ps1` parts
`phys2`, `phys3`, `kbd` (env `KBD_ACTIVE`, `KBD_CTRL` virtual-key codes,
`KBD_NONE=1` answers None instead of Cancel), `sd-cancel`, `sd-none`;
`Poke.cs`; `ASG_FILES=n` in New-Fixture.ps1; HomeSlot 2 and 3 fixtures in
New-Fixture.ps1 (not used successfully, see above). Run:

    $env:DRV_SCEN='scenario-assign.ps1'; $env:OPS_FAST='1'
    powershell -File VCCTEST/ASSIGN3/harness/Run.ps1 -HomeDisk <HOME.DSK> -Utils <CFUTILS.DSK> -HomeSlot 1 -FogBytes 17686 -Part rootd|phys2|phys3|kbd|sd-none|sd-cancel|none-active|none-inactive|move|swap|diff|cancel

## Pending, not changed here

- Right-click cancel while unthrottled opens the file popup on release (the main
  polling loop treats the release as a new action). Documented; not part of this
  assignment.
- RENAME accepts invalid 8.3 names, one BACKSPACE tap can erase the whole name,
  and a Group Move to a full destination reports Error 28 without the English
  message (recorded in the OPSRET record).

## Physical CoCo 3 acceptance checklist

Use ASSIGN3.DSK with the paired CFUTILS.DSK, arranged as for OPSRET, with a
disposable floppy in each physical unit you use. Buttons 2 and 3 are unit 0,
buttons 4 and 5 are unit 1, odd buttons are side 1. Repeat 2-8 with HOME in the
other SD slot.

1. Boot. HOME is lit and shows its listing. Press the key of a floppy drive so
   its button is lit and its disk is listed.
2. Move: Ctrl-click a blank button and choose that drive. The new button is lit
   and browsed, the old button is blank. Move it back.
3. Assign a different logical drive to a blank button: new button lit, that
   drive browsed.
4. Assign the other logical drive to the lit button: the buttons trade drives,
   the lit button stays lit.
4b. Mounted-disk context: open a mounted disk with more than one page of files,
   go to a later page, select a file and mark two or more. Press Ctrl+4 (the
   shared-column key) while that drive is browsed and choose Cancel. Repeat with
   Ctrl+digit of another mapped drive. Drive, page, selection and marks must be
   exactly as before.
5. SD context: press 8 (SD root), go into a nested directory, move to a later
   page, select a file and mark one or two with Ctrl-click. Ctrl-click a floppy
   button and Cancel; then again and choose None on an inactive button. The SD
   directory, page, selection and marks must be exactly as before.
6. Keyboard: while browsing one drive press Ctrl+digit of another mapped drive
   (try 2, 3, 4 and 5). The dialog opens without the browsed drive, button,
   listing, page, selection or marks changing. Cancel, then repeat and choose
   None on that other button: nothing but its label changes.
7. None on the lit button, with HOME on an SD slot and with HOME booted from
   physical drive 2 or 3 (required): HOME is lit with its listing, the cleared
   button is blank, and pressing its key is rejected. After Quit,
   PEEK(&H95A) is the HOME drive.
8. Choose the drive while the modifier is still held: no second dialog.
9. Empty-drive recovery: assign a drive to a button with no disk, see the error
   or "no disk", then use keys 2, 3, 4, HOME and mouse clicks.
10. After a move, COPY a file from and to the remapped floppy and KILL a
    disposable file on it. The intended disk is used.
11. Watch the pointer after a successful assignment and after None on the lit
    button: no stale pointer pixels on the button labels.
12. Quit and plain RUN as for OPSRET; record `?MEM` and `PEEK(&H95A)`.
