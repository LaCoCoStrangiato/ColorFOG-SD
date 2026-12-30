# UTLPOL verification

Candidate pair `UTLPOL.DSK` (HOME) and `CFUTILS.DSK` (Utilities), against UTLQUIT (`91bfe91`). Changed: `SRC512/FOG.BAZ`, `SRC512/UTIL.BAS`, the builder `SRC512/build.cjs`,
the resource `SRC512/RES/FONT.FOG` renamed to `FONTS.FOG`, and the runbook and architecture text (patch `utlpol.patch`, generator `tools/apply-edits.cjs`,
resource generator `tools/make-fonts-fog.cjs`). SETUP, THEME, the Loader, native code and HELP records are unchanged; `VCCTEST/POLISH` is untouched.

| | |
| --- | --- |
| UTLPOL.DSK SHA-256 | `480c557a27698dd7d8dcc4f788264044b13e61ffa98e1d31c8ba6fef69f4e81d` (two builds identical; tested disk = final disk) |
| CFUTILS.DSK SHA-256 | `c8b5b1460f47f7a0d8963c9a4a7019411d2b3f4233fe23ffec63968c9ed5df58` (two builds identical; tested disk = final disk) |
| Markers | `FOG-261220.4`, `UTIL-261222.2`; unchanged `THEME-261220.16`, `SETUP-261220.10`, `FOGLoader-261220.2` |
| Resident FOG.BAZ | 17,688 bytes (UTLQUIT 17,664: -4 banner text, +28 integrated launch), 8 granules |
| UTIL.BAS | 11,208 bytes (UTLQUIT 10,872, +336), 5 granules (limit 11,517, 309 spare) |
| Free granules | HOME 10 (23,040 bytes), CFUTILS 44 (101,376 bytes), unchanged |

## Changes
1. **FONTS.FOG**: the HOME collection is named `FONTS.FOG` (file bytes and pinned hash unchanged: eight SD links to `/FOG/CFUTILS.DSK`).
2. **Integrated launch of Utilities** (FOG.BAZ 665): `K=T$="BIN":T$=F$(R):DRIVEDR:IFT$="UTIL.BAS"THENGOSUB308:GOTO900ELSEHSCREEN0:WIDTH32:CLS:PRINT"Loading ";T$:GOSUB996:IFK=0THEN900`.
   UTIL.BAS stays in the graphics screen like a module: the header shows `Loading UTIL.BAS` through 308 (as SETUP does) and the shared `LOAD` at 900 runs with the HPRINT patch still in place; no text screen, no ROM-byte restore. `F$(R)` is the exact directory name (line 81 trims by the stored length, and the collection view uses the same name-plus-length records), so the comparison matches `UTIL.BAS` exactly. Collection references (`FA(R,2)>128`) are sent to 870 by line 661 and never reach 665. Every other BASIC or BIN program takes the unchanged generic launcher.
3. **SD branding**: `v1.0SD` at (1,3) is now `SD` at (6,3), as in SETUP.
4. **UTIL HPRINT (Option A)**: UTIL installs the patch itself (13-byte helper at `$01F0`, `$F00D/$F00E`, `$EF4A/$EF4B`, the same bytes as FOG's Loader) and restores the original ROM bytes at line 995, which every exit to BASIC passes (the Quit popup, BREAK, errors and the standalone confirmation). Leaving Utilities for FOG goes through the Loader, which re-installs its own patch.
5. **UTIL startup from FOG keeps the graphics screen** (found from your video: the black 40-column text screen was UTIL's own `WIDTH40` on line 3, and the empty popup was the template being drawn on screen on lines 105-106). Line 3 is now SETUP's test, `IFPEEK(&HE6)<>2THENWIDTH40`; line 4 sets `FG=PEEK(&HE6)=2` after the `CLEAR` (a variable set before it would be erased). When a graphics screen is up (`FG`): `RGB`/`COMPOSITE` and `HSCREEN2` are skipped (line 100/105), the popup template is not drawn, and FOG's artwork on the art page (buffer 2) is reused. Line 15 is SETUP's form (`GOSUB19`, `HPUT` the art, falls into 16, which switches back). Standalone builds the artwork as the Loader does (FOG.BAS 41-45): art-page buffer, HPRINT fill of rows 9-12 only so the four corner pixels keep the desktop colour (cropped corners, as in FOG), border and shadow with HDRAW, `HGET` into buffer 2. The diagnostic PRINT statements are unchanged.

## VCC: 28 PASS, failures=0 (the load checks were run at real speed so line 900 can be sampled)
- **UQB1** integrated launch: at the `LOAD` (line 900) the patched bytes are still in memory (the generic launcher would already have removed them); Utilities runs; Quit offers BASIC, FOG or Cancel; FOG returns through the Loader on HOME; the FOG banner shows no pixels in the old `v1.0` columns and `SD` at column 6. Screenshot `logs/integrated-launch-during-load.png` (FOG's graphics screen with the header message).
- **UQB2** ordinary BASIC program (`FOG.BAS`, the Loader, from HOME): the ROM bytes are already restored when the `LOAD` runs, and FOG restarts: the generic launcher is unchanged.
- **UQB3** BIN program (`PAL.BIN` on HOME): the ROM bytes are restored and the program ends at the BASIC prompt: the generic launcher is unchanged.
- **UQC1** startup from FOG, sampled from Execute to the idle menu: before the change the screen-mode byte `$E6` dropped to 0 (the text screen, 3 of 8 samples) and lines 105-106 drew the template; after it, `$E6` stays 2 for every sample, `FG=-1`, line 106 never runs, and the popup is FOG's own artwork with cropped corners (`logs/UQC1-before.trace`, `logs/UQC1-after.trace`, `logs/popup-from-fog-reused-art.png`).
- **UQB5** `FONTS.FOG` opens as a collection with its eight font links and the SD branding is correct.
- **UQA1** FOG-launched Utilities (integrated), Quit to BASIC: `Utilities ended.` and `OK`, ROM bytes restored. **UQA4** BREAK exits the same way. **UQA3** cold standalone (ROM bytes put back, helper cleared first): Utilities installs the patch, the popup renders, the standalone confirmation exits to BASIC and restores the bytes. The standalone popup, built the Loader's way, is identical in look to the FOG-launched one (`logs/popup-standalone-loader-style.png`).
- Observation: `FOGDAT.BAS` and `ERRCODE.BAS` are small stubs that chain into `UTIL.BAS` (a direct jump to the generator popup); they keep the generic launcher and then run Utilities with its own patch (`logs/fogdat-stub-chains-into-utilities.png`).

## Not exercised
- Hardware timing of the new transition, and a physical SD card with a loose `UTIL.BAS` in a native directory (it would take the integrated path from a directory listing, as designed).
- Exhaustive launcher regression (only the Loader, one BIN and the stubs).

## Physical acceptance checklist
1. Boot `UTLPOL.DSK` with `CFUTILS.DSK`; markers `FOG-261220.4`, `UTIL-261222.2`. The FOG header shows `SD` only (no `v1.0`), in the same place as SETUP's.
2. Utl, UTIL.BAS, Execute: the FOG screen stays up and shows `Loading UTIL.BAS` in the header, then Utilities appears with no black text screen and no empty popup flash. Its popups match FOG's (solid background, cropped corners).
3. Quit: BASIC ends at the BASIC prompt; FOG returns to the file manager on HOME. BREAK at the menu also ends at the prompt.
4. Run Utilities standalone from BASIC (`DRIVE0,"/FOG/CFUTILS.DSK"`, `RUN"UTIL"`): popups look the same and Quit asks `Are you sure?`.
5. HOME lists `FONTS.FOG` (not `FONT.FOG`); open it, Install a font and restore IBM as Default.
6. Another BASIC or BIN program still launches through the text-screen launcher as before.

## Physical acceptance

Robert physically accepted the UTLPOL pair (UTLPOL.DSK SHA-256 `480c557a27698dd7d8dcc4f788264044b13e61ffa98e1d31c8ba6fef69f4e81d`, CFUTILS.DSK SHA-256 `c8b5b1460f47f7a0d8963c9a4a7019411d2b3f4233fe23ffec63968c9ed5df58`; markers `FOG-261220.4`, `UTIL-261222.2`). Resident FOG 17,688 bytes, UTIL.BAS 11,208, HOME 10 free granules, CFUTILS 44. Not exercised: hardware timing of the transition and a loose `UTIL.BAS` in a native SD directory.
