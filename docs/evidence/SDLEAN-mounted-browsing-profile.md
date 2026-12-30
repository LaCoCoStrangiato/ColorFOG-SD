# SDLEAN mounted browsing profile

The control is SDLEAN.DSK, FOG-261208.3, source 08264b2. VCC 2.1.9.3
booted private checksum-matched copies with a 6809, 512K and SDC-DOS
1.75. Both 80-move runs alternated FOG.BAS and FOG.BAZ on mounted
HOME, drive 0, in the first page with no marked files. No retries
were required. [SDLEAN verification](../../VCCTEST/SDLEAN/VERIFY.md)

| Control | Steady CPU trace | Median sampled wall time | Highest wall time | Net string bytes per move without collection | Reclaimed space |
| --- | ---: | ---: | ---: | ---: | ---: |
| Keyboard | 363.364 ms, key recognition through polling | 357.4 ms | 1,004.1 ms | 55 B | 6 / 80 |
| Mouse | 274.478 ms, click sound through polling | 418.9 ms | 826.4 ms | 54 B | 6 / 80 |

The keyboard trace starts at $B68F and finishes after $A566. The mouse
trace starts at BASIC line 30's execute of the click sound at $A951.
It omits mouse-release recognition and hit testing at lines 132, 200,
290 and 295–298. The wall samples begin at posted keyboard input or
at mouse release with the button already latched and cursor in the
target cell. They include emulator scheduling and observer polling.
Treat the two CPU spans and the wall samples as separate measurements.

One naturally occurring keyboard collection traced at 613.103 ms,
249.739 ms above the clean trace. It occurred while the first HPRINT
evaluated its BASIC string expression. The largest wall time without
observed collection was 920.2 ms for keyboard and 826.4 ms for mouse.
The maximum mouse wall time on a move with observed reclamation was
750.3 ms. Wall-time outliers also occurred on moves without an increase
in free string space. The 80-move results are observed maxima and
collection counts for this fixture.

## Why a move allocates

The keyboard needs lines 123–124 and 140/145/150 to resolve the move,
erase the bevel and update coordinates via 173/36. The mouse does hit
testing and its intentional click, then uses lines 30 and 36. Held
Control, a marked selection or a click on the current cell uses existing
selection or menu behavior outside this measurement.

Both paths run 125/126 and the two HPRINTs for the name and metadata,
then draw the bevel and restore the pointer. The two HPRINTs took
27.27 and 43.05 ms in the clean keyboard trace, and 27.29 and
42.96 ms in the mouse trace. Line 126 allocates a copy of F$(R) in
F$(0), constructs and trims a 14-character name field, and assembles
the metadata with MID$, STR$, RIGHT$ and intermediate concatenations.
The two traces requested 82 and 79 allocation bytes at $B56D,
respectively. BASIC released some temporaries within the same move.
The 55 and 54 byte figures measure the actual change in free string
space across a move without collection. [FOG source](../../SRC512/FOG.BAZ)
[HPRINT implementation notes](<../Color FOG Unravelled.txt>)

- Keyboard allocation requests were 1 byte for input, 2 for arrow decode,
  7 for the F$(0) name copy, 19 and 14 for name padding, and 3, 4, 3, 7,
  2, 5, 4 and 11 for the metadata expression.
- Mouse had the same name and metadata requests. The one-byte
  difference in net allocation supports treating common name and
  metadata work as the first target.

## Smallest follow-on changes

| Scratch proposal | Resident BASIC | Native delta | Expected allocation effect |
| --- | ---: | ---: | --- |
| Direct mounted name reference and menu sentinel lookup | 17,739 (−12) | 0 | Removes the 7-byte copy in the measured case and the name-length copy generally |
| Grouped drive formatting | 17,746 (−5) | 0 | Estimated five fewer gross temporary bytes per ordinary drive suffix |
| Flat drive concatenation | 17,744 (−7) | 0 | Same projected gross allocation in this metadata expression |
| Arithmetic arrow table replacement | 17,752 (+1) | 0 | Removes the two-byte keyboard MID$ request, which was transient in this sample |

These counts are for isolated tokenizations. Allocation savings and
performance for the variants require execution measurements.

**First change.** Remove the mounted line 126 name copy. Use F$(R)
directly as the operand of the existing 14-character display expression.
Use that same selected entry at line 550's "blank disk" check. For the
blank mounted path, R=0 still addresses the existing sentinel.
Mounted restoration assignments at 1162 and 1169 and the SD blank
slot at 177 can stay during this separate change.

```basic
126 ...ELSEHCOLORTC,14:HPRINT(1,5),LEFT$(F$(R)+"            ",14):...
550 ...IFLEFT$(F$(1),5)="I/O E"ORF$(R)="blank disk"THEN558
```

Verify both no-file and I/O rows, context menus, collection labels,
INFO, marks and page restoration. Full width still matters when a
shorter file follows a longer name. SD's 12-byte labels are padded on
publication. Mounted names have meaningful variable length and feed
GET, RENAME, group records and file jobs. Retain those consumers'
existing names and lengths. Verify that the directly printed width and
colors stay the same on both routes.

**Second change to evaluate.** The drive suffix on an ordinary
mounted selection is the same four characters for drive numbers
0–3. Replacing `+RIGHT$("   "+STR$(DR),4)` with
`+("  "+STR$(DR))` avoids part of the temporary construction while
retaining the field. Test exact formatting, including drive 0.
The flat form `+"  "+STR$(DR)` grows an intermediate prefix and
therefore has no expected gross allocation advantage over the original.
Capture allocation and collection again before choosing either form.

**Defer broader rendering changes.** The row still rewrites invariant
drive text and often repeats identical type letters when moving between
files of the same type. A split might place the drive suffix on full
refresh only. First audit collection/mounted transitions, row clears,
errors, HELP/INFO restoration and full windows so stale suffixes
cannot survive. A second HPRINT would add interpreter and graphics cost
to a short field. The short keyboard arithmetic alternative
`(1+2*(K=3ORK=6))*(3+2*(K<5))` has the same four offsets and an extra
resident byte. Favor the common copy removal ahead of replacing this
small keyboard-only temporary or changing stable drawing code.

No executable source, protected image or candidate was changed by
this investigation.

## MNTNAME follow-up

MNTNAME removes only the mounted name copy from line 126 and
uses the selected array entry for line 550's blank-disk test.
The matched VCC traces show 75 allocated bytes and 27 immediately
released bytes for a net change of 48 on a steady keyboard move.
The trace observes the allocator at $B56D and the free-space pointer
updates at $B57B and $B66B. The mounted keyboard control requested
82 bytes and released the same 27, for a net 55.
[MNTNAME verification](../../VCCTEST/MNTNAME/VERIFY.md)

| Source of requests | Requested | Released in the same move | Net |
| --- | ---: | ---: | ---: |
| Line 132 INKEY$ result, needed for keyboard input | 1 | 0 | 1 |
| Line 140 two-character MID$ consumed by VAL | 2 | 2 | 0 |
| Line 126 name plus literal padding and the 14-character LEFT$ | 19 + 14 | 14 | 19 |
| Line 126 type and attributes, including their intermediate joins | 3 + 4 + 3 + 7 | 0 | 17 |
| Line 126 drive suffix STR$, pad join and RIGHT$ | 2 + 5 + 4 | 0 | 11 |
| Line 126 complete metadata display string | 11 | 11 | 0 |
| Total | 75 | 27 | 48 |

The unreleased intermediates are bytes left below BASIC's free-string
pointer after the move. That count measures pressure on subsequent
allocations, even after an intermediate's descriptor is gone.
The two displayed results are released as the
last allocations. The slack between the display strings and the
earlier requests is what the next collection reclaims.

### Options for separate review

1. Group the drive suffix as `+("  "+STR$(DR))`. For mounted drive
   numbers 0–3 the suffix stays four characters. Scratch tokenization
   produced 17,734 bytes, five fewer. Skipping the 5-byte pad
   intermediate is expected to save five bytes per move. Verify the
   net change and exact formatting in VCC before relying on it.
2. Pad the filename before the final concatenation. For the measured
   seven-character names, `F$(R)+LEFT$("            ",14-LEN(F$(R)))`
   would request seven spaces, followed by the final 14-character
   display string instead of retaining the 19-character intermediate.
   The capped literal preserves the original field width for lengths
   zero through twelve. The scratch program is 17,749 bytes, ten more
   than MNTNAME and two fewer than SDLEAN. Estimate a twelve-byte
   reduction per move if the final temporary is released as before.
   Time the added LEN lookup and verify the complete row after long
   and short names, blank disks and module restoration.
3. Investigate drawing the metadata only when it changes. The mounted
   FOG.BAS and FOG.BAZ captures matched across metadata columns 15–25
   with different selected names. Omitting the second HPRINT in that
   case could avoid around 43 ms of traced evaluation/draw time and
   28 bytes of sustained string pressure before the cost of deciding
   when to redraw. Establish which old metadata is still on screen
   after full refresh, view or page change, menu restoration, marked
   selection and collection paths before attempting it. The constant
   drive suffix may have its own full-refresh entry once those routes
   are established.
4. Keep the arrow decoder as-is for allocation pressure. A scratch
   arithmetic version took one additional BASIC byte, and the trace
   showed that VAL immediately releases the current two-byte string.

Only the mounted F$(R) change is implemented. The follow-on sizes are
from scratch tokenization. Their timing and allocation effects have
not been measured in execution, and the combined native call remains
under separate review.
