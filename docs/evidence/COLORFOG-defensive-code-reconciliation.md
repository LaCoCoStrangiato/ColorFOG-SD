# Color FOG defensive-code audit reconciliation

Control is MNTNAME.DSK, FOG-261208.4, source `fe56239`. Bob identifies
MNTNAME as the latest physically tested checkpoint. Its archived record
still lists formal acceptance as pending. SDLEAN remains the last
checkpoint with complete physical acceptance recorded in the repository.
The missing LIST button and outstanding .FOG INFO reconciliation remain
separate. This work used source, existing VCC traces, DECB tokenization,
and assembly in disposable scratch directories. It produced no new
disk image and made no executable changes.
[MNTNAME record](../../VCCTEST/MNTNAME/VERIFY.md) ·
[SDLEAN record](../../VCCTEST/SDLEAN/VERIFY.md) ·
[Directory consistency audit](SDLEAN-directory-consistency-audit.md)

## 1. Check the code when ownership can change

### Ownership and actual writers

| Immutable code or header | CPU addresses while mapped | Physical addresses | Production writer |
| --- | --- | --- | --- |
| Legacy SDC services and veneer targets | `$2000–$27EF`; `SDC1` begins at `$27F0` | bank 0, `$0000–$07EF`; marker at `$07F0` | Loader 365 loads SDCX and BOOT copies the bank payload. |
| Host, presentation router, mount code | `$2B00–$33FF` | bank 0, `$0B00–$13FF` | BOOT copies the independent host segment. |
| HGA1 adapter | `$3B80–$3C7F` | bank 0, `$1B80–$1C7F` | Loader 366 loads the presentation payload and INSTALL copies HGA1 from staging. |
| HGP1 helper | `$4000–$51FF` | bank 1, `$2000–$31FF` | INSTALL copies the two staged pieces and zero-pads to the fixed limit. |
| Cache sorter and collection media parser | `$5300–$56FF` | bank 1, `$3300–$36FF` | INSTALL copies the independent sorter page. |
| Resident gateway, mailbox and signature | `$7F00–$7FFF` in the task-0 map | bank `$3B`, `$77F00–$77FFF` | LOADM SDCX installs the veneer and signature; the live mailbox at `$7FE0` and readiness at `$7FF3` are deliberately mutable. |

The installer temporarily probes aliasing at offset `$1F20` and restores
the original words and MMU state. BOOT revokes readiness, copies and checks
legacy plus host, initializes state, then writes ready 7.
INSTALL revokes presentation-ready, verifies staged inputs and installed
copies, initializes HGP state, then publishes ready 15. The build generates
checksums against the padded spans and checks fixed call targets.

During supported resident operation, BANK writes its record and I/O
buffers at `$2800–$2A8F`; HOST16 and CACHEWIN use `$3400–$3B7F` for
paths, packets, raw windows and metadata; mount tracking uses physical
`$1C80/$1D80`. HGP uses `$5200–$52FF` and the existing BASIC buffers.
SORTER uses bank-1 records at `$5700–$5FFF` while sharing host metadata.
Ordinary directory scans, mounted-image transitions, BASIC GC, graphics
and module handoffs write those assigned data regions or upper-bank
BASIC, HBUFF, ROM-shadow and font memory. IRQ/FIRQ mapping guards and the
MPI wrapper restore mappings and slot selection. No maintained production
routine in the browsed call paths self-modifies the five protected images.
A bank change alters the view of RAM. The stack, MMU and busy checks
remain necessary on each view borrowed.

The exceptions matter to re-entry. FOG 665/666 exits to an external
program through LOADM/EXEC, and GROUP 137/138/175 can execute a BIN
and return to FOG.BAZ. That program can write any RAM it owns or maps.
The Ctrl+Enter LAUNCH route is a handoff to outside software. Legacy
service packages, external POKE/LPOKE, custom tasks/ISRs, or a foreign
LOADM can also overwrite a region. Standard packaged font and picture
payloads target their assigned memory, but LOADM itself accepts loader
addresses from the file. An out-of-range payload is not a normal
writer of the private banks. A file name extension is not memory
protection. A RAM fault or wrong pointer can damage code inside a session.
The current additive sums provide partial detection of that damage,
without authenticating the veneer itself or proving runtime data sound.
[BOOT](../../SRC512/ML/SRC/BOOT.ASM) ·
[INSTALL](../../SRC512/ML/SRC/INSTALL.ASM) ·
[BANK](../../SRC512/ML/SRC/BANK.ASM) ·
[Build/link checks](../../SRC512/pathtail.cjs) ·
[FOG.BAZ](../../SRC512/FOG.BAZ) ·
[GROUP.BAZ](../../SRC512/GROUP.BAZ)

### Why the original checks exist

SDCEXP section 3 describes the legacy bank sum as an ownership check
against mixing banking implementations or re-entering after foreign
software. It explicitly questions production re-entry validation and
already exempts OP1 Fetch after the checked OP0 ReadDir. The host,
adapter, helper and sorter added checks as new fixed banks and entry
points were established. Those installation checks still serve a
physical purpose. Repeating all of them for every selection repaint
now primarily resamples already installed executable bytes.

Claude's assertion that the loader catches foreign writes at load
needs a qualification. FOG.BAS 4 skips BOOT/INSTALL on the warm branch
when the SR marker, ABI version, BASIC environment and ready byte still
look valid. A stale marker can survive a write elsewhere. The normal
FOG.BAZ start goes through 936/937 and M=0 Query. HELP's Q=75 route
skips 937 and later reaches M=7 Resume at 1166 for SD. INFO and
FOGOPS return through their tagged FOG startup or M=7 restoration paths.
These are real validation boundaries today because their guarded calls
still run checks. They are places to keep full validation if a cheap
route is added. Start from a clean install after software that does
not preserve the documented mapping and resident gateway, including
mixed legacy implementations. Do not rely on a version byte for that.

The ready byte records successful installation. HM and HGP FLAGS
record browser activity and redraw state. ACTIVE records the current
borrow of the gateway. None is a revocable validation epoch. Reusing
one as a general verified flag would require every foreign handoff,
warm path and error path to revoke it before arbitrary code can run.
Checking selected commands at the existing boundaries can use the
current command packet without another state byte. This is simpler
than introducing an epoch handshake. A cold-only policy, including a
Loader that always reinstalls, still needs a decision for direct
module returns and externally executed BINs that bypass the Loader.
Deleting the warm branch alone reduced a scratch FOGLoader from
7,932 to 7,861 tokens, but forces two media payload loads, clears
resident listing state and is not the proposed solution.
SDCEXP report, section 3 (retained privately) ·
[FOGLoader line 4](../../SRC512/FOG.BAS) ·
[FOG startup](../../SRC512/FOG.BAZ)

### State, failure and destructive operations

- Preserve SDC1 in the expected and opposite mapping views, the resident
  SR ABI and readiness, the HGP signature/ABI, and HST1 response revision.
  If removing the bulk check of an image that currently implies its
  identity, add or retain its cheap header before dispatch. Preserve
  ACTIVE, floppy NMI and PLAY busy, dynamic stack clearance, the
  layout checks, interrupt masking around mappings, register/slot
  restoration, and command bounds.
- Keep BASIC descriptor, string-range/overlap and output-binding checks,
  public bounds/generation, ordinal/record identity, controller status
  and path grammar. The checksummed spans do not include live window
  metadata, path storage, BASIC heap or mailbox. Full executable checks
  are no substitute for validating those mutable values.
- Normal error and cancellation paths change status, pending state or
  cursor, with no writes to code. A controller/media error does not
  invalidate a verified image. A real E3 or ownership/layout error
  must still fail closed. Warm starts and foreign execution can affect
  code ownership independently of controller status. A successful
  check is not a license to continue after an unexplained mismatch.
- Keep full existing checks on current M=8 activation, M=9 mouse
  activation, M=13 (including the internal mounted-image release used
  by Up-Level), and M=15 collection media. M=8 also handles movement.
  A blanket fast M=8 would include Enter and M: mount. The firmware
  broker, HOME slot exclusion, source-drive protection, saved-image
  validation, and write/mount failure routes remain necessary.
  Direct native OP17 remains unsupported; HGA1 Compose owns private
  OP17. M=15 already calls `SORTER.MediaPath` directly under HGP without
  going through `CacheEnter`'s per-refill sorter sum. Its sorter code
  is installation-verified, with live path/drive checks. Full OP16
  validation therefore does not currently checksum every dependency of
  every media action.
- DECB Rename/Copy/Move/Kill and FOGOPS sector Un-Kill use BASIC/ROM
  file operations. They do not enter the native checksum chain as a
  precondition for every disk write. Their correctness rests on drive
  and selected-record identity, existing FSET and recovery rules, and
  actual DECB/SDC I/O status. Retain those protections and the
  established BREAK discipline.
[GATE16](../../SRC512/ML/SRC/GATE16.ASM) ·
[ADAPTER](../../SRC512/ML/SRC/ADAPTER.ASM) ·
[HOST16](../../SRC512/ML/SRC/HOST16.ASM) ·
[GUIFLOW](../../SRC512/ML/SRC/GUIFLOW.ASM) ·
[Mount](../../SRC512/ML/SRC/MOUNT.ASM) ·
[Up-Level media path](../../SRC512/ML/SRC/EJECT.ASM) ·
[FOGOPS](../../SRC512/FOGOPS.BAZ)

## 2. Options, cost and recommendation

### Existing cost

| Repeated scan | Checked bytes | Cycles per byte | Loop cost at 1.789 MHz |
| --- | ---: | ---: | ---: |
| GATE16 legacy code | 2,032 | 16 | 18.17 ms |
| GATE16 host code | 2,304 | 16 | 20.61 ms |
| ROUTER adapter | 256 | 15 | 2.15 ms |
| ADAPTER HGP1 | 4,608 | 16 | 41.21 ms |
| **OP16 total** | **9,200** | | **82.14 ms** |
| CACHEWIN sorter | 1,024 | 15 | 8.59 ms on actual cache work |

The existing trace measured 82.771 and 82.719 ms from `$7F06` to
`$4010`, out of 580.350 ms from input recognition back to polling on
SDLEAN. The calculated OP16 total explains nearly all of the gate
delay. MNTNAME has byte-identical native code; its 361.1 ms figure
is a measured **mounted** move, not a new SD timing. The physical
CoCo 3 fast mode uses nominal 1.79 MHz. Actual hardware elapsed times
may include different scheduling, graphics and controller waits.
Same-window keys do not access the controller or sorter.
[Measured trace](SDLEAN-combined-call-proposal.md) ·
[MNTNAME measurements](../../VCCTEST/MNTNAME/VERIFY.md) ·
[Local memory and clock notes](<../Color FOG Unravelled.txt>)

### Exact scratch layouts

Baseline code occupancy is GATE16 **223/224**, host router **47/48**,
adapter **253/256**, HGP1 **4,557/4,608**, and sorter **1,022/1,024**.
The host code ends at `$33FB`. The sizes below are actual token and
assembled instruction lengths, excluding immutable-window fill.
Projected times use the measured SDLEAN path with the indicated
checksum costs taken out and with new BASIC work estimated. The scoped Paint and movement variants also passed the existing scratch
native-link checks. Their executable paths have not been timed or tested.

| Architecture | Code change and tradeoff | Steady folder move |
| --- | --- | ---: |
| Existing two calls | MNTNAME 17,739 BASIC; baseline native. | **580.350 ms measured on SDLEAN** |
| Combined, existing sums and retained native geometry | Exact-footer proposal 17,803 BASIC and 4,593 HGP1 bytes. Eliminates one guard plus dispatch. | 455–485 ms projected |
| Two calls, skip HGP1 sum for M=2 Paint | 17,739 BASIC, HGP1 unchanged, adapter **242/256** with local checked branch encodings. All other calls keep current checksum coverage. | **About 539 ms** projected |
| Two calls, skip HGP1 sum for Paint and movement-only Event | 17,753 BASIC (+14), HGP1 **4,574** (+17), adapter **244/256**. An explicit M=18 command is checked and dispatched to Event while rejecting activation; BASIC line 123 selects it for N=3–10. Cancellation and page fallback retain their current paths. About 10–25 ms estimated for extra BASIC command selection. | 508–523 ms projected |
| Two calls, adapter and HGP checks only at install | Representative scratch kept GATE unchanged, used adapter **228/256** and tagged router **43/48**, with the preceding host code growing 6 bytes. It drops post-install checks for both layers even on media actions. | About 494 ms projected; greater loss of coverage |
| Two calls, all four bulk sums elided | Timing bound. Scratch with cheap HST/HGA/HGP header checks, full legacy access guard and install-only presentation checks exceeded GATE by **10 bytes**. It also does not establish the needed re-entry/privileged policy. | About 416 ms if safe and fitted |
| Combined with the narrower HGP1 omission | Applies the 41.21 ms omission to one fused movement entry. Allow 10–25 ms for BASIC command selection; revised fusion and command discrimination would need separate sizing. | 424–469 ms projected |
| Combined with all four bulk sums elided | Timing bound using the full-check combined native-geometry forecast minus one 82 ms scan set. A two-call simplification already captures most of the benefit. | 373–403 ms if safe and fitted |

**Recommended minimum to review for approval.** Keep two calls and
bypass only the HGP1 sum for M=2. In ADAPTER.Check, after normal stack,
SR ABI and MMU checks and after mapping bank 1, read COMMAND. For 2
branch over the sum to the existing HGP1 header/ABI checks. Other
commands go through the existing sum. The scratch version keeps all
original checks except this one sample and uses explicit local short
branches with the long stack/layout branches retained. No new state,
stack frame, or BASIC token is needed. Publish and draw paths and their
failure exits stay in place. Validate every path into BASIC 178, including
130/131 dirty dispatch, 60 and 1166 M=7 resume, and recovery. A fault that
changes only HGP code during the small interval after the preceding
fully checked action can evade the fast Paint check. Retaining the
HGP header and binding checks contains common layout and state faults.
Any other operation still validates the full HGP1 image.

The one-layer simplification does not yet match the prior combined
native forecast. A larger checksum simplification could do so, but
requires a proven re-entry boundary and a fitting layout with no weaker
protection on destructive native routes. The conditional M=18 scratch
illustrates the cost of classifying all movement apart from activation.
Keep it separate unless measurements justify the extra BASIC work.
The proposed broad scheme that preserves conditional router checks
with added tags also exceeds the existing router slot. No allocation,
new resident area, or epoch byte is justified by the current findings.
Retain CacheEnter's mapping/stack and sorter check at this stage. Its
8.59 ms is real on seeks and contributes zero to the target path.
[Router](../../SRC512/ML/SRC/ROUTER.ASM) ·
[Combined native layout](SDLEAN-combined-call-reconciliation.md) ·
[Exact-footer policy](SDLEAN-directory-consistency-audit.md)

## 3. Native cleanups, sized independently

| Finding | Assembled saving | Applicability and dependencies |
| --- | ---: | --- |
| MINSTACK entry sample | **19 HGP1 bytes**; production helper 4,538 | It only observes S at entry, with about 25–31 cycles per call. It does have a consumer: the VCC automation README documents sampling physical `$32F0`. Put it behind a diagnostic define or update that workflow to use instruction traces. Keep the 256-byte runtime check. A dedicated entry-sample diagnostic keeps the production footprint benefit. The separate full WATERMARK code with MINSTACK omitted assembled to 4,639, **31 over** the helper limit on its own. |
| `GenRoom` and its three call sites | **55 host bytes** | Checks exhaustion before a path commit or a new public-window identity. Generation equality itself is needed. Normal usage has no demonstrated route to four billion publishes in one session. Reserve this for a separate native space decision. |
| `Inc32` overflow fault and dedicated ordinal caller check | **14 additional host bytes** after removing GenRoom, **69 together** | Shared `$2A` failure and unreachable overflow branch/test are separate from the low-word carry into the high word. Preserve 32-bit arithmetic. Do not assume a 16-bit limit for valid selections based on the theoretical overflow discussion. |
| Count mismatch `$29` | **19 host bytes**, no state | Correction to the earlier count of 18. At `$313B` the load/load/JSR/long-branch group occupies 14, and the result stub uses 5. Retain SeekFault and CancelWork, which also handle real I/O failures and cancellation. The compared total just established on the first scan necessarily matches. Once per EOF, about 54 cycles. No same-page benefit. |
| Five active tests | **45 HGP1 bytes** in an all-removal scratch | Event (M=8), Paint (M=2) and Mouse (M=9/14) have BASIC HM gating at their maintained calling sites; dispatch and interrupted recovery still rely on native mode state. Activate also has M=11 and Refresh M=4 exposed directly. Those commands have no current direct maintained BASIC caller. Inside Event's activation branch the second active test covers a redundant condition, but sharing the unchecked body must leave M=11 protected. Do not remove all five or conflate HGP's mode bit with GATE16 ACTIVE. |
| HST1 reply checks and repeated generation comparison | Keep; exact comparison group in Info is **14 HGP1 bytes** | Info's packet revision, valid/count-known relation and bounds guard mutable values. `CheckDisplay` takes a second generation comparison over the same sample for activation. The earlier compare sets grid-dirty; that bit can already be set for other reasons, so it is not a drop-in equality result. Keep it unless an exact control-flow simplification is shown. |

The proof of count-mismatch reachability from the audit still comes from
live VCC host-folder edits, outside normal physical use. A real controller
read failure or malformed page is handled along another path. An anomaly
on an unchanged physical card is a diagnostic lead for firmware, media
or program state. It does not imply concurrent directory editing.
Checks that protect actual memory ownership and descriptor spans have a
different purpose from the development-era count guard or test watermark.
The scratch combination of MINSTACK removal and both host cleanups
recovered 19 HGP1 and 88 host code bytes. These are separate fixed regions.
The BASIC footprint and fixed-span checksum lengths are unaffected.
[AUTOMATION stack instructions](../../VCCTEST/AUTOMATION/README.md) ·
[WINDOW](../../SRC512/ML/WINDOW.ASM) ·
[CACHEWIN](../../SRC512/ML/SRC/CACHEWIN.ASM) ·
[GUIBIND](../../SRC512/ML/SRC/GUIBIND.ASM)

## 4. BASIC cleanups

Tokenized MNTNAME is **17,739 bytes**. Each result below starts with that
listing. Scratch sizing used unchanged build-marker length.

| Lines | Existing decision and proposed cleanup | Exact delta | Compatibility and verification |
| --- | --- | ---: | --- |
| 550/558 | Delete the I/O-prefix and blank-disk branch from 550, and delete 558. Keep the current group, attribute, extension and OS-9 decisions. Removing just the I/O-prefix test saves 20 B. | **−61 B** together | 505 is the only GOSUB550. 500/501 routes SD separately. The mounted menu passes through 502's FC=0 exit. 79 sets the blank label at F=0/FC=0; 1016 sets FC=0 and F$(1) to `no disk`, with separate HPRINT text. FS>0 returns from 550 before those tests. Both V1 listings have the old dual test and the FC guard, and V1 recovery already used `no disk`. Exercise mounted menus, blank disk, unmounted SD/empty floppy recovery, marked Group and ordinary/collection INFO. |
| 73 | Remove only the `FPATH.SWP` exclusion. Keep the active FOG/FSET/FDRV swap exclusions. | **−16 B** | No active producer/consumer found in maintained source, and no V1 equivalent found. The SDCEXP listing already hid it. Old disks with a leftover file would newly display it and count it toward pagination. This is an observable compatibility choice. Retain pending approval. |
| 66 | Remove `IFF<>-4THEN` and keep the actual clearing HPRINT. | **−7 B** | No -4 producer in the maintained or sampled historical listings. F is initialized 0/1, derived from a valid bordered key or mouse ordinal, a nonnegative saved byte/word, or unsigned native publication. Scroll arithmetic preserves a positive selection whenever it reaches the relevant draws. V1 drew and cleared rows unconditionally. Verify full/partial pages, cancellation, both crossing directions, HELP/INFO return and removal of any stale screen text. |

All three together tokenize to **17,655**, a reduction of **84**.
Taking the menu and row cleanups while retaining the legacy hidden name
gives **17,671**, a reduction of **68**. The LIST and .FOG INFO issues
need separate reconciliation. Keep their existing handoffs, restoration bounds and FSET reset during these cleanups.
[FOG.BAZ](../../SRC512/FOG.BAZ) ·
[Original Version 1 Unravelled](<../../V1_Installer+docs/Color FOG Unravelled.txt>) ·
SDCEXP BASIC source (retained privately)

## 5. Suggested sequence after approval

1. Review only the HGP1 Paint checksum omission first. If approved,
   verify an unmodified MNTNAME control and a matching implementation
   with native instruction traces, exact settled pixels and guarded
   call counts. Confirm full checks on M=0, M=7, M=8, M=9, M=13 and
   M=15, including a returning external BIN, warm-loader refusal or
   checked recovery where appropriate, and successful and failing media
   routes. Record the narrowed Paint detection window explicitly.
2. Verify native bounds and status-on-failure with existing test
   fixtures. For an intentional corruption test use a scratch copy and
   force a real checked boundary. An emulator injection tests detection,
   with physical CoCo verification covering normal HELP/INFO return,
   floppy/SD-drive access, crossing, mount, HOME, Cancel and Quit.
   Profile actual live stack with instruction traces or a fitting
   diagnostic build.
3. Consider lines 550/558 and 66 as independently reviewable resident
   savings. Decide explicitly whether to expose a legacy FPATH.SWP.
   Keep MNTNAME and SDLEAN available for same-fixture comparisons.
4. Move MINSTACK to diagnostics when updating its documented consumer.
   Revisit host count and overflow checks only against an actual space
   need. Reconsider a second guard shortcut or fusion only from the
   measured residual delay and with explicit approval.
