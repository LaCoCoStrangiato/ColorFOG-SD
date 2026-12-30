# TIMEPRB physical results and warm-return reassessment

Follow-up: [TIMEPRB2 analysis](../TIMEPRB2/ANALYSIS.md) revises ranks 1 and 3 (alternatives, not cumulative) and the byte costs.

Investigation only. Nothing here is implemented. TIMEPRB remains a diagnostic build, not a promotion candidate.
Checkpoint labels A-K are defined in [VERIFY.md](VERIFY.md). One tick is 1/60 s.

## 1. Physical evidence (Robert, real CoCo 3 with CoCo SDC and floppy)

### SD HOME, mixed collection sources, three runs

TIMER totals 9.17, 9.98 and 9.10 s, average about 9.42 s. Stopwatch about 10 s. Clean-exit `?MEM` 673.

### Floppy HOME, two complete runs

```
Run 1: A 56719 B 56816 C 56837 D 56938 E 57037 F 57041 G 57259 H 57418 I 57430 J 57553 K 57685
Run 2: A 59142 B 59228 C 59248 D 59351 E 59495 F 59499 G 59719 H 59881 I 59893 J 60015 K 60149
```

TIMER totals 16.10 s and 16.78 s, average 16.44 s. Stopwatch about 20 s. Robert confirmed the slowdown follows HOME,
not where the collection came from (floppy or SD gave the same result).

### Segment table (ticks derived from the runs above; seconds = ticks / 60)

| Segment | What runs | Run 1 | Run 2 | Floppy avg s | SD avg s (est.) | Floppy extra s (Robert) |
|---|---|---|---|---|---|---|
| A-B | FSET.SWP preparation (GOSUB83) | 97 | 86 | 1.53 | 0.27 | 1.26 |
| B-C | up to the GROUP LOAD | 21 | 20 | 0.34 | 0.34 | - |
| C-D | LOAD GROUP.BAZ (4 granules) | 101 | 103 | 1.70 | 0.70 | 1.00 |
| D-E | GROUP parse and FOG.SWP staging | 99 | 144 | 2.03 | 1.34 | 0.69 |
| E-F | to the FOG LOAD | 4 | 4 | 0.07 | 0.07 | - |
| F-G | LOAD FOG.BAZ (8 granules) | 218 | 220 | 3.65 | 1.46 | 2.19 |
| G-H | FOG.CFG, FOG.DAT, button labels | 159 | 162 | 2.68 | 1.59 | 1.09 |
| H-I | HBUFF and native init | 12 | 12 | 0.20 | 0.20 | - |
| I-J | palette, HSCREEN2, GUI chrome | 123 | 122 | 2.04 | 2.04 | ~0 |
| J-K | FOG.SWP list read and presentation | 132 | 134 | 2.22 | 1.36 | 0.86 |
| Total | | 966 | 1,007 | 16.44 | 9.37 | 7.09 |

The SD column is the floppy average minus Robert's measured extra, so it is derived, not measured. It sums to 9.37 s
against the measured SD average of 9.42 s, which supports the derivation. The SD hardware total (9.42 s) also matches
the earlier VCC run (9.5 s), so VCC is a fair model of SD HOME. The floppy-only cost, 7.09 s, is all disk access.

### Reading the numbers

- Floppy HOME is 75% slower than SD HOME (16.4 s against 9.4 s). 43% of the floppy time is floppy-specific disk cost.
- The stopwatch exceeds TIMER by about 3.6 s on floppy and only about 0.6 s on SD. This is consistent with Disk BASIC
  masking interrupts during floppy transfers, so TIMER undercounts exactly the disk time. The real floppy penalty is
  therefore nearer 10 s than 7 s, and every floppy figure in the table is a lower bound.
- Cost model from the two LOADs: about 0.25-0.27 s of extra floppy time per granule loaded (GROUP 4 granules, 1.00 s;
  FOG 8 granules, 2.19 s). A small file opened and accessed on floppy HOME costs about 0.5-0.6 s (FOG.CFG plus FOG.DAT
  together, 1.09 s).
- The 2.04 s palette and chrome redraw (I-J) does not depend on media. It is 22% of the SD time.
- The two module LOADs are 5.35 s of the 16.44 s (33%) on floppy and 2.16 s of 9.37 s (23%) on SD.

## 2. Reassessment of the opportunities

Savings are estimates from the table, not measurements. "Resident" is the change in FOG.BAZ bytes; the build is already
over the 17,800 ceiling (17,810), so any addition needs an offsetting trim or an explicit decision.

### Your four questions

**FOG.CFG and FOG.DAT reads.** Both are needed on every FOG start. The disk part is about 1.09 s on floppy, but the
larger share of G-H (about 1.6 s on SD) is CPU: INPUT parses 2,051 bytes of FOG.DAT into 17 strings, and the config
and label code runs. Keeping the data in RAM does not remove the CPU cost unless a native copy routine restores the
strings, because a BASIC LPEEK loop (the style of line 1310) is no faster than INPUT. Avoiding the reads would
therefore need the "elaborate caching" you ruled out. Not recommended now.

**GUI chrome redraw.** The existing tagged return (Q tag 75/82, used by INFO, HELP and FOGOPS) already jumps from
line 980 to line 1160 and skips the palette loop, HSCREEN2, the chrome in lines 100-115, HBUFF allocation and native
init. GROUP.BAZ line 45 already tolerates those tags, and line 1168 already rebuilds the list from FOG.SWP when
`Q+8` is 2 (the FOGOPS return after Kill or Move). So most of a lighter GROUP return exists today and only the .FOG
open does not use it. The chrome saving is not measured separately; the VCC INFO round trip showed the whole tagged
return saving about 1.4 s of 5.7 s. Estimate for a GROUP return: 1.0-1.5 s on any HOME.

**Is FSET.SWP preparation necessary?** As designed, yes: FSET.SWP is the job ticket GROUP reads at line 15 (name,
source drive, attribute and the FF flag). In principle no: FOG and GROUP already share a mailbox in low memory
(`LPOKE7808` count, `7809` drive number, `7810` drive, `7816` path buffer), and the INFO hand-off carries 20 bytes in
the Q packet. For a .FOG open, line 85 also calls GOSUB91, which opens, reads and closes FDRV.SWP only to compute a
mode byte that GROUP never reads (GROUP uses header bytes 1, 2 and 8; only FOGOPS uses byte 3). That read is pure
overhead for this operation.

**Existing preserved state for a simpler return.** Yes: the Q packet, the low-memory mailbox, the HBUFF buffers, the
palette and the graphics screen all survive `LOAD,R`. That is what the tag-82 return already relies on.

### Ranking

| Rank | Opportunity | Floppy saving | SD saving | Resident | Swapped modules | Risk |
|---|---|---|---|---|---|---|
| 1 | Skip the FDRV.SWP read when opening a .FOG | 0.4-0.6 s | 0.05-0.1 s | +10 to +20 B | none | Low, but line 83 is shared with file marking (line 34), so the skip needs a flag set only by line 871; a stale `OP=7` is not safe |
| 2 | Return from GROUP through the existing tag-82 path (no palette, HSCREEN2 or chrome redraw) | 1.0-1.5 s | 1.0-1.5 s | +20 to +40 B (set the tag and context before the GROUP LOAD) | GROUP none expected | Medium-high: list rebuild, collection flag FF, status line left by GROUP, palette in FF mode; needs hardware visual checks |
| 3 | Hand the open request to GROUP through the low-memory mailbox instead of FSET.SWP | 1.5-1.8 s (includes GROUP's own FSET read in D-E) | 0.3-0.4 s | +50 to +80 B net | GROUP +about 60 B | Medium: changes the FOG-GROUP contract; GROUP still needs FSET.SWP for its other callers |
| 4 | Cache FOG.CFG and FOG.DAT in RAM | up to 1.09 s | 0.1-0.3 s | +60 to +100 B, plus a native copy helper | none | High and elaborate; rejected for now |
| 5 | Shrink resident FOG or GROUP | about 0.12 s per KB per reload on floppy | about 0.05 s per KB | negative | none | Long term, no single lever |

Rank 1 is the cheapest and is mostly independent: it removes about a third to a half of the floppy-only FSET cost and
is subsumed by rank 3 if that is ever done. Rank 2 is the only item that helps every HOME type by a similar amount and
reuses code that already ships, so it has the best payoff per byte, but it carries the most behavioral risk and I
would not choose it without a measurement of what the tagged return actually costs. The FOG.SWP list read (J-K) has
little to remove: for a one-entry collection it is one open and one GET, and the rest is drawing.

Combined estimate if ranks 1-3 were all done (rank 1 is part of rank 3): floppy HOME about 16.4 s to 13-14 s of
TIMER, SD HOME about 9.4 s to 7.5-8 s. The two module LOADs (about 5.4 s on floppy) and the cold-style variable
rebuild remain.

### Non-code mitigation

An SD HOME gives 9.4 s against 16.4 s for floppy HOME, a larger gain than any code change above. This belongs in the
User Guide and in the Loader requirements check (ROADMAP item 16).

## 3. What I would measure before deciding

One more diagnostic run would settle rank 2 without guessing: the same checkpoint prints (G to K) on an INFO round
trip, to read the real cost of the tagged return on SD and floppy HOME, and one extra checkpoint between the FDRV.SWP
read and the FSET.SWP write inside GOSUB83 to split the 1.26 s. Both are small TIMEPRB variants; neither is
authorized by this document.

## 4. Caveats

- The SD column and every savings figure are derived or estimated; the per-segment SD hardware values were not
  recorded.
- Only two floppy runs and three SD runs exist; run 2 DE was 45 ticks longer than run 1, so expect about 0.5 s of
  run-to-run noise in individual segments.
- TIMER excludes interrupt-masked disk time, as above.
