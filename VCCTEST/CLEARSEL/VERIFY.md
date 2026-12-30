# CLEARSEL — Clear marks from the file-operation menu (FOG-261214.2)

Unpromoted, unpushed. **Hardware-accepted** (see below); Codex's independent review completed with no source blockers.

## Physical verification

CLEARSEL (FOG-261214.2, commit 6d0923f) passed all eight physical checks. Confirmed: keyboard Clear; mouse
Clear; BREAK cancellation preserves the marks; right-click cancellation preserves the marks; clearing marks
across pages preserves selection, page, bevel and pointer; normal Info and Rename availability restored;
clean exit to BASIC. Robert's observation: "no notes... smooth."

This closes the VCC gaps listed under "Not exercised in VCC" below for BREAK, mouse right-click and mouse
Clear: the cancellation and mouse-Clear tests that VCC could not drive (State timeouts) were confirmed during
the physical acceptance. Clean-exit ?MEM readings on hardware: 624 and 666 bytes. The workload preceding each reading was not
recorded and none is assumed.

## Baseline and size

Built on MARKONE (FOG-261214.1, hardware-accepted, 17,835).

| Build | Resident FOG |
|---|---|
| MARKONE (accepted) | 17,835 |
| CLEARSEL | **17,872** (+37) |

Two builds identical. `CLEARSEL.DSK` SHA-256 `b155f4a46b27990382f4cc1d0eb74e123fd775ffd70887e7cce63f450feebf9c`.
FOGOPS, native payloads and module sizes are unchanged against MARKONE; `CFUTILS.DSK` is byte-identical
(SHA starts d8de9d8c). No ?MEM figure is claimed from VCC.

## Source change (lines 2, 550, 1150 only; `clearsel.patch`)

```
2    '* FOG-261214.1  ->  '* FOG-261214.2
550  IFFS>0THENM$(1)="Group  ":ME=ME OR288:RETURN...
  -> IFFS>0THENM$(1)="Group  ":M$(9)="Clear  ":ME=ME OR32:RETURN...
1150 R=F-OF:IF33-FF>ASC(...)...
  -> IFFS>0THENGOSUB38:S=0:GOTO790ELSER=F-OF:IF33-FF>ASC(...)...
```

How it works. The menu already builds its labels in line 505 and then lets line 550 override them for
the current selection (`Group` when FS>0). With FS>0 line 550 disabled items 6 (Rename) and 9 (Info) via
`ME OR288`. Info is the bottom position, and the menu dispatch (`ON S GOTO`, line 545) sends item 9 to
line 1150. Line 550 now relabels the bottom item `Clear  ` (same 7-character width, so the menu geometry
is unchanged) and disables only Rename (`ME OR32`); line 1150 takes the Clear action when FS>0 and the
Info action otherwise. Clear is `GOSUB38` (the routine a plain click elsewhere already uses: clears the
status text, sets FS=0, zeroes the FSET header count), then `S=0:GOTO790`, the same restore-and-redraw exit
used by the Info rejection, which ends at line 125 and redraws the selection bevel and pointer. No new
state and no new geometry. Info was already unavailable while marks exist, so nothing is lost; after
clearing it is available again.

## VCC evidence (unthrottled `OPS_FAST=1`; `harness/csrun.sh`, `logs/`)

| Check | Result |
|---|---|
| Menu with 3 marks | Labels `Group  \|  \|Copy\|Move\| \|Rename\|Kill\| \|Clear`; item 9 reads Clear, item 1 Group (c1) |
| Reachable by keyboard | One Up from Group wraps to the bottom item (S=9); disabled Rename and blank rows are skipped (c1) |
| Enter on Clear | FS 3 -> 0; menu closed, line back in the browse loop (c1) |
| Selection, page, bevel, pointer | F=2 unchanged; OF unchanged; bevel pixel count 212 unchanged; pointer position (226,69) and pointer shades unchanged (c1) |
| Status row | Pixels of the status row (y 44-61) return to exactly the pre-marking row; they differ while marked (c1) |
| Menu after Clear | Item 1 `Execute`, bottom `Info` (the FS=0 form); marking works again (FS=1) (c1) |
| Cancel with F2 (right-click) | On Clear, F2: marks kept (FS=2), menu closed, same selection and bevel; reopened menu still Group/Clear (c2-f2) |
| Cross-page (HOME, 28 entries) | Shift+Right to page 2 (OF=12), two marks, Clear: FS=0, OF=12, selection and bevel preserved (c4) |
| FS=0 menu unchanged | Item 1 not Group, Rename present, bottom `Info`; choosing Info still reaches the Info loader (lines 1150-1157) (c3) |

All reported checks PASS (`SUMMARY failures=0` for c1, c2-f2, c3, c4).

### Not exercised in VCC

- **BREAK** cancel and a real **mouse right-click** cancel. Esc is not a BREAK key in this harness (an
  earlier part's note records the same) and `Lab.Right()` is the known flaky call; both runs ended in a
  harness State timeout while the menu was still open (`logs/c2-break.log`, `logs/c2-right.log`). F2 is the
  harness's right button and drives the same branch (line 525: `K$=CHR$(4)ORK$=CHR$(3)ORBUTTON(B+1)=1`
  sets S=0 and falls to the unchanged line 535/791 path), so those results are by construction rather than
  by separate VCC runs. Confirm on hardware.
- Mouse click on the Clear item; ?MEM; clean exit.

## Behavior notes

- Clear writes the zero live count to the FSET header through line 94, as a plain-click clear already does. Line 94
  writes it on HOME (`FW$`, selected by `GOSUB948`) and then restores DR; it is not written on the browsed drive.
- Rename remains unavailable while marks exist (unchanged). Info is unavailable while marks exist
  (unchanged) and is where Clear now sits.
- Not included (separate subsequent work): yellow highlighting of marked filenames and individual
  toggle-mark deselection (ROADMAP item 20).

## Hardware checklist

1. Boot CLEARSEL.DSK; confirm FOG-261214.2.
2. Mark 3 files (Ctrl+click or Ctrl+Enter), select one of them, press Enter. The bottom item reads Clear.
3. Press Up once (wraps to Clear) and Enter: the count text clears, the list returns with the same file,
   page, bevel and pointer; open the menu again and see Execute/Info.
4. Mark two files, open the menu, move to Clear, then cancel with BREAK and with right-click;
   the marks remain (count still shown).
5. On a drive with more than one page, mark files on page 2 and Clear: still on page 2.
6. With no marks, the menu is unchanged and Info works.
7. Group with marks still works (first item).
