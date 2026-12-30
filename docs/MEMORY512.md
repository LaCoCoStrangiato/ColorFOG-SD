# Color FOG SD memory reference

HOMELIST.DSK, build FOG-261209.3, source d88600f, is the control for the
maintained 512K CoCo 3 line. Counts refer to that checkpoint and the
normal build. Historical measurements name their respective disks.
Update this reference when a change moves a boundary or wider traces
supersede the existing observations.
[Checkpoint record](../VCCTEST/HOMELIST/VERIFY.md) · [Unravelled](<Color FOG Unravelled.txt>)

## BASIC workspace

FOG starts with CLEAR3000,&H7F00. In VCC, MEMSIZ is $7EFF and FRETOP is
$7347. Their difference reserves 3,000 bytes for strings. The upper
resident gateway starts at $7F00. In the normal task-0 map, program
text, scalars, arrays, interpreter frames and the live 6809 stack fit
below FRETOP. Strings and their temporaries have the separate 3,000-byte
reservation.

| Measurement | Definition | HOMELIST |
| --- | --- | --- |
| Tokenized resident FOG | VARTAB minus TXTTAB, excluding three-byte disk header | 17,699 bytes |
| Scalars | ARYTAB minus VARTAB. An ordinary scalar record occupies seven bytes and can be allocated on first use. | 448–504 bytes on sampled browse routes |
| Arrays | ARYEND minus ARYTAB, including their headers | 749 bytes on those snapshots |
| General BASIC arena | FRETOP minus ARYEND, shared with interpreter and machine stack use | 830–886 bytes on those snapshots |
| Free string space before collection | Pointer at $0023 minus FRETOP at $0021 | 13–695 bytes sampled across browse, drive switches and HELP return |
| Live stack clearance | Actual S minus the contemporaneous ARYEND at $001F | Measure by instruction trace on the affected route |
| Clean-exit ?MEM | BASIC's reported memory after returning to its prompt | 814, 800 and 818 bytes on physical HOMELIST |

Snapshots came from unchanged executable payloads on disposable VCC
media. They cover ordinary mounted and SD browsing, drive changes and
HELP return. Warmed file and collection operations require separate
measurements. HELP.BAZ (2,118 bytes), INFO.BAZ (4,542) and FOGOPS.BAZ
(8,081) load in place of FOG and have their own runtime variables,
arrays and stack requirements.

The directory ABI includes F$(0..24) and FA(0..24,0..2). FA takes
384 bytes with its header. Up to 24 marked ordinals occupy the existing
48 physical bytes below $4030. Marked names and operation records use
the HOME swap files. The Q handoff at physical $699BF, GROUP origin
and media in bank-00 workspace, graphics buffers, fonts and ROM
patches have separate owners. See Unravelled before editing an
address, array shape or packet field.
[BASIC sampler](../VCCTEST/AUTOMATION/Lab.cs) · [Array history](DIET.TXT)

### KEYRPT hardware measurement

The accepted KEYRPT executable (`2a4124d`, FOG-261224.4) is 18,126
tokenized BASIC bytes. The repeat state uses three seven-byte numeric
variables once exercised. Robert measured 363 bytes with `?MEM` at a
clean physical exit. The VCC samples of 424 bytes mounted and 396 bytes
in native SD measure the running BASIC arena, a different quantity.
[KEYRPT acceptance and measurements](../VCCTEST/KEYRPT/VERIFY.md)

### DOGLEAN hardware measurement (release freeze)

The accepted DOGLEAN executable (FOG-261224.8) is 18,046 tokenized BASIC
bytes. Robert measured 499 bytes with `?MEM` at a clean physical exit.
The diagnostic VCC sweep of native-entry clearance (S minus ARYEND at
the checked entries) gave a minimum of 400 bytes across idle, mounted
and marked files, paging, Disk INFO with its Close return and a Help
return, 144 above the 256-byte guard. The same sweep on the DOGFIN
build (FOG-261224.7, 18,145 bytes) gave 287. The compaction removed 99
program bytes and the two DEF FN records (14 bytes of variable storage).

Resident FOG is frozen for the initial public release except genuine
release-blocking defects. The 17,800-byte planning ceiling below was a
planning estimate, not a requirement for this release; the accepted
basis is measured clearance with the 256-byte guard unchanged.
[DOGLEAN acceptance and measurements](../VCCTEST/DOGLEAN/VERIFY.md)

### INFADR (INFO-261224.1)

INFO.BAZ grew from 4,542 to 5,158 tokenized bytes (two to three
granules; HOME free granules 4 to 3). It loads in place of FOG, so the
resident FOG arena and the tag-73 launch and tag-82 return are
unchanged. Codex estimated that the pointer inlining, two-entry artwork
array and shared result flag remove about 96 bytes of descriptor and
scalar storage while the BIN walker adds about 70 bytes of scalar
scratch and uses the existing 1,800-byte string reservation. The
smallest sampled gap from array end to the reserved-string boundary was
15,436 bytes at the completed display (an idle arena sample); peak
parser stack and physical timing were not measured. Robert reported
clean-exit `?MEM` as `492,457` and accepted the build.
[INFADR record](../VCCTEST/INFADR/VERIFY.md)

### Practical budget for final development

Keep 17,699 bytes as the working resident baseline. Use **17,800
tokens as a provisional planning ceiling**, about 100 bytes above
HOMELIST for drafting focused changes. The ceiling is an engineering
estimate. It cannot establish safe space on every route. Each added
token, activated seven-byte scalar and new array byte reduces general
clearance on an otherwise matched route. String construction and
garbage collection can also deepen the interpreter stack. Prefer a
nonresident module where a feature would consume several hundred
additional resident bytes.

GATE16 refuses an absolute stack below $4100 before mapping. HGA1.Check
and CACHEWIN.CacheEnter require S at least $6100 and S minus ARYEND at
least 256 bytes. Aim for at least 384 bytes at checked native entries
when planning growth, leaving a working allowance of 128 above the
guard. This is a planning margin. The runtime threshold stays at 256.
Use actual current traces to evaluate a change and compare deeper
execution against its control.

The historical INFOSPD warmed physical-drive transition measured just
257 bytes at the guard. SDLEAN measured 719 native and 694 full-path
bytes on its full refresh. MNTNAME's matched mounted moves measured
749 bytes across both traces. SDPAINT's same-page SD measurements
showed 826 bytes above the sampled array end. These are different
routes and checkpoints. HOMELIST's post-Quit MEM is a different
measurement. Exercise the relevant warmed menus, marks, drive and SD
transitions, page crossings, HELP/INFO restoration and real recovery.
Record minimum native and full-path S minus ARYEND, general arena,
scalars, arrays, raw string low point and collection.
[INFOSPD stack](../VCCTEST/INFOSPD/VERIFY.TXT) · [SDLEAN refresh](../VCCTEST/SDLEAN/VERIFY.md) · [MNTNAME](../VCCTEST/MNTNAME/VERIFY.md) · [SDPAINT trace](../VCCTEST/SDPAINT/VERIFY.md#timing-and-verification)

## Native executable reservations

Addresses are CPU addresses in the expected mapped view. Code lengths
exclude fixed fill. Spare bytes belong to their own reservation unless
a map or ABI change explicitly reallocates them.

| Region | CPU range | Physical location | Used / reserved | Spare |
| --- | --- | --- | ---: | ---: |
| GATE16 live code | $7F00–$7FDF | bank $3B, $77F00 | 223 / 224 | 1 |
| Mailbox and resident identity | $7FE0–$7FFF | bank $3B, $77FE0 | 32 / 32 | 0 |
| Legacy integrity span, including Up-Level | $2000–$27EF | bank 0, $0000 | 2,032 checked bytes | — |
| Up-Level within legacy span | $2630–$26FF | bank 0, $0630 | 189 / 208 | 19 |
| Host before router | $2B00–$334F | bank 0, $0B00 | 2,047 / 2,128 | 81 |
| Host presentation router | $3350–$337F | bank 0, $1350 | 47 / 48 | 1 |
| Host mount | $3380–$33FF | bank 0, $1380 | 123 / 128 | 5 |
| HGA1 adapter | $3B80–$3C7F | bank 0, $1B80 | 242 / 256 | 14 |
| HGP1 presenter | $4000–$51FF | bank 1, $2000 | 4,538 / 4,608 | 70 |
| Sorter and collection media parser | $5300–$56FF | bank 1, $3300 | 1,022 / 1,024 | 2 |

The host sum covers $2B00–$33FF including section gaps. HostCodeEnd
is $33FB. The legacy span includes seed code and fixed fill, with its
SDC1 tag at $27F0–$27FF. ENTRYSTACK diagnostics add 19 presenter bytes
and retain the same guard. Read the sample at CPU $52F0, physical
$32F0, only when native.entryStack is true. For a production or
deeper sample, trace S.
[SDPAINT region sizes](../VCCTEST/SDPAINT/VERIFY.md#resident-sizing) · [HOMELIST manifest](../VCCTEST/HOMELIST/BUILD.json) · [Trace instructions](../VCCTEST/AUTOMATION/README.md)

## Native data and transient ownership

| Mapped CPU range | Owner |
| --- | --- |
| $2800–$2A8F, bank 0 | Legacy I/O, path temporary, parsed records and statuses |
| $3400–$3B7F, bank 0 | Committed and work paths, raw sector, command, two 24-entry windows, generation and cache metadata |
| $3C80–$3E7F, bank 0 | Two 256-byte mount path records, physical $1C80 and $1D80 |
| $5200–$52FF, bank 1 | HGP flags, selected and published positions, ephemeral BASIC bindings and row/string work |
| $5700–$5FFF, bank 1 | Sorter cache and working records |
| $02C0–$02CF, normal low RAM | Shared 16-byte ABI bridge |
| Loader staging, task-0 upper BASIC RAM | Separate LOADM stages for BOOT/INSTALL. BASIC reclaims staging after startup. Use these entries only while the Loader owns the staging layout. |

GATE16 borrows $FFA1 for bank 0. The adapter and sorter borrow $FFA2
for bank 1 and restore its original view. IRQ/FIRQ masking protects
mapping changes. Never run BASIC while its program text is hidden.
Executable sums cover installed code and padding. Live state still
needs bounds, generation and selected-record checks, and BASIC array
and string ownership checks. Rebind descriptors across allocations
and garbage collection.
[Gateway](../SRC512/ML/SRC/GATE16.ASM) · [Adapter](../SRC512/ML/SRC/ADAPTER.ASM) · [Host](../SRC512/ML/SRC/HOST16.ASM) · [Sorter](../SRC512/ML/SRC/SORTER.ASM)
