# PERFOPEN — where the time goes when a .FOG collection opens

Investigation only: no executable change, no candidate. Build under test: RENDRV (FOG-261213.4, resident 17,810).
Harness: `harness/` (part `fogopen`; `PERF_FOG=1` adds a one-entry `ONE.FOG` to the disposable floppy; `PERF_DOWNS=5`
turns the run into an INFO round trip for comparison). VCC 2.1.9.3 at 1x (Throttle=1), because this is a timing measurement.
Sampling resolution is about 0.5 s (each RAM read costs that long), so phase times are +/-0.5 s.

## Measured (VCC 1x, floppy listing, one-entry collection, HOME = SD image)

| Phase | Time |
|---|---|
| FOG.BAZ: Enter on ONE.FOG, popup Execute, mark job (FSET.SWP write) | ~1.0 s |
| LOAD GROUP.BAZ | ~0.5 s |
| GROUP.BAZ runs (7,999 bytes): FSET read, path checks, parse, FOG.SWP staging | ~1.3-1.7 s |
| LOAD FOG.BAZ (17,810) | ~1.0-1.4 s |
| FOG.BAZ restart and first presentation | ~5.7 s |
| Total (two runs) | 11.2 s and 10.9 s |

INFO round trip for comparison (tagged context-restore return): FOG restart after the LOAD is about 4.3 s, so the tagged
return avoids only about 1.4 s of the 5.7 s.

## Reading

- Everything in the sequence is independent of collection size (one entry here): two module LOADs, three small HOME
  file operations, then a complete FOG restart.
- FOG's restart is the largest single block in VCC. It is pure BASIC: FOG.CFG parse (GOSUB680, several GETs), FOG.DAT
  (17 INPUTs), button labels, native init, palette, full GUI redraw (line 100 onward), then the 24-row list build and draw.
- VCC accounts for about 11 s of the more than 20 s seen on hardware. VCC models no floppy or SDC latency. The rest
  (about 9 s or more) is disk-side: LOADing roughly 8 KB plus 18 KB of tokenized program, FSET.SWP and FOG.SWP writes,
  FOG.CFG/FOG.DAT reads, drive motor spin-up and native SDC calls. This split is an inference, not a measurement.
- Not measured: an SD-mounted .FOG, physical timing, per-line CPU cost at finer than 0.5 s.
