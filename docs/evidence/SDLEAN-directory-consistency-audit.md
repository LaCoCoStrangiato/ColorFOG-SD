# SDLEAN directory consistency on the physical CoCo

This follow-up to the [combined-call reconciliation](SDLEAN-combined-call-reconciliation.md)
classifies the two VCC failures by how they were induced. The control
was a private copy of hardware-accepted SDLEAN.DSK, FOG-261208.3,
source `08264b2`. No program or protected disk was patched.

## Exact VCC procedures

### `$01/$84` on entering a cached folder

1. The private VCC card was a Windows directory. It contained the empty
   directories `ABAD` and `CGOOD`, `BGOOD/ONE`, `ZHOME/SDLEAN.DSK`, and
   `STARTUP.CFG` mounting the HOME image on logical drive 0.
2. Booted SDLEAN and pressed 8 to browse the card root. The published
   listing showed five items. `ABAD` was selected at F=1.
3. While the emulator was still running, removed the empty
   `CARD/ABAD` directory with PowerShell `Remove-Item -LiteralPath`.
   FOG still had the original entry cached and drawn.
4. Pressed Enter on that entry. `GoChild → StartCandidate → ListOnly`
   attempted `L:/ABAD/*.*` through command `$E0`. The VCC controller
   returned raw `$84`. `HOST16.Issue` mapped the transport failure to
   FOG result `$01`. The path and generation stayed unchanged, the
   root window stayed valid, and its scan cursor closed.
5. Pressed Right. F advanced to 2, selecting `BGOOD` in the same
   published window. The footer retained `SD status 01; raw 84`.
   Enter on `BGOOD` successfully opened the folder, restored the scan
   cursor and cleared the status.

The SDC User Guide, fourth edition, p. 29, defines the raw bits for
`L:` specifically. `$80` is failure, `$04` is invalid path, `$08`
is miscellaneous hardware error and `$10` is target directory not
found. The removed Windows directory produced `$84` in VCC. The test
did not establish the raw status that real SDC firmware would return
for any given media failure.
[NAVPATH](../../SRC512/ML/SRC/NAVPATH.ASM) ·
[HOST16](../../SRC512/ML/SRC/HOST16.ASM)

### `$29/$00` on a directory refill

1. Booted SDLEAN with a different private VCC card. Its root contained
   `A0001` through `A0160`, `ZHOME` and `STARTUP.CFG`. Pressed 8.
   FOG counted 162 visible entries and published the first 24 at
   origin 0, generation 2.
2. Pressed H for HELP. While HELP was active, created the empty
   `CARD/ADDED` directory from PowerShell. This brought the actual
   root count to 163 with FOG's known total still 162.
3. Pressed F2 to return from HELP. BASIC 1166 called M=7.
   `PRESENT.Resume → Suspend → ADAPTER.Invalidate` closed the scan
   cursor. FOG restored the first page with its saved total.
4. Pressed Down seven times, moving F from 1 to 22, then pressed Down
   again to request an origin of 12. `SORTER.FreshPlan` invalidated
   both descriptors for this refill. `CACHEWIN.RestartScan` reopened
   `L:/*.*`. Its successful directory pages ended with POS=163.
5. `ScanEnd.CheckTotal` compared POS against TOTAL=162 and generated
   FOG result `$29`. The controller raw status was `$00`. SeekFault
   discarded the pending work. F became 0 and the public-valid bit
   cleared while the old labels were still on screen. A follow-up key
   did not restore the old selection. There was no eligible same-page
   selection on that invalid publication.
[FOG.BAZ](../../SRC512/FOG.BAZ) ·
[PRESENT](../../SRC512/ML/SRC/PRESENT.ASM) ·
[ADAPTER](../../SRC512/ML/SRC/ADAPTER.ASM) ·
[SORTER](../../SRC512/ML/SRC/SORTER.ASM) ·
[CACHEWIN](../../SRC512/ML/SRC/CACHEWIN.ASM)

## Applicability on real hardware

- **User operations.** Enter, HELP and return, page crossings, and
  cancellation are normal. Switching to another directory commits a
  new listing through `StartCandidate → NewListing`, resets cached
  descriptors and count, and advances the generation. A cache miss
  or HELP return can require a rescan of the same directory. Mounted
  Disk BASIC Rename, Copy and Delete affect files *inside* the disk
  image and do not change the outer FAT name count. The SDC button
  can change the mounted image within a disk set. That changes the
  selected drive's image, independent of the host directory count.
- **Controller and media errors.** A real `L:` or Directory Page
  failure can occur on the stock CoCo SDC. It needs the existing
  error return and cleanup. Failure during `L:` must leave the
  old committed path intact. Failure during a refill must stop the
  pending seek and prevent partial publication. Validation of the
  page format uses the block already returned by the controller.
  It guards against consuming malformed responses.
- **Internal defects.** On a stationary card, successful firmware
  reads yielding a different count would warrant tracing the saved
  path, cursor lifetime, page parsing, and POS/TOTAL accounting.
  A malformed page or a silent firmware/media error might also
  produce an anomaly, but neither was demonstrated by the two tests.
  `$29` describes a count disagreement. It does not identify the cause
  and does not detect changes that leave the count the same.
- **Artificial VCC conditions.** Both failures required mutating the
  Windows-backed card alongside the running emulator. No supported
  physical workflow changes the FAT filesystem under a live Color FOG
  listing. Disk Extended Color BASIC is single-tasking. Editing the
  SD card externally and rebooting discards the old listing and its
  count. The SDC guide, p. 5, recommends shutting down the CoCo and
  MPI before swapping cards. Neither test demonstrates a physical
  need to handle concurrent filesystem changes.

## Cost and engineering judgment

The earliest maintained-source revision I found with the current count
guard is DIETFIN, `65af30e`. Its source places the comparison at the end of
a refill, before sorting/publishing against a saved total. I found
no accompanying record of a physical card producing `$29`. The
purpose can be established from the source. Earlier intent beyond
that is unrecorded.

Code sizes are assembled instruction spans from the maintained
source, excluding fixed padding. Each row gives the scope of its
count. The column does not represent a net saving from deleting
the named routine. Time estimates use 6809 instruction cycles at
about 1.79 MHz and exclude controller wait time. These are native
costs. BASIC already provides the input, continuation and footer
paths and has no dedicated tokens for the checks listed here.

| Check or recovery | Native code and state | When it runs and relevance |
| --- | --- | --- |
| Saved-total comparison and `$29` result | 14 B at `$313B` for compare/branch plus 5 B at `$3199` to set the result. No private state, since POS, TOTAL and KNOWN have separate listing/navigation uses. | Once per completed scan, no extra read. About 54 cycles (0.030 ms) on a matching total. The first scan compares the total it just copied. Independent of steady same-page navigation. Its demonstrated trigger is artificial. |
| Failed-seek cleanup and cancellation | `SeekFault` 10 B at `$319E`; shared `CancelWork` 27 B at `$3056`. The normal cancel command has a separate 6 B entry. | Clears the scan/cache state and discards the candidate on genuinely failed I/O. Cancellation and a superseding request also use CancelWork. This recovery remains justified. |
| Reopen and refill | `RestartScan` 45 B at `$31A8`; `FreshPlan` has 6 B of descriptor invalidation at `$5619` within the larger planner. | The reopen is real controller work on a required scan after cursor invalidation, never on an ordinary same-page key. The descriptor clears cost about 14 cycles and stop the UI treating an invalidated page as current. |
| Controller status and page format | `Issue` is 17 B including command wrapper, status capture and error mapping. The final-page zero check and its `$28` error return use 17 B inside `PageRead`, excluding the ordinary EOF/valid stores. | Controller status is checked on each actual transaction. For a page with unused records, the zero check scans 16–256 bytes already in the buffer, about 0.12–1.86 ms. Ordinary cached key movement does neither. |
| Record validity and index | 12 B in `WindowRecord` for valid-bit and index tests, excluding the normal load of the index and address calculation. | About 22 cycles (0.012 ms) per successful record lookup. Protects identity and prevents indexing past the published records after a cancelled or incomplete seek. |
| Generation and displayed identity | `GenCheck` 17 B plus 18 B across its two host call sites. `PRESENT.Info` generation comparison 14 B. `GUIFLOW.CheckDisplay` is 47 B including its status check, valid-bit test and stale recovery. `GenRoom` is a separate 24 B rollover guard, excluding call sites. | Generation distinguishes old and new publications within a single task. It protects requests, activation and restoration. `Info` spends about 54 cycles on its generation comparison, excluding the rest of Info and the gateway. `GenRoom` protects against 32-bit rollover, with no demonstrated practical exhaustion case. |
| Bank/stack guard and sorter integrity | `CacheEnter` 88 B, including the guard, mapping, fixed 1 KB checksum loop and failure exits. | Runs when entering cache work, never on ordinary record/path queries. The checksum loop alone is roughly 8.6 ms per entry. It protects the actual memory map, stack and native image, independently of filesystem consistency. |

Retain the existing protections during this investigation. If resident
host space is needed later, reconsider the 19-byte mismatch check
separately from the shared fault/cancel machinery. Any recovered bytes
would free code space inside a padded native region. The fixed memory
reservation and checksum spans would stay the same. There is no same-page
timing benefit. The initial count's immediate re-comparison also has
no meaningful performance cost.

For the combined-call proposal, carry the original footer status/raw
pair from the first Info snapshot. That preserves current behavior,
fits in fewer bytes than special-casing `$27`, and avoids designing a
new footer policy around emulator-only filesystem changes. Use the
Windows fixtures as deliberate fault injection, not as physical
acceptance scenarios. Physical verification should cover actual HELP
return, both crossing directions, cancellation, and existing I/O
recovery on the supported media setup.
[WINDOW](../../SRC512/ML/WINDOW.ASM) ·
[CACHEWIN](../../SRC512/ML/SRC/CACHEWIN.ASM) ·
[GUIFLOW](../../SRC512/ML/SRC/GUIFLOW.ASM)
