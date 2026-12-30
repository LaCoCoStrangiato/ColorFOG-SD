# DOGCMP verification

DISKOPS-261224.2 is a scoped replacement for DISKOPS-261224.1. Build
from the isolated `codex/dogcmp` branch. Copy the pinned DOGKEY HOME
image listed in BUILD.json and install the module into the copy:

```powershell
decb copy -0 -b -t -r SRC512/DISKOPS.BAZ VCCTEST/DOGCMP/DOGCMP.DSK,DISKOPS.BAZ
```

Use the unchanged DOGKEY CFUTILS.DSK for companion media. Claude can
install the BAZ from this branch into the final integrated build.
DOGCMP retains the FOG-261224.6 browser from the pinned packaged DOGKEY
input. It is a focused test disk.

| Measurement | Before | After |
| --- | ---: | ---: |
| Tokenized DISKOPS bytes | 16,248 | 15,864 |
| Installed file bytes, including 3-byte header | 16,251 | 15,867 |
| Granules allocated to DISKOPS | 8 | 7 |
| Free granules on HOME | 3 | 4 |

Total reduction is 384 bytes. Removing the row-6 announcement at 497
accounts for 35 of those bytes. The baseline and two matching builds
were parsed and hashed directly. Only DISKOPS.BAZ changed on HOME.
The complete changed token-line list is in BUILD.json. The native
DATA at 1200–1213, ROM write calls, sector transfer, Verify pass,
borrowed-slot cleanup, and raw diagnostics remain token-identical.

## Changed paths

- Backup setup requires a formatted 35-track, single-sided destination.
  The same-drive swap shows the selected drive, a full erase warning and
  default Cancel. The shorter text fits the ordinary popup.
- With the longest displayed number on each route, popup body lines fit
  21 characters. Format failures retain the drive, English diagnosis and
  check-disk instruction. The ROM error number and line and the Format
  I/O logs are still available on the text screen.
- 1020 reuses the normal popup while BREAK remains enabled for error
  drawing. The usual background set by 430 can be restored by 483 in
  standalone mode. Integrated mode returns through the existing packet.
- 497 clears the previous row-5 field and leaves row 6 to FOG's existing
  mark/status redraw. The motor, HOME route, GL and refresh fields use
  their existing return code.

## Focused verification

On the packaged DOGCMP binary in VCC 2.1.9.3, using private copies of
HOME and the media:

- Disk INFO Close preserved the selected ordinal, page and live mark
  count. The 200-pixel status strip on rows 48–55 matched before and
  after byte-for-byte, including the first three character cells.
- Backup showed the formatted destination and geometry instructions.
  The initial destination selection was the cancel button. Dismissal
  preserved the live mark and returned a zero refresh flag.

The two earlier harness attempts timed out waiting for synthetic
keyboard input. Pointer activation completed these checks on the same
candidate. No full transfer or verification regression suite was run.

In a disposable swap fixture, the geometry selection was treated as a
single-drive case and the read phase was bypassed. This exercised the
production swap prompt and cancellation code without doing a transfer.
The three shortened lines and default Cancel were present. Dismissal
set Q+8 to 2, cleared Q+11 and returned to the browser. The Format
confirmation in the same fixture also started on Cancel.

The Format-error fixture bypassed confirmation at 433 after the separate
default-Cancel check, and replaced the DSKINI call at 435 with a
divide-by-zero. The production handler retained error 10 and line 435,
showed the ordinary popup with "Disk operation error", "Can't format
drive 0" and "Check disk and drive.", and kept DF at 1. Acknowledging
it returned to drive 0 with Q+8=2 and Q+11=0. This confirms the error
dialog and return path with an injected BASIC error. Physical write failure remains a hardware check for this revision.

The fixture sources and altered media are scratch-only. The packaged
candidate contains the original write path at 433–435.
