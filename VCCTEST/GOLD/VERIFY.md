# GOLD build record (release candidate; awaiting final physical verification)

RELFIN passed physical acceptance (6 PASS, 0 FAIL, 0 OTHER; initial `?MEM` 527, final 499, delta -28). GOLD takes the final resources from Robert's physically edited disk `references/RELFIN_MAGIC.DSK` and applies **one** correction. No executable, marker or feature changed. `VCCTEST/INFADR`, `RELPOL` and `RELFIN` and the reference disks are untouched.

| | |
| --- | --- |
| HOME | `<repo>\VCCTEST\GOLD\GOLD.DSK`, SHA-256 `e6a0b184dba8e709cd0b6d2f70c8de7bbe52f6c8f938cefe82a56690d790565b` |
| Utilities (companion) | `<repo>\VCCTEST\GOLD\CFUTILS.DSK`, SHA-256 `0e1027e580c5b5ea9fa32724c15f0eabbced9f40c3b1ad02f3b39157bd305742` (byte-identical to RELPOL's and RELFIN's) |
| Base | RELFIN.DSK `77804169…f080` (RELPOL executables), hash-checked before use |
| Free granules | HOME 3, CFUTILS 44 (both unchanged) |
| Media method | in-place `decb kill` + `copy` of FOG.CFG and FOG.HLP only (`tools/make-gold.cjs`); the other 21 HOME files keep payload, directory slot and granule chain |
| Reference disk | `references/RELFIN_MAGIC.DSK` SHA-256 `ccdfee5908ec1a4408af815e6ddf948225f873d1e8a89fac6b6328fd20e3a13c`, read through a private copy, unchanged |

## Resource provenance
- **FOG.CFG** (832 bytes, `bf4552b8…ccd5`, `SRC512/RES/FOG-RELEASE.CFG`): the disk's FOG.CFG extracted unchanged (`5d5307bf…ba21`, kept in `extracted/`), then four bytes corrected: Magic's role colours TC (title) 15 -> **0** and MC (menu) 0 -> **15**.
  - **Field assignment verified against the source:** the five role colours are the last five bytes of a theme unit (offsets 10-14 of the 32-byte unit) and bytes 6-10 of record 1 (the active configuration), in the order T,S,M,P,B = TC,SC,MC,PC,BC. THEME line 920 and SETUP line 278 read `TC=U(6):SC=U(7):MC=U(8):PC=U(9):BC=U(10)` (U indexed from 0, so U(6) is the first role byte); FOG.BAZ line 682 reads `TC=FNB(7)…BC=FNB(11)` from record 1; SETUP line 626 compares `MID$(U$,9,1)` with MC.
  - **Result:** Magic unit (slot 1) roles and the active record 1 roles both read T,S,M,P,B = 0,14,15,4,13 (as found: 15,14,0,4,13). H/D/L and every other byte are Robert's.
  - Only these four bytes differ from the disk's CFG (offsets 6, 8, 330, 332).
- **FOG.HLP** (6,512 bytes, 176 records, `7e452420…b36a`, `SRC512/WORK/FOG.HLP`): extracted byte for byte, not rewritten.
- **Builder seeds:** `WORK/POLISH.json` pins both. A from-seed `build.cjs --candidate GOLDCK VCCTEST/POLISH` build matches GOLD file for file (23 HOME, 13 CFUTILS; CFUTILS image hash identical, HOME granule layout differs as for INFADR). `SRC512/build.cjs` gained a three-line switch, `configSeed.factoryMap: "as-is"`: the builder normally writes a factory drive assignment (button 4 = drive 3) into record 3, which would overwrite Robert's drive record; with "as-is" the seed's record 3 is kept byte for byte. No other builder behavior changed.
- Earlier seeds are kept as evidence: RELPOL `9d195a85…f285`, RELFIN `67711be5…3f63` (also `VCCTEST/GOLD/FOG-RELFIN-seed.CFG` and `.HLP`).

## What differs from RELFIN (Robert's physical edits, preserved)
Compared with the RELFIN CFG, GOLD's CFG differs in 11 bytes: Robert's edits on hardware plus the Magic correction.
- **Record 3 (drive and button record), offsets 132-134, 143, 146, 149:** RELFIN `02 03 02 04` and buttons ` 0 `, ` 1 `, ` 2 `, ` 0 `, ` 3 ` became `00 04 04 04` with only ` 0 ` and ` 1 `. The factory assignment of buttons 2-4 added in RELPOL is therefore not in GOLD (zero floppy pairs, so the Utl button 6 shortcut is shown). This is Robert's physical configuration and is kept as supplied.
- **Blues (slot 10), offsets 613, 619, 621:** D (RGB) 25 -> 29, S 9 -> 14, P 5 -> 4.
- **Magic role M** (offset 332): 0 -> 15 is the requested correction.
- Theme order is unchanged: 1 Magic, 2 Blue Sky, 3 Lime, 4 Victory, 5 Rose, 6 BlBonnet, 7 Banana, 8 Plum, 9 Aqua, 10 Blues, 11 Limey, 12 Grey; default theme index 0 (Magic).
- **HELP:** the context table and four streams (4/2/3/2 pages) match RELFIN's, but the file is ten records shorter: the unreferenced "FHEDIT HELP" page (RELFIN records 157-166, a typo page no context pointed at) is gone, so the FHEDIT stream now starts at record 157 instead of 167.

## Verification (`tools/verify-gold.cjs`, output in `verify-gold.log`)
- CFG: four-byte difference from the extraction; 12 theme headers valid (`CF 01 11..1C`); names and palettes listed in the log; Magic default (index 0).
- HELP: 176 records of 37 bytes, `"FOGHLP1"` signature, 64 context pointers all in range and on page boundaries; context 10 -> record 67 (4 pages), 11 -> 107 (2), 21 -> 127 (3), 22 -> 157 (2), every other context -> record 66 (fallback entry); each stream has its `CHR$(31)` end marker; no text line over 34 characters; records 1-66 identical to the extraction.
- Executables: the 21 other HOME files (FOG.BAS, FOG.BAZ, SETUP, THEME, GROUP, FOGOPS, HELP, INFO, DISKOPS and the data and binary files) are byte-identical to the accepted RELPOL, with the same directory slots and granule chains; CFUTILS.DSK is identical.
- No VCC run: no code path changed, so the first physical boot is the verification.

## Physical verification checklist (Pass / Fail / Other; record `?MEM` before and after)
Boot `GOLD.DSK` with GOLD's `CFUTILS.DSK`. Initial `?MEM` at the cold BASIC prompt before RUN"FOG": ____ . Final `?MEM` after a clean exit to BASIC: ____ . (RELFIN: 527 / 499.)
1. Cold boot: FOG-261224.8, normal HOME listing, 3 free granules, Magic default; Magic's title and menu text show TC 0 and MC 15 as intended.
2. SETUP and THEME: Magic top-left, Grey bottom-right, Blues and Limey in positions 10 and 11, Apply/Close/Chart as in RELPOL.
3. Help in FOG, SETUP, THEME: Robert's final text on every page.
4. Ctrl+F1 with CFUTILS mounted (Utl button 6 first): FHEDIT opens on the originating module's Help.
5. Clean exit to BASIC without a line 999 stop.
