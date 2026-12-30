# PTRERA — keyboard mount pointer erasure (FOG-261213.8)

Candidate on top of the hardware-accepted ALLOCC (FOG-261213.7). Unpromoted, unpushed. Hardware-exercised through MARKONE's physical testing (14/14, which includes this change). Codex's independent review of PTRERA was completed as part of its MARKONE review, explicitly covering lines 2 and 130, the keyboard and mouse mount paths, pointer-erasure timing and artifact verification.

## Finding

Mounting an SD image does not erase the pointer on either input path. The native
mount runs inside `GOSUB174/175` (keyboard: M=8 from line 123; mouse: M=9 from line
298). It returns HM>127 and both paths meet at line 130 (`IFHM>127THEN249`), then
redraw the drive buttons (225-229) and wipe the list (line 42). No `GOSUB8` (erase
pointer, restore saved background) runs.

- Mouse: the pointer is over the clicked list cell, which the line 42 wipe clears, so
  the pointer disappears incidentally.
- Keyboard: the pointer is wherever the mouse last left it. Outside the wiped list area
  (header, drive buttons) it stays on screen through the whole transition. The redraw
  then overwrites part of it, and line 120 saves that corrupted area as the new
  background. When the pointer later moves, rows 0-1 of the old pointer remain as a
  ghost (control log: after-move `FDDDDDDFF9999F...` where the pristine background is
  `FFFFFFDFFFFFF...`).

## Change

`SRC512/FOG.BAZ` line 130 (plus the line 2 marker):

```
130 IFHM>127 THEN249ELSE...   ->   130 IFHM>127 THENGOSUB8:GOTO249ELSE...
```

One shared erase at the common point where both mount paths return, using the existing
routine. No new variables, redraws or persistent state. Placing it at 249 instead would
also run for drive-button clicks, where a second `HPUT` of the saved background could
revert the button highlight, so it was not used.

## Size

Resident FOG 17,815 -> 17,821 (+6). FOGOPS, native, nonresidentINFO and module sizes
unchanged against ALLOCC; CFUTILS.DSK byte-identical (SHA starts d8de9d8c). Two
builds identical: `PTRERA.DSK` SHA-256
`b51dd30303c5ecd2a77735d47dae35cf71577bf72e9ae090dfaa1383818fcf44`.

## VCC results (unthrottled; harness `harness/`, parts `ptrmount`, `ptrwatch`)

`ptrwatch` samples BASIC line and the 7x5 pointer pixels continuously (about 1 ms
resolution) from the Enter key or click through the mount. Logs in `logs/`.

| Case | ALLOCC (control) | PTRERA |
|---|---|---|
| Key, pointer at (151,30), header | pointer stays visible through lines 175, 225, 42; ghost after moving away | erased as the native returns (line 42 shows background); old area after move equals the pristine background exactly |
| Key, pointer at (101,99), list area | wiped by line 42 | erased; no ghost |
| Key, pointer at (256,15), top buttons | not logged on control | erased; background restored; no ghost |
| Mouse click on MANY.DSK | pointer wiped by line 42 | erased at native return; list redraws normally |

Pristine check: the pixels at the pointer position captured before aiming were
`FFFFFFDFFFFFFEEEE...`, identical to the area after the mount and a pointer move.

Regression parts (OPS_FAST): rootd, move, swap, btnhome, none-active all
failures=0. `kbd` passes at 1x on candidate and control (it times out when
unthrottled on both, a harness limit). `cancel` was run once at 1x on the candidate and
reported a State timeout; its control run was cut short when the system stopped the
background job for low memory, so `cancel` is **inconclusive** and has not been
repeated. It exercises the drive-assignment dialog, not the mount path.

## Not tested

Hardware. The VCC mount takes about 1 s, so intermediate frames are captured only by
the line/pixel watcher, not on a physical screen.

## Hardware checklist

1. Boot PTRERA.DSK; confirm the marker FOG-261213.8 and ?MEM on a clean exit.
2. SD root, move the mouse over the drive buttons or logo, select an image with the
   keyboard and press Enter. The pointer should vanish when the mount begins and return
   after the redraw. Move it away over the former spot: no leftover pointer pieces.
3. Repeat with the pointer over the list area, and over the top button row.
4. Mount the same image by mouse click. Behavior unchanged apart from the earlier erase.
5. After each mount, navigate with keys and mouse, open a folder, mount another image,
   and use the drive buttons.
6. Normal floppy and HOME navigation, drive buttons, Help/Setup round trip, clean exit.
