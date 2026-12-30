# HOMELIST hardware-accepted checkpoint

| Item | Value |
| --- | --- |
| HOME image | HOMELIST.DSK |
| Paired Utilities image | CFUTILS.DSK |
| Embedded browser build | FOG-261209.3 |
| Embedded Help build | HELP-261209.1 |
| Source | d88600fddd607fcfd5c4e0e56be5bb54b429247a |
| LIST source commit | 3d7b14d |
| Hardware-accepted reference | SDPAINT.DSK, FOG-261209.1, 8768a60 |
| HOME SHA-256 | 43e3390fbbaf3a2d5567608ba2885b687c8aab7097b4c79ecc8c5f1799b27770 |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. All 18 physical CoCo 3 checks passed. Unpromoted. |

Both disks reproduced byte-for-byte from the source commit. The
SDPAINT pair retained its recorded hashes. The package uses the normal
native build. Only FOG.BAZ and HELP.BAZ payloads differ from SDPAINT.
[Build manifest](BUILD.json) · [SDPAINT verification](../SDPAINT/VERIFY.md)

## LIST and HELP

Version 1 draws LIST and starts the marked-file count at column 4.
The leading space from STR$ puts the digit in column 5. SDPAINT's
line 311 started at column 1 and printed three extra spaces over the
button. The new line prints from column 4 through the same right edge
at column 25. Line 308 and HELP line 6 respect the left boundary when
marks survive. On return, lines 1166 and 310 clear the full field
only when there are no marks. The explicit Used/Free footer at 800
respects the same boundary and fits its full text in the field.

In VCC 2.1.9.3, first and second marks produced the singular and plural
count. The count's leading column was clear and the first digit was in
column 5. All 160 pixels in the LIST rectangle matched through single
mark, multiple marks, HELP entry and return, the Used/Free readout, and
cancelling the LIST view after moving the pointer off the button. The
same two marked ordinals and selected entry survived. Selecting a new
file without Ctrl cleared the marks and LIST. Unmarked HELP also
returned with the field clear. The LIST-only build and the exact
HOMELIST build both passed these checks.
[SDPAINT investigation and Version 1 comparison](../../docs/evidence/SDPAINT-quit-list-audit.md)

## Resident RUN

The Loader stores the configured HOME drive in GL+1. FOG startup
already selects it before loading resources. FOG line 5 now also makes
it the initial browsing drive in the existing text-screen startup
branch. Tagged HELP and INFO returns still restore the saved drive and
selection. Untagged graphical module return can still take BASIC's
current drive, as used by FOGOPS when returning from font operations.
GROUP's saved-drive handling is unchanged. The Quit, quick exit,
BIN, DOS and other launch statements are identical to SDPAINT.

VCC cold-started through the Loader with HOME in either logical SD
slot, navigated to a valid CFUTILS disk in the other slot and confirmed
Quit. BASIC's default byte at $095A still named that other drive on the
text screen. Plain RUN of the resident program opened HOME and listed its
files. Quick exit also left BASIC on the browsed drive.

| HOME slot | Loader browsing/default drive | After confirmed Quit | After plain RUN | After returning to the other drive and quick exit |
| --- | ---: | ---: | ---: | ---: |
| 0 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 1 | 0 |

## Resident sizes

These are the tokenized BASIC lengths in VCC. Disk framing is excluded.

| Module | SDPAINT | LIST stage | HOMELIST | Net change |
| --- | ---: | ---: | ---: | ---: |
| FOG.BAZ | 17,671 | 17,693 | 17,699 | +28 |
| HELP.BAZ | 2,097 | 2,118 | 2,118 | +21 |
| INFO.BAZ | 4,542 | 4,542 | 4,542 | 0 |

HELP replaces FOG in BASIC memory while open. The HELP addition is
separate from the +28 FOG cost. The field-boundary changes reuse X
and K. Native payloads, checksums and reservations match SDPAINT,
including HGP1 at 4,538 bytes and HGA1 at 242.

## Collection INFO reconciliation

The hardware-accepted INFOSPD disk contains INFO-261127.5 and its
verification covers both a selected .FOG file and aliases inside a
collection. The current INFO-261205.1 retains the ordinary directory and
granule-chain inspection for a selected .FOG file at lines 13–18, and the
ordinal-based alias and saved-path inspection at 38–59. Newer SD image
INFO uses a separate dispatch at 12 and 27–36. The comparison found no
missing historical collection INFO implementation.

On HOMELIST, INFO for the supplied historical FONT.FOG fixture
displayed its 256-byte Data file and one-granule allocation. INFO for
the COCO3.FNT alias displayed the collection name and /CFUTILS.DSK,
the path saved in that particular file. Both returns restored the
original drive, page and ordinal. The fixture was used only on a
disposable copy of Utilities. Its root-relative path is the previously
observed data issue, separate from INFO. Physical CoCo 3 testing
confirmed both .FOG file INFO and alias INFO. The previous INFO
discrepancy did not recur.
[INFOSPD verification](../INFOSPD/VERIFY.TXT) · [Maintained INFO source](../../SRC512/INFO.BAZ)

## Physical CoCo 3 acceptance

On 2026-12-09, Robert reported all 18 tests passed on HOMELIST.DSK
(FOG-261209.3, d88600f). The report covered the following behavior.

- Startup and resident RUN with HOME in either logical slot.
- Deliberate Quit preserves the browsed drive.
- LIST stays visible, the marked-file count appears in its field, and
  cancellation returns from LIST.
- HELP entry and return preserve marks.
- INFO works for a .FOG collection file and for an alias inside a
  collection. The drive, page and selection restore correctly.
- SD keyboard navigation is responsive and Quit returns cleanly.

Clean-exit ?MEM readings were 814, 800 and 818 bytes. Robert assessed
the overall appearance and responsiveness as very good.

### Retest procedure

1. Boot HOMELIST.DSK as HOME in logical slot 0. Open a populated disk in
   slot 1 and confirm Quit. At the BASIC prompt verify that PRINT
   PEEK(&H95A) returns 1. Type plain RUN and confirm that the HOME files
   appear. Repeat with HOME in slot 1 and the other disk in slot 0.
2. In mounted-disk view, Ctrl-click two different files. Check the
   singular and plural count position and that LIST stays visible.
   Open LIST, cancel, enter HELP with both marks present, and return.
   Check the original marked files, count and LIST. Clear the marks
   with a normal selection and verify that the control disappears.
3. Open INFO on a .FOG file and on an alias in the open collection.
   Check the displayed details and drive, page and selection restoration
   after each return.

HOMELIST is the latest hardware-accepted checkpoint. SDPAINT and earlier
checkpoints are preserved. The drive highlight observations and OS-9
work remain deferred. The combined-call implementation remains suspended.
