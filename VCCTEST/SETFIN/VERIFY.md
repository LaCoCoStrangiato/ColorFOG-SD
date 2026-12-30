# SETFIN verification

Candidate `SETFIN.DSK`: final SETUP/THEME visual corrections and the IBM default font, against SETLAY (`59cbea2`). Changed: `SRC512/SETUP.BAZ`, `SRC512/THEME.BAZ` (generator
`tools/apply-edits.cjs`) and the builder `SRC512/build.cjs` (patch `setfin.patch`). Resident FOG, Loader, native code and HELP records are unchanged; `VCCTEST/POLISH/POLISH.DSK` is untouched.

| | |
| --- | --- |
| SHA-256 | `dbc9d9a8be34a0d66f4dc4476a9ae09a05f4616ee00196d083121792f9c6a54a` (two builds identical; the tested disk is the final disk) |
| Markers | `SETUP-261220.10`, `THEME-261220.15`, `FOG-261220.3` |
| SETUP.BAZ | 16,121 bytes (SETLAY 16,120, +1: the longer marker), 7 granules (limit about 16,125, about 4 bytes of headroom) |
| THEME.BAZ | 9,841 bytes (SETLAY 9,816, +25), 5 granules |
| HOME | 7 free granules; resident FOG unchanged 17,664 |

## Changes
- SETUP: the heading `-=<Setup Utility>=-` is at column 10 (was 13). `Loading Themes...` is untouched (column 11).
- THEME: line 834, the routine that draws and captures the button artwork, first clears the Drive 2 setting line (row 17, `HCOLORTC,14:HPRINT(1,17),STRING$(38,32)`). The artwork is captured from the screen at y=140, so the lower part of that line was copied into all twelve buttons; clearing it once at the source fixes them all. SETUP redraws its own settings when THEME returns.
- Default font (persistent): `SRC512/build.cjs` now copies `IBM.FNT` over `FOG.FNT` in every polish candidate (a `copies` step in `buildImage`, same type and flags, payload checked after the build) and writes `FOG.CFG` record 12 with the label `IBM.FNT` (`factoryConfig`; the seed's 704 bytes are unchanged, the record is appended, 768 bytes, still one granule). `BUILD.json` carries `"defaultFont": "IBM.FNT"`. The label is reference metadata only; `FOG.FNT` holds the font. SETUP's Default Font row reads the label.

## VCC (mode FN, unthrottled): 8 PASS, failures=0; the same measurements on SETLAY are the "before"
| Measurement | SETLAY (before) | SETFIN |
| --- | --- | --- |
| Heading leftmost pixel x (column 10 = 80) | 104 | 80 |
| `NF$` shown on the Default Font row | `FOG.FNT` | `IBM.FNT` |
| Non-background pixels inside the four top THEME buttons (y 141-143) | 90 | 0 |
| Non-background pixels in row 17 above the buttons (y 136-139) | 146 | 0 |
| Drive 2 line after returning to SETUP (pixels, `S$(17)`) | 307, `None` | 307, `None` |

Logs: `logs/FN-after-SETFIN.trace`, `logs/FN-before-SETLAY-probe.trace`.

## Not exercised
- The visual balance of the new heading column and the IBM font on hardware (Robert's evaluation).
- A candidate built from a seed that already has a font record (the builder asserts the seed is 704 bytes).

## Physical acceptance checklist
1. Boot `SETFIN.DSK`; markers `SETUP-261220.10`, `THEME-261220.15`; the IBM font is the default and the Default Font row reads `IBM.FNT`.
2. SETUP heading `-=<Setup Utility>=-` starts three positions further left; `Loading Themes...` is where it was.
3. Open THEME: no lettering shows through at the top of the swatch buttons, in any of the twelve; Cancel and Apply return to a normal SETUP with the Drive 2 line restored.

## Physical acceptance

Robert physically accepted SETFIN.DSK (SHA-256 `dbc9d9a8be34a0d66f4dc4476a9ae09a05f4616ee00196d083121792f9c6a54a`; SETUP-261220.10 16,121 bytes and THEME-261220.15 9,841 bytes, both markers confirmed; FOG-261220.3 unchanged; SETUP 7 granules, THEME 5, HOME 7 free). All three physical checks passed. Not exercised: a seed that already has a font record.
