# DOGPOL

DOGPOL is a visual and input refinement of hardware-tested DISKINT.
Robert reported 11 functional passes and 699 bytes from physical
`?MEM` after a clean exit on DISKINT. DOGPOL is awaiting physical
visual and responsiveness acceptance.

## Pie correction

FOG-261224.1 placed the bevel helper at line 54 in the ordinary
disk-header drawing sequence. Line 53 fell into that helper and its
RETURN skipped the original pie fill, disk name and usage readouts at
55-56. The original pixel test covered the bevel alone.

FOG-261224.2 moves the helper to line 1172. The original fill runs
after line 53, and the two explicit callers draw the normal bevel.
Only FOG.BAZ changed relative to the previous DOGPOL disk.

## Source scope

- FOG.BAZ 55-56, 820, 1167-1168 and 1172 use the normal and reversed bevels
  of the existing pie outline. The pressed pie and the existing loading
  message acknowledge the click before LOAD. The warm return restores the
  light direction before FOG restores the file pane.
- FOG.BAS 47 and 150-154 render the frame from HELP.BAZ 8-9 once on
  a normal Loader startup. The Color FOG logo and Help text are Help
  content. The INFO heading uses the same position and horizontal rule.
- DISKOPS.BAZ 8, 88 and 710-718 show the HELP frame before opening
  FOG.CFG or reading the browsed media. If the live MC or BC changed
  since the cache was made, DISKOPS draws and recaptures the same frame.
- DISKOPS.BAZ 390-405 spaces out the INFO fields. The existing live
  disk-name, geometry and allocation reads still run behind the early
  frame. OS-9 retains its volume name with allocation and geometry marked
  unavailable. All INFO lettering uses MC. The temporary loading caption
  gives way to the normal mark count or blank status field.
- DISKOPS.BAZ 720-746 polls for pointer motion and left-button release
  using the FOG interaction pattern. It checks button hit rectangles
  only on release, preserves visible keyboard focus and draws the
  selected bevel pressed before entering the existing operation.
  A single character pad flanks each caption. Cursor restoration uses
  the usual HBUFF 1.
- The tag-68 and tag-75 contract, HOME route restoration, write engine
  and destination/confirmation popups retain the DISKINT behavior.
  Standalone Disk Info still scans the DECB FAT.

## Banked artwork

| HBUFF selector | Physical bank | Screen rectangle | Payload size |
| --- | --- | --- | --- |
| 107 | $2B, $56000-$57FFF | (8,64)-(313,106) | 6,579 bytes |
| 108 | $2C, $58000-$59FFF | (8,107)-(313,149) | 6,579 bytes |
| 109 | $2D, $5A000-$5BFFF | (8,150)-(313,191) | 6,426 bytes |

Each bank has one HBUFF image. The MC/BC key and signature occupy bytes
7000-7001 in bank $2B (physical 359256-359257). Repeated absolute-memory
calls can use the final bytes of a mapped bank temporarily. The candidate
places its key below that area and above the bitmap allocation. A rebuild
invalidates the signature until all three bands have been captured. All
paths restore the standard HBUFF selector before using the cursor or
operation popup.

The artwork is above the Backup staging area ($10000-$375FF) and below
HSCREEN2 (beginning at $60000). It occupies neither native bank 0/1,
the ordinary or alternate HBUFF banks $34/$37, the FOG packet or the
bank-$3B gateway. See [memory reference](../../docs/MEMORY512.md).

## Build

Starting with a private copy of the preserved DISKINT.DSK, replace
FOG.BAS, FOG.BAZ and DISKOPS.BAZ with `decb copy -0 -b -t -r`.
CFUTILS.DSK is copied directly from DISKINT. The source in this
checkout is the input. See BUILD.json for hashes, markers and sizes.

## Focused VCC evidence

VCC 2.1.9.3 with the native 512K environment and private SDC DSK copies
was used for visual and integration checks. Frame captures come from
HSCREEN2 and use the fixture's RGB palette.

- Confirmed cold Loader cache publication and reuse across INFO opens.
- On FOG-261224.2, the mounted disk showed 65 used granules and three
  free, with both colors visible. All 249 sampled interior pixels
  matched before the press, through INFO, and after Close. The press
  changed 63 other pie pixels on the bevel. The normal chart matched
  again on return, outside the cursor patch. Disk statistics and the
  browsed file and page were preserved. The corrected build reached
  its first frame pixels in 2.47 seconds and input polling in 6.12.
- Confirmed the live DECB fields, pointer motion without hover selection,
  and mouse Close with the original file, page and mark preserved.
- The keyboard Format action opened the existing HOME protection popup.
  Right-dismissal returned to the original marked view. Mouse Backup
  entered the existing destination selector. Backup cancellation input
  was inconclusive in VCC. The operation entry checks preceded the
  final caption and status-field changes, and the operation routines
  are token-identical across those builds.
- The full verified disk engine was carried forward with byte-identical
  tokenized operation bodies. This increment exercised the entry points
  without repeating DISKINT's write and verification tests.
- In the instrumented DECB fixture, DISKOPS took 2.20-2.25 seconds to
  load after release. The first sampled frame pixels appeared at
  2.46-2.51 seconds, and input polling began at 6.04-6.13 seconds. The
  remaining work includes the ordinary resource and live media reads.
  FOG-261224.1 measured 2.23 seconds to load, 2.48 to first frame
  pixels and 6.13 to input polling. These are VCC wall-clock observations,
  separate from physical timings.
- A matched DISKINT timing run did not reach the timing trigger. Its
  startup input opened FOG's file menu, and the harness could not
  return it to the intended starting state. Robert's video remains the
  reference for the old hardware sequence.

See press feedback (retained privately), early HELP frame (retained privately)
and interactive INFO (retained privately).

## Physical visual check

1. Cold launch DOGPOL on the CoCo SDC. Click the pie and check the pressed
   bevel and immediate loading text. Observe when the HELP frame appears,
   and when the mouse begins following movement. Check a second opening.
2. Check the frame, shadow, INFO text color, gaps and lighting of all three
   buttons. Move the mouse across buttons without clicking. Click Close
   and verify the normal pie bevel, selection and marks return.
3. Open INFO with a mounted SD image and a physical floppy. Confirm name
   and geometry presentation as applicable. If handy, try an OS-9 disk.
4. Use both keyboard and mouse to activate a function. Confirm that a
   protected HOME Format still refuses writes and that cancellation
   returns cleanly. Repeat INFO after a theme change to check the cached
   frame uses the current colors. Measure clean-exit `?MEM`.
