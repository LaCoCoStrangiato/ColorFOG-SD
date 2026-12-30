# THMLOAD — THEME opens FOG.CFG once for the theme scan

**Physically accepted by Robert (see Physical acceptance below).** Unpromoted, unpushed. Baseline: hardware-accepted POPLEAN, commit `0e2c837`. Only `SRC512/THEME.BAZ` changed ([thmload.patch](thmload.patch), reproducible with [tools/apply-edits.cjs](tools/apply-edits.cjs)); SETUP, resident FOG, the Loader, native code, `FHEDIT.BAZ`, the CFG format, HELP records and Utilities are untouched. THMEDIT (ROADMAP item 31) is not part of this candidate.

## Candidate

| Item | Value |
| --- | --- |
| **Physical acceptance disk** | `<repo>\VCCTEST\THMLOAD\THMLOAD.DSK` (SHA-256 `9daff8be7b0ec937627710add5016aef6737f78eeda5b240cae9750f95f9b78a`, two builds identical) |
| Companion | `VCCTEST/THMLOAD/CFUTILS.DSK` (`d8de9d8c…1092`, byte-identical to POPLEAN) |
| Markers | `THEME-261220.9` (THEME.BAZ line 2); `SETUP-261220.6` and resident FOG `FOG-261220.3` unchanged (17,664) |
| Build | `node SRC512/build.cjs --candidate THMLOAD VCCTEST/POLISH <empty dir>`; [BUILD.json](BUILD.json) |

## Sizes

| | POPLEAN | THMLOAD | Change |
| --- | ---: | ---: | ---: |
| SETUP.BAZ | 16,059 | 16,059 | 0 |
| THEME.BAZ | 9,892 | **9,694** | **−198** |

Granules: SETUP **7**, THEME **5** (unchanged); HOME disk free 7 granules (16,128 bytes).

## Source changes (THEME.BAZ)

| Item | Change |
| --- | --- |
| 1. One open for the scan (600–617) | Lines 600–602 and the per-record open of 611–614/617 are replaced by one routine at 611–616: `OPEN"D",#2,"FOG.CFG",32:FIELD#2,32 AS U$` once, then `FORQ=5TO13`: slots 5–12 and, when `SN<5`, the factory source `N=SN` (Q=13; skipped when `SN>4`). Each record is read by `GET`, its signature checked, and its 11 values validated while being converted into the existing `U()` (the same ranges as before). Only a record that passes every test is published: 603 copies `U()` to `R(N-1,·)` and 605/606/608 take the name from `U$` before the next `GET` overwrites the FIELD. Missing records (`LOF`), bad signatures, out-of-range values and invalid names keep the built-in defaults exactly as before. `CLOSE#2` is at the end of the scan, before the drawing sequence. The progress messages are kept. |
| Error handling | Unchanged in kind: line 1001 still closes, keeps going and jumps to 621 for an error inside the scan; its window is now 611–616 (was 611–614). Errors in the name routines 603–608 stay fatal, as before. The `U$=U$` copy and `S` flag are gone (no longer needed). |
| 2. User fallback colours (490–497) | The four user rows no longer repeat the Blue Sky values: 490 reads the eight built-in rows with colours, then copies `R(1,·)` into slots 9–12 and reads only their names; DATA 497 is `User 1,User 2,User 3,User 4`. The copy happens in 490, before any scan, so a saved factory-source override of slot 2 cannot change the fallbacks. |
| 3. Dead lines | 719–720 removed (nothing referenced them). |

No new arrays, caching, native code or buffers; the warm-transfer packet, live SETUP state, graphics resources, palette behaviour and buffer ownership are untouched.

## VCC (unthrottled; fixture-local ini; harness (retained privately), traces in logs (retained privately))

Mode **F** on the POPLEAN disk (baseline) and the THMLOAD disk, each with two patched `FOG.CFG` variants ([tools/make-fixtures.cjs](tools/make-fixtures.cjs); the file is rewritten and read back to confirm it). All four runs `SUMMARY failures=0`. After THEME opens, the scenario selects each of the 12 slots in turn and records the name and the 11 values in `U()` (loaded from `R()` on selection).

| Fixture | Records | Result |
| --- | --- | --- |
| **A** (active theme 7) | slot 6 shade > 63; slot 7 bad signature; slot 9 quote in the name; slot 10 colour role 10; slot 12 record missing; the rest valid | The 12-slot tables of baseline and candidate are **identical**. Slot 6 stays `Navy`, slot 7 `Rose` (built-in values); slot 9 keeps its saved colours with the default name `User 1`; slot 10 gets the Blue Sky colours and `User 2`; slot 12 is `User 4` with Blue Sky colours; valid records (names `Rose`, `Plum` default for a blank name, `Blues`) are published |
| **B** (active theme 1, so `SN<5`) | factory source: record 12 (slot 2) holds a saved override; slot 12 missing | Tables **identical**. Slot 2 shows the override (shade 44, text colour 3); slot 12 still shows the **built-in** Blue Sky colours, so the fallbacks are initialised before the override |

Successful startup: THEME reached idle in all runs; three launches per run.

**Startup timing** (existing harness, throttled at 1x so CPU time counts, fixture A, key press to THEME idle, including about 1.0 s of fixed key hold and gap; three launches each; unthrottled runs show no difference because the emulated disk is instant):

| | Launch 1 | Launch 2 | Launch 3 | Mean |
| --- | ---: | ---: | ---: | ---: |
| POPLEAN | 9,072 ms | 9,098 ms | 9,099 ms | 9,090 ms |
| THMLOAD | 9,026 ms | 9,044 ms | 9,021 ms | 9,030 ms |

About 60 ms (0.7 %) faster under emulation, consistent across the three launches but small against the roughly 8 s launch, which is dominated by loading SETUP.BAZ and THEME.BAZ. Eight fewer opens of `FOG.CFG` should matter more on real media (directory search and open per record on the SD card or floppy); that is for the physical test.

## Not exercised

- An injected error inside the scan (the 1001 window change 611–614 → 611–616 follows the new line numbers but was not run).
- A missing `FOG.CFG`, a read-only HOME and real media timing.
- The THEME features themselves (selection, editing, Help, Colors chart): unchanged code, covered by earlier acceptance.

## Physical acceptance checklist

1. Boot `THMLOAD.DSK`; markers `THEME-261220.9`, `SETUP-261220.6`. Open THEME from SETUP's Color Theme row: it starts as before, with all themes and names you expect, user names included.
2. Compare how long THEME takes to appear against POPLEAN (a stopwatch from Enter to the grid is enough); report any difference.
3. Select each of the 12 slots: names and colours as before (default `Blue Sky`-coloured `User 1`–`User 4` for slots that have never been saved).
4. Start with a factory theme (Grey, Blue Sky, Lime or Victory) active in SETUP, then open THEME: the active theme loads normally.
5. Save a user theme, leave THEME, re-enter: the saved name and colours are found.

## Physical acceptance

Robert physically accepted THMLOAD.DSK (SHA-256 `9daff8be7b0ec937627710add5016aef6737f78eeda5b240cae9750f95f9b78a`; THEME-261220.9 9,694 bytes; SETUP-261220.6 16,059 and FOG-261220.3 unchanged). THEME-261220.9 confirmed and all five physical checks passed. Physical loading time: POPLEAN about 11 seconds, THMLOAD about 10 seconds. SETUP 7 granules and THEME 5, unchanged. Not exercised: an injected error inside the scan, a missing FOG.CFG, a read-only HOME.
