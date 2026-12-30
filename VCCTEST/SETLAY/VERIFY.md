# SETLAY verification

Candidate `SETLAY.DSK`: SETUP lower pane re-ordered, drive-button sounds, THEME polish, against APPLYSND (`d27ee73`). Changed: `SRC512/SETUP.BAZ`, `SRC512/THEME.BAZ`
(generator `tools/apply-edits.cjs`, patch `setlay.patch`). Resident FOG, Loader, native code, CFG format and HELP records are unchanged.
Post-build data step (`tools/set-default-font.sh`): `IBM.FNT` is copied over `FOG.FNT` on the candidate disk (identical bytes, same attributes); the label in `FOG.CFG` is left alone.

| | |
| --- | --- |
| SHA-256 | `4f984208893fe56d361995a0cb3fa196bb8a6f1ded73eb6a8582c003685c8ad3` (program build `8e0b6bdf0e622416f0eb51d232f44eb704343678ffcfc705c50bff865fd295b5` before the font copy; both builds identical; the tested disk is the final disk) |
| Markers | `SETUP-261220.9`, `THEME-261220.14`, `FOG-261220.3` |
| SETUP.BAZ | 16,120 bytes (APPLYSND 16,119, +1), 7 granules (limit about 16,125, about 5 bytes of headroom) |
| THEME.BAZ | 9,816 bytes (APPLYSND 9,943, -127), 5 granules |
| HOME | 7 free granules; resident FOG unchanged 17,664 |

## SETUP lower pane (S$ is indexed by row)
Rows: 9 Color Theme, 10 Monitor type, 11 Default Font, 12 Home Path, 13 blank, 14 Floppy Drives, 15-17 Drive 0-2 icon. Labels end in a colon at column 17 and values start at column 19.
Navigation wraps between rows 9 and 17 and skips blank rows, the Default Font row (no `S$`) and `None` drive rows; the initial row is Monitor type; returning from THEME selects Color Theme.
Mouse rows use the same numbers (205); activation (500) is re-ordered `ONT GOTO608,400,130,450,130,420,440,440,440` with the monitor row (T=2) keeping its own sound.
`DIM S$(17)`; the drive count is `S$(14)`, drive icons `S$(15..17)` (425, 427-429, 440-448, 815). The title reads `-=<Setup Utility>=-` at the same start column (13); `Loading Themes...` starts at column 11; the header text `v1.0 SD` is now `SD` at (6,3).

## Drive buttons and sounds
- The SDC icon is drawn above the "/" and "^" cells (buttons 8 and 9), which carry fixed `" / "` and `" ^ "` labels in the header (not stored in `B$`, which is written to and validated against `FOG.CFG`).
- Rejected (`PLAY P0$`): a button pair with no configured drive (2-3, 4-5, 6-7), buttons 8 and 9, the keys 7, 8, 9 as appropriate (a key above `ND*2+1`), a `None` drive row, the Default Font row and the current drive's button.
- Silent: blank rows, empty space, buttons 0 and 1 and their keys.
- 220 drops two tests (`CX>=176`, `CY>=32`) that line 200 already guarantees.

## THEME
- Title and row 4 position unchanged; the editing hint is exactly `Up/Dn  Ent Brk (Sh)`. Both hints are 19 columns wide, so each completely overwrites the other (the residue `ols` is gone).
- Ctrl+Enter edit entry and its prompt are removed: Enter is Apply (671 goes to 651; 678 deleted). Ctrl+click still works as the mouse edit entry: it chooses the destination slot (as Shift+arrow does), and a user slot starts the first field directly, with no prompt (641); a factory slot rejects.
- The popup routines (10, 15, 750-775) stay: the "Not saved" error message at 1005 uses them. The error window for the scan now starts at 609 (the P0$ read).

## VCC (mode SL, throttled so reject sounds can be sampled): 44 PASS, failures=0
SETUP: initial row, all row values (`S$` 8-17), title width, SDC icon pixels, Up/Down wrap and skips, blank rows silent, Default Font and `None` rows reject, below-list silent, absent drive pair and buttons 8 and 9 reject, keys 7/8/9 reject, keys 0/1 silent, key 2 opens its popup, click selects then opens the icon popup and a changed icon redraws, three drives and back to two update rows 14 and 17, the monitor popup opens and cancels, the Color Theme row opens THEME and `Loading Themes...` starts at column 11.
THEME: a field letter starts editing and leaving the field restores the hint line exactly (row 5 identical to entry), Cancel, Ctrl+click on a user slot starts editing without a prompt (destination slot 6, source 8), Ctrl+click on a factory slot rejects, Apply reaches the name editor, and Ctrl+Enter now simply applies and returns to SETUP on the Color Theme row.

## Not exercised
- The sounds themselves, the current-drive button rejection, visual balance of the new layout and title (Robert's evaluation), a failing Save on real media.
- The "Default Font" label in `FOG.CFG` is unchanged; SETUP's row therefore still shows that label (e.g. `FOG.FNT`) while `FOG.FNT` now holds the IBM font.

## Physical acceptance checklist
1. Boot `SETLAY.DSK`; markers `SETUP-261220.9`, `THEME-261220.14`; the IBM font is the default.
2. SETUP: rows in the order Color Theme, Monitor type, Default Font, Home Path, blank, Floppy Drives, Drive 0/1/2 icon; labels right-aligned to one colon column, values aligned; title `-=<Setup Utility>=-`; header shows `SD` only; SDC icon over the `/` and `^` cells.
3. Up/Down visits Color Theme, Monitor, Home Path, Floppy Drives and the configured drive icons only; clicking each row selects, a second click opens its popup; each setting changes and redraws as before; Color Theme opens THEME and `Loading Themes...` sits two positions left.
4. Sounds: blank rows and empty space silent; Default Font, a `None` drive row, absent drive pairs, `/` and `^` buttons play "no".
5. THEME: the editing hint reads `Up/Dn  Ent Brk (Sh)` and leaving a field restores `- keyboard controls` with nothing left over; Enter applies; Ctrl+click on a user slot starts editing; letters still start editing; Apply while editing goes to the name editor.

## Physical acceptance

Robert physically accepted SETLAY.DSK (SHA-256 `4f984208893fe56d361995a0cb3fa196bb8a6f1ded73eb6a8582c003685c8ad3`; SETUP-261220.9 16,120 bytes and THEME-261220.14 9,816 bytes, both markers confirmed; FOG-261220.3 unchanged; SETUP 7 granules, THEME 5, HOME 7 free). All five physical checks passed. Not exercised: the current-drive button reject and a failing Save on real media.
