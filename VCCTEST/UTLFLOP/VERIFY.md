# UTLFLOP verification

Candidate pair `UTLFLOP.DSK` (HOME) and `CFUTILS.DSK` (Utilities), against UTLPOL (`937965d`). Changed: `SRC512/FOG.BAZ` and the builder `SRC512/build.cjs` (patch
`utlflop.patch`, generator `tools/apply-edits.cjs`). SETUP, THEME, UTIL.BAS, the Loader, native code and the Utilities disk are unchanged (`CFUTILS.DSK` is byte-identical to UTLPOL's).

| | |
| --- | --- |
| UTLFLOP.DSK SHA-256 | `7bd567d1fc544a618dd87ecd1a02260608ce988a9d30169438b84c723394ca79` (two builds identical; tested disk = final disk) |
| CFUTILS.DSK SHA-256 | `c8b5b1460f47f7a0d8963c9a4a7019411d2b3f4233fe23ffec63968c9ed5df58` (unchanged) |
| Markers | `FOG-261220.5` (was `.4`); unchanged `UTIL-261222.2`, `THEME-261220.16`, `SETUP-261220.10`, `FOGLoader-261220.2` |
| Resident FOG.BAZ | 17,737 bytes (UTLPOL 17,688, +49), 8 granules |
| HOME | 22 files, 11 free granules (25,344 bytes; UTLPOL 10), as on the hardware after you deleted FOG.USR |
| CFUTILS | 44 free granules, unchanged |

## Changes
1. **FOG.USR leaves the distribution** (builder, polish candidates): `build.cjs` removes it with the four fonts (one granule). It is no longer built into HOME; the seed, `RES` and the accepted checkpoints keep their copies. No source reads it (grep of every module and the native sources). `BUILD.json` lists it under `homeRemoved`.
2. **Utl with HOME on a physical floppy** (FOG.BAZ 1311, SD HOME unchanged): `1311 IFHD>1THENV=PEEK(55453+HD):D=3+(V AND6)-SGN(V AND64):GOTO221ELSE` followed by the unchanged SD code.
   - HD 2 or 3 is a physical floppy HOME (physical drives 0 and 1 are SD slots and cannot be HOME). `V` is the real drive-table byte of HOME.
   - The two sides of a floppy are a button pair whose bytes differ by bit 6 (lines 701 and 946: `2^INT((N-2)/2)+(N AND1)*64`). `D=3+(V AND6)-SGN(V AND64)` is the opposite side's button: it equals toggling bit 6 with `V=V+64-(V AND64)*2` and then `2+(V AND6)+SGN(V AND64)`, but about 20 bytes shorter (+49 total, against about +69 measured for the two-step form).
   - Control then goes to the existing button path at 221, which selects that button and browses its drive (195, 225 and the listing). Nothing is searched, identified or verified, and the opposite side is assumed to hold the Utilities. A blank partner button is ignored by that path (line 221).
   - The spaces after `V` matter: `VAND6` is tokenized as a variable name, not as `V AND 6` (the first build computed 3 every time; found by the VCC check and fixed).
3. Mouse (220) and keyboard (190, key 6) both reach 1311, so both are covered. With Ctrl held, the existing path at 221 offers the assign dialog for the partner button (the same behaviour as Ctrl+click on any button).

## VCC: 12 PASS, failures=0 (a test-only HOME variant, `harness/FLOPCFG.DSK`, puts logical 2 on button 4 and logical 3 on button 5, drive 1 sides 0 and 1; `Poke.cs` sets FOG's `HD` to 2 or 3 so HOME behaves as a physical drive, as in the ASSIGN3 harness)
- **UQF1** SD HOME unchanged: Utl mounts `CFUTILS.DSK` and lists `UTIL.BAS`, `FOGDAT.BAS`, `ERRCODE.BAS`.
- **UQF2** HOME on logical 3 (button 5, side 1, byte 66): Utl selects button 4 (logical 2, side 0) and lists the real disk in drive 1 (`logs/physical-home-opposite-side-listing.png`). **UQF5** the same by keyboard (key 6).
- **UQF3** HOME on logical 2 (button 4, side 0, byte 2): Utl selects button 5, logical 3 (the single-sided test image has no side 1, so FOG reports `no disk` in its usual way).
- **UQF4** default configuration (HOME at button 2, partner button 3 blank): nothing changes and FOG stays responsive.
The startup also confirmed the drive-table bytes the formula expects (`LUT[2]=2`, `LUT[3]=66` for buttons 4 and 5; `LUT[2]=1` for button 2).

## Not exercised
- A real double-sided floppy and a CoCo 3 with an SDC and floppies (VCC has no real second side): the opposite-side listing is the existing button path, verified here with drive 1 side 0.
- A floppy HOME whose partner button is unassigned in a real configuration (ignored silently by the existing path).

## Physical acceptance checklist
1. Boot `UTLFLOP.DSK`; marker `FOG-261220.5`. HOME lists 22 files and shows 11 free granules (no `FOG.USR`).
2. SD HOME: Utl still mounts and lists `CFUTILS.DSK` as before.
3. Floppy HOME (a double-sided floppy with the Utilities files on the other side, both sides configured as a button pair): Utl, by click and by key 6, selects the opposite side and lists it; run Utilities from there.
4. With the opposite side not configured as a button, Utl does nothing.

## Physical acceptance

Robert physically accepted the UTLFLOP pair (UTLFLOP.DSK SHA-256 `7bd567d1fc544a618dd87ecd1a02260608ce988a9d30169438b84c723394ca79`, CFUTILS.DSK SHA-256 `c8b5b1460f47f7a0d8963c9a4a7019411d2b3f4233fe23ffec63968c9ed5df58`; marker `FOG-261220.5` confirmed). Results: SD HOME PASS; physical HOME side 0 PASS; physical HOME side 1 WAIVED; keyboard and mouse PASS. Operator: "Working as advertised!" The FOG.USR removal is accepted (HOME 22 files, 11 free granules). Resident FOG 17,737 bytes. Not exercised: physical HOME side 1.
