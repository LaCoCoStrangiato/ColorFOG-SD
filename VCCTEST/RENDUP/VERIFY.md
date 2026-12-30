# RENDUP — RENAME padding, duplicate-name recovery, fatal-screen deduplication

Build FOG-261213.3, based on RENTY (commit 9a02c86). Unpromoted. Only FOG.BAZ differs from RENTY;
CFUTILS.DSK and the native payloads are unchanged.

Rebuild: `node SRC512/build.cjs --candidate RENDUP VCCTEST/POLISH <outdir>` (two builds gave one hash).
RENDUP.DSK SHA-256 `002a8e65e2ba1441d4d78c281503e2289df568760211af298f8a9a330a0c69d7`. Resident FOG 17,799 (payload 17,802).

## Changes and measured cost (resident bytes, against RENTY 17,761)

| Change | Line | Cost |
|---|---|---|
| Trim up to three trailing spaces from the editable name: `FORL=1TO3:T$=LEFT$(T$,LEN(T$)+(RIGHT$(T$,1)=" ")):NEXT` | 625 | +41 |
| Duplicate filename (Error 33 at 638) reuses the FN recovery: `IF(EC=31OREC=33)ANDEL=638` | 1000 | +8 |
| Fatal screen: drop the second `PRINT"Drive";D` from line 1090 | 1090 | -11 |
| Total | | +38 (17,799) |

Trim alternatives measured: FOR/NEXT on one line +41; conditional loop on a new line 624/625 (needs the dispatch
retargeted at 545) +44 and fewer string operations when nothing needs trimming (one RIGHT$ test versus three
LEFT$/LEN/RIGHT$ rounds). The FOR form is smaller and bounded: the extension field is at most three characters
wide. `F$(R)` is unchanged and still used as the RENAME source. `L` is the scratch variable (reset at line 880).

Fatal-screen audit. Line 1008 prints the raw marker `ERNO in ERLIN` (mandatory, kept) and line 1010 prints
`Drive` + D. Line 1090 printed `Error EC in FOG EL`, `FOG STOPPED` and `Drive` + the same D, so the drive line
appeared twice. Only the duplicate in 1090 is removed; the marker, the 1010 drive log line, the 1090 error line
and line 998's current-drive report remain. The text screen stays the diagnostic log.

## VCC results (2.1.9.3, unthrottled, disposable image mounted through FOG's SD browser, harness in harness/)

| Check | Result |
|---|---|
| Extensionless `LOTUS` | editor opens `LOTUS.` (RENTY: `LOTUS.   `) |
| One-character ext `AB.C` | `AB.C` |
| Two-character ext `CD.EF` | `CD.EF` |
| Three-character ext `GH.IJK` | `GH.IJK` |
| Type `PM4` after the period (no clearing) | renamed to `LOTUS.PM4`, shown in its row, bevel unchanged |
| Rename to existing `F02.TXT` | refused with EC 33 EL 638 at the global handler, editor kept with `F02.TXT`, no stop |
| Then `ZZ.TXT` | renamed; F, row and bevel unchanged |
| Duplicate, then cancel, F=49 OF=36 (later page) | context identical after cancel |

All SUMMARY failures=0. Not covered in VCC: the fatal stop screen itself (needs a forced fatal error), BREAK on
hardware, physical floppy directory read-back (VCC does not update the emulated floppy directory).

## Physical checklist

1. Rename an extensionless file: the editor shows `NAME.` with no trailing spaces; type an extension, Enter.
2. Rename a file with a 1-, 2- and 3-character extension: no padding appears.
3. Rename LOTUS.PM4 to an existing name (for example KAT.FNT): beep, editor keeps the text; edit to a new name or
   cancel with Enter on an empty field or BREAK; page, selection and bevel are unchanged.
4. Confirm RENAME on a physical floppy and an image mounted through FOG still work.
5. Force a genuine fatal error if convenient: the stop screen shows the raw marker, `Drive` once, `Error n in FOG l`,
   `FOG STOPPED` and the current-drive report.
6. Record ?MEM at a clean Quit and after an error.
