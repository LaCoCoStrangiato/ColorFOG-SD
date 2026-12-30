# ALLOCSTR — mounted-directory string allocation (investigation, no candidate)

No change to `SRC512`. The variants below are scratch patches against HEAD (RENDRV, FOG-261213.4, 17,810 bytes); no
variant disk is kept or promoted. Evidence: `walk-*.log` (allocation walk), `visual-*.log` (pixel comparison),
`variant-*.patch`, and `harness/` (new part `allocwalk`; env `AW_MOVES`, `AW_NAMES`, `PERF_FOG=1`, `OPS_FAST=1`).

## 1. The original analysis and whether it still applies

Recovered from [SDLEAN mounted browsing profile](../../docs/evidence/SDLEAN-mounted-browsing-profile.md), its MNTNAME
follow-up, and [section 3 of the HOMELIST reconciliation](../../docs/evidence/HOMELIST-final-optimization-reconciliation.md).
Codex measured 75 requested, 27 released and 48 net bytes per ordinary keyboard move in MNTNAME, and proposed a
"capped padding plus grouped drive suffix" variant estimated at 31 bytes.

Current source: FOG.BAZ line 126 is exactly the MNTNAME form (the F$(0) name copy is already gone):
`HPRINT(1,5),LEFT$(F$(R)+"            ",14)` and `...+RIGHT$("   "+STR$(DR),4)`. The metadata line is unchanged by RENTY,
RENDUP and RENDRV. `D$(13)` is used only there. So the findings apply unchanged.

## 2. Measured here (VCC, 60 keyboard moves on a mounted floppy listing, steady state)

The allocation pointer is `$23` (it moves down by each net allocation; a jump up is a garbage collection) and the pool
floor is `$21`. Net bytes per move and collection events:

| Variant | Line 126 change | Resident | Net bytes per move (60 moves, 4 files of 9 chars) | Collections in 60 moves | 40-move run, 11 files of 1 to 12 chars |
|---|---|---|---|---|---|
| Base | none | 17,810 | 49.6 (48 to 50) | 4 | 48.8 |
| A | `+("  "+STR$(DR))` | 17,805 (-5) | 44.7 | 3 | 43.8 |
| B | `F$(R)+LEFT$("            ",14-LEN(F$(R)))` | 17,820 (+10) | 34.3 | 3 | 35.1 |
| C | A and B together | 17,815 (+5) | 29.3 (29 to 31) | 2 | 30.1 |

The base figure agrees with Codex's 48 (his names were seven characters, mine nine). C matches his predicted 31.

Pool and collection interval: the live strings (mostly the 2 KB of FOG.DAT) leave a pool of about 850 bytes
(a collection moves the pointer up by 844 to 871 bytes). That gives a collection every 17 moves in the base, 19 for A,
25 for B and 29 for C.

## 3. Pixels

For 40 moves over 11 files with names from 1 to 12 characters (`X`, `A.B`, `AB.C`, `Q.DAT`, `MID.BAS`, `LONGNAME.TXT`,
`ABCDEFGH.IJK`, the PHYS files and `ONE.FOG`), a hash of the whole 320x192 frame after every move is identical for the
base and for A, B and C (11 distinct frames, zero differences at any move). That includes a long name followed by a
one-character name, so the erasure of the longer value is preserved. Width arithmetic: the capped literal gives the
original width for every length 0 to 12 (original `LEFT$(name+12 spaces,14)`: length 0 gives 12, 1 gives 13, 2 or more
gives 14; the capped form matches each). Drive suffix: STR$ supplies the leading space, so `"  "+STR$(DR)` is the same
four characters for drives 0 to 3 (including 0).

## 4. Navigation latency

Not measured at the millisecond level here (VCC at full speed). The existing SDLEAN trace gives the scale: a clean
keyboard move is about 361 ms and one collection added about 250 ms. At that cost, average collection time per move is
about 14.6 ms (base), 13.2 (A), 10.1 (B), 8.6 (C): C saves about 6 ms per move (under 2%) and cuts the number of 250 ms
hitches from about 5.8 to 3.4 per 100 moves. B and C add one `LEN` and a subtraction per move, not timed; I expect well
under a millisecond. These are estimates from one earlier trace, not new latency measurements.

## 5. Other candidates evaluated

| Idea | Result |
|---|---|
| Reuse of string variables | No gain: BASIC copies on every concatenation and `MID$`; the only avoidable bytes are the pad literal, the suffix pad and the joins. |
| 4-character type table (`"bas dat exe src asc bin "`) to drop the `+" "` join | About 3 bytes per move saved for about +1 resident byte, but it changes the data table and the blank-disk indexing; not recommended. |
| Skip the second HPRINT when metadata is unchanged | Rejected earlier: line 126 is also reached after page reads, mode changes and restoration, and a second HPRINT costs graphics time. Not reopened. |
| Arrow decode `MID$("-1+1+3-3",...)` | Released immediately (net 0); leave it. |

## 6. Proposal (not implemented)

| Step | Change | Resident | Per-move saving | Risk |
|---|---|---|---|---|
| 1 | A: group the drive suffix | -5 | 5 bytes, fewer operations | none seen; frames identical |
| 2 | B on top of A (that is C) | +10 over A, +5 net over RENDRV | a further 15 bytes (20 total, about 40%) | A name longer than 14 characters would raise an Illegal Function Call at line 126; every F$ source is at most 12 characters (directory records, collections and the fixed labels), so I rate it low, but it is a new failure mode the original expression did not have |

Recommendation: do step 1 now (smaller and faster than the original), and do step 2 only if you accept +5 resident bytes
net for roughly 40% fewer allocations and a collection about every 29 moves instead of 17. Resident would be 17,815 (+5 over RENDRV). RENDRV is already over the 17,800 ceiling, so step 2 is your decision. Hardware checks if implemented: browse a mounted directory with mixed name lengths, a blank disk, an I/O error
disk, page changes, a collection and an INFO/HELP return; compare the name and metadata fields by eye against RENDRV.
