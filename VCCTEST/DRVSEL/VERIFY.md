# DRVSEL drive-selection validation

Latest candidate after DRVKEY2 (hardware accepted). DRVKEY2.DSK, DRVKEY.DSK,
HOMELIST.DSK and every earlier checkpoint are unchanged.

| Item | Value |
| --- | --- |
| HOME image | VCCTEST/DRVSEL/DRVSEL.DSK |
| Paired Utilities image | VCCTEST/DRVSEL/CFUTILS.DSK (byte-identical to HOMELIST's and DRVKEY2's) |
| Embedded browser build | FOG-261210.3 |
| Source | c6b0d7059726cdeeb47ee97516e90caf8704aae2 |
| Previous | DRVKEY2.DSK, FOG-261210.2, 6bb8047 (hardware accepted) |
| HOME SHA-256 | f49e3ac398d37c3e7f3ba20936366531b43c28a7feb49eb7857219370f78124e |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. Physical CoCo 3 acceptance pending. Unpromoted. |

Four builds from identical source (this directory and three disposable trees)
gave one HOME hash. [Manifest](BUILD.json)

## The two defects

Both ran GOSUB8 (erases the file-selection bevel and the pointer) or changed
DN, DX and DY before the selection was known to be valid.

1. A logical key 2 or 3 with no button mapped to that drive ran GOSUB8 in line
   192, then searched, then rejected.
2. A mouse click on a blank or absent button ran GOSUB8 and assigned DN, DX and
   DY in line 220 before the checks in 221 rejected it.

## The change

Validate first; share the existing transition.

    190 K=VAL(K$):D=K:IFK>3ANDK<8THENIFK>ND*2+1ORB$(K)="   "THEN130
    191 IFK>1ANDK<4THENFORD=2TOND*2+1:IFVAL(B$(D))=K THEN192ELSENEXT:GOTO130ELSEIFK<>9THEN192ELSEIFFF THENM=12:GOTO876ELSEFF=0:M=13:GOSUB174:GOTO130
    192 GOSUB8:TX=DX:TY=DY:T=DN:IFK=8THENQ=-(HD=0):GOTO249ELSEIFK<2THEN250ELSE195
    195 DN=D:GOSUB193:DR=VAL(B$(D)):GOTO225
    220 ...ELSEK=0:D=INT((CX-80)/24)*2+INT(CY/8)-2:IFD>ND*2+1THEN130
    221 IFD<2ANDPEEK(342)=191THEN130ELSEIFPEEK(342)=191ANDB$(D)<>STR$(HD)+" "THENK=1ELSEIFB$(D)="   "ORVAL(B$(D))<0ORVAL(B$(D))>3THEN130
    222 GOSUB8:TX=DX:TY=DY:T=DN:DN=D:GOSUB193:IFK THEN230ELSEDR=VAL(B$(D))

- Every selection (keys 2-7 and mouse clicks) now resolves one candidate slot in
  D and is validated before GOSUB8 or any state assignment. A rejected selection
  goes to the polling loop having touched nothing. There is no redraw or state
  restoration code.
- The logical-key search moved from 192 to 191, in front of the GOSUB8. Keys 2
  to 7 then share one transition (195), so the duplicate search-and-transition
  in 192 is gone. The blank-label test in the search is dropped: VAL of a blank
  label is 0, which never equals 2 or 3.
- The mouse route reuses GOSUB193 for DX and DY instead of recomputing them. For
  a click reaching 220 (CY 16 to 31) the result is identical.
- The modifier-click "Assign floppy" route is unchanged in behaviour: it still
  sets up DN and the SD/physical state exactly as before and goes to 230. A
  flag in K selects it after the shared setup.
- Not touched: SD keys 0, 1, 8 and 9, COPY, KILL, checksums, performance.

| | HOMELIST | DRVKEY2 | DRVSEL |
| --- | ---: | ---: | ---: |
| Resident FOG, tokenized | 17,699 | 17,700 | 17,691 |
| FOG.BAZ file payload | 17,702 | 17,703 | 17,694 |

DRVSEL is 9 bytes smaller than DRVKEY2 and 8 smaller than HOMELIST. Checked
file by file (25 of 26 files byte-identical to both DRVKEY2 and HOMELIST),
only FOG.BAZ differs. SDCX.BIN and SDCGUI.BIN are identical. Reservations
unchanged: HGP1 4,538/4,608, HGA1 242/256, sorter 1,022/1,024, host code end
13,307.

## Verification (VCC 2.1.9.3, disposable media, factory mapping)

Mapping: slot 2 = logical 2 (empty floppy), slots 3 and 5 blank, slot 4 =
logical 3 (disposable floppy with PHYSA/B/C.TXT), logical 0 and 1 are SD images.

Mouse coordinates: the host-to-CoCo pointer mapping is offset and not exactly
linear (for example host x=116 gives CX=96). The harness therefore aims in a
closed loop: it moves, reads the program's own CX and CY back, corrects, and
requires the program's own button arithmetic to name the intended slot (and CX
and CY to lie in that cell) before it clicks. Each run prints the aim result.
Valid clicks also assert DN equals the intended slot.

Assertions are those of DRVKEY2: precondition that the pointer and bevel are
visible, then HD, DR, DN, DX, DY, HM, F, OF, CX, CY, BX, BY, BASIC default
drive, last-I/O drive, lit button, listing and a SHA-256 of the whole frame are
unchanged, and pointer and bevel are still visible. A failure exits non-zero.

Sequence per run (parts mouse, key, unmapped):

- Rejected clicks on blank slot 3 and 5 and absent slots 6 and 7.
- Valid clicks on 2 (empty floppy), 4 (floppy), both SD slots and HOME.
- Rejected click on blank slot 5 after real transitions.
- Rejected keys 5, 6 and 7; valid keys 4, 2 and the HOME key.
- Modifier-click on slot 4, choose None (the assign route), then rejected key 3
  and a rejected click on slot 4 (both now unmapped).
- Valid key 2; modifier-click slot 2, choose None; rejected key 2 and key 3.

| Disk | HOME slot | Result |
| --- | ---: | --- |
| DRVKEY2 (control) | 1 | 27 failures. First failure of each class with a clean precondition: mouse slot 3 (DN, DX and frame changed, bevel 212 to 0), mouse slot 5 after transitions, key 3 unmapped, key 2 unmapped, all with the bevel 212 to 0 |
| DRVKEY2 (control) | 0 | 25 failures. Same four clean detections. Later failures cascade from the unrepaired screen |
| DRVSEL | 1 | 23 checks, 0 failures, exit 0 |
| DRVSEL | 0 | 23 checks, 0 failures, exit 0 |

The assign route (modifier-click, None) worked on both builds: the slot became
blank, so the routes through 221, 222 and 230 are exercised and the unmapped
states in the tests come from it.

Regression part sd (HOME slot 1), run on both builds with identical results:
key 4, key 8, key 9, key 4, mouse click on the SD-root button, key 4, mouse
click on the parent button. The state after every step is the same on DRVKEY2
and DRVSEL (key 8 and the root click go to SD slot 0; key 9 and the parent
click leave the physical drive selected).

Not repeated: file operations on the floppy. The valid transition (195) is
unchanged from DRVKEY2, which passed hardware testing. Floppy writes in VCC
remain unreliable (separate emulator question).

## Harness

harness (retained privately) extends the DRVKEY2 harness: closed-loop pointer aiming,
mouse and unmapped-key scenarios, a Part selector, and probe.ps1, which prints
the pointer mapping. Run:

    powershell -File VCCTEST/DRVSEL/harness/Run.ps1 -HomeDisk <HOME.DSK> -Utils <CFUTILS.DSK> -HomeSlot 0|1 -FogBytes 17691 [-Part mouse,key,unmapped,sd] [-ExpectFail]

The maintained VCCTEST/AUTOMATION files are unchanged.

## Pending, not changed here

- Batch COPY and KILL return to HOME. Robert's requirement: the source browsing
  context is the preferred return path. A later assignment.
- Floppy write discrepancy in VCC.
- BASIC's default drive after Quit was not independently confirmed on hardware.

## Physical CoCo 3 acceptance checklist

Use DRVSEL.DSK with the paired CFUTILS.DSK, arranged as for the DRVKEY2 tests.
Use disposable floppies. Repeat 1-6 with HOME in the other logical slot.

1. Boot. The HOME button is lit and the HOME listing shows.
2. Keys: press 4, 2 and the HOME key. Each lights its button and shows its
   listing, as in DRVKEY2.
3. With a file selected (bevel visible) and the pointer on the list, press a
   blank or absent button key (5, 6, 7). Nothing changes: bevel, pointer,
   highlight, heading and listing untouched.
4. Unmapped logical key: Ctrl-click a physical button and choose None. Press
   that drive's number key (2 or 3). Nothing changes. Press the other mapped
   drive's key; it still works.
5. Mouse, rejected: click a blank physical button and the empty area beyond the
   last configured button. Bevel, pointer, highlight and listing stay exactly as
   they were.
6. Mouse, valid: click every mapped button (both SD slots, HOME, each floppy,
   the empty drive). Exactly one button is lit and the listing matches. HOME
   protection is unchanged.
7. Ctrl-click an unassigned or other floppy button, assign a drive from the
   menu, then choose None. Both work as before.
8. SD root and parent buttons by mouse, and keys 8 and 9, behave as in DRVKEY2.
9. With a floppy selected, do a copy, Rename and Kill of disposable files and
   confirm they act on the displayed drive (COPY and KILL still return to HOME,
   a known pending item).
10. Plain RUN opens HOME. After a clean Quit, report ?MEM and, if possible,
    BASIC's default drive (PEEK(&H95A)) to close the DRVKEY2 gap.
