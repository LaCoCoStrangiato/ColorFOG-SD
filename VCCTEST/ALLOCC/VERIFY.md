# ALLOCC — mounted-directory string allocation (acceptance candidate, unpromoted)

FOG-261213.7. RENDRV with variant C at FOG.BAZ line 126 only (`allocc.patch`; the other change is the line 2 marker):

- name field `LEFT$(F$(R)+"            ",14)` became `F$(R)+LEFT$("            ",14-LEN(F$(R)))`
- drive suffix `+RIGHT$("   "+STR$(DR),4)` became `+("  "+STR$(DR))`

| Item | Value |
|---|---|
| Disk | `ALLOCC.DSK`, SHA-256 `562de3a5463840a6770a3bfb9132cec31c1582ed55c946a79f85e8c22155a691` (two builds identical) |
| Resident FOG | **17,815** (+5 against RENDRV 17,810; approved above the 17,800 planning ceiling) |
| FOGOPS | 8,248, same as OPSERR2 (English error reporting preserved; source untouched) |
| Native and Utilities | `native` and `nonresidentINFO` sections of BUILD.json identical to RENDRV; `CFUTILS.DSK` SHA `d8de9d8c…1092` identical |
| Source change | `git diff` touches only FOG.BAZ lines 2 and 126 |

All earlier corrections (RENTY, RENDUP, RENDRV, OPSERR2) are untouched: no other line differs from HEAD.

## 14-character bound (no defensive check added)

`14-LEN(F$(R))` is negative only if `LEN(F$(R))>14`. Every value `F$(R)` can hold when line 126 draws (the `HM` path
returns before the expression):

| Source | Length |
|---|---|
| `F$(N)=LEFT$(T1$,ASC(T2$))`, directory and collection entries (line 81) | at most 12: `T1$` is a 12-byte FIELD in the collection path and a 12-byte descriptor in the native USR2 bind (the helper stores length 12; scratch record name field is 12 bytes) |
| `F$(0)="blank disk"` (empty directory) | 10 |
| `F$(1)="no disk"` (no medium) | 7 |
| `F$(1)="   *DOS*"` (OS-9/DOS volume) | 8 |
| `F$(N)=" "` fillers and `F$(0)=" "` | 1 |
| `F$(0)=F$(F-OF)` (restore copy, line 1162/1169) | same as a source above |
| `STRING$(12,32)` fillers (HM path only) | 12 |

The "I/O error" text is an `HPRINT` literal at line 280, not an `F$` value. The invariant holds, so no check was added.
Width: for lengths 0, 1 and 2 to 12 the original field is 12, 13 and 14 characters and the new form is the same.

## Reused evidence ([ALLOCSTR](../ALLOCSTR/README.md))

Re-confirmed on this disk rather than the scratch variant (VCC, OPS_FAST):

- Net bytes per move, 60 keyboard moves: mean **29.3** (29 to 31), 2 collections; RENDRV control was 49.6 (48 to 50), 4 collections.
- Pixels: the 40-move, 11-name run (names of 1 to 12 characters including `X`, `A.B`, `ABCDEFGH.IJK`) produces frame hashes
  identical to the RENDRV control at every move (zero differences).
  Logs: `latency/ALLOCC-walk.log`, `latency/ALLOCC-visual.log`.

## Latency (normal speed, VCC Throttle=1)

Diagnostic builds (not kept; recipe `latency/timer-patch.cjs`) add `ZT=TIMER` at line 123 and print `TIMER-ZT` after the
selection is drawn (end of line 128), so each number is the ticks from key decode to the finished redraw. Two
60-move runs per build over 11 names, keyboard right and left. One tick is 16.7 ms.

| Build | Samples | Steady-move mean | Median | Mean over all moves | Collections | Pause per collection |
|---|---|---|---|---|---|---|
| RENDRV | 56 + 60 | 18.65 ticks (311 ms) | 19 | 19.53 ticks (325.5 ms) | 8 in 116 moves (one per 14.5) | +11 to +13 ticks (about 200 ms) |
| ALLOCC | 56 + 58 | 18.72 ticks (312 ms) | 19 | 19.18 ticks (319.6 ms) | 4 in 114 moves (one per 28.5) | +12 to +13 ticks (about 210 ms) |

- Steady movement: ALLOCC is 0.07 ticks (about 1 ms) slower, below the 16.7 ms timer resolution and the
  run-to-run spread (the two RENDRV runs differ from each other by 0.03 ticks, the two ALLOCC runs by 0.04). The added
  `LEN` and subtraction therefore do not measurably affect ordinary selection movement.
- Garbage-collection pauses: unchanged in size (about 200 ms) but half as frequent.
- Net effect: the mean over all moves improves by about 5.9 ms (1.8%), which is the collection frequency, not the steady cost.
- Limits: sampled from the text screen (a few samples were lost to row wrapping, hence 56 to 60 per run); VCC timing,
  not hardware; the steady figure includes the emulator's keyboard handling.

## Hardware checklist for Robert

Browse a mounted directory (drive 2 or 3 image or a physical floppy) with mixed name lengths including a one-letter name
and a 12-character name; confirm the name and the type/drive field are identical to RENDRV, with no leftover characters
when a long name is followed by a short one. Repeat on an empty disk ("blank disk"), with no disk, in a collection,
after a page change, after an INFO/HELP return, and after a RENAME. Move through a long listing quickly and note whether
the pauses are less frequent.
