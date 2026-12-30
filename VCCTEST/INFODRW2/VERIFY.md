# INFODRW2

Physical acceptance pending. This Loader-only follow-up starts from
[INFODRAW](../INFODRAW/VERIFY.md), commit `8119e0a`. INFODRAW is preserved
as a separate checkpoint.

## Change

Loader line 110 now exits when `D>85` instead of `D>150`. It takes
86 polls to expire from zero. Line 105 still checks F2 and either
right button first, then Space and either left button. The skip
assignment `D=151` still clears the new threshold immediately. The
chooser, its commands and the default FOG or Setup dispatch are unchanged.

Only BASIC lines 2 and 110 differ from the INFODRAW Loader on disk.
`FOGLoader-261227.3` is 8,105 tokenized bytes (8,108 on disk), down one
byte, with the existing four granules. The Loader keeps Robert's splash
and revised scrolling DATA from the INFODRAW build. DISKOPS remains
`DISKOPS-261227.1`. The resident `FOG-261224.8`, CFUTILS and every other
HOME payload match INFODRAW. The [build record](BUILD.json) identifies the
input, matching builds and disk hashes.

## Matched VCC timing

VCC 2.1.9.3 and SDC-DOS 1.75, RGB and throttled CPU with double-speed
clock enabled. Both timed runs started cold with the same private Magic
CFG and HOME in slot 1. The interval is measured from the first sampled
poll on lines 105–110 to the sample where the counter crossed the
automatic-exit threshold. Cold boot is measured from Return at the
BASIC launch command to the FOG browse and selection path, excluding
time waiting for joystick selection.

| Measurement | INFODRAW | INFODRW2 | Reduction |
| --- | ---: | ---: | ---: |
| Post-selection chooser interval | 3.496 s | 1.918 s | 1.578 s |
| Cold boot to FOG browse | 25.091 s | 23.573 s | 1.518 s |

The control was first sampled on its second poll and the candidate on
its first. The elapsed values are wall-clock samples. Both runs reached
the FOG browser with the expected terminal count (151 and 86).
NOFMT's earlier Magic boot measured 27.662 s in the separate Disk INFO
comparison. The [INFODRAW Disk INFO timings and verification](../INFODRAW/VERIFY.md#matched-vcc-timing)
still apply to those payloads.

## VCC shortcut checks

Each shortcut used a separate private cold-start fixture. Inputs were
sent after the post-selection loop had started.

| Input | Observed result |
| --- | --- |
| F2 | PASS. Entered the chooser at counter 11, then F loaded FOG. |
| Right-click | PASS. Entered the chooser at counter 11, then F loaded FOG. |
| Space | PASS. Skipped to the default launch with counter 151. The second scripted tap was the one accepted. The two existing keyboard polls are unchanged. |
| Left-click | PASS. Skipped to the default launch with counter 151 on the first click. |

See the [sampled trace results](VCC.txt). Physical timing and shortcut
checks are pending.

## Physical acceptance

Boot `INFODRW2.DSK` as writable HOME. The companion is the same
`CFUTILS.DSK` as INFODRAW and NOFMT. Use a cold launch for each shortcut.
Run the [INFODRAW visual and first-launch checklist](../INFODRAW/VERIFY.md#physical-acceptance)
on this disk as well. The first launch still has no `FOG.CFG`.

| Check | Pass / Fail / Other | Comments |
| --- | --- | --- |
| Move the mouse or stick to complete joystick selection. Leave both buttons and the keyboard alone. The chooser interval now lasts about two seconds before the default module loads. | | |
| Press F2 during that interval. The chooser offers FOG, Setup and Restart. Select FOG to continue. | | |
| Right-click during that interval. The same chooser appears. Select FOG to continue. | | |
| Press Space during that interval. The default module begins loading immediately. | | |
| Left-click during that interval. The default module begins loading immediately. | | |


## Physical acceptance record (received December 27, 2026)

Physical CoCo 3 testing by Robert Emery, December 27, 2026, on `INFODRW2.DSK`
(SHA-256 `72bbfedd8b985276d62045c6028383777885ad78cfc95a30707d048a80959878`),
Codex commit `fe36f5aa725ed6d8dbe607ef91fd3b477e3234d6`. The Claude Code integration
copied the commit and its parent INFODRAW `8119e0a589fc8d5c7468bf7e8da7cdb0344f0192`
into `candidate/cfgtrim` at `33b4d4c` and `dc9db05`, and repinned the canonical builder
(see [STANDALONE](../../docs/STANDALONE.md#canonical-release-build-cfsd512-hardware-accepted)).
The figures below are the author's report as relayed; they were not re-measured here. The first relay of the
benchmark table was cut off; this section carries the complete table received afterward.

The focused INFODRW2 acceptance tally was **18 PASS, 0 FAIL**, before the subsequent
optional FHEDIT limitation investigation (its outcome is not part of this record).
Robert also completed the HELP editorial review; no HELP change is integrated by this record.

Accepted behavior:

- Configured cold and warm startup.
- Setup entry and alternate-theme rendering.
- Disk INFO early visual feedback and complete information display.
- Repeated INFO invocation with different selected files and a group, preserving browsing state.
- BACKUP cancellation, returning safely to browsing.
- FORMAT unavailable guard.
- F2 and right-click opening the Loader module chooser.
- Space and left-click bypassing the splash delay.
- Restart from the module chooser.
- Desktop HELP and normal return.
- Clean exits.
- Actual HOME backup from SD to physical floppy with successful verification.
- Cold and warm startup from physical floppy HOME.

Additional physical observations:

- Utl successfully browses CFUTILS on the opposite physical floppy side.
- Disk INFO and Setup operate from physical floppy HOME.
- Restart from the Loader module chooser works.
- Disk INFO has no context-specific HELP, which Robert considers unnecessary.

Physical benchmarks (Robert Emery, December 27, 2026):

| Operation | SD HOME | Physical floppy HOME |
| --- | ---: | ---: |
| Configured cold startup | ~25 s | ~45 s |
| Warm startup | ~8.5 s | ~14 s |
| Disk INFO, fully populated | ~6 s | ~13 s |
| Setup entry | ~9 s | ~18 s |
| Clean exit `?MEM` | 499 | 492 |

SD clean exit was observed at 499 bytes twice. The timings were counted manually by Robert
with an estimated accuracy of ±0.25 seconds. Video evidence exists and has not been analyzed.
The existing FOG.CFG was retained. Cold startup includes normal joystick detection and is
measured from Enter on RUN until browsing; preparation of the physical floppy mapping is
excluded. Warm startup follows a clean exit without a reset. The SD and floppy `?MEM`
figures belong to different configurations and are not a memory-loss comparison.

Deferred GUI improvements (recorded December 27, 2026; no implementation now):

- Selected and unselected button colors can both appear white under certain themes.
- The BACKUP and FORMAT selection popups retain hover detection. Restore Robert's original
  interaction method and remove the unnecessary hover code in a future development cycle.
- Consider returning to Disk INFO after canceling BACKUP rather than returning directly to browsing.
- Consider an absolute record-range indicator beneath Help and Exit in FHEDIT.
- Consider consistent HELP cancellation using the standard cancellation controls.

FHEDIT limitations (accepted release limitations; no fix is implemented):

- Ctrl+F1 HELP editing is unsupported when HOME is on a physical floppy. Observed FC errors:
  SETUP line 300 and FOG line 309. The failure persisted with CFUTILS accessible on the opposite
  physical side and mounted in SDC drive 0, although Utl browsing of the opposite side works.
- With SD HOME and CFUTILS not mounted, Ctrl+F1 from FOG terminates the program instead of
  recovering gracefully.
- Future work: validate that FHEDIT is available and return safely to the calling module when it is not.
- The root cause is unverified. The original evidence is preserved in ROADMAP item 51, whose scope
  is broadened accordingly.
- Public documentation must state that HELP editing requires SD HOME and CFUTILS already mounted
  in the other SDC drive.

## Integration record (December 27, 2026)

- Integrated by cherry-pick (`-x`) onto NOFMT's successors: INFODRAW at `33b4d4c`, INFODRW2 at `dc9db05`. `SRC512/FOG.BAS` and `SRC512/DISKOPS.BAZ` are blob-identical to Codex's `fe36f5a`; `VCCTEST/INFODRAW` and `VCCTEST/INFODRW2` are tree-identical to it. Neither candidate directory was altered, and the NOFMT checkpoint and tag are untouched.
- The canonical builder (`WORK/POLISH.json`) now pins DISKOPS-261227.1 (LF-normalized SHA-256 `36ce33d9a2d1030c574fdd70a21620787e29113a576a632e4692aa14f6ec9bbd`); its Format guards pass unchanged.
- `build.cjs --candidate CFSD512 VCCTEST/POLISH <dir> --omit-config` yields `CFSD512.DSK` `915a5430154061bbe3fa277d6a3cc62ad8285a1b0f9ad42a89ce834803b2842f` and `CFUTILS.DSK` `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` (identical to the accepted CFUTILS). The HOME image equals the accepted `INFODRW2.DSK` in every file payload, cluster chain, directory entry and the FAT; the two differ in 606 bytes, all after the end of file in the last granule of FOG.BAS and DISKOPS.BAZ (accepted image: residue of earlier versions; builder: 0xFF).
- Release basis (Robert, December 27, 2026): the canonical builder's clean HOME image is the basis for final release assembly, and the 606 after-EOF differences are acceptable. Codex's original physically accepted `INFODRW2.DSK` (`72bbfedd8b985276d62045c6028383777885ad78cfc95a30707d048a80959878`) and its hash are preserved unchanged as historical evidence. The final release image will have a new hash after the pending HELP and Loader acknowledgment changes.
- Superseded for release assembly (December 27, 2026): the HELP text and the Loader acknowledgment were integrated afterward, and the final canonical build is CFSD512 `bacdc009…a6b7`; see [../CFSD512/VERIFY.md](../CFSD512/VERIFY.md). This INFODRW2 record, its images and its hash `72bbfedd…9878` stay as the physically accepted historical evidence.
