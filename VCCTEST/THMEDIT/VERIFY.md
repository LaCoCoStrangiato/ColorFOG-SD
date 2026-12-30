# THMEDIT — THEME edit mode: Cancel returns to selection, Save/Cancel buttons, dimmed controls, row 6 label

Unpromoted, unpushed, not staged; awaiting Robert's physical acceptance. Baseline: hardware-accepted THMLOAD, commit `d89b20d`. Only `SRC512/THEME.BAZ` changed ([thmedit.patch](thmedit.patch), reproducible with [tools/apply-edits.cjs](tools/apply-edits.cjs)); SETUP, resident FOG, the Loader, native code, `FHEDIT.BAZ`, the CFG format, HELP records and Utilities are untouched. Implements ROADMAP item 31 (the consolidated requirements).

## Candidate

| Item | Value |
| --- | --- |
| **Physical acceptance disk** | `<repo>\VCCTEST\THMEDIT\THMEDIT.DSK` (SHA-256 `291fde6c7be54901505f972d1fcddd105694f20d658812251a72cf552410c935`, two builds identical; the tested disk is this disk) |
| Companion | `VCCTEST/THMEDIT/CFUTILS.DSK` (`d8de9d8c…1092`, byte-identical to POPLEAN and THMLOAD) |
| Markers | `THEME-261220.10` (THEME.BAZ line 2); `SETUP-261220.6` and resident FOG `FOG-261220.3` unchanged (17,664) |
| Build | `node SRC512/build.cjs --candidate THMEDIT VCCTEST/POLISH <empty dir>`; [BUILD.json](BUILD.json) |

## Sizes

| | THMLOAD | THMEDIT | Change |
| --- | ---: | ---: | ---: |
| SETUP.BAZ | 16,059 | 16,059 | 0 |
| THEME.BAZ | 9,694 | **9,658** | **−36** |

Granules: SETUP **7**, THEME **5** (unchanged); HOME disk free 7 granules (16,128 bytes). The removed legend text and the absence of any dirty-state code more than pay for the new handler.

## Source changes (THEME.BAZ)

| Item | Change |
| --- | --- |
| Cancel | New line 910 is the single Cancel handler: `IFES=0THEN900ELSEES=0:GOSUB14:HCOLORTC,14:GOSUB833:GOSUB630:GOTO660`. Outside an edit session it is exactly the old exit to SETUP (900). During one it ends the session without writing anything (`R()` changes only at 658): `GOSUB630` reloads the working colours from the saved theme and repaints the swatch, `GOSUB833` redraws the selection labels normally, `GOSUB14` waits for the mouse buttons so a held button cannot cancel twice, and 660 restores the top pane. Every Cancel entry point now goes to 910: the C key and BREAK (671), the Cancel box (684), the right button (683) and Ctrl+C in the name editor (655). Field-level BREAK (668/674) is unchanged. |
| Save | The Apply button reads **Save** during editing (`MID$("Apply Save  ",1-6*(ES<>0),6)`), drawn by line 38 together with the Colors button, so the label follows `ES` on every redraw path (session start 665, Save/Cancel through 630, error recovery). Save stays enabled; there is no change test. The confirmation popup (652) reads `Save <name>?` with buttons `Save`/`Cancel` (keys S and C); the existing name editor remains part of Save, so renaming, copying and modifying all work. The A key and the Apply box still start Save. Saving still writes the slot only; adoption into SETUP remains the Apply path outside an edit session. |
| Dimming | When you answer Yes to `Edit … theme?` (641) the unselected theme names are redrawn in grey 8 with the existing label routine 833 (the selected name keeps its colour; the Colors button was already grey). Save redraws them through 830/833 and Cancel through 910. Help opened during an edit redraws the grid in 385, which now dims it again (`IFES THENHCOLOR8,14:GOSUB833`). Grid input stays blocked by the existing `ES` tests. |
| Legend and field label | Line 660 no longer prints `Apply  Cancel`; it clears row 6. The field label (`Highlight`, `Menu background`, …) moved from row 4 to row 6 (667), so the title `-=<Theme Editor>=-` stays on row 4. The key hints `UP/DOWN SHIFT ENTER BREAK`, which used row 6, now sit on row 5 to the right of `Now:`. Leaving the field (Enter on an empty entry, field BREAK, Save, Cancel, the Apply prompt's Cancel) goes through 660, which clears row 6, so no label stays; leaving THEME clears rows 5–6 as before (902; the old row-4 cleanup in 901 is no longer needed). Keyboard shortcuts are unchanged. |
| Name-field residue | Found by the VCC check below: a name editor cancelled with Ctrl+C left the editor's two blank cells at columns 15–16 of the swatch, which the redraw (it started at column 17) did not cover. Line 26 now prints those two cells itself (`HPRINT(15,13),"  "+…`); the normal swatch is pixel-identical. |

## VCC (unthrottled; fixture-local ini; harness (retained privately), trace in logs (retained privately))

Mode **J**, one THEME session on slot 8 (Plum), `SUMMARY failures=0` (26 PASS lines). "Normal controls" means: the whole top-and-lower region hash (rows 4–23) equals the hash taken before editing, the Colors button is in theme text colour, no grey dimmed label pixels remain in the grid, row 6 is blank, and `ES=0`.

| Check | Result |
| --- | --- |
| Entry | Normal controls; row 6 blank (the legend is gone) |
| Edit starts (Ctrl+Enter, Yes) | `ES=1`; Colors greyed; 1,223 dimmed label pixels; the Apply/Save label cell changed; the field label is on row 6 (187 pixels) and the title on row 4 unchanged (278 pixels) |
| Field-level BREAK (Ctrl+C) | Session continues (`ES=1`, `EA=0`); row 6 cleared; controls still dimmed |
| **Save with no change** | The Save prompt opens; the name editor follows; Enter saves; slot unchanged; **region hash identical to the entry hash**, controls normal |
| **Name-only change** | Backspace ×4, `Q`, Enter: `F$(8)="Q"`, `U()` unchanged, `ES=0`, controls normal |
| **Copy without colour change** | Shift+Left sets destination 7 with source 8; edit, Save, Enter: `SN=TN=7`, `F$(7)="Q"`, `U()` equals slot 8's; controls normal |
| **Cancel with a pending change** | `U(10)` set to 3, then Cancel: stays in THEME, `U(10)` and all of `U()` back to the saved values, `ES=0`, **region hash identical to the pre-edit hash**, controls normal |
| Right button during an edit | Edit cancelled, still in THEME (no exit), controls normal, hash identical |
| Ctrl+C in the name editor | Edit cancelled, still in THEME, `F$(7)` unchanged, hash identical (this found the residue above; passes after the fix) |
| Help during an edit, then Cancel | Help returns with the labels dimmed again (1,129 pixels; slots 7 and 8 now carry the shorter name `Q`); after Cancel the controls are normal and only rows 8, 15 and 16 differ, which is the SETUP text Help clears (known and accepted since DRAWLEAN) |
| Cancel in selection mode | Returns to SETUP |

Saving a slot and adopting a theme stay distinct: the Save checks end in THEME with `SN=TN`; the adoption path (Apply outside editing) was not changed.

## Not exercised

- The Save write failing on real media, and the Colors chart (blocked during editing by the existing `ES` test).
- Cancel by clicking the Cancel box (the mouse hit box is unchanged and routes to 910, as the right-button test does); the Apply box likewise.
- Whether the Save popup's S key feels right against the old A key (A still starts Save from the main screen).

## Physical acceptance checklist

1. Boot `THMEDIT.DSK`; marker `THEME-261220.10`. Open THEME: row 6 is empty (no `Apply Cancel` legend); the Apply and Cancel buttons are in the swatch as before.
2. Ctrl+Enter or Ctrl+click a user theme, Yes: the other theme names and the Colors button go grey, the Apply button reads **Save**, and the field name (for example `Highlight`) appears on row 6 with the key hints beside `Now:`; the title stays on row 4.
3. Press Enter with nothing typed, or BREAK: the row 6 label disappears and you can pick another field. Choose a field, type a number, Enter: the label stays while you are in the field.
4. Change a colour, then Cancel (key C, the Cancel box, or the right button): the colours return to the saved theme, you stay in THEME, and the names, Colors button and Apply label are normal again. Cancel again: back to SETUP.
5. Save with no colour change: Save, Enter at the name editor: the theme is rewritten unchanged. Repeat with a new name only. Repeat after Shift+arrow chose a different destination slot: the theme is copied there.
6. In the name editor press Ctrl+C: the edit is cancelled and you are back in selection with no leftover letters in the swatch.
7. Open Help (F1 or `?`) during an edit and leave it: the names are still grey.
8. Use (Apply outside editing) still takes the theme into SETUP.

## Physical acceptance

Robert physically accepted THMEDIT.DSK (SHA-256 `291fde6c7be54901505f972d1fcddd105694f20d658812251a72cf552410c935`; THEME-261220.10 9,658 bytes; SETUP-261220.6 16,059 and FOG-261220.3 unchanged). THEME-261220.10 confirmed and all eight physical checks passed. Robert noted that entering edit mode automatically when a variable name is typed works well and that the Apply/Save transition is a good visual cue. SETUP 7 granules and THEME 5, unchanged. Not exercised: a Save failing on real media, clicking the Cancel and Apply boxes.
