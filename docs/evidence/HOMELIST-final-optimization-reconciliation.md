# HOMELIST reconciliation and transition review

Control is HOMELIST.DSK, FOG-261209.3, source d88600f. All 18 physical
checks passed and clean-exit ?MEM was 814, 800 and 818 bytes. The release
baseline is INFOSPD. This review used the accepted program in disposable
VCC fixtures and tokenized or assembled scratch proposals. The two packed
control binaries reproduced the installed HOMELIST payloads byte for byte.
No proposal was executed and no acceptance image was built.
[HOMELIST acceptance](../../VCCTEST/HOMELIST/VERIFY.md) · [Claude's original assessment](COLORFOG-retrospective-and-takeover-assessment.md)

## 1. Drive-state ownership and repair order

| Value | Owner and lifetime |
| --- | --- |
| HD | The Loader takes the successful load drive from DSKCON $00EB, records it in the low two bits of GL+1, and selects HOME on Loader entry. FOG 5 and submodules decode it. Browse actions leave it alone. |
| DR | FOG's logical browsing drive. Disk reads at 50/70/72, the native read mailbox, Rename and the ordinary selection job at 83 depend on it. Collection job entries use FA(R,1) because alias media and the collection source can differ. |
| DN, DX, DY | Selected GUI button slot and its coordinates. B$(0/1) are the SD button slots. Physical button slots start at 2 and their assigned logical drive is VAL(B$(slot)). FOG 193 computes geometry from the slot, while 225/228 paints the old and new slots and 229 commits the BASIC drive and backend state. |
| BASIC default $095A and last I/O $00EB | DRIVE changes the default; a qualified disk I/O sets the last I/O drive independently. HOME resource reads temporarily select HOME. An untagged graphical FOG entry reads the default into DR. The text-screen branch initializes DR=HD, then 6 selects HOME for resources and 110 selects the browsing drive. |
| Device and mount mapping | SDC mode bytes are $014A–$014D, virtual-floppy indices $014E–$0151, and the physical unit/side LUT $D89D–$D8A0. FOG 700–708 reconcile labels, 945–947 apply the LUT, and 948 explicitly selects and protects HOME resources. Native Mount chooses a non-HOME SD slot; TrackMount records its successful path and Up-Level checks the protected slot. A color or button slot cannot establish which medium is in use. |

[Loader 7 and 300–301](../../SRC512/FOG.BAS) · [Browser drive transitions](../../SRC512/FOG.BAZ) · [Native Mount](../../SRC512/ML/SRC/MOUNT.ASM) · [Up-Level](../../SRC512/ML/SRC/EJECT.ASM)

### COPY is a packet decision

FOG 600–602 and 304–305/1154 create a job packet tagged 79. Q+1 is the
logical browsing drive, Q+20 the GUI slot, Q+8 the restoration mode, and
Q+11 and the bytes below Q carry active marks. FSET.SWP holds the separate
source drive, mode and filenames. FOGOPS 31–35 validates the source
against FDRV.SWP. Its explicit, qualified COPY operands at 120 come from
the job source and selected destination. The return route starts after
the data operation.

Successful COPY sets ST=0 at 126. FOGOPS 800–802 converts tag 79 to 75
only for ST=1, so success clears it. Line 803 explicitly selects HOME
before loading FOG.BAZ. Line 5 then inherits $095A=HOME on an untagged
graphical entry. This branch explains the batch COPY destination at
return and predates HOMELIST's resident RUN fix. Claude correctly
identified the mechanism at line 5. The source determines the precise
drive and reason. It is always HOME on that return, independently of
which drive received the files. Cancel already uses the saved packet.
The file error route deliberately clears the return tag at 856 and
returns via 803. Font operations have a different contract. FOGOPS
601 preserves AD, and 611 selects AD while loading FOG explicitly from
HOME. Collection font returns can also use the group context.

A single-file VCC COPY on the same handler carried tag 79, DR=1 and
DN=1 into FOGOPS, copied a disposable file byte-for-byte, then
returned with tag 0, DR=DN=$095A=0. The earlier batch symptom was
reported on hardware. The VCC multi-mark setup did not establish
a complete batch run. Both cases share FOGOPS 120, 126 and 802.

For approval, route successful COPY through existing tag 75 with
Q+11=0 and Q+8=2. This reuses 1160–1168 to restore DR and DN and refresh
the source listing, and keeps consumed marks cleared in both the
packet and FSET.SWP. Leave Move, Kill, cancel and failure behavior out
of the first correction. A draft confined to FOGOPS 802 tokenized at
8,114 from 8,081 bytes, +33 in that module and zero in resident FOG or
native code. It refreshes the original source after success. It does
not promise to retain the previous ordinal through a fresh read.
Verify both HOME assignments, batch and single COPY to HOME and to a
third drive, collection aliases, cancellation, and a real I/O failure.
Keep the source-drive check and on-disk selection reset.
[FOGOPS 29–36, 114–126 and 800–858](../../SRC512/FOGOPS.BAZ) · [SDPAINT hardware observations](../../VCCTEST/SDPAINT/VERIFY.md#separate-hardware-observations)

### The drive highlight has two source-level failure routes

- **Incomplete selection.** FOG line 195 assigns DN, DX/DY and DR from
  the numbered physical button and returns straight to polling for an
  in-range slot. The 225–229 switch never runs. For an out-of-range slot
  it restores DN/DX/DY but still goes to 225 with the changed DR. The mouse
  path also assigns DN and geometry before validating the range or blank
  labels at 220–221. Some early exits leave the pending button indexed
  as though committed. In-range keyboard selections of a mapped button
  can leave the visible listing and BASIC on one drive and FOG's DR on
  another. Operations with explicit DR or FSET source can then name
  another medium. The FSET mode check cannot detect every wrong logical
  drive with a compatible mode. This is a correctness issue.
- **Old button state on mount.** An SD mount writes its actual destination
  into Q and sets HM bit 7. BASIC 130 jumps directly to 249, bypassing
  the capture of TX/TY/T at 192 and 220. These scratch values are reused
  by menus, and 228 itself transforms TX into a pixel position. Line
  225 can therefore clear the wrong button even if the new DR, DN and
  BASIC default correctly reflect the mount. A scratch snapshot of
  DX/DY/DN at this handoff cost +19 FOG bytes. It is proof of size for
  the isolated route, not a request to duplicate the state capture or
  redraw after mount.

In VCC with HOME 0, physical button slot 4 was assigned logical 3.
Pressing 4 from HOME left its pixels and the HOME file listing intact
while DR became 3 and DN became 4. $095A was still 0. Pressing 2 from
there reached logical drive 2 and a normal empty-drive result, with
the HOME fill still highlighted. In a second sequence, pressing 8
after 4 opened SD with HD=0, DR=DN=$095A=1 and the HOME fill still
highlighted. HELP returned with the same packet drive and slot and
the same stale pixels. Mounting the Utilities image updated the active
drive; in this particular sequence it did not erase the stale HOME
fill. This reproduces a closely related physical symptom using normal
keys and the factory mapping. Robert's intermittent case cleared on
mount and its exact input sequence remains open. The COPY return is a
different source-level defect, even though both cross drive-state
ownership boundaries.

Preserve one transition that validates the destination and captures the
old committed button before changing DR/DN, then applies mode, LUT,
BASIC default, and the one existing two-button paint. First fix the
numbered physical-key route. An early guard at 192 with line 195
falling through the existing 225 path tokenized at 17,703, +4 resident
bytes and zero native growth. This layout rejects empty and out-of-range
slots before the old bevel or drive state is touched. Then review the
mouse and mount writers against that proven transition, using existing
scratch fields. Test assignments where a slot's number and logical
drive differ, empty media, Home in both slots, and mounting after
HELP or an operation menu. Confirm highlighted pixels, visible
listing, DR, DN, $095A, LUT and mount modes together.
[FOG 130, 190–195, 220–260 and 945–949](../../SRC512/FOG.BAZ) · [Native mount origin and status](../../SRC512/ML/SRC/MOUNT.ASM)

### Returns and recovery relevant to these fixes

- HELP carries DR, DN, page, binding/count data, drive labels and marks
  in the existing Q=74/75 packet. FOG 1160–1166 restores the browse
  state and its mounted or SD pane. The drive heading remains on
  screen, so HELP can faithfully restore state while retaining stale
  pixels already there. It did so in the VCC sequence above.
- INFO Q=73/82 keeps the selected drive/window and returns via
  1160–1162 or a full refresh on the SD route. Mounted INFO reads on
  its saved logical drive. Collection alias INFO uses the ordinal
  and the saved collection identity. HOMELIST physical acceptance
  confirmed file and alias INFO and drive/page/selection restoration.
- GROUP carries the collection source and source-mode bit at
  physical 7810/7811, its origin button at 7809, and the saved label
  table at 7816. FOG 912 and 111 use that context on group-mode entry.
  FOG 93 deliberately opens the HOME swap and can leave BASIC's
  default on HOME during collection processing. The displayed group
  origin, alias source and temporary BASIC default can legitimately
  differ. Audit any new file action at its boundary using its existing
  qualified source. Do not globally assign DR from every DRIVE.
- Empty logical drives (including SD slots with no image mounted) use
  1008/1015–1017 for the ordinary no-disk pane. That path clears the
  selection and leaves the chosen drive/button in place. FOG's
  deliberate Quit 995/998–999 issues no DRIVE. The physically accepted
  mounted/SD contract is to leave the browsed default alone; the
  existing text-screen entry at 5 reestablishes HOME on plain RUN.
  Preserve both paths and test them in each slot. The audit does not
  extend that acceptance to every temporary HOME selection in GROUP.

## 2. Stateless executable integrity

Keep the accepted two-call layout and the Paint omission now. A closed,
explicit movement command is the only additional skip worth considering
if physical responsiveness ceases to be acceptable. No revision counter
or validation epoch is needed. This agrees with Claude's end-state
principle, with two boundary qualifications.

First, Q=75 bypasses FOG 937. SD HELP performs checked Resume at 1166.
Mounted HELP does not unconditionally run Query or Resume. Its ordinary
return uses the existing imported directory and does not run foreign
machine code. Untagged and INFO entries run Query at 937. The Loader's
ready markers are an installation record, so FOG startup Query and
the SD Resume check must remain. Second, a Move Event at a boundary
can execute OP9 Window immediately. A cache miss at WINDOW/CACHEWIN
ContinueWindow can reopen the scan and read the card synchronously.
A movement-only command can be made incapable of activation or writes.
It is not an I/O-free promise. Pure same-page motion stays off the
controller and sorter. If the policy requires every page read to check
the HGP1 bulk sum too, retain the current policy or first find a
natural checked fallback. Splitting Enter to M=11 would bypass Event's
N Consumption, BREAK discrimination and command return conventions
unless those responsibilities are preserved.

| Scan retained in HOMELIST | Relevant boundary and steady cost |
| --- | --- |
| Legacy GATE16 sum, 2,032 bytes | Detects a substituted bank after warm or external software and protects transport on ReadDir and card operations. OP1 Fetch already inherits the preceding checked ReadDir. For a same-page move and Paint, the legacy SDC1 map signatures retain a distinct purpose. The repeated bulk sum is largely a resample while ownership is stable, about 18.17 ms per call. |
| Host GATE16 sum, 2,304 bytes | HostEntry and OP15/OP10 are actually used by selection and Paint; OP9 seek and OP11–13 navigation may reach the controller. Keep the full check on these externally callable and ownership-transition boundaries. Repeating the host sum for settled repaint resamples executable code, about 20.61 ms. A cheap host tag would identify a mapping/version but would not detect interior damage. |
| ROUTER adapter sum, 256 bytes | Verifies the mapped adapter before executing Check or using its composition/cursor vectors, including after warm returns. It costs about 2.15 ms per entry. Any cheaper route needs a mapped HGA1/ABI check before the jump. |
| ADAPTER HGP1 sum, 4,608 bytes | Runs at startup/Resume and checked commands including mount, parent, refresh, tick and collection media. Paint uses just HGP1's signature/version plus normal live guards. One sum takes about 41.21 ms. The installed code and immutable padding are covered; runtime buffers and BASIC strings are separate. |
| CACHEWIN sorter sum, 1,024 bytes | CacheEnter checks readiness, its bank and live stack before sorter use during real cache work, about 8.59 ms, zero on same-page moves. M=15 uses SORTER.MediaPath through the checked HGP entry without this per-refill sum. Its installed sorter and live path, record and drive checks are separate protection. |

Cold BOOT and INSTALL validate the staged and installed images before
publishing readiness. Warm Loader can skip installation. External BIN
execution through FOG or GROUP, or out-of-range LOADM payloads, can
change private RAM without revoking a marker. A full Query after
re-entry catches much of that damage. If foreign software overwrote
the gateway itself or did not preserve the normal mapping, reinitialize
under the Loader from a clean environment. A valid checksum cannot
authenticate its own executing gateway. Ordinary module returns,
mapped access with restoration, GC, valid font/picture payloads, failed
I/O and cancellation write the assigned mutable regions. A RAM fault
or internal bad write can still corrupt executable bytes between checks.
A lighter route extends detection of those writes to the next full
validation. The installed Paint experiment measured that exact tradeoff
with changed HGP padding after Event. The header check still detected
a damaged signature, and the live binding and stack checks still failed
closed. Natural cache and media errors need their existing recovery;
the checksum compares executable bytes, not media or selection health.

Retain both-view SDC1 mapping, SR readiness/ABI, HGP1 and HST1 identity,
IRQ/FIRQ restoration, active/NMI/PLAY exclusions and dynamic BASIC stack
clearance. Preserve descriptor and string ownership rebinding, current
record/ordinal identity, generation/count bounds, HOME exclusion,
path format, source-drive checks and real I/O statuses. DECB COPY,
Rename, Kill and Move rely on qualified filenames/job identity and DOS
I/O. They do not pass through OP16 as a general pre-write check. Adding
a full sum to those routines cannot fix an invalid source selection.

| Region | Capacity | HOMELIST | Scratch M=18 and Paint |
| --- | ---: | ---: | ---: |
| Resident FOG.BAZ | See memory reference | 17,699 | 17,713 |
| Resident GATE16 | 224 | 223 | 223 |
| Checked host before router | 2,128 | 2,047 | 2,047 |
| Host router | 48 | 47 | 47 |
| Host mount | 128 | 123 | 123 |
| HGA1 adapter | 256 | 242 | 244 |
| HGP1 presenter | 4,608 | 4,538 | 4,558 |
| Sorter/media parser | 1,024 | 1,022 | 1,022 |
| Up-Level | 208 | 189 | 189 |

Scratch M=18 changes FOG 123 to M=8-10*(N>2ANDN<11), recognizes 2/18
in the adapter and maps 18 to Event in HGP1. Event branches directly
to movement range validation for the new command, bypassing cancel and
activation, and otherwise keeps the original command and KEYCODE
handling. It uses no new scalar, data allocation or stack push.
This implementation is +20 HGP1 bytes, three more than the earlier
sizing cited by Claude. BASIC is +14 and the adapter +2. Other region sizes are unchanged. Imported addresses and
checksums are recomputed during scratch linking.

A representative broader scratch route conditionally skipped both
GATE16 bulk scans on OP16 commands 2/18, preserving the SDC1 checks
and adding the matching HST1 tag/revision. The assembled body was
287/224 bytes with the necessary long branches. A corresponding
conditional router with an HGA1/ABI check was 85/48. These isolated
layouts do not establish an optimized lower bound, but clearly do
not fit. The shipped gate is inherited from the pinned seed with its
checksum operands patched. A change would also alter native packaging
provenance. The large savings from skipping further sums are an upper
bound, not a fitting production option.

VCC SDPAINT folder inputs took 538.47 and 538.59 ms from key recognition
through resumed polling, on the same two-call path that HOMELIST
retains. Nominal timings here use 1.789 MHz, the basis of the recorded
VCC cycle conversion. No new physical clock or timing measurement was
made. Removing 41.21 ms for the Event HGP1 sum and allowing the earlier
estimated 10–25 ms for BASIC classification projects about 507–522 ms.
That is about 16–31 ms faster than the current trace. Eliminating the
remaining three sums on both steady calls as well would have a timing
bound near 425–440 ms under the same assumptions, with a larger
integrity window and no fitting layout. The earlier combined proposal
required more resident code plus geometry and status changes. Shelve
it. Robert's acceptance report gives no reason to trade further coverage
or complexity for that improvement.

Before approving any movement skip, use the same acceptance disk as
the VCC control. Count the guarded entries, trace key-to-poll timing,
compare settled pixels and footer status, and exercise page crossings,
pending seek/cancel, old generation, empty lists and first binding.
Weight cold and warm entry, HELP/INFO and external BIN return, valid
and failed mount/media actions, real binding and stack failures, and
a controlled HGP-only change between checked and light calls. An
emulator fault injection verifies the chosen detection interval. It
does not establish a physical simultaneous-writer requirement.
[Existing detection test](../../VCCTEST/SDPAINT/VERIFY.md#timing-and-verification) · [Earlier checksum tradeoffs](COLORFOG-defensive-code-reconciliation.md) · [Memory reference](../MEMORY512.md)

## 3. Mounted string allocation

The MNTNAME VCC trace measured 75 requested, 27 immediately released
and 48 net bytes per ordinary keyboard move. FOG 132 contributes the
input byte. The two-character arrow lookup releases its own temporary.
Line 126 contributes 19 unreclaimed filename-pad bytes and 28 metadata
bytes for the tested seven-character names. The two printed results
are released. The steady mounted control was about 361 ms. The SDLEAN
control measured about 27 ms for the name print and 43 ms for the
metadata expression and print. These are existing measurements.
HOMELIST retains this common output path.

| Isolated line 126 scratch variant | FOG tokens and delta | Estimated net bytes per ordinary move |
| --- | ---: | ---: |
| Current, LEFT$(F$(R)+"            ",14) and +RIGHT$("   "+STR$(DR),4) | 17,699 | 48, measured on MNTNAME |
| Use +("  "+STR$(DR)) | 17,694, -5 | 43 |
| Use +MID$("   0   1   2   3",4*DR+1,4) | 17,712, +13 | 41 |
| Trim the capped twelve-space literal before joining, F$(R)+LEFT$("            ",14-LEN(F$(R))) | 17,709, +10 | 36 |
| Capped padding and grouped drive suffix | 17,704, +5 | 31 |
| Replace the capped padding literal with CL$, grouped suffix | 17,693, -6 | 31 in the measured-name case, different one-space clearing width |

The grouped suffix has the same four bytes for logical 0–3 because STR$
supplies its leading space. The capped padding variant preserves the
original print width even for the one-space mounted placeholder that
can reach line 126 from 63/79/1170. The shorter CL$ spelling pads that
case farther than the original and is unsuitable for exact pixels.
Mounted entry names have variable length and other consumers use the
stored value. Rename, INFO and FSET should keep that value.

A metadata skip could avoid the measured ~43 ms and 28 net bytes on a
clean move where both entries already have identical type/attributes.
The drive part is also unchanged until a drive transition. FOG 140/145
and mouse 30 still have both selection identities before committing
F, while the common line 126 is also reached after page reads, blank
media, mode changes, popup return, group entry and restoration. A
comparison at the common print cannot prove the old pixels survived.
Splitting a second field write or threading a flag is a poor fit for
the remaining phase. Keep the current shared draw. If a last mounted
measurement is justified, compare the grouped suffix alone and the
capped pair over long, short, empty and repeated same-type selections.
Measure net allocation, GC intervals and tail latency alongside the
pixel comparisons. Gross allocation savings are not wall-time claims.
Prefer the small suffix variant if the paired change offers little
additional measurable benefit.
[Measured allocations](SDLEAN-mounted-browsing-profile.md#mntname-follow-up) · [Mounted checkpoint](../../VCCTEST/MNTNAME/VERIFY.md)

## 4. Review and transition order

1. Approve the physical-key drive-state correction first because it
   can point later work at the wrong medium. Validate the source drive
   and screen together in VCC and on hardware before widening the
   change. Reconcile the mouse validation and native mount origin at
   the same ownership boundary as a separate follow-up.
2. Approve a separate COPY return correction using the packet. Test
   refresh after success and existing cancel/error behavior. Retain
   all older checkpoints and obtain Robert's physical acceptance.
3. Leave the accepted checksum policy in place. Consider at most
   the simple mounted allocation experiment after correctness work,
   with Robert deciding whether the measured benefit warrants a final
   change. Continue the release checks, font distribution, HELP and
   separate OS-9/vertical-popup designs from the existing roadmap.

**Proposed first Claude Code assignment for approval.** Fix the numbered
physical-button route in FOG 192/195 as a standalone functional
correction. Before editing, reproduce the accepted disk's mixed
state with a valid physical slot mapped to a different logical drive.
Implement the smallest pre-validation and normal commit path. Exercise
configured slots 4–7, blank slots, empty media, and control comparisons
with both HOME mappings, logical keys and mouse. Compare state, mapping
and settled display before and after; preserve Quit and resident RUN.
Measure DECB tokens, check identical native outputs and reservation
sizes, reproduce two disposable builds from pinned inputs, run the
maintained VCC launcher with a focused scenario, and prepare the
manifest and checkpoint notes. The test should verify the selected
drive and file identity without performing destructive real-media
operations. Codex would independently review its diff, evidence and
test coverage before Robert decides on hardware acceptance. Keep
COPY, the mount return, mouse mapping changes and optimization outside
that assignment. Claude remains in observation mode pending approval.
