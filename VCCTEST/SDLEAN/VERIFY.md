# SDLEAN hardware-accepted checkpoint

| Item | Value |
| --- | --- |
| HOME | SDLEAN.DSK |
| Utilities | CFUTILS.DSK |
| Source | 08264b2526a6dd9bb2a605db0fe911ec3083d66e |
| FOG build | FOG-261208.3 |
| Reference checkpoint | SDHEAD.DSK, FOG-261207.3, 790f7b2 |
| HOME SHA-256 | 55ee15d3d687f1590788829d80163cee2f397e036f46b3ee11e6f240c812a9ab |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. All 14 physical CoCo 3 checks passed. Unpromoted. |

The package was built from the maintained source and pinned POLISH input.
Every FOG.BAZ token line matched the source commit. The control was the
frozen SDHEAD.DSK. VCC booted a checksum-matched copy of SDLEAN.DSK with
a 6809, 512K, and SDC-DOS 1.75. All prior checkpoints were retained.

## Independent measurements

| Source checkpoint | BASIC bytes | HGP1 code bytes | Steady folder | Steady image | Traced folder with collection | Allocation per clean move | Moves reclaiming space | Highest observed wall time |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| SDHEAD, 790f7b2 | 17,753 | 4,605 | 627.9 ms | 632.4 ms | 901.8 ms | 89 B | 13 / 80 | 1,007.5 ms |
| Mounted F$(0), be07b68 | 17,753 | 4,605 | 624.6 ms | 629.1 ms | 898.6 ms | 77 B | 11 / 80 | 1,000.2 ms |
| Padded name, e5e93a3 | 17,749 | 4,557 | 584.0 ms | 588.1 ms | 853.3 ms | 39 B | 5 / 80 | 939.9 ms |
| Reused H$, 08264b2 | 17,751 | 4,557 | 581.1 ms | 585.6 ms | — | 1 B | 0 / 80 | 765.9 ms |

Exact CPU traces span ROM key recognition at $B68F through resumed
polling at $A566. The sustained run of 80 alternating folder moves
measured the highest wall time from posted input to observed polling,
including emulator scheduling and observation overhead. An increase
in sampled free string space indicates reclamation. The final
80-move run provided no collection-bearing move to time.

| Source checkpoint | Minimum native clearance, matched steady and collection traces | Minimum full-path stack clearance in those traces | General BASIC headroom |
| --- | ---: | ---: | ---: |
| SDHEAD | 731 B | 721 B | 790 B |
| Mounted F$(0) | 729 B | 729 B | 790 B |
| Padded name | 735 B | 734 B | 794 B |
| Reused H$ | 733 B | 732 B | 792 B |

The final full folder refresh traced at 2,158.3 ms, with 719 bytes
minimum native clearance and 694 bytes minimum across BASIC and native.
Both memory reservations were preserved. CLEAR 3000 still reserves the
same string region, and the native code occupies 4,557 of 4,608 bytes.
The original 256-byte native stack guard remains part of the gateway.

## Functional verification

- The mounted-disk display and SD image INFO handoff passed independently.
  INFO was opened over a different image from the prior selection.
- Name row 5 and the palette matched all 15 baseline snapshots after
  accounting for the mouse cursor position. Captures included mounted,
  page, empty-folder, HELP and INFO restoration states.
  A visual header comparison and a 12-to-5-character name change confirmed
  the entire old glyph area was erased.
- SD browsing, mouse mounting, Up-Level, both page directions, and HOME
  restoration passed. The final package reproduced the Cancelled footer
  and the subsequent image footer exactly.
- The FSET reset retained its 16-byte file record. The temporary FIELD
  now uses T5$, which is rebound to the 1-byte collection attribute before
  reading a FOG.SWP collection record. H$ is established through the existing
  SD initialization and resume path and stays BASIC-owned across drive
  switches. The native binding checks resolve its live descriptor on every
  paint. VCC opened CHECK.FOG and displayed its file record after the reset.
  An SD drive with no image mounted produced the existing no-disk result,
  followed by successful HOME restoration and SD reentry.
- PathText, numeric publication, footer drawing and the two guarded calls
  follow their existing routes.

## Physical CoCo 3 acceptance

Bob reported all 14 physical acceptance tests passed for SDLEAN.DSK,
FOG-261208.3 from 08264b2. A clean exit to BASIC reported ?MEM=753 bytes.
SDLEAN is the latest hardware-accepted checkpoint. Release promotion
requires separate approval.

## Physical CoCo 3 checklist

- Boot a working copy of SDLEAN.DSK as HOME. Use the companion CFUTILS.DSK
  for Utilities checks.
- In a long SD path with more than 24 entries, repeat arrow navigation for
  several dozen moves. Include 12-character image names followed by shorter
  names. Verify the complete row 5, the bevel, and the folder/image footers.
- Cross pages in both directions, enter an empty directory, return with
  Up-Level, and open and return from HELP and image INFO. Verify the
  mounted-to-SD and SD-to-mounted transitions, including HOME.
- Test cancellation followed by another selection. Clear marked files on
  a mounted disk and return to SD browsing. Check the usual empty-drive
  behavior with an SD drive that has no image mounted.
- Quit to BASIC after sustained navigation and record ?MEM and any
  perceptible pauses. Preserve SDHEAD.DSK as the rollback checkpoint.
