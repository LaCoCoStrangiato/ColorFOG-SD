# OPSRET source-context return after COPY, Move and KILL

Latest candidate after DRVSEL (hardware accepted). DRVSEL.DSK, DRVKEY2.DSK and
every earlier checkpoint are unchanged. The assign-floppy return finding is a
separate outstanding correction and is not part of this candidate.

| Item | Value |
| --- | --- |
| HOME image | VCCTEST/OPSRET/OPSRET.DSK |
| Paired Utilities image | VCCTEST/OPSRET/CFUTILS.DSK (byte-identical to HOMELIST's and DRVSEL's) |
| Embedded build | FOGOPS-261211.1 (FOG.BAZ is still FOG-261210.3) |
| Source | 1f906706765bec9b85534a33d37511e58c20e090 |
| Previous | DRVSEL.DSK, FOG-261210.3, c6b0d70 (hardware accepted) |
| HOME SHA-256 | 7d9b479c440cf06ad8a9b3d7f2e386f5f38063e34490ad9db55b86e8316ee627 |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. Physical CoCo 3 acceptance complete (20 of 20, 2026-12-12). Codex audit passed. Unpromoted. |

Four builds from identical source (this directory, two disposable trees and one
made from the identical working tree before the commit) gave one HOME hash.
[Manifest](BUILD.json)

## Cause

COPY, Move and KILL save a job packet tagged 79 (FOG 602, 304) and load FOGOPS.
FOGOPS 802 converted that tag to 75 (the existing "restore the browsing context"
tag that HELP, INFO and cancel already use) only for a cancel, ST=1. A
successful job cleared it, so FOG reloaded untagged, line 5 took BASIC's
default drive, which FOGOPS had set to HOME at 803, and the browser opened HOME.
KILL shares exactly that cause. Rename is handled inside FOG.BAZ and never
leaves it, which is why it already returned correctly. No new protocol was
needed: the packet already holds the source drive, button, page and selection.

## The change (FOGOPS.BAZ only)

    800 Q=432575:IFLPEEK(Q)=79ANDST<2THENIFN=0OROP=1THENRC=LPEEK(Q+11)*ST:LPOKEQ+11,RC:LPOKEQ+8,0ELSELPOKEQ+11,0:LPOKEQ+8,2
    802 IFLPEEK(Q)=79THENLPOKEQ,-75*(ST<2)

- Success (ST=0) now takes the same branch as cancel. COPY (OP=1) keeps restore
  mode 0: the saved drive, page and selection come back exactly. Move and KILL
  use mode 2: the source listing is re-read and shows from the top. Consumed
  marks are cleared in the packet and in FSET.SWP (RC=0).
- Cancel (ST=1) is unchanged: RC=LPEEK(Q+11)*1 is the old value, mode 0 or 2 as
  before. Errors (ST=2) skip the block and still clear the tag at 802 and 856,
  returning to HOME as before.
- Move is included because it shares these two statements. It now returns to
  the source, like KILL. It was not asked for separately; see the checklist.

| | DRVSEL | OPSRET |
| --- | ---: | ---: |
| FOGOPS.BAZ, tokenized | 8,081 | 8,093 (+12) |
| FOGOPS.BAZ, file payload | 8,084 | 8,096 |
| Resident FOG.BAZ | 17,691 | 17,691 (unchanged) |

Checked file by file, 25 of 26 files are byte-identical to DRVSEL: only
FOGOPS.BAZ differs. FOG.BAZ, SDCX.BIN, SDCGUI.BIN and every other module are
the same. Reservations are unchanged.

## Behaviour to expect

KILL leaves the killed file in the listing as a `?`-named entry (FILE03.TXT
becomes ?ILE03.TXT) and the entry count does not change. This is existing,
accepted FOG behaviour (BANK.ASM turns a deleted first byte into `?`), and
removing deleted entries from the listing is a roadmap item. Quit FOG and DIR
shows the true count. The tests below accept that and check the disk image
directly. After a KILL the selection is the first entry; a retained position
would need resident FOG changes and is not part of this candidate.

## Verification (VCC 2.1.9.3, disposable media)

Fixture: HOME image in one SD slot and a disposable SD image SRC.DSK of
distinctive files (FILE01.TXT onward) mounted in the other. Operations are
driven through the real popup menu. Marks are made with Ctrl-click. The
scenario records HD, DR, DN, DX, DY, BASIC's default drive, the lit button, F,
OF, FC, FS and the listing before and after, and checks them after return.
After the emulator exits the disk images are read back: copied files must
match byte for byte and killed files must be gone.

| Run | Build | HOME slot | Result |
| --- | --- | ---: | --- |
| COPY: single file page 1, single file page 2, batch of 3 | DRVSEL control | 1 | 3 of 3 fail: lands on HOME (DR=1, DN=1, HOME listing); files copied correctly |
| KILL: cancel, last file on a page, single, batch | DRVSEL control | 1 | last file and single fail: lands on HOME. Cancel passes. (The batch step then hit a stale-listing marking fault; the 4 failures are the two returns, that, and its consequence) |
| COPY: same three | OPSRET | 1 | 3 of 3 pass; 5 files verified on disk |
| COPY: same three | OPSRET | 0 | 3 of 3 pass; 5 files verified on disk |
| KILL: cancel, last file on page 2 (page empties), single, batch of 3 | OPSRET | 1 | all pass; 5 files verified gone |
| KILL: same | OPSRET | 0 | all pass; 5 files verified gone |
| KILL both files of a 2-file disk (empty directory) | OPSRET | 1 | passes; HOME key and the source key both work afterwards |

A pass means: same drive, same button lit, DR, DN, BASIC default drive and lit
button agree, marks cleared, COPY returns to the same page and selected file,
KILL shows the source from the top, and the disk image is correct.

Not run in VCC, by choice or because it cannot be: Move; the error return (it
is unchanged by construction: ST=2 skips line 800 and 802 clears the tag as
before); the empty directory with HOME in slot 0 (same code); collection and
inside-file sources (FF, GR); and real physical floppies (VCC's mixed-drive
emulation is incomplete, so the floppy write discrepancy is unresolved). Those
belong on the hardware checklist.

Test setup: the later runs used the harness switch OPS_FAST, which sets
Throttle=0 in the fixture's private Vcc.ini only so VCC runs unthrottled. The
maintained VCCTEST/AUTOMATION template is unchanged. The harness aims the
pointer in a closed loop (as in DRVSEL) and retries Ctrl-click marking until
the mark count is confirmed.

## Harness

harness (retained privately) is the DRVSEL harness extended with the COPY/KILL scenario,
a source-image fixture and the disk read-back. Run:

    powershell -File VCCTEST/OPSRET/harness/Run.ps1 -HomeDisk <HOME.DSK> -Utils <CFUTILS.DSK> -HomeSlot 0|1 -FogBytes 17691 -Part copy|kill|empty|cancel [-ExpectFail]

## Pending, not changed here

- Assign-floppy return: after assigning a drive to a button the selected button
  becomes unmapped and the return fails. Separate correction.
- Deleted entries stay listed as `?` until removal is implemented (roadmap).
- Keeping the selection position after KILL.
- The floppy write discrepancy in VCC.

## Physical CoCo 3 acceptance checklist

Use OPSRET.DSK with the paired CFUTILS.DSK, arranged as for the DRVSEL tests,
and disposable disks. Repeat 2-6 with HOME in the other logical slot.

1. Boot. HOME is lit and shows its listing. Press the key of another drive
   (SD image or physical floppy) so it is browsed.
2. Select a file near the start and COPY it to another drive. After the copy
   the same drive button is lit, the same file is selected, the same page
   shows and the destination (check later) holds the file.
3. Scroll to a later page and COPY a file from there. The same page and file
   return.
4. Mark three files (Ctrl-click) and COPY them as a batch. Same drive, page and
   selected file return and the marks are gone.
5. KILL a single disposable file on an SD image. The same drive button stays lit
   and the listing shows from the first entry, the killed file as `?name`.
6. KILL a batch of marked files, then KILL the only file on the last page, and
   then every file on a small disposable disk. After each the source drive stays
   selected and the empty disk is shown without a problem.
7. With a real physical floppy: repeat 2 and 5 with the floppy as the source,
   and COPY from an SD image to the floppy and back. The source stays selected.
8. Move a file. It should return to the source from the first entry. This is a
   new behaviour (it shares the changed lines): report it either way.
9. Cancel a COPY or KILL at the prompt. Same selection returns as before.
10. Rename a file: same drive and selection, as before.
11. Provoke an error (for example copy to a full or write-protected disk). The
    error message shows and the program still returns to HOME as before.
12. Quit and plain RUN as for DRVSEL. After Quit, ?MEM and `PEEK(&H95A)`.

## Physical CoCo 3 acceptance

Bob completed physical acceptance of OPSRET.DSK (FOGOPS-261211.1, source
1f90670) on 2026-12-12. All 20 tests passed: single and batch COPY, Move and
KILL, later-page restoration, collection alias COPY, Up-Level restoration,
inside-file operations, physical floppy operations and both HOME assignments.
Clean exit ?MEM was 813, 799, 843, 780, 833 and 861 bytes. Codex's
independent audit also passed. Recorded as the latest hardware-accepted
development checkpoint. Unpromoted; every earlier checkpoint is preserved.

### Additional physical findings (recorded only, not changed here)

- RENAME accepts invalid 8.3 filenames, such as LATOR.BINDDR, and then fails
  with an FN error.
- A single tap of BACKSPACE during RENAME can erase the whole filename one
  character at a time. Bob confirms this is not new behaviour.
- A Group Move of two files to a full destination produced Error 28 at FOGOPS
  line 120. The error was handled, but the English-language error message was
  missing.

These are outstanding corrections. None is part of the assign-floppy
assignment.

### Assign-floppy observations (separate assignment)

Remapping logical drive 3 from button 4 to button 3 and back selected the
newly assigned button and browsed drive 3. The earlier I/O error did not
reproduce. Assigning None to the currently browsed drive's button clears the
button but refreshes the directory using the unmapped drive context. That is
the confirmed defect for the next assignment.
