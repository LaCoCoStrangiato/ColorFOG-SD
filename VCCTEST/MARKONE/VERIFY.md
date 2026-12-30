# MARKONE — Ctrl+click and Ctrl+Enter mark the selected file (FOG-261214.1)

Unpromoted, unpushed. **Hardware-accepted** (see Hardware acceptance below); Codex completed its review before physical acceptance.

## Hardware acceptance

Robert completed physical verification of MARKONE (FOG-261214.1, source commit 49426e2). All 14 physical
checks passed, including the inherited PTRERA correction, single-file Group creation, keyboard marking,
actual 24-file marking across pages, rejection of the 25th mark, and pointer/bevel alignment. Robert
reports that keyboard navigation in list mode works very well.

Clean-exit memory observations on hardware:

- 661 bytes after extensive browsing.
- 710 bytes after RUN and an immediate clean exit.
- 654 bytes after Quit with 24 files marked.

The VCC-based expectation of about 689 (below) was not borne out and is superseded by these observations.

### Correction: archived VCC memory log

`logs/m6.log` identifies the build as FOG-261213.8, which is **PTRERA**, not MARKONE; its `?MEM` of 710
belongs to PTRERA. The 696 previously reported for MARKONE was therefore not independently verified and
must not be treated as a MARKONE VCC measurement. The hardware observations above are the recorded
memory figures for MARKONE.

## Usability observation (from physical testing)

There is no obvious keyboard method to clear all marks without changing drives. Recorded for the visual
marking and individual deselection work (ROADMAP item 20): use the bottom position of the file-operation
menu for a Clear List action when FS>0, preferably reusing GOSUB38 and the existing restoration path.

## Baseline

Built on the committed source `330d673`, which is PTRERA (FOG-261213.8, resident 17,821). The
hardware-accepted ALLOCC is 17,815, so MARKONE also carries PTRERA's unaccepted line 130
pointer-erase change (+6). Cost of this change alone: **+14**. Against accepted ALLOCC: **+20**.

| Build | Resident FOG | VCC clean-exit ?MEM |
|---|---|---|
| ALLOCC (accepted) | 17,815 | 716 (hardware: 709) |
| PTRERA | 17,821 | 710 |
| MARKONE | 17,835 | not verified in VCC (archived m6.log is PTRERA); hardware 710 after RUN and clean exit |

The earlier expectation that VCC ?MEM tracks resident size byte for byte (hardware about 689) was not borne out; see Hardware acceptance.

## Source change (lines 2, 30, 298 only; `markone.patch`)

```
2   '* FOG-261213.8                  ->  '* FOG-261214.1
30  ...F=N:IFPEEK(342)=191THENIFLEFT$...   ->  ...F=N:IF(PEEK(342)AND64)=0THENIFLEFT$...
298 ...ELSEIFN=F THEN500ELSEGOSUB30:GOTO125
                                   ->  ...ELSEIFN=F ANDPEEK(342)AND64THEN500ELSEGOSUB30:GOTO125
```

Why it works: the `N=F` test sent a click on the selected file to the menu before line 30, the
only place that tests Ctrl, could run. Line 298 now goes to the menu only when Ctrl is up
(`N=F AND PEEK(342) AND 64` is nonzero only for N=F with bit 6 set). With Ctrl held, a click or
Enter on the selected file reaches `GOSUB30` and the existing marking path, so every existing
restriction and the duplicate rejection apply unchanged.

Ctrl convention: line 30 used the whole-byte test `PEEK(342)=191`, which fails when another key
in keyboard column 4 is held (CTRL shares it with digit 4, as found in ASSIGN2). Line 190 uses
the bit mask. Lines 30 and 298 now both use the mask, so dispatch and marking always agree.
Lines 221, 300, 661 and 673 keep the old test; changing them would be a keyboard refactor.

Size: line 30 +3, line 298 +11. Two builds identical. `MARKONE.DSK` SHA-256
`60ead63a8c29d0c4c48d395589fb548d59a70778865bcc3403fb0ab3be8ed707`. FOGOPS, native payloads
and module sizes unchanged against PTRERA; `CFUTILS.DSK` byte-identical (SHA starts d8de9d8c).

## VCC evidence (unthrottled; `harness/mkrun.sh`, `logs/`; scenarios `markone` steps m1-m6)

Every step below reported PASS. Ctrl is held through the harness's Ctrl matrix check.

| # | Requirement | Result |
|---|---|---|
| 1 | Mark the initially selected file, multi-file disk | Ctrl+click on the selected first file: FS=1, F=1, no menu, text "1 file selected" (m1) |
| 2 | Mark the sole file, SD image mounted through FOG | `ONE.DSK` mounted via keyboard in the SD root: FC=1, Ctrl+click marks it (FS=1) (m3) |
| 3 | Single-entry .FOG, reopen, verify reference | Group menu item with FS=1 reached the filename editor; typed ONE; `ONE.FOG` saved on HOME. Contents (`fixtures/ONE.FOG`): `SOLO.TXT` + `SD` + path length 9 + type 129, then `/MANY.DSK`. Reopened from the HOME listing: FF=1, FC=1, entry SOLO.TXT (m3, m3b) |
| 4 | Mark subsequent files | FS 1, 2, 3 with "2 files selected", "3 files selected" (m1) |
| 5 | Duplicate rejection | Selected and marked: FS unchanged, no menu. Not selected and marked: FS unchanged, F moves to it, as before (m1, m3) |
| 6 | Ctrl+Enter | Marks the selected file; repeat is rejected; next file marks (FS=2) (m2) |
| 7 | Ordinary behavior | Plain click on the selected file opens the menu and keeps marks; plain click on another file clears marks; plain Enter, F2 and right-click open the menu (m1, m1b, m2) |
| 8 | Bevel, pointer, count, list | Bevel pixel count 212 unchanged by marking; pointer shades normal; counts correct; selection-list display (line 815) opens, closes with Enter and keeps FS=3 (m1) |
| 9 | Restrictions | FS=24: Ctrl+click on a selected or other file adds nothing, no menu (m4). Deleted entry `?ONE.TXT`: not marked, no menu (m5). Collection view (FF=1): Ctrl+click and Ctrl+Enter reject, no menu (m3b) |
| 10 | Clean exit and ?MEM | Exit and Y reached BASIC (m6). The ?MEM in m6.log is PTRERA's (710), so no MARKONE VCC ?MEM is claimed; see Hardware acceptance |

Notes:
- The first `m3` run's "ONE.FOG listed on HOME FAIL" is a harness search error (ONE.FOG is on
  page 2 of the 28-entry HOME listing); `m3b` and a `decb dir` of the HOME image confirm it.
- `m1` stopped at the harness time limit after its last passing check; `m1b` covers the rest.
- The selection-list close leaves the status row blank (count text not redrawn). This is existing
  behavior of untouched lines 810-815.

## Behavior changes to be aware of

- Ctrl+click or Ctrl+Enter on the selected, already-marked file now gives the duplicate rejection
  instead of opening the menu. Plain click, Enter and right-click still open it.
- Inside a collection (FF=1) Ctrl+click on the selected entry now beeps (marking is disabled there)
  instead of opening the menu.
- Ctrl+Enter is a new keyboard marking route (approved).
- Floppy sources can be marked but GROUP still rejects them ("Floppy source rejected"); a group
  also needs the source image mounted through FOG. Neither depends on this change.

## Deferred

Individual deselection (Ctrl+click on a marked file removes it) is deferred; see ROADMAP item 20.

## Not tested

Hardware. FS=24 was set by poking FS (24 real clicks not repeated). HM (SD directory) views are
unaffected: line 298 returns to the native before the changed test.

## Hardware checklist

1. Boot MARKONE.DSK; confirm FOG-261214.1.
2. Floppy or SD image with several files: Ctrl+click the initially selected first file; expect
   "1 file selected" and no menu. Ctrl+click further files; counts rise.
3. Ctrl+click an already marked file (selected and not selected): beeps, count unchanged.
4. Ctrl+Enter on the selected file marks it; plain Enter opens the menu.
5. Plain click on the selected file, right-click and F2 open the menu; plain click elsewhere clears marks.
6. Mount an SD image with exactly one file through FOG, Ctrl+click it, open the menu, choose Group,
   name it, then open the new .FOG and confirm the single entry.
7. In a collection, Ctrl+click is rejected. Marks never apply to deleted (`?`) entries.
8. Click the selection-list button with marks; Enter closes it and the marks remain.
9. Exit cleanly and record ?MEM (hardware result recorded above: 710 after RUN and clean exit).
