# Mailbox and tag-82 reassessment (investigation only)

Nothing here is implemented; sizes below come from throw-away builds that were not kept (tree restored). Timings are
VCC at 1x with an SD-image HOME ([VERIFY.md](VERIFY.md)); floppy values wait for the TIMEPR2 hardware runs.

## 1. Does a collection open need the general job-ticket path?

No. `GOSUB83` builds a ticket for FOGOPS and group saves: a header (count, drive, mode byte, FF flag) plus one 16-byte
record per marked file, after reading FDRV.SWP to compute the mode byte. For a .FOG open GROUP reads only:

| Needed by GROUP (F=7) | Where it is read |
|---|---|
| collection file name (up to 12 characters, with length) | GROUP 25, FSET record 2 |
| source drive | GROUP 25 (`SD=ASC(U4$)`) |
| attribute `AK` (`>128` routes to the "Source image unavailable" path) | GROUP 25 |
| collection flag `GR` (FF, opening from inside a collection) | GROUP 20, header byte 8 |

The count is always 1. The mode byte (header byte 3) is read only by FOGOPS (line 31, `SM`), never by GROUP, so the
FDRV.SWP read is useless for this operation. Sixteen bytes carry everything.

## 2. Can the existing low-memory mailbox carry it?

Not without clobbering live state. The block at `LPOKE 7808` is the record of the collection that is open now, not a
job channel:

| Address | Meaning | Users |
|---|---|---|
| 7808 | count and validity (0 none, 255 invalid, FC valid, 128+FC resolved) | GROUP 30/45/102/900-920, FOGOPS 630/900, INFO 41, FOG 111 |
| 7809 | drive highlight `DN` | FOG 111 and 875 |
| 7810 | source drive | FOG 912, FOGOPS 636, GROUP 100/194 |
| 7811 | removable-media flag | FOG 1302, GROUP 100/194, FOGOPS 636 |
| 7812 | source changed flag | FOG 1302, GROUP/FOGOPS |
| 7816.. | saved 30-byte button-label string (written at 875 for a directory open) | FOG 875/931 |

Its extent is not recorded in `MEMORY512.md` or the architecture notes; it is defined only by these code uses. Putting
a 16-byte request there would either overlap 7816 or require a bigger reservation, and a failed open would leave the
previous collection's state corrupted. I would not use it.

The better carrier is the Q packet (`Q=432575`), which is already the FOG-to-module request channel: INFO, HELP and
FOGOPS requests write DR, cursor, name (Q+5..Q+16), colors and count into Q+1..Q+21 at lines 1153-1154, with the tag
at Q+0 written last. A tag-0 request needs no new reservation: those bytes are already overwritten by every INFO
request. The one cost is that it invalidates a SETUP/THEME packet (magic 84), which INFO already does.

Conclusion: ranks 1 and 3 are alternatives, not cumulative. Rank 3 (a request in the Q packet) removes both the
FDRV.SWP read and the FSET.SWP write, and GROUP's own FSET.SWP read. Rank 1 only removes the FDRV.SWP read and keeps
the other two. FDRV.SWP and FSET.SWP stay in use for marking, FOGOPS and group saves.

## 3. Reusing the tag-82 return for GROUP

What exists: tag 82 makes FOG skip HBUFF0, the palette loop, HSCREEN2, the chrome (lines 100-115) and HBUFF
allocation, and restore the list from the Q packet (lines 1160-1162). GROUP line 45 already passes tags 75/82
through. FOGOPS already returns with `Q+8=2` to rebuild a changed list (1168).

VCC measured the ceiling of the benefit: G-K for an INFO round trip is 3.35 s against 5.10 s for the GROUP return,
a 1.75 s difference that is all chrome, HSCREEN2 and native init. G-H (config, FOG.DAT, labels) is unchanged, so
none of that cost is saved by this route.

It is not a drop-in reuse, because tag 82 restores the same listing and a collection open shows a new one:

| Gap | Detail |
|---|---|
| Old context in the packet | 1160 restores `DR`, cursor `N`, offset `T` and count `FC` from Q+1..Q+3 and Q+18; they hold the old directory. A new collection needs F=1, OF=0, the new FC and the source drive (line 912 sets `DR`, then 1160 overwrites it). GROUP would patch these bytes before returning. |
| Fallback | `IFHM ORN>FC ORN<=T ORN>T+24 THEN981` silently falls back to the full redraw if the packet does not fit the new list. |
| File count | The direct path calls `GOSUB58` (the "Files:" count, OS9 mark); 1162 does not. |
| Disk panel | The old directory's disk name and gauge are still on screen; the direct path never redraws them for a collection either, but the full redraw clears them. A warm return would leave the old panel visible unless it is cleared. This needs a screen comparison on the real display. |
| Request packet | FOG would have to write the INFO-style packet (20 bytes) before the GROUP load, then GROUP rewrites part of it. |

So it is a moderate adapter, not a reuse: I estimate +60 to +100 bytes in FOG and +50 to +70 bytes in GROUP, with a
visible-screen risk that only a physical check can close.

## 4. Revised ranking and costs

Sizes: RENDRV 17,810. Sizing builds (not kept): rank 1 17,826 (+16); rank 3 FOG side 17,930 (+120), before the
GROUP-side reader (about +100 bytes in GROUP, which is a swapped module).

| Rank | Option | VCC measured | Floppy | Resident | Risk |
|---|---|---|---|---|---|
| 1 | Skip the FDRV.SWP read (flag around `GOSUB91`) | 0.07 s | from hardware a-P | +16 B | low |
| 3 | Q-packet request instead of FSET.SWP (supersedes rank 1) | 0.25 s (A-B 15 ticks) plus GROUP's FSET read | from hardware A-B and part of D-E | +120 B FOG, about +100 B GROUP | medium |
| 2 | Tag-82 style GROUP return (independent of 1 and 3) | at most 1.75 s | the chrome part is media independent | about +60 to +100 B FOG, +50 to +70 B GROUP | medium-high |

My earlier byte estimate for rank 3 (+50 to +80) was low; the sizing build gives +120 for FOG alone.

On SD HOME the whole job-ticket step is only 0.25 s, so ranks 1 and 3 matter on floppy HOME. The measured VCC split
(drive select 0.07 s, FDRV.SWP read 0.07 s, FSET.SWP write 0.12 s) shows no CPU hot spot in either; the floppy cost is
disk accesses, so the hardware run of the new `a`/`P` checkpoints decides whether rank 1 captures enough of the
1.26 s floppy penalty to skip the larger rank 3. Rank 2 is the only one that helps every HOME type (about 1.7 s).

## 5. Recommendation

1. Run TIMEPR2 on floppy HOME and SD HOME (both flows). That settles rank 1 against rank 3 and gives the real tagged
   return on floppy.
2. Prefer rank 3 over rank 1 only if A-B on floppy minus the FDRV.SWP share is large. Rank 1 is the cheaper first step.
3. Treat rank 2 as a separate, visible-behavior change that needs a screen check; do not combine it with 1 or 3.
4. Do not pursue FOG.CFG or FOG.DAT caching (per the assignment).
5. User Guide note (not a Loader requirement): an SD HOME opens collections about 7 s faster than a floppy HOME
   (9.4 s against 16.4 s TIMER); floppy HOME remains fully supported.
