# Warm return from a swapped module — what a FOG restart really needs (analysis only)

Superseded in part by [PHYSICAL-RESULTS](PHYSICAL-RESULTS.md), which reassesses this analysis with the hardware timing.

Nothing here is implemented. Source: FOG.BAZ lines 3-6, 910-938, 980-982, 100-125, 1160-1170 and the module
return paths in GROUP, FOGOPS, INFO and HELP. Timings are the VCC probe above (1x, no disk latency).

## Why a restart rebuilds so much

`LOAD,R` replaces the program and all ordinary variables, and FOG.BAZ line 4 also runs `CLEAR3000`. Only data held in
CASBUF, the Q packet (`LPOKE`/`LPEEK` area), the saved path buffers, the HBUFF graphics buffers and disk files survives.

## Cold start versus return, step by step

| Step | Cold start | GROUP return (now) | INFO/HELP return (tag 75/82) | Needed on a warm return? |
|---|---|---|---|---|
| Re-DIM F$, FA, M$, D$, DD, DEFFN | yes | yes | yes | Yes (variables are gone), but cheap |
| FOG.CFG parse (GOSUB680, 5+ GETs) | yes | yes | yes | Only the colors and drive map; the Q packet already carries TC, SC, MC, BC |
| FOG.DAT read (17 INPUT strings, the HDRAW draw strings) | yes | yes | yes | Needed, but static; could be cached once in high RAM |
| Button labels (GOSUB700 / 1164) | yes | yes | skipped | Rebuild only if the drive map changed |
| Drive power and map (945) | yes | yes | yes | Only after a SETUP or assignment change |
| HBUFF allocation | yes | yes | skipped | Not after a plain return; the buffers survive |
| Native init (GOSUB174) | yes | yes | skipped | Mostly once per session |
| Palette and HSCREEN2 | yes | yes | yes | Palette only |
| Full GUI redraw (HCLS + frame, icons, buttons) | yes | yes | partly (HCLS14 in GOSUB42) | The screen survives LOAD; static chrome could be restored with HPUT |
| Directory list | read from disk | FF list from the new FOG.SWP | restored from the saved Q context | After GROUP open, yes (new content); after INFO/HELP/cancel, no |

## What the data says

- The INFO/HELP tagged return saves about 1.4 s of 5.7 s in VCC, so the existing fast path skips little: FOG.CFG,
  FOG.DAT, the DIMs, the palette, HCLS and the redraw all still run.
- On the probe's GROUP run, FOG restart G-K is 5.1 s and the cold start 7.7 s.
- Largest restart blocks (VCC, 1x): palette and GUI redraw 2.07 s, config and labels 1.55 s, directory build 1.32 s.

## Possible warm-return path (not implemented)

A single "warm" tag meaning: variables rebuilt as today, but FOG.CFG not re-parsed (carry the few values in the Q
packet), FOG.DAT cached in high RAM instead of re-read, no HBUFF or native init, and the GUI chrome restored from a
saved graphics buffer. The list is rebuilt only for the module that changed it (GROUP, FOGOPS). It would help GROUP,
FOGOPS, INFO and HELP together, and its main risk is a stale value after SETUP or a drive assignment (those would keep
the full path). Expected saving in VCC: roughly 2.5-3.5 s of the 5.1 s restart, plus the disk reads of FOG.CFG and
FOG.DAT on hardware. Decide after the hardware timing shows whether the restart or the two LOADs dominate.
