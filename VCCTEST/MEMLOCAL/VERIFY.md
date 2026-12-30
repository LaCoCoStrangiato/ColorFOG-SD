# MEMLOCAL — Group B local rewrites (FOG-261215.2)

Unpromoted, unpushed. Physically accepted and independently reviewed (see Acceptance status). Baseline: MEMTIDY (`f61ae40`, accepted in `b0ebf9b`), preserved unchanged. Not authorized and not done: Group C, audible click feedback, any change to `CLEAR3000`.

## Acceptance status

**Physically accepted by Robert on 2026-12-16** (executable commit `109c322`, `MEMLOCAL.DSK`, FOG-261215.2): 10 pass, 0 fail.

1. Boot, browsing and file information — PASS
2. Keyboard and mouse drive selection and assignment — PASS
3. Blank disk and empty-drive error displays — PASS
4. Rename padding, cursor and cancellation — PASS
5. SETUP round trip — PASS
6. INFO round trip — PASS
7. Marking across pages, menus and Clear — PASS
8. Quit/Exit dialog cancellation — PASS
9. Clean exit after light use — PASS
10. 24 marks across pages followed by Q exit — PASS

Hardware clean-exit `?MEM`: **830 bytes** after light use; **795 bytes** after 24 marked files and Q exit. The workloads differ from the VCC measurement (823), so the readings are not a like-for-like confirmation of the +119 saving. Robert: "no complaints... very smooth for what it is".

Codex's independent review is complete with no source blockers.

**Cumulative resident recovery:** DUPSEL 17,992 → MEMTIDY 17,834 (−158) → MEMLOCAL 17,715 (−119) = **277 bytes** in total.

**Frame-comparison reconciliation.** The six differing pixels match the `CHR$(127)` underline glyph in the editor's cursor cell. That is consistent with the two builds being captured at opposite cursor blink phases, but phase-matched equivalence was not proven.

**Evidence tiers, kept distinct.**
- Completed VCC assertions: frame comparison (35 of 36 identical, the difference above), `y10` 9/9, `y1` 15/15, `y2` four page assertions, Assign dialog, SETUP transition, clean-exit `?MEM`.
- Harness limitations: `y2` exits 1 after the page assertions without an End-key result (artifact recorded for YELMARK); `MeasureExit.ps1` still asserts the YELMARK marker.
- Untested paths: timing, an actual file-operation error popup (line 1021) was not specifically exercised in VCC or on hardware, and the exit dialog was exercised only by cancellation.

## Result

Resident FOG **17,715 bytes (−119 against MEMTIDY 17,834)**; the estimate was about 120. `MEMLOCAL.DSK` SHA-256 `1df108ab8a914810a0b5be21732ae8d116abcac33429d274e7949a834c120ddc`; two builds were identical. `CFUTILS.DSK` is byte-identical to the previous one (SHA starts `d8de9d8c`). Build: `node SRC512/build.cjs --candidate MEMLOCAL VCCTEST/POLISH <empty output directory>`. Change: [memlocal.patch](memlocal.patch) (build marker line 2 is now `FOG-261215.2`).

Tokenized savings, measured with the real `decb` tokenizer ([tools/measure-savings.cjs](tools/measure-savings.cjs), [logs/savings.log](logs/savings.log)):

| Item | Change | Alone | In sequence |
| --- | --- | ---: | ---: |
| B1 | Lines 270/271/275: the `X`,`Y` computation moves from 270 and 275 into 271 | −26 | −26 |
| B2 | `LEFT$(CL$,n)` replaces blank literals at lines 79, 126, 882, 1016 | −36 | −62 |
| B3 | Lines 16/19 share new line 18 through scratch variable `N` | −15 | −77 |
| B4 | Line 395 ends `GOSUB948:GOTO1200`, dropping its own `POKEGL` | −19 | −96 |
| B5 | `IF x THEN` replaces `IF x>0THEN` / `<>0THEN` (13 sites) | −19 | −115 |
| B6 | Line 41 uses the clamped subscript directly | −4 | −119 |

The sum of the individual savings equals the combined saving (−119); the changes do not overlap.

## Reassessment against the MEMTIDY source, per item

**B1 — drive-button routine.** Entry points of 270: `GOSUB270` from lines 113, 243, 258, 260; falls through into 271. Entry points of 275: `GOSUB275` from 252 and 259; it jumps to 271. Nothing else enters 271. `X` and `Y` are only used from 271 onward (HPRINT, then rewritten as pixel coordinates), and 270's `HCOLOR` choice does not use them, so setting them at the top of 271 gives the same values at every use and the same values on return. Both callers' fall-through and the 275→271 jump keep their order.

**B2 — `CL$`.** `CL$` is assigned once, at line 935 (`STRING$(38,32)`), during startup and never modified in place (lines 53, 66, 89, 177, 308, 311, 800, 1153 only read it or copy it). It is 38 blanks, longer than every padding it replaces (14, 14, 12 plus text, 14). Lines 79, 882, 1016 produce exactly the same string as before. Line 882 is `LEFT$(T$+MID$+CL$,12)`, so the visible result is identical. **Line 126** is the one behavioral difference, accepted in the assignment: the old 12-blank literal limited padding to 12 cells; `LEFT$(CL$,14-LEN(F$(R)))` pads the full 14 − length. The names the directory routine produces are at least 2 characters (a name such as `A` appears as `A.`), so the padding is at most 12 and the output is identical; only the placeholder `F$(R)=" "` (length 1) would show one extra blank cell at column 14, and column 15 onward (the type and attribute field) is not touched. No two-space popup string and no centering expression was changed.

**B3 — scratch variable.** The proposal used `A`. Measurement showed that `A` costs a 7-byte variable on a cold start (`A` is otherwise created only on OS9 disks and keyboard hovering), so the cold `?MEM` gain was 112 instead of 119. The shipped change uses `N`, which already exists from startup and is a pure scratch variable: every read of `N` in the program follows an assignment (`FOR N`, `N=JOYSTK(0)`, `N=0`, `N=F`). The callers of the shared routine are line 15 (from 625 rename, and by fall-through from 10 for the assign dialog at 230, the exit dialog at 995 and the file-operation error at 1021) and line 502; at each, the next use of `N` is a fresh assignment (`FORN` at 230 and 505, `N=0` at 882) and nothing reads an old `N` across them. The POKE addresses (57556, 58275, 58635) and values (116 and 119) are unchanged; 16 and 19 jump to the new line 18, which ends in `RETURN`, so 16 no longer falls into 19. Line 18 was unused.

**B4 — line 395.** The old order was `POKEGL…`, `GOSUB948`, `GOTO1201`; the new order is `GOSUB948`, then `GOTO1200`, whose first statement is the same `POKEGL,(PEEK(GL)AND192)+2`, falling into 1201. Line 948 (`DRIVEHD`, `POKE55453+HD`) neither reads nor writes `GL`. If 948 raised an error the fatal handler at 1090 clears the same `GL` bits (`PEEK(GL)AND192`), so no recovery path depends on the earlier `POKEGL`. Execution order of everything else is unchanged.

**B5 — truth tests.** Replaced only where the tested value is never negative: `FS` (0 to 24; `LPEEK` result, reset to 0 above 24), `FC` (`LOF`, `LPEEK`, increments), `ND` (`FNB`, an `ASC`), `W` at line 108 (29, 18, 7 or 0 immediately before: lines 106–108), and the `<>0` tests on `PEEK` results and bit masks. `IF x THEN` and `IF x>0 THEN` (or `<>0`) agree for every value from 0 up, and `<>0` agrees for every value. The space in `IFFS THEN` is required: the tokenizer does not split `THEN` off a variable name. Arithmetic uses such as `X=1-3*(FS>0)` (lines 308, 800) were deliberately not changed.

**B6 — line 41.** The subscript `-R*(R>0ANDR<25)` is the same expression as before and evaluates to 0 for any off-page mark, so slot zero behaves as it did, and the highlight loop still runs for every `L` from 1 to `FS`. The only difference is that `R` is no longer overwritten with the clamped value. Every consumer of `R` after a page build assigns it first (`R=F-OF` at lines 125, 145, 173, 502, 550, 625, 1150; `R=BUTTON(…)` at 132; `R=OF+N` inside the page-build loop).

## Verification (unthrottled VCC, one build)

| Check | Result |
| --- | --- |
| **Frame comparison against MEMTIDY** (`scenario-memlocal.ps1`, `compare-frames.cjs`; [logs/frame-compare.log](logs/frame-compare.log)). Same sequence run on both builds, raw frame compared after every step. | 36 frames: 35 pixel-identical. The one difference is 6 pixels on one scanline at the rename editor's blinking cursor (blink phase), not padding. |
| Drive buttons: keys 0, 1, 2, 4 and HOME, mouse clicks on buttons 1, 4, 0 | 9 of 9 frames identical (B1) |
| Short and long names across 12 file positions (`A.`, `AB.`, `ABC.D`, `Z.Y`, `LONGNAME.TXT`), the file menu, name-entry editor with cleared, one-character and full names | Identical, apart from the cursor above (B2 at lines 126 and 882, B3 through the menu popups) |
| Blank disk, drive with no disk (I/O error display, line 1016) and back | Identical (B2 at lines 79 and 1016) |
| `y10`: HCLS operands, marked-list popup, HELP round trip, Clear, drive change | 9 of 9 PASS ([logs/y10.log](logs/y10.log)) |
| `y1`: marking, outside regions, bevel and pointer, Clear restores colours | 15 of 15 PASS ([logs/y1.log](logs/y1.log)) |
| `y2`: highlighting follows the visible ordinals across pages, 26 marked on page 2 stays off page 1 (B6, slot zero) | 4 page assertions PASS ([logs/y2.log](logs/y2.log)). The run then exits 1 with no End-key result; this is the harness artifact already recorded for YELMARK. |
| `none-active`: Assign-floppy dialog and answer (line 230, `GOSUB10` caller of B3) | PASS ([logs/none-active.log](logs/none-active.log)) |
| SETUP transition (B4): Setup button loads `SETUP.BAZ`, `GL` low bits = 2 when it starts | PASS on MEMLOCAL; MEMTIDY behaves the same ([logs/memlocal-checks.log](logs/memlocal-checks.log)) |
| Clean-exit `?MEM`, cold launch, build marker `FOG-261215.2` on screen | **823 bytes** ([logs/memory-vcc.log](logs/memory-vcc.log)), against MEMTIDY's 704: **+119**, equal to the program saving (no new variable). `MeasureExit.ps1` still asserts the old YELMARK marker and reports its own assertion failure after capturing the screen; the harness is unchanged. |

Not run: timing, an Info-module (`INFO.BAZ`) round trip, an actual file-operation error popup (line 1021), the exit-confirmation dialog on its own, unrelated regression suites, and any hardware test. Those paths share the changed routines but were not exercised separately. The expected hardware `?MEM` after the same early reading as MEMTIDY's accepted 704 is about 823; that is a prediction, not a measurement.

## Physical test checklist

1. Boot; the BASIC marker after exit reads `FOG-261215.2`.
2. Drive buttons: select each configured drive by key and by mouse; the highlight and labels draw as before. Setup and back.
3. Browse a disk with very short and very long names (for example `A`, `AB`, a 12-character name); the name row above the list and the type and attribute field beside it draw correctly. Put the pointer on a short name after a long one: no stale characters.
4. Blank disk and an empty drive: the "blank disk" and "I/O error" displays draw as before.
5. File menu on a file, Rename with an empty name, a one-character name and a full name; Escape and Enter. The editor's blank padding erases old text.
6. Mark files on page 1, change pages, mark on page 2, return: highlights follow the visible names; Clear removes them.
7. Help, Info and the exit-confirmation dialog open and close normally.
8. Clean exit with Q and with X, early and after marking 24 files; record `?MEM` for each.
