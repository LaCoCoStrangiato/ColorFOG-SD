# TIMEPRB — collection-open timing probe (DIAGNOSTIC ONLY)

**Not a promotion candidate and not for release.** It exists only to measure where the time goes when a `.FOG`
collection opens. The instrumentation is kept out of the source tree: `timing-probe.patch` applies to the
current SRC512 (HEAD, FOG-261213.4 / GROUP-261201.1) and the disk is built from the patched tree.
Rebuild: `git apply VCCTEST/TIMEPRB/timing-probe.patch`, then
`node SRC512/build.cjs --candidate TIMEPRB VCCTEST/POLISH <outdir>`, then `git checkout SRC512/FOG.BAZ SRC512/GROUP.BAZ`.
TIMEPRB.DSK SHA-256 `81fa01e44c2cfa6d59dc462c2963c4ef5bdbca567a6a66f097990d1c8bfef27c` (a rebuild from the patch gives the same hash). Resident FOG 17,900 (+90 against
RENDRV, over the ceiling, diagnostic only); FOGOPS and the native and Utilities payloads are unchanged; CFUTILS.DSK is
identical. Markers: FOG-261213.5, GROUP-261213.1.

## What it prints

Each checkpoint does `PRINT"x";TIMER;` (no newline) to the text screen, the same log the existing diagnostics use.
None is inside a tight loop; the K and J lines also print on any later redraw, so do nothing else before reading it.

| Label | Where | Meaning |
|---|---|---|
| A | FOG.BAZ 870 | Execute on the `.FOG` entry |
| B | FOG.BAZ 871 | after the FSET.SWP preparation (GOSUB83) |
| C | FOG.BAZ 876 | immediately before `LOAD GROUP.BAZ` |
| D | GROUP.BAZ 10 | GROUP entry |
| E | GROUP.BAZ 45 | collection parsed and FOG.SWP staged |
| F | GROUP.BAZ 175 | immediately before `LOAD FOG.BAZ` |
| G | FOG.BAZ 3 | FOG entry |
| H | FOG.BAZ 935 | FOG.CFG, FOG.DAT and button labels done |
| I | FOG.BAZ 938 | native initialization done |
| J | FOG.BAZ 120 | palette and GUI redraw done (start of directory build) |
| K | FOG.BAZ 120/121/122 | directory presentation done, just before the idle loop |

A cold start prints G to K once as well, so the first lines of the log are the start-up baseline.

## TIMER notes

- TIMER is the 60 Hz counter at $0112, so seconds = ticks / 60. Neither `CLEAR` nor `LOAD,R` touches it; VCC showed
  a continuous, increasing series across both module loads.
- It is 16-bit and wraps at 65,536 (about 18.2 minutes). If a later label is smaller than an earlier one, add 65,536
  to the difference.
- **Disk BASIC masks interrupts during disk transfers**, so TIMER undercounts disk time on hardware. VCC models no
  such delay. Record a stopwatch total (Enter on Execute until the list appears) as well: stopwatch minus TIMER total
  is roughly the disk time.

## Reading the log

1. When the collection is showing, exit FOG to BASIC (Exit button, Yes). The text screen keeps the log; the exit
   report scrolls only a few lines. Capture the screen (photo or retype). Numbers can wrap across a row, for example
   `G 52` then `41`.
2. Find the last run of `A ... K` (the open); the first run of `G ... K` is the start-up.
3. Differences: AB FSET.SWP prep, BC to the GROUP load, CD LOAD GROUP, DE parse and FOG.SWP staging, EF final
   hand-off, FG LOAD FOG.BAZ, GH config and labels, HI native init, IJ palette and GUI redraw, JK directory build.

## VCC result (floppy collection, HOME SD image, 1x), proving the probe

`G 2047 H 2140 I 2152 J 2292 K 2510 | A 4980 B 4996 C 5032 D 5073 E 5153 F 5157 G 5241 H 5334 I 5345 J 5469 K 5548`

| Segment | Ticks | Seconds |
|---|---|---|
| A-B FSET.SWP prep | 16 | 0.27 |
| B-C | 36 | 0.60 |
| C-D LOAD GROUP | 41 | 0.68 |
| D-E parse and stage | 80 | 1.33 |
| E-F | 4 | 0.07 |
| F-G LOAD FOG | 84 | 1.40 |
| G-H config and labels | 93 | 1.55 |
| H-I native init | 11 | 0.18 |
| I-J palette and GUI redraw | 124 | 2.07 |
| J-K directory | 79 | 1.32 |
| **A-K** | **568** | **9.5** |

FOG restart (G-K) is 307 ticks (5.1 s); the cold start's G-K was 463 ticks (7.7 s).

## Test matrix for Robert

HOME on floppy or SD, with a single-entry collection on a floppy or an SD-mounted image: four combinations. For each,
note the HOME type, the collection location, the stopwatch total and the log. Keep the usual
disposable media; the open writes FSET.SWP and FOG.SWP on HOME.

Physical results from Robert and the reassessment: [PHYSICAL-RESULTS](PHYSICAL-RESULTS.md).
