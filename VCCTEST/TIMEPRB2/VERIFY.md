# TIMEPR2 — second timing probe (diagnostic only, not a promotion candidate)

Built on HEAD (RENDRV source, FOG-261213.4) plus `timing-probe2.patch` (this folder; it includes the first probe). `SRC512` is unchanged.

| Item | Value |
|---|---|
| Disk | `TIMEPR2.DSK`, SHA-256 `5c58980121d2e46d9782faeec19f07d629e16667061dd6ca5d3a2aef0238d7ce` (two builds identical) |
| Resident FOG | 17,945 bytes (+135 against RENDRV 17,810; diagnostic only) |
| Markers | FOG-261213.6, GROUP-261213.1 |
| Unchanged | FOGOPS 8,248, native payloads, `CFUTILS.DSK` (SHA `d8de9d8c…1092`) |

Rebuild: apply the patch, `node SRC512/build.cjs --candidate TIMEPR2 VCCTEST/POLISH <outdir>`, then `git checkout SRC512/FOG.BAZ SRC512/GROUP.BAZ`.

## Checkpoints (each is `PRINT"x";TIMER;`, 60 ticks per second, 16-bit wrap at 65,536)

Flow 1, opening a .FOG collection (as TIMEPRB, with two new letters inside the job-ticket routine, FOG.BAZ GOSUB83):

| Label | Where |
|---|---|
| A | start of the .FOG open (line 870) |
| a | line 84, after the drive select and motor-on (`GOSUB948`) |
| P | line 85, after the FDRV.SWP open, read and close (`GOSUB91`) |
| B | line 871, after the FSET.SWP open, two PUTs and close |
| C, D, E, F, G, H, I, J, K | as in `../TIMEPRB/VERIFY.md` |

So A to a is drive select, a to P is the FDRV.SWP read, P to B is the FSET.SWP write.

Flow 2, an INFO round trip from the normal directory listing (also covers HELP and FOGOPS returns that use the tag path):

| Label | Where |
|---|---|
| G | FOG restart (line 3) |
| H | config, FOG.DAT and labels done (line 935) |
| I | native init done (line 938) |
| j | after the tagged-return list rebuild (`GOSUB62`, line 1162) |
| K | end of the tagged-return restore, before the input loop |

## Physical test (Robert)

Run each flow on floppy HOME and SD HOME. Read the log from the text screen after leaving FOG to BASIC with Exit and Yes.
Add 65,536 to any negative difference. Record a stopwatch total as well; TIMER excludes interrupt-masked disk time.

1. Open flow: Enter on a one-entry .FOG, Execute. Read the last `A a P B C D E F G H I J K` run.
2. INFO flow: Enter on any file in a floppy directory listing, choose Info, press a key to return. Read the last `G H I j K` run.
   Each flow leaves other `G H I J K` runs before it (the start-up baseline); use the last run that matches the flow.

## VCC results (1x, SD-image HOME, floppy listing, one-entry ONE.FOG)

Open flow, log read from the text screen:
`A 5900 a 5904 P 5908 B 5915 C 5949 D 5990 E 6070 F 6074 G 6159 H 6251 I 6263 J 6388 K 6465`

| Segment | Ticks | Seconds |
|---|---|---|
| A-a drive select, motor | 4 | 0.07 |
| a-P FDRV.SWP read | 4 | 0.07 |
| P-B FSET.SWP write | 7 | 0.12 |
| B-C to the GROUP load | 34 | 0.57 |
| C-D LOAD GROUP | 41 | 0.68 |
| D-E GROUP | 80 | 1.33 |
| E-F | 4 | 0.07 |
| F-G LOAD FOG | 85 | 1.42 |
| G-H config, FOG.DAT, labels | 92 | 1.53 |
| H-I native init | 12 | 0.20 |
| I-J palette and chrome | 125 | 2.08 |
| J-K FOG.SWP list and draw | 77 | 1.28 |
| Total A-K | 565 | 9.42 |

INFO round trip (tag 82), same build: `G 6428 H 6518 I 6527 j 6623 K 6629`.

| Segment | Ticks | Seconds |
|---|---|---|
| G-H | 90 | 1.50 |
| H-I | 9 | 0.15 |
| I-j tagged restore and list | 96 | 1.60 |
| j-K | 6 | 0.10 |
| Total G-K | 201 | 3.35 |

Against the GROUP return (G-K 306 ticks, 5.10 s) the tagged return is 105 ticks (1.75 s) shorter. All of the difference is
the palette, HSCREEN2 and chrome redraw plus native init and HBUFF work; G-H is unchanged (90 against 92).
VCC models no disk latency, so these are CPU figures. Floppy values for the split of A-B come from the hardware run.

## Physical results (Robert, floppy HOME, two complete open runs)

```
Run 1: A 36267 a 36271 P 36323 B 36355 C 36377 D 36475 E 36656 F 36660 G 36846 H 36979 I 36990 J 37114 K 37245
Run 2: A 39904 a 39908 P 39960 B 39992 C 40012 D 40109 E 40254 F 40257 G 40445 H 40583 I 40595 J 40717 K 40849
```

| Segment | Run 1 ticks | Run 2 ticks | Average s |
|---|---|---|---|
| A-a drive select, motor | 4 | 4 | 0.07 |
| a-P FDRV.SWP read | 52 | 52 | 0.87 |
| P-B FSET.SWP write | 32 | 32 | 0.53 |
| B-C to the GROUP load | 22 | 20 | 0.35 |
| C-D LOAD GROUP | 98 | 97 | 1.62 |
| D-E GROUP parse and staging | 181 | 145 | 2.72 |
| E-F | 4 | 3 | 0.06 |
| F-G LOAD FOG | 186 | 188 | 3.12 |
| G-H config, FOG.DAT, labels | 133 | 138 | 2.26 |
| H-I native init | 11 | 12 | 0.19 |
| I-J palette and chrome | 124 | 122 | 2.05 |
| J-K FOG.SWP list and draw | 131 | 132 | 2.19 |
| Total A-K | 978 (16.30 s) | 945 (15.75 s) | 16.03 s |

Stopwatch for the whole open: about 23 s (TIMER undercounts interrupt-masked floppy disk time by about 7 s here).
The FDRV.SWP read (0.87 s) is 59% of the 1.47 s job-ticket step and the FSET.SWP write (0.53 s) is 36%.
INFO-flow floppy numbers were not part of this report.

## Conclusion

Robert confirmed that floppy HOME performance is not a primary optimization target; floppy HOME stays supported.
The collection-loading investigation is closed. Every proposed optimization (ranks 1 to 3, FOG.CFG/FOG.DAT caching)
is shelved, and nothing is implemented. The builds (TIMEPRB, TIMEPR2), patches and this evidence are kept as is.
