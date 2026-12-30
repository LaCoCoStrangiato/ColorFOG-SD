# SNDFDBK verification

Candidate `SNDFDBK.DSK`: audible navigation feedback in SETUP and THEME, against THMLABEL (`31ea8d9`). Changed: `SRC512/SETUP.BAZ`, `SRC512/THEME.BAZ`
(generator `tools/apply-edits.cjs`, patch `sndfdbk.patch`). Resident FOG, Loader, native code, CFG format and HELP records are unchanged.

| | |
| --- | --- |
| SHA-256 | `132d2f15d0ef30af67e2ed2d9eab3317c7c0a155cc0f2013298c9c9d412238a3` (two builds identical; the tested disk is the final disk) |
| Markers | `SETUP-261220.7`, `THEME-261220.12`, `FOG-261220.3` |
| SETUP.BAZ | 16,106 bytes (THMLABEL 16,059, +47), 7 granules (limit about 16,125) |
| THEME.BAZ | 10,076 bytes (THMLABEL 9,793, +283), 5 granules |
| HOME | 7 free granules; resident FOG unchanged 17,664 |

## Sound convention
Valid navigation, selection and activation use the existing resident click (`EXEC43345`); rejected actions and invalid clicks use the user's "no" sound `PLAY P0$`
(the existing SETUP convention; SETUP's popups keep their existing click, `P1$` and `P0$` behaviour). Sounds fire on key events and on button release only, never from
the idle polling loops, and a held button cannot repeat (SETUP and THEME act on release / debounce with `GOSUB14`).

## SETUP
- Up/Down row navigation clicks (150/155). Selecting a row with the mouse clicked already; activating the selected row (Enter, Space, right button, or a click on the selected row) clicks once in 500; the click in 205 now only fires for a new selection so a click on the current row is not doubled. The monitor row (T=6) skips the 500 click because 400 already plays `P1$`.
- Rejected (line 506 `PLAY P0$:GOTO130`): a drive key outside the available buttons (190), a click on a blank or `None` row, which includes the Default Font row (205), a click on an unavailable drive button (220), and a click on the current drive's button (225).
- Not changed: unassigned keys (B, C, E, arrows left/right) stay silent; the Default Font row is never selected by the keyboard.

## THEME
- `P0$` is read from `FOG.CFG` (record 5 = 32-byte records 9 and 10) in the same open as the theme scan (line 609, called from 611); an absent or invalid record leaves it empty, which plays nothing.
- Click: every slot change by keyboard or mouse (840); Apply/Save by key or box (651/652); Cancel by key, box, right button or the name editor (910); a Colors click; a valid parameter letter, an accepted value, a value step, Enter or BREAK leaving a field; Enter accepting the name; popup choices (762, 770); opening and leaving Help.
- Rejected (`PLAY P0$` through 648/649): navigation past a row edge, any navigation or Ctrl+Enter, swatch click or Colors click while editing, a parameter letter or Ctrl+Enter on a factory theme (slots 1-4 are intentionally not editable), an out-of-range parameter value (typed or at Save), a quote, colon or ninth character in the name editor, and popup Cancel / BREAK / right button (as in SETUP).
- Two clicks in quick succession occur when Ctrl+Enter, Yes opens the first field (popup choice, then field start). Kept as is.

## VCC (mode SF, unthrottled): 39 PASS, failures=0
VCC cannot hear, so it checks that each affected path does exactly what it did, that rejected attempts change nothing, and that nothing errors. Run: `logs/SF-sound-input-paths.trace`.
- SETUP: Down skips the Default Font row; its click is rejected; drive keys 9 and 0 are rejected with the popup area unchanged; the monitor row opens and cancels; a drive key opens the drive popup and cancels; a blank-row click and an unavailable drive-button click are rejected; the first click on row 8 selects, the second activates, and the popup cancels.
- THEME: `P0$` read equals SETUP's (`V15T15L10O2ECV10CV6CV3C`); a row-edge move is rejected; Down and Up move; a factory slot rejects a field letter and Ctrl+Enter; a letter on a user theme starts the edit; while editing, keyboard navigation, Ctrl+Enter, a swatch click and a Colors click are all rejected with the selection unchanged and THEME still shown; an out-of-range value is rejected and stays in the field, a valid value is accepted, BREAK leaves the field; the Save popup opens and cancels back to the edit; the name editor rejects a quote and accepts a letter, and cancels with the name unchanged; the Cancel box discards the edit; Help opens and returns; the Apply box returns to SETUP.
- Harness notes: SETUP clicks erase the pointer until the next move (intentional), so SETUP comparisons use the popup area only; SETUP popups cancel on BREAK or the right button, not on Ctrl+C (which arrives as the letter C).

## Not exercised
- The sounds themselves (audible check is Robert's on hardware), including the double sound on the monitor row path and the click-then-beep on Ctrl+click of a factory swatch.
- A missing or damaged `FOG.CFG` record 5 (P0$ stays empty), a failing Save on real media.

## Physical acceptance checklist
1. Boot `SNDFDBK.DSK`; markers `SETUP-261220.7`, `THEME-261220.12`. In SETUP, Up/Down clicks once per move; Enter or a click on the selected row clicks once and opens its popup; clicking a blank row, an unavailable drive button or the current drive's button plays the "no" sound; pressing 0, 1, 8 or 9 for a drive plays "no"; the monitor row sounds as before.
2. Mouse: single clicks make one sound on release; holding a button down does not repeat it; idle makes no sound.
3. THEME: arrow keys and swatch clicks click; moving past the end of a row plays "no".
4. Type a parameter letter on a user theme: click; on a factory theme: "no". While editing, arrows, swatch clicks, the Colors button and Ctrl+Enter play "no".
5. Type an out-of-range value (for example 20 for T): "no"; a valid value, Enter, and BREAK click.
6. Save: click; in the name editor a quote or colon plays "no"; popup Cancel plays "no".
7. Cancel, Apply and Help (open and close) click.

## Physical acceptance

Robert physically accepted SNDFDBK.DSK (SHA-256 `132d2f15d0ef30af67e2ed2d9eab3317c7c0a155cc0f2013298c9c9d412238a3`; SETUP-261220.7 16,106 bytes and THEME-261220.12 10,076 bytes, both markers confirmed; FOG-261220.3 unchanged; SETUP 7 granules, THEME 5, HOME 7 free). All seven physical checks passed. Not exercised: a damaged FOG.CFG record 5 and a failing Save on real media.
