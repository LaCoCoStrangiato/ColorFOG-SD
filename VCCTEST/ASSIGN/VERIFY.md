# ASSIGN assign-floppy return behaviour

Latest candidate after OPSRET (hardware accepted). OPSRET.DSK, DRVSEL.DSK and
every earlier checkpoint are unchanged. RENAME, error translation, checksum
policy and performance code are not touched.

| Item | Value |
| --- | --- |
| HOME image | VCCTEST/ASSIGN/ASSIGN.DSK |
| Paired Utilities image | VCCTEST/ASSIGN/CFUTILS.DSK (byte-identical to OPSRET's) |
| Embedded build | FOG-261212.1 (FOGOPS.BAZ is still FOGOPS-261211.1) |
| Source | ff09828a732c371de3d2c2b2e047132adb8efc07 |
| Previous | OPSRET.DSK, FOGOPS-261211.1, 1f90670 (hardware accepted) |
| HOME SHA-256 | 74320192b916f250aafd247ff7f086be94e661386a6fbc5a7488bef678874b3a |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. Physical CoCo 3 acceptance pending. Independent Codex review pending. Unpromoted. |

Two builds from the same source and pinned inputs (`node SRC512/build.cjs
--candidate ASSIGN VCCTEST/POLISH <dir>`, two different directories) gave one
HOME hash and identical manifests. [Manifest](BUILD.json)

## Cause

The Assign-floppy dialog (FOG.BAZ 230-242) was entered after line 222 had
already moved `DN` to the clicked button, and the dialog's menu routine (750)
overwrites `T`, `TX` and `D`, so the previously active button was gone by the
time the choice was made. Measured on the OPSRET control build in VCC:

| Action | OPSRET result |
| --- | --- |
| None on the active button | `DR` stays on the unmapped drive, `DN` is the cleared button, no button lit, old listing stays (the reported defect) |
| None on an inactive button | `DN` moves to the cleared button, no button lit |
| Cancel on an inactive button | `DN` moves to the clicked button while the lit button and `DR` stay on the old one |
| Any successful assign (move, swap, different drive) | `DR` and `DN` agree but no button is lit (the button redraw at 95 wipes the highlight) |

The I/O error from the DRVSEL report did not reproduce. Moving drive 3 from
button 4 to button 3 shows "no disk" in the fixture because buttons 2 and 3 are
physical unit 0 and only unit 1 (buttons 4 and 5) holds a disk. That is the
expected physical mapping, not a defect.

## The change (FOG.BAZ only)

    222 GOSUB8:IFK THENV=D:GOTO230ELSETX=DX:TY=DY:T=DN:DN=D:GOSUB193:DR=VAL(B$(D))
    228 ...:IFDN>1ANDK<9ANDPEEK(342)=191ANDB$(DN)<>STR$(HD)+" "THENV=DN:GOTO230ELSE...
    235 IFS=0THEN790ELSEOL$=B$(V):IFS=M THEN243ELSENV=VAL(M$(S))
    240 FORI=2TOND*2+1:IFI<>V ANDB$(I)<>"   "ANDVAL(B$(I))=NV THENB$(I)=OL$
    242 NEXTI:B$(V)=STR$(NV)+" ":GOSUB95:K=9:D=V:GOTO192
    243 B$(V)="   ":IFV=DN THENK=HD:GOTO192ELSEGOSUB270:S=0:GOTO790

- The dialog target now lives in `V` (assigned before every use elsewhere, and
  not touched by the menu routine). `DN` and `DR` keep describing the browsed
  button and drive for the whole dialog.
- Cancel (S=0) goes to 790 with nothing changed.
- None on an inactive button clears and redraws only that button (270, the
  routine that draws one button) and returns through the cancel path, so there
  is no directory reload.
- None on the active button takes the existing HOME-key path (K=HD into 192,
  then 250, 249 and the shared transition 225-229). `K=HD` is the same call the
  HOME key makes.
- A successful assignment redraws the labels (95) and enters the existing
  drive-selection transition through 192 and 195 (the same one keys 2-7 use).
  That lights the new button, browses its drive and runs the DRIVE, 945 and
  listing steps already in 228 and 229, replacing the DRIVE DR,OFF, 945,
  refresh sequence that 242 and 791 carried.
- `K=9` marks the post-dialog entry. Line 228 re-opens the dialog when a
  modifier is still held and `DN>1`; `K<9` stops that after a dialog result
  (K is 0 to 8 on every other route), so choosing with Shift still down does not
  start a second dialog. This was checked with the modifier held through the
  choice (ASG_HOLD=1).
- Line 228 also sets `V=DN` for its own route into 230 (the key plus modifier
  route, where `DN` is already the target).

| | OPSRET | ASSIGN |
| --- | ---: | ---: |
| Resident FOG.BAZ, tokenized | 17,691 | 17,718 (+27) |
| FOG.BAZ file payload | 17,694 | 17,721 (+27) |
| Free granules on HOME disk | | 7 |

Checked file by file with decb, 25 of 26 files are byte-identical to OPSRET.
Only FOG.BAZ differs. SDCX.BIN, SDCGUI.BIN and FOGOPS.BAZ are unchanged, so the
native payloads and their reservations are unchanged. A first draft (sequence
243/244 with its own relight and a K=-1 marker) cost +49 and was replaced.

## Behaviour to expect

HOME means the existing HOME key: button and drive `HD`. Where a drive is moved
to a button that has no disk behind it in the fixture, the listing reads
"no disk"; that is the physical unit mapping (buttons 2 and 3 are unit 0, 4 and
5 are unit 1, odd buttons are side 1).

## Verification (VCC 2.1.9.3, disposable media, factory mapping)

Mapping: slot 2 = logical 2 (empty), slots 3 and 5 blank, slot 4 = logical 3
(disposable floppy PHYSA/B/C.TXT), logical 0 and 1 are SD images. Each scenario
records HD, DR, DN, DX, DY, BASIC's default drive, the lit button, the button
labels, the listing and the program line, and passes only if the lit button is
DN, the label of DN names DR and BASIC's default drive is DR. Cancel and
inactive-None also require every recorded value to equal the value before.

| Scenario | OPSRET control | ASSIGN |
| --- | --- | --- |
| None on the active button (button 4, then button 2) | fail: unmapped `DN`, nothing lit, old listing | passes: HOME button lit, HOME listing, default drive HOME; the cleared key is then rejected, keys 2, 3, 4 and HOME work |
| None on an inactive button | fail: `DN` moved, nothing lit | passes: identical state, only that label cleared |
| Move drive 3 from button 4 to 3 and back | fail: nothing lit | passes: new button lit, `DR` stays 3, then back to button 4 |
| Swap (assign logical 2 to the active button 4) | fail: nothing lit | passes: button 4 lit, buttons trade drives, `DR` 2 |
| Assign logical 2 to blank button 5 | not run | passes: button 5 lit, `DR` 2 ("no disk" is recovered from with key 3 and HOME) |
| Cancel on an inactive button | fail: `DN` moved | passes: state identical |
| Cancel on the active button | not run separately | passes: state identical |

Runs on ASSIGN.DSK (FogBytes 17718), counted by run:

- Normal speed, HOME in slot 1: 7 scenarios. HOME in slot 0: 7 scenarios. Modifier
  held through the choice, HOME in slot 1: 6 scenarios. Of these 20, 19 passed
  and one (none-inactive, slot 1) was invalid because the harness's modified
  click acted as a plain click and changed the selection (the harness now
  reports that as invalid); three reruns gave 2 passes and 1 repeat of that
  harness flake.
- Unthrottled (OPS_FAST), the same 20 runs: 17 passed. The three cancel runs
  timed out for a harness reason (FOG cancels while the 250 ms right-button
  press is still down, and the release then opens the file popup). Cancel passes
  at normal speed on both HOME slots and with the modifier held: 5 passes. A
  Ctrl+D cancel did not register in the harness, so that option was removed.
- DRVSEL regression scenarios (mouse, key, unmapped, sd), 1 run per HOME slot at
  normal speed: slot 1 passes with 0 failures. Slot 0 failed `unmapped` at
  `AssignNone 4` (the old helper's click acted as a plain click); three
  unthrottled reruns of that part passed with 0 failures.
- The harness still cannot open the dialog from the keyboard (Ctrl plus a digit
  does not open it in VCC on the OPSRET control either). The two lines that
  route changed (228) are covered by reasoning and by the mouse route's use of
  the same 230 and 243 code, and belong on the hardware checklist.

Not covered in VCC: the physical-floppy write path after a remap, real floppy
timing, the keyboard modifier route, and the interrupted-operation recovery.

## Harness

harness (retained privately) is the DRVSEL harness plus `scenario-assign.ps1`. Run:

    $env:DRV_SCEN='scenario-assign.ps1'   # DRVSEL's scenario.ps1 is the default
    powershell -File VCCTEST/ASSIGN/harness/Run.ps1 -HomeDisk <HOME.DSK> -Utils <CFUTILS.DSK> -HomeSlot 0|1 -FogBytes 17718 -Part none-active|none-active-2|none-inactive|move|swap|diff|cancel [-ExpectFail]

`ASG_HOLD=1` keeps the modifier held through the dialog choice. `OPS_FAST=1`
sets Throttle=0 in the fixture's private Vcc.ini only; run the cancel part
without it. The maintained VCCTEST/AUTOMATION template is unchanged.

## Pending, not changed here

- RENAME accepts invalid 8.3 names, one BACKSPACE tap can erase the whole name,
  and a Group Move to a full destination reports Error 28 without the English
  message (recorded in the OPSRET record).
- Deleted entries stay listed as `?` until removal is implemented (roadmap).

## Physical CoCo 3 acceptance checklist

Use ASSIGN.DSK with the paired CFUTILS.DSK, arranged as for the OPSRET tests,
with a disposable floppy in each physical unit you use. Repeat 2-8 with HOME in
the other logical slot. Remember the unit mapping: buttons 2 and 3 are unit 0,
buttons 4 and 5 are unit 1, odd buttons are side 1.

1. Boot. HOME is lit and shows its listing. Press the key of a floppy drive so
   its button is lit and its disk is listed.
2. Move: Shift-click (or the modifier you use) a blank button, choose that
   drive. The new button is lit and its drive is browsed (or "no disk" if
   nothing is in that unit), the old button is blank. Move it back.
3. Assign a different logical drive to a blank button. The new button is lit and
   that drive is browsed.
4. Assign the other logical drive to the lit button. The two buttons trade
   drives, the lit button stays lit and the new drive is browsed.
5. None on a button that is not lit. Only its label clears. The lit button, the
   listing and the selected file do not change and nothing reloads.
6. None on the lit button. HOME is lit and its listing shows, the cleared button
   is blank, and pressing the cleared drive's key is rejected without changing
   anything. After Quit, PEEK(&H95A) is the HOME drive.
7. Cancel the dialog on the lit button and on another button (right click,
   BREAK, Ctrl+C or Ctrl+D). Nothing changes.
8. Choose the drive with the mouse while the modifier is still held. A second
   dialog must not appear.
9. Empty-drive recovery: assign a drive to a button with no disk behind it,
   see the I/O error or "no disk", then use keys 2, 3, 4, the HOME key and mouse
   clicks. Each lights its button and shows its listing.
10. After a move, COPY a file from and to the remapped floppy and KILL a
    disposable file on it. The intended disk is used and other disks are
    unchanged.
11. Quit and plain RUN as for OPSRET. After Quit, ?MEM and `PEEK(&H95A)`.
12. If your CoCo's Shift-plus-digit route opens the dialog, try Shift+4 then
    None, and report either way.
