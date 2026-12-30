# RELFIN build record (final release content on the accepted RELPOL media; awaiting physical acceptance)

RELPOL passed physical acceptance (15 PASS, 0 FAIL, 0 OTHER; initial `?MEM` 499, final 518, delta +19). RELFIN changes **only two data files** on those images: FOG.CFG (Limey and Blues swapped) and FOG.HLP (Robert's final text). No executable, marker, size or functional change. `VCCTEST/RELPOL` and `VCCTEST/INFADR` are untouched.

| | |
| --- | --- |
| HOME | `<repo>\VCCTEST\RELFIN\RELFIN.DSK`, SHA-256 `778041690885e3ca6c07ba007df7f80ea6a20d25d685a35ed2b5588d6d6bf080` |
| Utilities (companion) | `<repo>\VCCTEST\RELFIN\CFUTILS.DSK`, SHA-256 `0e1027e580c5b5ea9fa32724c15f0eabbced9f40c3b1ad02f3b39157bd305742` (byte-identical to RELPOL's) |
| Base | RELPOL.DSK `b5820aa3…c5480` and RELPOL CFUTILS.DSK `0e1027e5…5742`, hash-checked before use and unchanged |
| Free granules | HOME 3, CFUTILS 44 (both unchanged) |
| Media method | in-place `decb kill` + `copy` of FOG.CFG and FOG.HLP only (`tools/make-final.cjs`); the other 21 HOME files keep payload, directory slot and granule chain |
| Reference disk | `references/FOG_CFG.DSK` is now `e0172f26bbf97a0222ca02acb3797339176b1db47077b97c290b0bc3a117a056` (Robert's updated disk, read through a private copy, not modified). The earlier reference disk (`ccbbeb89…7b47`) is no longer on disk; its FOG.CFG (`c3c97886…4cf0`) is byte-identical in the new disk, and the text it supplied is preserved in RELPOL.DSK |

## Changes
| File | Before (accepted RELPOL) | After | Note |
| --- | --- | --- | --- |
| FOG.CFG | 832 bytes, `9d195a85…f285` | 832 bytes, `67711be5…3f63` (`SRC512/RES/FOG-RELEASE.CFG`; the accepted copy is kept as `VCCTEST/RELFIN/FOG-RELPOL-accepted.CFG`) | slot 10 Limey→Blues, slot 11 Blues→Limey |
| FOG.HLP | 6,882 bytes, `881579b5…0a39` | 6,882 bytes, `405bc838…1f72` (`SRC512/WORK/FOG.HLP`) | Robert's final text, byte for byte, hash and size as stated |
| THEME / SETUP / FHEDIT / all others | — | — | unchanged; markers unchanged (THEME-261225.1, SETUP-261225.1, FHEDIT-261225.1, FOG-261224.8) |

**DATA tables:** the compiled `DATA` line (495) in THEME, SETUP and FHEDIT names only slots 1-4 (Magic, Blue Sky, Lime, Victory). Limey and Blues are slots 10 and 11, which take their names and colours from FOG.CFG alone, so no DATA change applies and no module changed.

## Verification (`tools/verify-final.cjs`, output in `verify-final.log`)
- **Theme order** (slot: name, values H/D/L RGB, H/D/L composite, T,S,M,P,B):
  1 Magic, 2 Blue Sky, 3 Lime, 4 Victory (unchanged, DATA names); 5 Rose, 6 BlBonnet, 7 Banana, 8 Plum, 9 Aqua; **10 Blues** (59,25,10,60,29,12,15,9,6,5,9); **11 Limey** (58,17,2,48,49,31,15,9,15,5,9); 12 Grey (unchanged). Default theme index 0 (Magic).
- Palettes travel with the names: slot 10's values equal the accepted slot 11 (Blues) and slot 11's equal the accepted slot 10 (Limey). Each theme header (`CF 01 id`) stays with its slot.
- 22 bytes differ from the accepted CFG, all inside slots 10-11 (offsets 612-659); records 1-5 and slots 1-9 and 12 are byte-identical, so Magic stays top-left and the default.
- **HELP structure:** 186 records of 37 bytes; signature record `"FOGHLP1"`; 64-entry context table, header records 1-66 and the four text streams (start records 67, 107, 127, 167; 4/2/3/2 pages, `CHR$(31)` end marker on each last page) are identical to the accepted HLP; no line over 34 characters. 47 text records differ from the accepted text (content only).
- **Executables:** 21 of 23 HOME files identical to RELPOL in payload, slot and granule chain; only FOG.CFG and FOG.HLP changed; CFUTILS.DSK hash identical.
- **From-seed build** (`build.cjs --candidate RELFINCK VCCTEST/POLISH`) with the updated `WORK/POLISH.json` pins: all 23 HOME and 13 CFUTILS file contents match RELFIN (HOME granule layout differs, as for INFADR; its CFUTILS image hash equals RELFIN's).
- No VCC run: only data files changed and no code path or measured memory differs from the accepted RELPOL. The first physical run is the check.

## Physical acceptance checklist (Pass / Fail / Other; record `?MEM` before and after)
Boot `RELFIN.DSK` with RELFIN's `CFUTILS.DSK`. Initial `?MEM` at the cold BASIC prompt before RUN"FOG": ____ . Final `?MEM` after a clean exit to BASIC: ____ . (RELPOL: 499 / 518.)
1. Cold boot: FOG-261224.8, normal HOME listing, 3 free granules, Magic default colours.
2. THEME: Magic top-left, Grey bottom-right; Limey and Blues in swapped positions (10 Blues, 11 Limey) with their own colours.
3. Select Blues and Limey and confirm each shows its own name and palette (preview and Apply).
4. Help (F1 in FOG, SETUP, THEME and FHEDIT): the updated text displays on every page; page counts 4/2/3/2.
5. Clean exit to BASIC without a line 999 stop.
