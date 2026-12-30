# SDPAINT hardware-accepted checkpoint

| Item | Value |
| --- | --- |
| HOME disk | SDPAINT.DSK |
| Paired Utilities disk | CFUTILS.DSK |
| Embedded FOG identifier | FOG-261209.1 |
| Source | 8768a603006cd31162bbca70382fa8c2881e42a2 |
| Physical reference | MNTNAME.DSK, FOG-261208.4, fe56239 |
| Previous fully accepted checkpoint | SDLEAN.DSK, FOG-261208.3, 08264b2 |
| HOME SHA-256 | 98627f9ce6b62f2d37150037cbe7549fd0f9f8d8f3d9cde10752304a07c5d8e5 |
| Utilities SHA-256 | d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 |
| Status | VCC verified. All 14 targeted physical CoCo 3 tests passed. Unpromoted. |

The line 2 marker changed with Stage 1 BASIC. The exact source commit
and image digest identify the subsequent native stages. The shipped
disk uses the normal build, with `native.entryStack` false. Check the
pristine checkpoint image hashes before making test copies.
[Build manifest](BUILD.json)

## Independently verified stages

| Stage and source | What changed | Verification |
| --- | --- | --- |
| 1 · `7eeeb00` | Removed the obsolete conditions at BASIC 66 and 550/558. | The only changed payload versus MNTNAME was FOG.BAZ, with token rows 2, 66, 550 and 558 different. VCC checked the mounted menu, selected-file INFO and HELP return, SD paging and HELP return, the blank mounted disk's refusal to open a file menu, and the return to the SD browser. Line 73 still hides FPATH.SWP. |
| 2 · `b203ea4` | Gated MINSTACK sampling with the diagnostic build switch. | Production left physical `$32F0` zero through cold startup and SD navigation. The diagnostic reproduced the prior disk bytes, and the documented reader observed S=29,477 with array end 28,625. The live stack guards remain in both modes. |
| 3 · `9440754` | Removed generation exhaustion and the shared increment overflow result. | Confirmed that the sorter Offer and Project paths cannot set a controller result and that both positions and generations use the same carry routine. A disposable VCC fixture seeded a low-word carry. Page publication reached `$00010000` with matching displayed generation, and directory entry plus publication reached `$00020001`. The `$29` count check, generation equality, record bounds and seek/cancel recovery are intact. |
| 4 · `8768a60` | Omitted only the HGP1 bulk checksum for M=2 Paint. | Measured below. All other commands retain the HGP1 scan. Paint retains the mapped HGP1 signature/version, writable BASIC binding and live stack checks. |

## Resident sizing

Counts are actual tokens and assembled code high-water marks, excluding
fixed region fill. The pre-router host footprint is through TrackReturn.
The higher fixed mount slot leaves HostCodeEnd at `$33FB` in all stages.
Runtime reservation sizes and the BASIC 3,000-byte string space are
unchanged.

| Region | Reserved limit | MNTNAME | Stage 1 | Stage 2 | Stage 3 | SDPAINT |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| FOG.BAZ tokens | Same BASIC ceiling | 17,739 | 17,671 | 17,671 | 17,671 | 17,671 |
| Gateway code | 224 | 223 | 223 | 223 | 223 | 223 |
| Host before router | 2,128 | 2,116 | 2,116 | 2,116 | 2,047 | 2,047 |
| Host router | 48 | 47 | 47 | 47 | 47 | 47 |
| Host mount code | 128 | 123 | 123 | 123 | 123 | 123 |
| HGA1 adapter | 256 | 253 | 253 | 253 | 253 | 242 |
| HGP1 presenter | 4,608 | 4,557 | 4,557 | 4,538 | 4,538 | 4,538 |
| Sorter | 1,024 | 1,022 | 1,022 | 1,022 | 1,022 | 1,022 |
| Legacy Up-Level routine | 208 | 189 | 189 | 189 | 189 | 189 |

## Timing and verification

VCC 2.1.9.3 used a 6809 with 512K, SDC-DOS 1.75, throttling on and no
overclock. The same 35-record directory was used in both runs. These
traces measure from key recognition at `$B68F` through the return to
input polling at the `$A566` boundary. The last emitted instruction is
`$A564`. One partial trace in each build was excluded. Both complete
samples retained two guarded entries and zero controller transactions.

| Move | Stage 3 cycles / ms | SDPAINT cycles / ms | Saved |
| --- | ---: | ---: | ---: |
| Right | 1,037,560 / 579.72 | 963,736 / 538.47 | 41.25 ms |
| Left | 1,038,018 / 579.97 | 963,954 / 538.59 | 41.38 ms |

The Event gateway was about 82.7 ms in both builds. Paint's gateway
fell from about 82.8 to 41.4–41.5 ms. The complete moves used one byte
of string space per key with no collection. The lowest traced S
through each complete move was 29,451, leaving 826 bytes above the
observed BASIC array end. The measurements are emulator CPU-cycle
times at the nominal fast clock. Physical latency remains to be
verified.

On the shipped payload, VCC verified cold startup, the mounted menu,
mounted INFO return, HELP and selection restoration in both browser
modes, SD directory entry, forward and backward page crossings, blank
mounted media, and Up-Level back to SD. The visible framebuffer
matched byte for byte at the root and three settled same-page
selections against Stage 3. Cancellation and a rejected folder name
kept their existing footer and recovery behavior. A separate VCC
controller fault test removed a cached folder from the Windows
fixture. The `$01/$84` footer survived selection Paint and a later
successful directory open cleared it. This is deliberate fault
injection under VCC.

In a private VCC fixture, one byte in HGP1 padding was changed after
Event and before Paint. The full-check stage rejected the same Paint
with E3. SDPAINT completed Paint, then rejected the next Event with E3
and restored BREAK. A changed HGP1 signature still failed Paint with E3.
An invalid BASIC string binding still produced E5, and an intentionally
low stack still produced E0. Both released the gate and restored BREAK.
A changed staging byte at cold boot returned F4 with presentation
readiness revoked. A valid external BIN returned to DECB, and warm
FOG entry resumed mounted and SD operation. A second test BIN changed
HGP1 padding and returned to DECB with its installation markers intact.
The warm FOG entry detected E3 before normal interaction. The full
verification used disposable copies. Test payloads and trace dumps
are excluded from the hardware disk.

## Physical acceptance

Robert reported all 14 targeted physical tests passed. Clean exits to
BASIC returned `?MEM` values of 801, 819 and 874 bytes. SD keyboard
browsing felt noticeably smoother than earlier builds. It still felt
slower than mounted-disk navigation, and the cumulative improvement was
substantial and perceptible. SDPAINT is the latest hardware-accepted
checkpoint.

### Separate hardware observations

- Drive-button 0 was highlighted while drive 2 was active on one
  occasion, possibly during the first empty-drive test. Robert has seen
  this before and will try to capture it on video. It is currently
  unreproducible. Investigation and repair are deferred.
- Browsing an OS-9 disk appeared to display a stale filename from a
  recently browsed directory. This is part of the existing OS-9
  identification and Disk BASIC directory-suppression work.
- After a clean Quit away from HOME, plain RUN can report an error.
  Robert recovered with DRIVE# followed by RUN. See the source review
  before any change is approved.
- During SD browsing, the HOME button sometimes remains highlighted.
  Mounting another image restores the appropriate highlight. HOME
  remained mounted and protected throughout. The visual issue is deferred.
- Robert saw the LIST button appear and then be overwritten with
  spaces when marking files. The LIST repair and outstanding .FOG INFO
  reconciliation remain open.
[Quit and LIST investigation](../../docs/evidence/SDPAINT-quit-list-audit.md) ·
[Roadmap](../../docs/ROADMAP.md)

## Physical checklist used

1. Use a working copy of SDPAINT.DSK as HOME and the matching Utilities
   disk where needed. Cold boot and verify the mounted list, normal
   file menu, ordinary file INFO and a blank disk.
2. Open a long SD path with more than 24 entries. Alternate folder and
   image selections across both directions, comparing responsiveness
   with MNTNAME. Check the selected name, old/new bevel, path, footer
   and scrollbar. Cross both page boundaries. Try an empty folder
   and Up-Level from an image and directory.
3. Verify HELP and INFO restoration, cancellation, switching between
   mounted and SD browsing, and a normal I/O error on an empty physical
   drive or SD drive with no mounted image. Verify HOME protection.
   Run a known compatible returning BIN and re-enter Color FOG normally.
   Record clean Quit and `?MEM` after repeated navigation.
4. Keep the deferred missing LIST report and outstanding .FOG INFO
   reconciliation separate. This candidate carries no fix or acceptance
   change for either issue.

Keep the Paint exception experimental. A broader policy could
retain full checks at verified entry, restoration and native media
boundaries and use only the cheap checks in a proven immutable interval.
It must handle warm Loader and returning external BINs. The recovered
69 bytes are in the pre-router host region. They do not enlarge the
gateway, which still has one free byte. Moving verification behind
an already executed unverified component would change what the guard
protects. A separate movement-only command also adds 14 BASIC tokens
in the sized proposal. These alternatives need separate review. The
combined-call proposal remains suspended.
[Defensive code reconciliation](../../docs/evidence/COLORFOG-defensive-code-reconciliation.md)
