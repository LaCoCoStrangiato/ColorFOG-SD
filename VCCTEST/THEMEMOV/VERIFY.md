# THEMEMOV — theme selection, preview, editing and the Colors chart move from SETUP into THEME

**Physically accepted by Robert (see Physical acceptance below).** Unpromoted, unpushed. Corrected after Codex's reviews and Robert's visual corrections. Baseline: hardware-accepted MEMTRIM, commit `7ff5a6e` (FOG-261220.3). Only `SRC512/SETUP.BAZ` and `SRC512/THEME.BAZ` changed ([thememov.patch](thememov.patch), reproducible with [tools/apply-edits.cjs](tools/apply-edits.cjs)). Resident FOG, the Loader, native code, `FHEDIT.BAZ`, the configuration format, the theme record format and Utilities are untouched.

## Candidate

| Item | Value |
| --- | --- |
| **Physical acceptance disk** | `<repo>\VCCTEST\THEMEMOV\THEMEMOV.DSK` (SHA-256 `bca817f7c7c5feef93094f0093ca00a6cdbc94a4544c9cf8cd4b1cb52ac9e028`, two builds identical; previous accepted-for-test build `9008cadd…1566`) |
| Companion | `VCCTEST/THEMEMOV/CFUTILS.DSK` (`d8de9d8c…1092`, byte-identical to MEMTRIM) |
| Build markers | `SETUP-261220.4` (SETUP.BAZ line 2) and `THEME-261220.6` (THEME.BAZ line 2). Resident FOG stays `FOG-261220.3`, the Loader `FOGLoader-261220.2`; both byte-identical to MEMTRIM. |
| Build | `node SRC512/build.cjs --candidate THEMEMOV VCCTEST/POLISH <empty dir>`; [BUILD.json](BUILD.json) |
| Other payloads | every other file on the HOME disk is byte-identical to MEMTRIM |

## Sizes and memory

| | MEMTRIM | THEMEMOV | Change |
| --- | ---: | ---: | ---: |
| SETUP.BAZ (resident BASIC bytes) | 18,842 | **16,119** | **−2,723** |
| THEME.BAZ | 8,280 | **9,939** | **+1,659** |
| Net across the two modules | | | −1,064 (HOME disk free: 7 granules, 16,128 bytes) |

Runtime free memory (`FRETOP − ARYEND`, RAM snapshots in the final runs):

| Module | Free |
| --- | ---: |
| SETUP, MEMTRIM baseline (measured earlier) | 409 |
| **SETUP, THEMEMOV, at idle** | **3,180** (+2,771); 47 scalars |
| **THEME, THEMEMOV, at launch** | **9,497** (47 scalars); string space 2,200 (`CLEAR2200` kept) |

THEME baseline free memory was not measured (earlier estimate 10.5–10.8 K). Against revision `.2` (SETUP 15,965, THEME 9,667) SETUP grew 155 bytes and THEME 259 bytes: THEME grew 167 bytes in the second correction round (session flag, failure recovery, reused startup clear) and 92 in the third (right-button wait, double-error containment).

## The five corrections

1. **Preview redraw stack leak.** Line 630 is now a balanced subroutine (load `U` from `R`, restore any popup, redraw the swatch) and ends in `RETURN`; 843 still ends `GOTO630`, so `GOSUB840` returns to its caller on every path. Startup (621) and the post-save redraw (659) call it with `GOSUB630` and continue at 660; old line 650 is gone. The existing drawing routines 19 and 20 are reused.
2. **Edit-session state.** A new flag `ES` marks the edit session (set at 665 with `EA`); `EA` keeps its meaning of "numeric-field input active". Enter with no digits leaves the field and returns to idle at 660 with `ES` still set, so Apply saves. Apply (651) adopts only when `ES=0`. **Cancelling the Apply confirmation** (652) restores the popup and returns to 660 with the working values intact. While a session is open, grid keys, Shift+Arrows, Ctrl+Enter, grid clicks and the Colors box are ignored (a deliberate choice to keep the working values; Apply and Cancel remain).
3. **Adoption versus cancellation.** A save and an adoption are separate. Explicit **Use** (Enter, Apply outside a session, or the Apply box) sets `UA=1` and returns bit 5 (`32`) in the existing warm-return packet (`GL+2`, bits 0–3 `P`, bit 6 SV, bit 7 chart relaunch). SETUP (952, new 960–962) loads and applies theme `P` **only when that bit is set**: it compares the new colours and the six shade bytes with the entry active values, marks SETUP dirty (`SV=1`) if anything differs (even when the slot number is unchanged), then applies them and refreshes the popup artwork when MC, BC or the highlight changed (Option A). On Cancel, Ctrl+Help and chart return the entry colours (restored from the packet, `TC…BC`) and the bank-0 palette table are kept, and palettes 10–12 are reset from that table; the theme record is not reloaded. Line 6's warm test now masks `AND31` so bit 5 is not read as a cold start. No CFG format change.
4. **Initial workspace drawing.** Startup now calls the Help-return routine (385: clear rows 8–23, redraw the grid and the swatch) after capturing the grid artwork (621: `GOSUB834:GOSUB630:GOSUB385`), so no SETUP text stays behind.
5. **Failed theme-record write.** (see also the third round below) Lines 625–628 are now a straight-line chain (`GOTO625` from the name editor, `GOTO658` after `PUT`), so there is no subroutine frame to unwind. Publishing the slot in memory (`R`, `F$`) moved to 658, after the write. The error handler (1000) recognises errors in lines 625–628, closes files and goes to 1005, which shows the existing popup `Theme not saved` (`OK`), restores the swatch and returns to 660 with the working edit, `SN`/`TN` and the SETUP packet untouched. Other errors behave as before (1001–1002).

## Third review: four corrections

1. **Right-button release.** Line 14 (the existing release wait) now waits for either button, and the Apply/edit-prompt menu returns through it on both the left-button accept (770) and the right-button/BREAK cancel (775). One press gives one action. Control: the same scenario on the previous build (`THEME-261220.3`) leaves THEME for SETUP; on this build THEME stays in the edit session.
2. **Active theme name.** SETUP line 120 now loads the theme (`GOSUB480`, which reads the record name) before the new line 121 draws the screen and the Color Scheme row (`GOSUB800:GOSUB825`), so a non-adoption return shows the named theme, not the factory fallback.
3. **Colors chart palette.** After the chart-return reinitialisation restores the saved palette (935), `GOSUB407` re-applies palettes 13–15 and the border from the bank-0 shade table, which holds the live (adopted, unsaved) theme; palettes 10–12 are redrawn by THEME on relaunch. Existing state reused: the table written by 279.
4. **Failed-write cleanup.** 1000 saves `EC`/`EL` and keeps the raw marker (`POKE&HADEB,189`) first. The recoverable path (1003) switches the error trap to 1004, runs `CLOSE`, restores the trap and goes to the popup, so a second error during `CLOSE` cannot reach the fatal exit (999) that clears the warm packet; the popup now shows `Not saved: ERR n line L` from the original error. Non-recoverable errors keep the existing path (1001, 1002).

| Mode | Check | Result |
| --- | --- | --- |
| **R** | Apply confirmation, right button held (250 ms): THEME stays, `PF=0`, `ES=1`, `EA=0`, working `U(10)=3` | PASS (control on `.3` fails as described) |
| **S** | Rename slot 8 `ZED` with a different desktop shade, Use: `P=7`, `SV=1`, `S16=ZED`; relaunch THEME and Cancel: `S16` still `ZED` (not `Plum`), `SV=1`; Colors chart, return: `SN=TN`, then Cancel: `P=7`, `SV=1`, `ZED`, and the bank-0 shade table unchanged (`59,40,5,57,25,9` before and after) | PASS |
| **Z** | Scratch build with errors injected at line 625 **and** in the cleanup (1003): the popup appears, `ES=1`, `SN=TN=8`, `NP=7`, `U(10)=3`, slot name `Plum`, Cancel returns with `P=7`, the unsaved icon and `SV=1` (the primary-error-only run is in `logs/previous-corrections`) | PASS |

**Item 3 is not observable in RAM snapshots**: the palette registers are hardware and the live registers could not be read; the Colors chart round trip and the shade table were checked, and the fix is by source inspection. Items 2 and 4 are covered as above; the failure injection is a scratch build (not the candidate).

## Fourth review: raw error marker

THEME line 1000 again begins `POKE&HADEB,189:PRINTERNO"in"ERLIN::` (the AGENTS.md raw diagnostic), before `EC`/`EL` are saved, the dispatch (1003) and any `CLOSE`, so the original error is reported before a cleanup error can occur. The fatal path (1001) no longer prints the error a second time (it keeps `PRINT"Disk drive";DR`). Verified by source and by the embedded listing: line 1000 on `THEMEMOV.DSK` contains the tokens `PRINT ERNO "in" ERLIN ::` (`87 FFAC 22696E22 FFAD 3A3A`), and line 1001 does not. No other change; no VCC run (as agreed), so the earlier results were obtained on `THEME-261220.4` and differ only in these two lines and the marker.

## VCC on the earlier revision SETUP-261220.3 / THEME-261220.4 (unthrottled; fixture-local ini; harness (retained privately), traces in logs (retained privately))

The scenarios below ran on `SETUP-261220.3` with `THEME-261220.4` (the last functional revision, before the raw error diagnostic and the three visual corrections). The accepted final build is `SETUP-261220.4` / `THEME-261220.6`, which was not re-run under VCC. Four focused scenarios, each `SUMMARY failures=0`:

| Mode | Checks | Result |
| --- | --- | --- |
| **X** | Initial THEME workspace vs after the Help return (region rows 8–23): hashes identical. 12 arrow moves and 4 plain clicks that change the preview: no leaked GOSUB-frame patterns below FRETOP (0; the previous build showed one `A6 02 A5` frame per move, which is how the leak was confirmed) | PASS |
| **Y** | Ctrl+Enter, Yes; Enter leaves the first field and keeps the session (`ES=1`, `EA=0`); edit the menu background (`U(10)=3`); Apply, **Cancel** returns to editing with `U(10)=3`; Apply, name, **save into the active slot**: THEME stays with `SN=TN=8`, `ES=0`; **Cancel** returns to SETUP with `P=7`, `BC=9` (entry) and `SV=0`; relaunch and **Use**: `BC=3`, `SV=1`, same slot | PASS |
| **Z** (first round) | Scratch build that raises an error at line 625 (a `1/0` inserted for the test only; not in the candidate): the popup `Theme not saved` appears, dismissing it returns with `ES=1`, `SN=TN=8`, `NP=7`, `U(10)=3` still edited, the slot name still `Plum` (not published), and Cancel returns to SETUP with `P=7`, the unsaved icon and `SV=1` | PASS |
| **Q** | Use of the edited theme (`BC=3`), exit SETUP with **No Save** to FOG: the FOG exit-popup region hash equals the default-theme reference `DBBBB20FD3DF7551` (the cached artwork is the saved colours) | PASS |

**Correction to the earlier record.** The previous revision's "No-Save popup art" check (mode E) edited the highlight field, because the `B` key is ignored while a field is active; it did not change the menu background and so did not exercise the artwork refresh. Mode Q above does, and replaces it.

Results of the earlier full runs (navigation, mouse, Ctrl+Enter, Help, Ctrl+Help, chart) were obtained on `THEME-261220.1/.2` and are in logs/earlier-revisions (retained privately); the corrections touched startup, 630/650, 651–659, 665, 676–685, 900 and the error handler, so those runs are **not** a substitute for a final regression, and were not repeated here.

## Visual corrections after physical testing (SETUP-261220.4, THEME-261220.6)

Robert's physical test of `.3`/`.5`: 22 checks passed, two not exercised (the failed-write test and Ctrl+Help). Physical allocation confirmed: SETUP 7 granules, THEME 5, one granule recovered against MEMTRIM. Three visual corrections, nothing else changed (HELP records untouched):

1. **Label.** SETUP line 825 now reads `Color Theme:` (one character shorter than `Color Scheme:`; the value column is fixed, so nothing else moves).
2. **Selected-theme text.** THEME line 837: the selected name is drawn in palette colour **13** (was 8, the grey). The existing contrast guard is kept in the same form: it falls back to colour 1 only if palette 14 (the desktop) equals palette 13 (was: palette 8). Editing is still shown only by the destination bevel (line 835), so selection and editing stay distinct. The Colors-button grey on line 38 is a different element and is unchanged.
3. **Entry redraw.** Cause: line 621 ran GOSUB630 (draws the swatch) and then GOSUB385, the Help-return routine, which blanks rows 8–23 and rebuilds grid and swatch. Line 621 now runs `POKE&HFF40,0:GOSUB834:GOSUB830:GOSUB630:GOTO660`: grid artwork is drawn once (834 saves the row art in the existing HBUFF2, 830 draws it), then the swatch is drawn once, and nothing is cleared. SETUP rows 8, 15 and 16 (Floppy Drives, Home Path, Color Theme) and the top pane are left as SETUP drew them; the swatch covers rows 9–14, which the previous SETUP text occupied inside the swatch columns. No new buffer, routine or graphics path; HBUFF ownership unchanged (1 pointer, 2 grid row art, 3 popup save). I did not add an HGET/HPUT of the area behind the swatch: it is about 6.7 KB, larger than any existing buffer, and THEME never removes the swatch (SETUP reloads and redraws completely on return), so there is nothing to restore. The Help return (385) still rebuilds rows 8–23 because Help overwrites them, so after Help the SETUP rows 8, 15 and 16 are gone; row 16 shows the theme that was active at entry and is not refreshed in THEME.

Verification: source and embedded-listing only, no VCC session (as agreed). Two builds identical; THEMEMOV.DSK listing contains `Color Theme:` and no `Color Scheme`. Not exercised in this round: the failed write on real media and Ctrl+Help. Hardware check needed: the entry sequence (no erase/redraw), colour 13 legibility on every theme (grey vs the desktop shade), row 16 text beside the swatch.

## Remaining uncertainties and not exercised

- The failed write (and a second error during its cleanup) was exercised with **injected BASIC errors** (lines 625 and 1003 of scratch builds), not with write-protected or full media (a read-only HOME image would stop the Loader, which writes `FDRV.SWP` at start, and no other way to make the emulated write fail was found). The recovery path is the same entry (the error handler) for any error in 625–628; a real `?WP`/I/O error is for the physical test.
- The Ctrl+Help and Colors-chart returns, plain click selection, the Apply and Cancel mouse boxes, right-button cancel and the Ctrl+Click prompt were not re-run on this build; their THEME code is unchanged, and Cancel in X, Y and Z covers the shared SETUP return.
- The SETUP **Save** path (artwork after a saved theme change) and a control run without the 626 refresh.
- Name-editor BREAK still exits THEME and a name typed before a failed save is not kept (both accepted by Robert).
- Live palette registers 13–15 after the chart cannot be read in VCC; check the colours on hardware.
- `ES` blocks grid and Colors input during an edit session (approved by Robert).
- Hardware: pointer, mouse feel, keyboard repeat, and a real failed write.

## Physical acceptance checklist

1. Boot from `THEMEMOV.DSK` (markers `SETUP-261220.4`, `THEME-261220.6`; resident FOG `FOG-261220.3`). In SETUP, `Color Theme: <name>` is the last row; no theme buttons below it.
2. Make an unsaved SETUP change (floppy count, an icon or Home Path), then Enter on that row (or a second click): THEME opens without erasing and redrawing the lower pane: the swatch and grid appear once, SETUP rows 8, 15 and 16 stay visible around the swatch, and you get the grid, the previewed theme and the pointer.
3. Arrows and clicks move the highlight and update the swatch (many times in a row); Shift+Arrow moves only the destination bevel; factory slots 1–4 can be highlighted but not edited.
4. Ctrl+Enter / Ctrl+Click on a user slot asks `Edit <name> theme?`; Yes starts editing; Enter leaves a field and you can edit another; Apply then **Cancel** returns to editing with your values; Apply, rename, save: THEME stays with the saved theme previewed.
5. After saving into the **active** theme, Cancel: SETUP keeps its previous colours and does not become unsaved because of the theme. Repeat and press Use (Enter): SETUP takes the new colours and is marked unsaved, even though the slot number is the same.
6. With a write-protected or full HOME card (or a disposable one), Apply and save: `Theme not saved` appears, you can keep editing or cancel, and nothing is lost from SETUP.
7. F1 Help returns to THEME; Ctrl+F1 (Utilities mounted) returns to SETUP with the entry theme and your unsaved change; the Colors box shows the chart and returns to THEME.
8. After Use of a theme with different menu colours: Save and return to FOG, then repeat with No Save; in both cases FOG's popups and menus match the colours FOG uses.
9. Hold the right mouse button while dismissing the Apply confirmation: you stay in THEME (a single action). After a Cancel return, `Color Scheme` shows the slot's saved name.
10. After adopting a theme with a different desktop shade (unsaved), use the Colors chart and return: the bevel and desktop colours are the adopted theme's, not the saved ones.
11. Clean exit `?MEM`; SETUP's free memory should be about 3.2 K.

## Physical acceptance

Robert physically accepted THEMEMOV.DSK (SHA-256 `bca817f7c7c5feef93094f0093ca00a6cdbc94a4544c9cf8cd4b1cb52ac9e028`; SETUP-261220.4, THEME-261220.6, FOG-261220.3 unchanged). Previous revision: 22 functional checks passed. Final revision: all six focused visual checks passed. SETUP occupies 7 granules and THEME 5 (one granule recovered against MEMTRIM); Robert observes SETUP loading in under ten seconds; THEME looks more natural with the preserved background and no redundant redraws; returning from Help and to SETUP are visually acceptable. Sizes: SETUP 16,119, THEME 9,939, combined saving against MEMTRIM 1,064 bytes, resident FOG unchanged at 17,664.

Limitations: real-media failed-write recovery was not physically exercised (only injected errors in VCC); Ctrl+Help was not exercised and may be obsolete after the earlier removal of the FHEDIT shortcut; F1 does not open Help in SETUP (predates THEMEMOV; slash, question mark and mouse access work; roadmap item 29); Robert will revise the HELP record headings separately.
