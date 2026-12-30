# Color FOG retrospective and takeover assessment

Reviewer: Claude Code (second engineer, read-only). Date: 2026-12-09.
Reviewed against HEAD `daff3c4` on `candidate/cfgtrim`. No source was
modified, nothing was built, no emulator was run, and no candidate was
promoted. Codex retains implementation responsibility. Robert retains final
approval authority.

**Evidence legend.** **[V]** means I verified it by reading source, diffs or
arithmetic. **[C]** is a measurement or result recorded by Codex or reported
by Robert, which I did not reproduce. **[E]** is my estimate. **[P]** is a
personal engineering preference. **[U]** is unknown or untested.

Read for this report: the commit history since `410c8f8`, `ROADMAP.md`,
`CHECKPOINTS.md`, `VCCTEST/HOMELIST/VERIFY.md`, Codex's
`COLORFOG-defensive-code-reconciliation.md`, `SDPAINT-quit-list-audit.md`,
and the source diffs for `ADAPTER`, `PRESENT`, `CACHEWIN`, `NAVPATH`,
`WINDOW`, `pathtail.cjs`, `FOG.BAZ` and `HELP.BAZ`.

## 1. Current project status

- **Checkpoint [C].** HOMELIST.DSK (`d88600f`, FOG-261209.3) passed all 18
  physical checks. Clean-exit `?MEM` was 814, 800 and 818 bytes. It is
  unpromoted. SDPAINT, SDLEAN, MNTNAME, SDHEAD and the earlier disks are
  retained.
- **Resident BASIC [C].** FOG.BAZ is 17,699 bytes (SDPAINT 17,671; LIST stage
  17,693; MNTNAME 17,739). The net since MNTNAME is -40 bytes. HELP.BAZ is
  2,118 bytes (+21), but HELP replaces FOG in memory while open, so that
  increase is not resident cost [C, `VERIFY.md`].
- **Native [C].** HGP1 is 4,538 of 4,608 bytes. HGA1 is 242 of 256. The host
  gained about 69 bytes from the generation cleanup. The GATE16 resident gate
  (223 of 224) and the router (47 of 48) are effectively full.
- **Navigation [C].** The Paint checksum change measured about 41 ms. Robert
  reports SD keyboard browsing is noticeably smoother. Mounted browsing
  (about 361 ms) is still faster. The combined guarded call remains
  suspended.
- **Repository [V].** The working tree holds only Robert's uncommitted
  philosophy edit, `ColorFOG-Context.md`, and my three untracked evidence and
  report files.

## 2. Assessment of changes since my audit

### Dead BASIC conditions (`7eeeb00`, -68 bytes) [V diff, C size]

This takes my two highest-confidence items (550/558 and 66) and correctly
keeps `FPATH.SWP` pending the legacy-compatibility decision. Line 66 is now
a plain `HPRINT`. No concerns.

### MINSTACK moved to diagnostics (`b203ea4`) [V diff, C size]

I was wrong that nothing reads it. Codex's README documents sampling the
physical address `0x32F0`, which is the same cell as CPU `$52F0`. My search
used only the CPU form. Codex's resolution is better than the one I
proposed: a build-time `ENTRYSTACK` flag, `BUILD.json` records
`native.entryStack`, the README is updated, and it saves 19 HGP1 bytes. My
suggested `WATERMARK` define would not have fit, because the full watermark
build assembles 31 bytes over the helper limit [C].

### Generation and ordinal overflow (`9440754`) [V diff]

The cleanup is clean. I checked the one thing I could find at risk. The
removed `tst >RESULT / lbne SeekFault` after `Inc32` in `ScanRecord` also
followed `jsr $5300` (the sorter's `Offer`). `SORTER.ASM` contains no
reference to `RESULT`, so that test guarded only the overflow flag. `Inc32`
keeps its carry into the high word. `StartCandidate` now goes straight to
`ListOnly`.

### Paint checksum exception (`8768a60`) [V diff]

- `ADAPTER.Check` reads the mailbox `COMMAND` byte after mapping bank 1. For
  command 2 it branches over the HGP1 sum to the existing `ImageTag`
  signature and ABI checks.
- It is state-free and adds no stack frame.
- The stack, SR-ABI and MMU-layout checks all remain.
- The bypass and the dispatch read the same byte, and nothing between them
  writes it.
- The residual window is a fault that changes only HGP1 code between the last
  fully checked call and a Paint. Codex records this explicitly [C].
- This is the narrowest and simplest form of the idea. I have no objection.

### LIST and HELP (`3d7b14d`) [V diff, C sizes]

The measured cost was +22 in FOG and +21 in HELP.

- **Root cause [V].** `HPRINT` fills the whole character cell background, so
  any footer text starting at column 1 paints over the LIST button's columns
  1-3. Five writers share that field: the count (311), the loading message
  (308, five callers), Used/Free (800), the clear (37), and HELP's title.
- **The six-byte saving [V].** Line 311 alone fixes the observed overwrite
  while marking, and it is genuinely six bytes shorter. The remaining +28 bytes
  protect the other three writers and keep the V1 layout for unmarked
  footers.
- **HELP's 21 bytes [C].** They are not resident cost, because HELP.BAZ loads
  in place of FOG.
- **Was it necessary?** I could not identify a smaller repair that meets the
  stated goal. With the cost per site (about 15 bytes for 308 and 800, plus
  a small change to 310 and 1166), the +22 matches my hand estimate within a
  couple of bytes [E].
- **Not traced [U].** I did not establish how the button survives HELP
  (what line 42's `HCLS` clears, and what restores the left pane on return).
  So I cannot certify minimality. I can only say I found no simpler
  alternative.

### Resident startup (`d88600f`, +6 bytes) [V diff]

Moving `HD`/`DR` to line 5 and setting `DR=HD` only in the text-screen branch
returns plain `RUN` to HOME while leaving tagged module returns and Quit
unchanged. It is small and well-scoped. See section 6 for a related
inference about FOGOPS.

## 3. What I would have done differently

- **Checksums: I withdraw part of my audit.**
  - I said the Loader catches foreign writes at load. That is wrong for warm
    starts. `FOG.BAS` line 4 skips BOOT and INSTALL when the SR marker, ABI
    byte, `PEEK(&H2D0)=4` and the ready byte look valid [V]. Codex was right.
  - I also proposed an epoch byte. Codex's objection holds: every foreign
    handoff, warm path and error path would have to revoke it, and the ready
    byte, `HM` and `ACTIVE` are not revocable epochs.
- **LIST:** nothing materially different. An unconditional shift of all footer
  text to column 4 would save roughly 40 bytes [E] but would change the
  appearance of every unmarked footer. I would not take that trade [P].
- **Everything else:** Codex's order (dead BASIC first, instrumentation, then
  the narrowest checksum change, then bugs from hardware) matches what I'd
  have done. I found no overlooked simpler implementation and no correction
  that added unnecessary resident overhead.

## 4. Revised checksum recommendations

- **No epoch machinery.** The natural boundaries already carry full checks, and
  a stateless policy can express them. Every FOG.BAZ start goes through the
  `M=0` Query, which is an OP16 call that runs the full chain. Module returns
  go through `M=7` Resume [C, V line 4]. Activation, mount, Up-Level and media
  (`M=8` activate, 9, 13, 15) keep the full chain [C].
- **End-state policy [P].** Full bulk verification on commands that begin or
  resume a session, or act outside the browser view. Header-only checks on
  pure repaint and movement. The Paint exception is the first member of that
  class.
- **Next member: movement-only Event.** Codex sizes it at +14 BASIC and +17
  native bytes for about 41 ms [C]. It needs a way to tell movement from
  activation, since both use `M=8`. Codex's proposed `M=18` does this; I'd
  also look at routing Enter through the existing `M=11` [U].
- **Not worth pursuing:** skipping the legacy-bank sum (18 ms) and host sum
  (20.6 ms) on repaint [V arithmetic]. They protect code that repaint barely
  or never executes. But they live in GATE16 and the router, which are full,
  so any change must be byte-neutral. Leave them.
- **Combined guarded call: not worth pursuing now.**
  - Codex's projections [C]: two calls with Paint and movement skips is about
    508-523 ms; combined with the narrow omission is about 424-469 ms.
  - The extra 40-100 ms costs +50 or more BASIC bytes, +30-45 native bytes,
    the footer-status decision, first-allocation of `RO`/`CO`, and a larger
    test surface.
  - Robert already rates physical responsiveness "very good". I'd revisit it
    only if the measured feel is still objectionable after the movement step.
- **Eliminate rather than optimize, in order of ms per byte [C sizes, E
  ratios]:** movement skip (about 41 ms for 31 bytes); conditional footer
  redraw (about 60 ms on folder moves for 64 bytes); selection-only numeric
  publication (1.6-5.6 ms for 21 bytes, so poor). One idea I would measure
  before designing is trimming the footer's blank tail. For the name,
  36.7 of 58 ms was the blank tail. The footer is padded to 38 characters and
  its normal texts are about 23-25 [E].

## 5. Recommended development priorities

Stop optimizing SD navigation after the movement step, or even now if Robert
is satisfied. What remains returns tens of milliseconds per tens of bytes
while native reservations are nearly full.

1. **Release-gating items.** Release compatibility, licensing, runtime Help
   and clean-media smoke tests (roadmap 5). Ship only COCO3.FNT and FOG.FNT
   (6). These cost no resident bytes.
2. **Correctness issues seen on hardware.** The batch COPY return to HOME
   (see section 6). Then the drive-button highlight mismatch, when Robert's
   video is available.
3. **OS-9 recognition and launch (7).** Today the Disk BASIC renderer shows
   garbage on affected disks and can show a stale filename. That is a
   visible defect. The agreed scope (recognize, label, offer launch only) is
   right.
4. **Vertical SD image popup with right-click consistency (8, 12), as one
   design.** DISKOPS (BACKUP and similar) belongs on the Utilities disk, with
   no resident cost. Settle the popup first, because it decides where the OS-9
   and DISKOPS actions attach.
5. **HELP naming and ten-line format (9).** Nonresident and low risk. Do it
   with release docs.
6. **Error reporter (4)**, 160-230 resident bytes. Schedule it after the
   features, depending on remaining budget.
7. **After release:** keyboard filename navigation (10) and the INFO entry
   count (11).

**Resident-byte budget.** Nothing in the documents states how much more
resident BASIC the browser can take. Minimum traced clearance is about
694-733 bytes against a 256-byte guard [C]. The error reporter, OS-9 support
and the popup together could use several hundred of that. I recommend Robert
and Codex state a growth ceiling before starting item 3, and favor nonresident
modules where a feature allows it.

## 6. Outstanding concerns and knowledge gaps for takeover

- **Batch COPY returning to HOME [E, hypothesis].** Line 5 now takes
  `DR=PEEK(&H95A)` on an untagged graphical return, and the HOMELIST record
  says FOGOPS uses that route. If FOGOPS leaves BASIC's default drive on HOME
  or the destination, that explains the symptom. It is also a safety concern:
  later operations would act on the wrong disk. Check this before the
  optimization items.
- **Documentation gaps.**
  - `docs/Color FOG Unravelled.txt` was last changed on 2026-12-07 and
    contains no reference to SDPAINT, HOMELIST or `ENTRYSTACK` [V]. Its
    gateway section still says only that it "verifies SDC1/checksum for
    relevant operations". It does not describe the Paint exception, the
    generation changes or the reservation occupancy.
  - Reservation figures (223/224, 47/48, 242/256, 4,538/4,608) live in
    scattered evidence files, not one current native-memory map.
  - `HISTORY512.md` ends at DIETFIN (2026-11-30).
  - The root `AGENTS.md` still says 128K in its Project section.
- **Build reproducibility.** I reproduced the POLISH build byte for byte in
  Phase 1 [V]. Codex reports HOMELIST reproduces too [C], which I have not
  checked. `build.cjs` starts from pinned POLISH seed disks and, per the ML
  README, retains seed bytes for part of the legacy bank. So rebuilding every
  binary from source alone is not demonstrated. The provenance of the seed
  chain back to INFOSPD and `VCCTEST/AR261105` needs a short written
  root-of-trust.
- **Procedure.**
  - I have not made a BASIC module change end to end (the ToolShed
    tokenizing workflow, build markers, disk payload framing).
  - I have not run any of the VCC automation (`Control.ps1`, `RunVcc.ps1`,
    `TraceCpu.ps1`, `VerifyRename.ps1`). I would want Codex to walk me
    through one full verification and then repeat it myself.
  - Hardware acceptance is Robert's alone, and acceptance steps live in
    per-checkpoint `VERIFY.md` files rather than one standing checklist.
- **Unresolved factual point [U].** Whether the CoCo runs the gateway at 1.79
  or 3.58 MHz, which sets the real millisecond value of every cycle figure
  here. Robert's hardware would settle it.
- **Git hygiene (suggestion only).** Accepted checkpoints exist only as
  commit IDs in documents. Only `checkpoint/split1` is tagged. Tags for the
  accepted checkpoints would make rollback unambiguous.
- **My own corrections this cycle.** I narrowed two claims after Codex's
  review: the warm-start loader check, and the MINSTACK consumer. In both I
  had searched too narrowly. For a takeover I would search every address
  form (CPU, physical, hex and decimal) and every load path before calling
  something unused.
