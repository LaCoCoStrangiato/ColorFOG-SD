# THMLABEL verification

Candidate `THMLABEL.DSK` against THMEDIT (`27698f9`); only `SRC512/THEME.BAZ` changed (generator `tools/apply-edits.cjs`, patch `thmlabel.patch`).

| | |
| --- | --- |
| SHA-256 | `a6bf0c4ff15be39965fdc588780d88e3f5f9fd82d3a3af6225a78013339265d3` (two builds identical) |
| Markers | `THEME-261220.11`, `SETUP-261220.6`, `FOG-261220.3` |
| THEME.BAZ | 9,793 bytes (THMEDIT 9,658, +135), 5 granules |
| SETUP.BAZ | 16,059 unchanged, 7 granules; HOME 7 free granules |

## Changes
- Row 4 title `-=<Theme Manager>=-`.
- Row 5 keeps `H D L   T M S P B` throughout; the active letter alone is drawn in palette 13 (line 665); every field exit already redraws row 5 through 660.
- While a field is active, row 5 columns 19-38 show `U/D Ent Brk (Sh)`; 660 restores `- keyboard controls` (now 20 columns so the hint is fully cleared).
- Row 6: `Now:` value, then the full parameter name (667, 673). S now reads `Selected Text` (666).
- First entry into an edit session, by Ctrl+Enter/Yes or by a typed field letter, greys the other names once (new 646/647; 641 no longer dims itself; Help return in 385 calls 647).
- The dim colour is grey 8, or dark grey 1 when palette 8 equals the background, as 837 does for the highlight: names against palette 14 (647), the greyed Colors button against palette 11 (38).

## VCC (mode JL, unthrottled, one THEME session on slot 8): 22 PASS, failures=0
Typed D dims names and greys Colors; the D letter alone is lit; row 6 label; hints shown; a typed value accepted stays in the field with the letter lit; Enter on empty leaves the field (letter normal, row 6 clear, row 5 hash equals entry, names still dimmed); B (last letter) lit alone; BREAK leaves the field; S field; Help in a field keeps letter, label and dimming; Cancel restores normal controls, row 5 and the saved colours; Ctrl+Enter/Yes path dims and lights the letter; Save from a field restores normal (only Help's known rows 8, 15, 16 differ).

## Not exercised
- The dark grey 1 fallback (needs a theme whose palette 8 equals the background); the expression copies the existing line 837 test.
- Save failing on real media; the Cancel/Apply boxes.

## Physical acceptance checklist
1. Boot; marker `THEME-261220.11`. Title reads Theme Manager.
2. On a user theme type a field letter (for example D): other names go grey, Colors greys, Apply reads Save, only that letter is highlighted, row 6 shows `Now: value  name`, hints `U/D Ent Brk (Sh)` on row 5.
3. Type a value and Enter (stays in the field); Enter again or BREAK: letter normal, row 6 clear, hints replaced by `- keyboard controls`, names stay grey.
4. Check each letter, especially S (`Selected Text`) and B.
5. Cancel and Save both return normal names, Colors, Apply label and row 5.
6. With a grey desktop, the greyed names and Colors button should remain visible (dark grey).

## Physical acceptance

Robert physically accepted THMLABEL.DSK (SHA-256 `a6bf0c4ff15be39965fdc588780d88e3f5f9fd82d3a3af6225a78013339265d3`; THEME-261220.11 9,793 bytes; SETUP-261220.6 16,059 and FOG-261220.3 unchanged; HOME 7 free granules). THEME-261220.11 confirmed and all six physical checks passed, including the grey-desktop check. No further VCC testing was required. Not exercised: a Save failing on real media, clicking the Cancel and Apply boxes. Observation recorded for later discussion (no change made): direct parameter-letter entry may have made Ctrl+Click and Ctrl+Enter redundant.
