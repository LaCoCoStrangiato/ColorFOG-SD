# RELPOL build record (release-polish candidate on INFADR; awaiting physical acceptance)

Narrow polish on the accepted INFADR checkpoint (`VCCTEST/INFADR`, tag `infadr-261224.1-hw-accepted` in the Codex checkout, untouched). Resident FOG (FOG-261224.8) and every executable other than THEME, SETUP and FHEDIT are byte-identical to INFADR. SETUP and FHEDIT changed only in their theme `DATA` line (see "Magic top-left").

| | |
| --- | --- |
| HOME | `<repo>\VCCTEST\RELPOL\RELPOL.DSK`, SHA-256 `b5820aa3ec675b24e9437652b70aa8ca4c3fc57a8c475f9925c105d213fc5480` |
| Utilities (companion) | `<repo>\VCCTEST\RELPOL\CFUTILS.DSK`, SHA-256 `0e1027e580c5b5ea9fa32724c15f0eabbced9f40c3b1ad02f3b39157bd305742` (differs from DOGLEAN's only in FHEDIT.BAZ) |
| Base images | INFADR.DSK `24183e7a…414c`, DOGLEAN CFUTILS.DSK `725f898c…7d78` (both verified before use, unchanged after) |
| Free granules | HOME 3 (unchanged), CFUTILS 44 (unchanged) |
| Media method | in-place `decb kill` + `copy` of only the changed files into copies of the base images (`tools/swap-candidate.cjs`); the other 19 HOME and 12 CFUTILS files kept payload, directory slot and granule chain |
| Reference disk | `references/FOG_CFG.DSK` SHA-256 `ccbbeb89dcfae30a6778b850e44174af01e7e3b9547263c4f506098960a87b47`, read in place, identical before and after |

## Resources
- **FOG.CFG**: 832 bytes. Extracted from the reference disk (`c3c97886…4cf0`), then Magic moved to slot 1 and Grey to slot 12 with the default theme index set to 0 (installed file `9d195a85…f285`, `SRC512/RES/FOG-RELEASE.CFG`, generator `tools/make-release-cfg.cjs`). Everything else is Robert's: 13 valid records, the eight named custom slots (Rose, BlBonnet, Banana, Plum, Aqua, Limey, Blues and Magic's former slot, now Grey) and Magic as the default theme.
- **FOG.HLP**: 6,882 bytes, `881579b5…0a39`, installed byte-for-byte as Robert supplied it. Validated against the reader's format (186 records of 37 bytes, context table unchanged, four context streams of 4/2/3/2 pages, every line at most 34 characters, end markers present). Content not rewritten.
- **Builder seeds**: `WORK/POLISH.json` `configSeed` (`RES/FOG-RELEASE.CFG`) and `help` pins, `WORK/FOG.HLP` replaced. A from-seed `build.cjs` build with these pins produces identical file contents to this candidate (HOME 23 files, CFUTILS 13); its granule layout differs, as noted for INFADR.

## Magic top-left (Robert's late request)
Slots 1-4 take their names from the `DATA` line 495 compiled into THEME, SETUP and FHEDIT, not from FOG.CFG. With Robert's approval ("edit the DATA tables too") slot 1 in those three modules is now `Magic,63,41,6,63,41,6,,14,,4,13` and Grey is slot 12 in the CFG. Consequence: SETUP's regenerated default FOG.CFG (when none exists) no longer contains Grey; the shipped CFG does.

## Module changes (tokenized bytes)
| Module | Marker | Before | After | Change |
| --- | --- | ---: | ---: | --- |
| THEME.BAZ | THEME-261225.1 | 9,704 | 9,977 | +273, 5 granules |
| SETUP.BAZ | SETUP-261225.1 | 15,943 | 15,945 | +2 (DATA slot 1), 7 granules |
| FHEDIT.BAZ (CFUTILS) | FHEDIT-261225.1 | 12,180 | 12,182 | +2 (DATA slot 1), 6 granules |

THEME behavior:
1. **Colour sample**: while a colour is being edited, columns 6-8 of row 5 (the space between L and T) are a solid block of the colour being edited (H, D and L use the preview registers 10-12 that follow the edit live; the role fields T, M, S, P and B use their role register). Line 660 reprints the command line, so the cell returns to the desktop colour (14) whenever editing ends. Lines 673, 700-701.
2. **Enter** applies the selected theme and returns to Setup (unchanged, line 651).
3. **A and a click on Apply** now apply and stay in THEME (lines 651, 920-921): the live H/D/L registers and the five role colours switch to the selected theme, THEME redraws itself, and the applied theme is remembered for the return. Edit mode keeps its existing "A saves the edited theme" behavior.
4. **Cancel is now Close.** Closing returns the theme that was applied (or the original if none was), so it never undoes an applied theme; an unapplied preview is discarded. The C, Ctrl+C and BREAK keys behave as before.
5. **Colors is now Chart.** The three labels are all five characters at column 28 (2 px from the left of the 50 px box, 8 px on the right; HPRINT cannot centre inside a box). Narrowing the boxes would also change the pressed-button art and hit tests, so it was not done.

Rows 1-3 (Setup's header) are not redrawn by an Apply in THEME. They recolor through the shared H/D/L palette registers; text drawn in a role colour there updates when Setup redraws on Close.

## Focused VCC evidence (VCC 2.1.9.3, real-time, private copies)
- Default theme: SETUP "Color Theme" shows Magic (index 0); THEME buttons: slot 1 Magic, slot 2 Blue Sky, slot 12 Grey.
- Sample: idle gap = desktop 14; editing H -> register 10, D -> 11, L -> 12, T -> its role register (2); after each, Ctrl+C restores 14.
- Apply stays: key A and a mouse click on Apply left THEME running with NP and UA set and TC/SC/MC/PC/BC switched to the selected theme (Blue Sky TC 0 -> 6, SC 13, MC 6, PC 5, BC 9).
- Close: after an Apply, key C and a mouse click on Close returned to SETUP showing the applied theme (Blue Sky, then Victory), with SV=1 (unsaved); Close after only a preview returned the earlier theme (Lime).
- Enter on a previewed theme applied it and returned to SETUP (Lime).
- Edit-mode Apply (the other branch of line 651): in a custom slot, `H`, one Up, then `A` reached the name prompt (line 655); Enter saved and returned to selection mode, still in THEME.
- Not run: Chart click (label only), FHEDIT launch, Help paging, any other module (unchanged).
- Harness corrections along the way (not product defects): Theme is SETUP row 9, built-in slots 1-4 cannot be edited, edit-mode `A` goes to the name prompt (no popup).

## Physical acceptance checklist (Pass / Fail / Other; record `?MEM` before and after)
Boot `RELPOL.DSK` with `RELPOL`'s `CFUTILS.DSK`. Initial `?MEM` at the cold BASIC prompt before RUN"FOG": ____ . Final `?MEM` after a clean exit to BASIC: ____ .
1. Cold boot: FOG-261224.8, normal HOME listing, 3 free granules, the new default colours (Magic).
2. SETUP shows Color Theme: Magic. In THEME, Magic is the top-left button and Grey the bottom-right.
3. Edit a colour (select a custom theme, press H, D, L, then T/M/S/P/B): the gap between L and T shows the colour being edited and follows Up/Down; on a composite monitor check H and L. Ctrl+C or BREAK returns the gap to the desktop colour.
4. Enter applies the selected theme and returns to Setup.
5. A and a click on Apply apply the theme and stay in THEME (the screen recolors).
6. After Apply, Close (button, C, BREAK) returns to Setup with that theme still applied and Save available; Close after only previewing leaves the previous theme.
7. The buttons read Chart, Apply and Close; check their alignment in the boxes; Chart still opens the colour chart and any key returns.
8. Edit-mode Apply (custom slot): A names and saves the edited theme, then back to selection.
9. Help (F1 in THEME and FOG): Robert's updated text displays on every page.
10. FHEDIT (Utilities) still launches and its Help pages display.
11. Clean exit to BASIC without a line 999 stop.
Waivable: Utilities with a physical floppy HOME (waived for INFADR).

## Physical acceptance result (reported by Robert via Codex, 2026-12-25)
RELPOL passed: **15 PASS, 0 FAIL, 0 OTHER**. Initial `?MEM` 499, final 518, delta +19. Later release-content adjustments (Limey/Blues swap, final FOG.HLP) are recorded in `VCCTEST/RELFIN`; this candidate's media are unchanged.
