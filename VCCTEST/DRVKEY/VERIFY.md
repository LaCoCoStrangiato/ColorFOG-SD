# DRVKEY physical drive-button shortcut correction

| Item | Value |
| --- | --- |
| HOME image | VCCTEST/DRVKEY/DRVKEY.DSK |
| Paired Utilities image | VCCTEST/DRVKEY/CFUTILS.DSK (byte-identical to HOMELIST's) |
| Embedded browser build | FOG-261210.1 (HELP, INFO, FOGOPS, SETUP unchanged) |
| Source | 39fc91f4f8043b71c089c7dc6143a4530fd9673e |
| Control | HOMELIST.DSK, FOG-261209.3, d88600f |
| HOME SHA-256 | 33c497279102e2e914bfb610e7822393e993b15a01822b3cec967f8b664ac296 |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. Physical CoCo 3 acceptance pending. Unpromoted. |

Built three times from the commit (two disposable output trees and this
directory) with `node SRC512/build.cjs --candidate DRVKEY VCCTEST/POLISH <out>`.
All three HOME images hash identically. [Manifest](BUILD.json)

## The defect

FOG line 195 handles keys 4-7 (physical button slots). It assigned DN, DX/DY and
DR, then returned to polling at 130 for any slot within range, so the
225-229 transition (repaint both buttons, DRIVE, mount/LUT, listing read) never ran.
Blank slots took DR=VAL("   ")=0. A slot beyond the configured buttons restored
DN/DX/DY but kept the new DR and ran 225, which issued DRIVE with it.
Keys 2 and 3 (logical drives) and the mouse route already used the full transition.

## The correction

    195 IFK>ND*2+1ORB$(K)="   "THEN130ELSEDN=K:GOSUB193:DR=VAL(B$(K)):GOTO225

The slot is validated before DN/DX/DY/DR are touched (192 has already captured
TX/TY/T for the old button), then the existing 225 path does the rest. The
restore-on-failure code is no longer needed. Codex's estimate for an early
guard at 192 was +4 bytes. This form is smaller.

| | HOMELIST | DRVKEY |
| --- | ---: | ---: |
| Resident FOG, tokenized | 17,699 | 17,692 (-7) |
| FOG.BAZ file payload | 17,702 | 17,695 |

SDCX.BIN, SDCGUI.BIN and every other disk file are byte-identical to HOMELIST.
Native checksums and reservations are unchanged (HGP1 4,538/4,608, HGA1 242/256,
sorter 1,022/1,024, GATE16 223/224, host 13,307 of 13,312).

## VCC results (2.1.9.3, 1.79 MHz, disposable media, factory mapping)

Mapping in the fixture: slot 2 = logical 2 (empty floppy), slot 3 and 5 blank,
slot 4 = logical 3 (disposable floppy holding PHYSA/B/C.TXT). Logical 0 and 1 are
SD images (HOME and Utilities). Each step records DR, DN, BASIC default $095A,
the lit button (palette sampled from the framebuffer) and the listing, and fails
unless lit button = DN, $095A = DR, label of slot DN = DR.

Sequence 4,2,H,5,H,6,H,7,H,3,H,8,H,4,4,H (H = HOME key), HOME in slot 1 and in slot 0:

| Build | HOME slot | Steps | Failures |
| --- | ---: | ---: | ---: |
| HOMELIST (control) | 1 | 16 | 7: key 4 (three times), key 2, blank 5, 6 and 7 |
| HOMELIST (control) | 0 | 16 | 5: key 4 (three times), key 2 (two lit), blank 5 |
| DRVKEY | 1 | 16 | 0 |
| DRVKEY | 0 | 16 | 0 |

Control failures with HOME in slot 1: key 4 gave DR=3 and DN=4 with $095A=1 and
the HOME button and listing unchanged; blank slot 5 gave DR=0; slots 6 and 7
switched the default drive to 0 and listed the Utilities disk while the HOME
button stayed lit; key 2 after a stale key 4 left two buttons lit. With HOME in
slot 0 slots 6 and 7 happened to pass because DR=0 equals HOME.

DRVKEY: key 4 lists the floppy with DR=3, DN=4, $095A=3 and button 4 lit; key 2
shows the empty-drive pane with button 2 lit; each recovery to the floppy, to
HOME, to the other SD slot and to the SD root was consistent. Blank and
out-of-range slots changed nothing. Repeat presses were consistent.

File-operation check (candidate, HOME 1 and 0): floppy -> empty drive -> floppy ->
the other SD slot, then Rename of its first file. Utilities UTIL.BAS became
RENU.BAS in that slot's image, confirmed with ToolShed after VCC closed.
Both HOME images were untouched.

Mouse route (unchanged code) gave identical results on control and candidate
for the same four clicks. The coordinates did not land on the intended slots,
so treat that as a non-regression check only.

## Limits

- Rename and file writes to the emulated floppy did not change its directory in
  VCC, on the control too. The write landed at a different offset of the image.
  That is an emulator or fixture issue and is separate from this change. The
  physical write path needs the hardware checklist.
- No timing or stack measurement was made. The edit removes work and adds none.
- The VCC runner waited a fixed 2 s for the window. On this host after sleep
  VCC took 4-8 s, so the harness copies here use a longer wait.
- Harness copies are in harness (retained privately). They hold absolute project paths.

## Physical CoCo 3 acceptance checklist

Use DRVKEY.DSK with CFUTILS.DSK as the paired image, in the same arrangement as
the HOMELIST tests. Use disposable floppies. Repeat 1-5 with HOME in the other
logical slot.

1. Boot and confirm the HOME button is lit and the HOME listing shows.
2. Press 4. The button 4 pair lights, the heading names that drive and the
   listing is that drive's (the one mapped to logical 3). Press 2. Button 2
   lights and the empty drive or its disk shows. Press the HOME key to return.
3. Press 5, 6 and 7 (blank or absent buttons). Nothing changes and the
   highlight, heading and listing stay put.
4. From each of buttons 2 and 4, press the other, then press the HOME key and
   the other SD slot's key. Exactly one button is lit each time.
5. With a floppy selected by key 4, do a copy to or from it, a Rename and a Kill
   of a disposable file. Confirm each acts on the displayed drive.
6. Leave a floppy selected by key 4. Confirm Quit and plain RUN behave as for
   HOMELIST (Quit keeps the browsed drive, RUN opens HOME).
7. Use the mouse on the same buttons and confirm the same results.
8. Report ?MEM after a clean exit.

Known and separate: batch COPY returns to HOME, and the mouse route still
assigns DN/DX/DY before validating the slot. Neither is changed here.
