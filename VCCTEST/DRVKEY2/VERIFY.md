# DRVKEY2 rejected physical-key selection correction

Supersedes DRVKEY.DSK for physical acceptance. DRVKEY.DSK, HOMELIST.DSK and
every earlier checkpoint are unchanged.

| Item | Value |
| --- | --- |
| HOME image | VCCTEST/DRVKEY2/DRVKEY2.DSK |
| Paired Utilities image | VCCTEST/DRVKEY2/CFUTILS.DSK (byte-identical to HOMELIST's) |
| Embedded browser build | FOG-261210.2 (HELP, INFO, FOGOPS, SETUP unchanged) |
| Source | 6bb8047db9fbf0b8f1df6552fd8af27821a9004c |
| Previous | DRVKEY.DSK, FOG-261210.1, 39fc91f. Control: HOMELIST.DSK, FOG-261209.3, d88600f |
| HOME SHA-256 | 469959ead0b752c762f04b9543b87e992e36bcb32b05f4195054e36aab95ec6d |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. Physical CoCo 3 acceptance pending. Unpromoted. |

Four builds from the commit (this directory and three disposable trees, one made
from the identical working tree before the commit) produced the same HOME hash.
[Manifest](BUILD.json)

## The review finding

In DRVKEY, FOG line 192 ran GOSUB8 first. That erases the file-selection bevel
and the pointer. The slot check was at line 195, so a rejected key (blank or
absent button) still blanked the desktop although no program state changed.
Codex reproduced this. The earlier harness compared only state values.

## The revision

    190 K=VAL(K$):IFK>3ANDK<8THENIFK>ND*2+1ORB$(K)="   "THEN130
    195 DN=K:GOSUB193:DR=VAL(B$(K)):GOTO225

Line 192 is the original. The guard ends line 190. When it rejects, control goes
to the polling loop before GOSUB8, so nothing is drawn or erased. When the
first condition is false the false IF skips the rest of line 190 and execution
continues at 191 as before, so keys 0-3, 8 and 9 take their original paths.
The mouse route does not pass through 190.

| | HOMELIST | DRVKEY | DRVKEY2 |
| --- | ---: | ---: | ---: |
| Resident FOG, tokenized | 17,699 | 17,692 | 17,700 |
| FOG.BAZ file payload | 17,702 | 17,695 | 17,703 |

DRVKEY2 is +8 against DRVKEY and +1 against HOMELIST. The first arrangement
tried, the guard as an IF...ELSE at the head of 192, was 17,702. A further 8
bytes could be saved by dropping the explicit range test (K>ND*2+1) and relying
on SETUP blanking every label past the configured buttons (SETUP 426). That
trusts the configuration file instead of checking it, so it was not taken.

SDCX.BIN, SDCGUI.BIN and every other disk file are byte-identical to HOMELIST
and DRVKEY. Native checksums and reservations are unchanged: HGP1 4,538/4,608,
HGA1 242/256, sorter 1,022/1,024, host code end 13,307.

## Verification (VCC 2.1.9.3, disposable media, factory mapping)

Mapping: slot 2 = logical 2 (empty floppy), slots 3 and 5 blank, slot 4 =
logical 3 (disposable floppy with PHYSA/B/C.TXT), logical 0 and 1 are SD images.
The pointer is parked once on the file area and never moved. Each run asserts:

- Rejected keys (blank slot 5, absent slots 6 and 7): precondition that the
  pointer and bevel are visible; afterwards HD, DR, DN, DX, DY, HM, F, OF, CX, CY,
  BX, BY, BASIC default drive, last-I/O drive, lit button, listing and a SHA-256
  of the whole 320x192 frame are unchanged; pointer and bevel still visible
  (pointer region shows 4 shades, bevel outline 212 non-background pixels).
- Valid keys: lit button = DN, $095A = DR, label of slot DN = DR.
- A failed assertion exits non-zero. An opt-in expected-failure mode reports
  failures and exits 0, for checking that the harness detects a known fault.

| Disk | HOME slot | Rejected-key checks | Valid-key steps | Result |
| --- | ---: | ---: | ---: | --- |
| DRVKEY (previous) | 1 | 4 of 4 fail: bevel 212 to 0, pointer shades 4 to 3, frame changed | 5 pass | expected fail, detection confirmed, normal mode exits 1 |
| DRVKEY2 | 1 | 4 of 4 pass | 18 pass | 0 failures, exit 0 |
| DRVKEY2 | 0 | 4 of 4 pass | 18 pass | 0 failures, exit 0 |

The valid sequence is 4,2,H,5,H,6,H,7,H,3,H,8,H,4,4,2,4,H (H = HOME key). It covers
SD to floppy, floppy to the empty drive, recovery, SD root and repeated presses.
The previous DRVKEY file-operation check (Rename on the non-HOME SD slot after
floppy and empty-drive transitions) is not repeated: the valid transition at
line 195 is byte-for-byte the same.

## Harness changes

harness (retained privately) is a fixed copy of the DRVKEY scripts. It now resolves the
project root by walking up to AGENTS.md (the previous fixture script assumed two
levels), takes paths from that root instead of absolute strings, throws on
failed assertions, includes frame, bevel and pointer checks, and keeps the pointer
stationary. The maintained VCCTEST/AUTOMATION files are unchanged. RunVccSlow.ps1
is the maintained runner with a 14 s window wait, because VCC took 4-8 s to
show its window on this host after sleep. Run it with:

    powershell -File VCCTEST/DRVKEY2/harness/Run.ps1 -HomeDisk <HOME.DSK> -Utils <CFUTILS.DSK> -HomeSlot 0|1 -FogBytes 17700

## Pending, not changed here

- Mouse drive selection assigns DN, DX and DY before validating the slot (line 220).
- Logical keys 2 and 3 with no button mapped to that drive also run GOSUB8
  before rejecting at the end of the loop in line 192, so they probably blank
  the bevel and pointer the same way. Not reproduced or changed here.
- Batch COPY return to HOME.

## Physical CoCo 3 acceptance checklist

Use DRVKEY2.DSK with the paired CFUTILS.DSK, arranged as for the HOMELIST tests.
Use disposable floppies. Repeat 1-5 with HOME in the other logical slot. Rest
the pointer on a file in steps 3 and 4.

1. Boot. The HOME button is lit and the HOME listing shows.
2. Press 4. Button 4 lights, the heading names that drive and the listing is that
   drive's. Press 2. Button 2 lights and the empty drive or its disk shows. Press
   the HOME key to return.
3. With a file selected (bevel visible) and the pointer resting on the list, press
   5, 6 and 7. Nothing at all changes: the bevel stays around the file, the
   pointer stays drawn, the highlight, heading and listing are untouched.
4. Press a blank or absent slot key straight after a valid switch (for example
   4 then 5). Same result.
5. From each of buttons 2 and 4, press the other, then the HOME key and the
   other SD slot's key. Exactly one button is lit each time.
6. With a floppy selected by key 4, do a copy to or from it, a Rename and a Kill
   of a disposable file. Confirm each acts on the displayed drive. Floppy
   writes did not work in VCC for any build (a separate emulator question), so
   this is the only check of them.
7. Quit and plain RUN behave as for HOMELIST (Quit keeps the browsed drive, RUN
   opens HOME).
8. Use the mouse on the same buttons and confirm the same results as HOMELIST.
9. Report ?MEM after a clean exit.
