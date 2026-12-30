# MNTNAME hardware acceptance candidate

| Item | Value |
| --- | --- |
| HOME | MNTNAME.DSK |
| Utilities | CFUTILS.DSK |
| Source | fe562396f482b8832cfb711d826a8e598eb7deec |
| FOG build | FOG-261208.4 |
| Hardware-accepted control | SDLEAN.DSK, FOG-261208.3, 08264b2 |
| HOME SHA-256 | 8870140150172caf813b8cc08bcfaab48e204313094d8bda059db91991fb6aac |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. Physical acceptance pending. Unpromoted. |

The only changed disk payload is FOG.BAZ. Every token line matches
the committed listing. Resident BASIC is 17,739 bytes, a reduction
of 12 from SDLEAN. The native payloads match SDLEAN byte for byte.
VCC 2.1.9.3 tested checksum-matched private copies under a 6809,
512K and SDC-DOS 1.75.

## Matched mounted keyboard measurements

| Measure | SDLEAN | MNTNAME |
| --- | ---: | ---: |
| Resident tokenized BASIC | 17,751 B | 17,739 B |
| HGP1 code | 4,557 B | 4,557 B |
| Steady move, key recognition to resumed polling | 364.1 ms | 361.1 ms |
| One traced move with collection | 613.8 ms | 604.5 ms |
| Net string pressure per move without collection | 55 B | 48 B |
| Observed reclamation in 80 moves | 6 | 6 |
| Median sampled wall time | 362.1 ms | 357.1 ms |
| Highest sampled wall time | 689.4 ms | 753.7 ms |
| Sampled general BASIC headroom | 799 B | 811 B |
| Minimum traced stack clearance across both traced moves | 737 B | 749 B |

Both runs alternated FOG.BAS and FOG.BAZ within the mounted HOME
page. Each filename is seven characters. The ROM allocation requests
for a clean move fell from 82 to 75 bytes, with 27 bytes released
within each move. Reclamation counts use changes in free string space.
The wall samples include posted input, the emulator and polling by
the measurement harness. Both runs had zero input retries. The
candidate's wall-time maximum was higher in this run even though
its steady and collected CPU samples were shorter.

## Functional verification

- Verified the mounted keyboard and mouse selection paths, the file
  menu, and INFO handoff with FOG.BAZ still selected on return.
- Verified two marked files, Group menu activation, cancellation back
  to the marked desktop, and clearing both marks on an ordinary click.
  The candidate and SDLEAN left identical selection-reset and filename
  records in FSET.SWP.
- Verified that a mounted blank image has no file actions and returns
  to HOME normally.
- Compared twelve settled VCC framebuffer and palette captures,
  including menu and INFO restoration. The comparison accounts for
  cursor position and INFO's expected file-size change from 17,754
  to 17,742 on-disk bytes.

[Remaining allocation breakdown and follow-on options](../../docs/evidence/SDLEAN-mounted-browsing-profile.md#mntname-follow-up)

## Physical CoCo 3 checks

- Boot a working copy of MNTNAME.DSK as HOME. Use the paired
  CFUTILS.DSK for Utilities tests.
- Repeat mounted keyboard and mouse selection over names of different
  lengths. Check the selected name, metadata and bevel, and use INFO
  to confirm the selected identity and desktop restoration.
- Mark two files, open Group, cancel and clear the marks. Use a blank
  mounted disk and confirm file actions remain unavailable.
- Quit after sustained navigation. Record ?MEM and any noticeable
  pauses. Keep SDLEAN.DSK for rollback.
