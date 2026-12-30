# SDHEAD hardware acceptance candidate

| Item | Value |
| --- | --- |
| HOME | SDHEAD.DSK |
| Utilities | CFUTILS.DSK |
| Source | 790f7b29aafb7dcc25fbd771e21ad3d9cd3d11f8 |
| FOG build | FOG-261207.3 |
| Resident BASIC | 17,753 tokenized bytes |
| HOME SHA-256 | aff3896d69ecebddcea510d59634fe299fb1e6b027450b83baa96ad65e475599 |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC and physical CoCo 3 acceptance passed. Unpromoted. |

Built using SRC512/build.cjs with the pinned POLISH input. Every token
line in FOG.BAZ matched the result of tokenizing the committed source.
Comparison with the frozen CFGTRIM3 HOME disk isolated payload changes
to FOG.BAZ. The matching Utilities disk is byte-identical to the
CFGTRIM3 companion.

The private VCC 2.1.9.3 run used a checksum-matched copy of SDHEAD.DSK
with the 6809, 512K and SDC-DOS 1.75. It verified cold boot to FOG,
mounted-disk navigation, 24 alternating same-page SD folder moves,
and same-page SD
image selection by keyboard, mouse activation of an image and return
to browsing, page crossings in both directions, folder entry, Up-Level,
an empty directory and return from HELP and INFO. String space was
reclaimed on 4 of 24 moves. The run measured 790 bytes of general BASIC
headroom and verified the 3000-byte string reservation.

## Physical CoCo 3 acceptance

On 2026-12-08, Bob reported all 13 checks passed on SDHEAD.DSK,
FOG-261207.3 from 790f7b2. The test covered cold boot, an SD path with
more than 24 entries, repeated keyboard moves over folders and images,
a stable path row, correct name and bevel tracking, both page
directions, folder entry, Up-Level, HELP and INFO restoration, SD
and mounted-disk view changes, and clean exit.

Quit readings from BASIC ?MEM were 799, 792 and 767 bytes. Keyboard
navigation felt slightly faster and still sluggish.

## Physical CoCo 3 checklist


- Boot a working copy of SDHEAD.DSK as HOME on the CoCo SDC. Use the
  paired CFUTILS.DSK with tests that use Utilities.
- In an SD directory with more than 24 entries and a long path, make
  several dozen same-page arrow moves over both folders and disk images.
  Check responsiveness, the selection bevel and selected name, and
  watch for path-row flicker, corruption or an error after repeated moves.
  Activate a folder or disk image with the mouse and check the return
  to browsing.
- Cross the page boundary in both directions. Enter a folder, then
  Up-Level. Return to the same SD page from HELP and INFO. Check that
  the path is correct and that the selection follows the existing behavior.
- Switch to a mounted image and return to HOME. If an SD drive has no
  image mounted, a normal I/O error is acceptable. Verify recovery.
- Quit cleanly after repeated browsing and record the BASIC ?MEM reading.
  Use disposable media for any physical-floppy Delete and Move retests.
