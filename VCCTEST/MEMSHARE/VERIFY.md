# MEMSHARE — shared vertical-menu navigation and wait-for-key (FOG-261215.3)

Unpromoted, unpushed. Physically accepted and independently reviewed (see Acceptance status). Baseline: MEMLOCAL (`109c322`, accepted in `c74c9de`), preserved unchanged. Authorized: C1 vertical menu and C4 shared wait-for-key only. Not done: C2 (deferred), C3, C5, the horizontal menu, `CLEAR3000`, audible click feedback.

## Acceptance status

**Physically accepted by Robert on 2026-12-16** (executable commit `08dc4df`, `MEMSHARE.DSK`, FOG-261215.3): 8 pass, 0 fail, 1 inconclusive. All nine tests were performed; the unticked box on test 9 was an omitted checkbox, not an omitted test.

- Tests 1–3 and 5–9: PASS.
- Test 4 (menu walk with keyboard and pointer): inconclusive for simultaneous directional-input priority. Both inputs were responsive, but Robert could not reliably distinguish priority. No further directional-input testing is requested. Codex confirmed by source inspection that the original priority logic is preserved (the up test still runs first).

**Hardware clean-exit `?MEM`:** **823 bytes** after light use; **843 bytes** after 24 marks followed by Q exit. These are measured results of different workloads, not a controlled like-for-like comparison, and not a confirmation of the −62 saving (MEMLOCAL read 830 and 795 under the same two workloads).

**Robert's observations, verbatim:**

> "Ctrl+clicking might feel slightly more sluggish than I remember... I could be misremembering. milliseconds, not multiple tenths or anything. (If actually at all)"
>
> "When selecting multiple files, I had one random lockup (first run) that I had to reset from, but never reproduced."
>
> "Still feels good overall, looks great!"

- **Possible Ctrl+click slowdown:** subjective and unmeasured. No timing investigation was started. Marking is not among the lines MEMSHARE changed.
- **Lockup:** a single unreproduced event, on the first run, recovered by reset. The focused source review below found no credible relationship to the MEMSHARE changes. Watch for recurrence; no further investigation is initiated.

**Focused source review (C1 and C4 only).** The diff touches lines 505–521, 815 and 1021–1022 only.
- C1 runs only after the file-operation menu is opened. Ctrl+click marking never executes these lines. `N` is reassigned by `N=JOYSTK(0)` at 515 on every poll, so the ±1 direction value never survives into code after the menu, and no `FOR N` loop is open around the menu. Up, down and entry paths reach the same `S`, `T`, `TY` and click as before. No `GOSUB`, `FOR` or `EXEC` nesting was added.
- C4: line 1022 is now a subroutine with exactly two callers, 815 and 1021, each balanced by its `RETURN`. Nothing else references 1021 or 1022, so no stray `RETURN` (`?RG ERROR`) path exists. Line 815 is reached by `GOTO810` from the marked-list hotspot at line 200, which was read in full (`…ELSEIFCX<30ANDCX>8ANDCY>48ANDCY<56ANDFS>0THEN810`); the new `GOSUB` is therefore entered from the main loop. The 1021 handler already used `GOSUB10` before this change.
- No concern found; the closing check of line 200 revealed nothing.

**Independent review.** Codex's review is complete with no source blockers. Its evidence corrections, reconciled:
- The automated menu walks covered BASIC and text files, not the intended picture file, so the "three file types" wording below is narrower than it reads for pictures.
- The 96 retained menu frame pairs were identical.
- Three reverse-path pointer captures reused filenames and are not independent captures.
- Physical testing subsequently covered picture menus and right-button popup dismissal.
- The controlled `LOADM` error (line 672 into the 1021 handler) exercises the error popup and its wait, but does not establish disk-write error coverage.

**Design decision retained.** C1 keeps four additional bytes (17,653 rather than the estimated 17,649) so the idle poll at 515/516 executes the same statements as before, preserving its original execution cost.

**Resident-memory recovery phase closed.** Accepted resident sizes: DUPSEL 17,992; MEMTIDY 17,834 (−158); MEMLOCAL 17,715 (−119); MEMSHARE 17,653 (−62). **Total accepted recovery: 339 bytes.** C2, C3, C5, horizontal-menu consolidation and `CLEAR3000` remain deferred. Audible click feedback remains a separate future enhancement.

## Result

Resident FOG **17,653 bytes (−62 against MEMLOCAL 17,715)**. The authorization expected −66 (17,649); the 4-byte difference is deliberate, see C1. `MEMSHARE.DSK` SHA-256 `46da2741d88b59707b282f5fcbae6a9c254331d7ff3acdc674bd18107af89ae7`; two builds were identical. `CFUTILS.DSK` is byte-identical to the previous one (SHA starts `d8de9d8c`). Build: `node SRC512/build.cjs --candidate MEMSHARE VCCTEST/POLISH <empty output directory>`. Change: [memshare.patch](memshare.patch) (build marker line 2 is now `FOG-261215.3`).

| Item | Change | Alone | Combined |
| --- | --- | ---: | ---: |
| C1 | Vertical menu, lines 505–521: shared move, wrap and skip | −48 | |
| C4 | Wait loop at 815 and 1022 shared | −14 | −62 |

Measured with the real `decb` tokenizer ([tools/measure-savings.cjs](tools/measure-savings.cjs), [logs/savings.log](logs/savings.log)); the two savings are independent.

## C1 — vertical menu (lines 505–521)

```
505 …:N=JOYSTK(0):S=1:T=S:TY=INT(FNY(JOYSTK(J+1))/15)*15:N=1:GOTO520
515 K$=INKEY$:N=JOYSTK(0):JY=INT(FNY(JOYSTK(J+1))/15)*15:IFK$="^"ORJY<TY THENN=-1:GOTO518
516 IFK$=CHR$(10)ORJY>TY THENN=1ELSE525
518 TY=JY:T=S:S=S+N:EXEC43345
520 IFS<1THENS=9ELSEIFS>9THENS=1
521 IFM$(S)=" "ORFNM(S)=8THENS=S+N:GOTO520ELSE510
```

(old lines 516, 522 removed; old 518, 520, 521 replaced). `N` is −1 (up) or +1 (down).

**Deviation from the −66 estimate, on purpose.** My first form computed the direction with one assignment and `IFN=0` tests before the shared move (−52). That adds statements to the idle poll at 515, which runs continuously while the menu is open. This form keeps the two direction tests exactly as they were (same two `IF` evaluations per idle iteration, no extra assignment or test), so the idle path executes the same statements as before; the shared statements run only when a key or pointer move is acted on. It costs 4 bytes more than the first form.

- **Conflicting inputs:** the up test (`K$="^"` or `JY<TY`) still runs first, so up still wins; down is tested only when up is false.
- **Initial entry:** line 505 sets `N=1` and jumps to 520, which does what `GOTO521` did: wrap check, then skip disabled and blank items forward from item 1.
- **Wraparound:** up can only produce `S<1` (to 9) and down only `S>9` (to 1); the combined test at 520 handles both. Skipping continues in the direction of travel (`S=S+N`), as before.
- **Blank and disabled items:** same test (`M$(S)=" "` or `FNM(S)=8`), same direction of skip.
- **Fall-throughs:** old up path 515→516→518→510 and down path 520→521→522→510 became 515→(518)→520→521→510 and 515→516→518→520→521→510. Only line 505 entered the old 516–522 region (`GOTO521`); nothing else referenced lines 516, 518, 520, 521 or 522. Exits (525, 530, 535) are untouched.
- **Audible feedback:** `EXEC43345` still runs once per move, after `TY`, `T` and `S` are updated, as before.
- **`N` ownership.** Reading every use of `N` (`varuse` scan, plus the B3 analysis): `N` is a pure scratch variable. Inside the menu it is already clobbered each poll by `N=JOYSTK(0)` (505, 515). After the menu, every read of `N` follows a fresh assignment: lines 30–34 (callers 298 sets `N`), 83 (callers 34, 600, 871 set `N`), 123 (`N=K`), 140, 145 (follows 140), 160, 165, 298, 600, 871, 1160, 1163, and all loop variables (`FOR N`) are assigned at loop start. The menu never leaves a value that is read: previously `N` held a joystick value there, now it holds −1, 0 or 1. `FNM(X)` takes its own parameter.
- **Idle-poll execution:** the polling loop is statement for statement the old one (515, 516 and the 525/530 tests). The old second `IF` is now at 516 in the same position. No added work in the idle iteration, so responsiveness is as before.

## C4 — shared wait-for-key

```
815  GOSUB1022:HCOLORTC,14:GOSUB60:HPUT(8,48)-(26,55),3,PSET:GOTO125
1021 T1$="File operation error":T2$="ERR"+STR$(EC)+" line"+STR$(EL):T3$="Press a key":GOSUB10:K$=INKEY$:GOSUB1022:S=0:GOTO790
1022 IFINKEY$=""ANDBUTTON(B)=0ANDBUTTON(B+1)=0THEN1022ELSERETURN
```

- **Same input handling:** the test is character for character the old one, so a key is consumed by the test itself and either mouse button ends the wait. The continuations (`HCOLORTC,14…GOTO125` and `S=0:GOTO790`) run in the same order. Nothing else referenced 1022.
- **Error-handler context:** 1021 already called `GOSUB10` (with `GOSUB15`/`18`) before this change. The new `GOSUB1022` is balanced by its `RETURN` and contains no `FOR` loop, so it cannot purge a stack frame the way a `FOR N` nested in a `GOSUB` could. `EC`, `EL`, `ERNO` and `ERLIN` are untouched by it.
- **Timing:** the poll loop is the same one-line self loop; the only addition is one `GOSUB` and one `RETURN` per use.

## Verification (unthrottled VCC; MEMLOCAL run first as baseline, same sequence on both builds)

| Check | Result |
| --- | --- |
| **Vertical menu, keyboard** ([scenario-memshare.ps1](harness/scenario-memshare.ps1) part `menu`): three file types (an executable `.BAS`, a `.PM3`, a `.TXT`), entry row, 12 Down presses, 12 Up presses, 3 more Down, closed with F2. Selected row logged after every key. | Row trajectories identical on both builds: entry rows 1, 3, 3 (a disabled Execute is skipped on entry); down 3,4,6,7,9,1,3,… and up 9,7,6,4,3,1,9,… (blank rows 2, 5, 8 and disabled rows skipped; wraps both ways). |
| **Vertical menu, pointer** (joystick/mouse, ten moves down and up in 15-pixel bands) | Identical trajectory on both builds: 9,3,4,4,4,3,9,7,6,4. |
| Frames of all menu steps | **96 frames compared, 96 pixel-identical** ([logs/frame-compare-menu.log](logs/frame-compare-menu.log)). |
| **File-operation error popup** (controlled: a `.PM3` file containing text, View from the menu, so `LOADM` fails at line 672 and the handler runs line 1021; part `error`) | On both builds the popup appears, the wait sits at line 1022 with no input, a key dismisses it and the listing returns; second run dismissed by a mouse click, also returns. All checks PASS; 5 frames identical ([logs/frame-compare-error-marked.log](logs/frame-compare-error-marked.log)). |
| **Marked-file list popup, line 815** (two marked files, part `marked`) | Popup opens on both builds, waits (line 815 before, shared line 1022 now), dismissed once by Enter and once by a mouse click, listing restored. All checks PASS; 5 frames identical. |
| `y10` (HCLS operands, marked-list popup, HELP return, Clear, drive change) | 9 of 9 PASS ([logs/y10.log](logs/y10.log)) |
| Clean-exit `?MEM`, cold launch, build marker `FOG-261215.3` on screen | **885 bytes** ([logs/memory-vcc.log](logs/memory-vcc.log)), against MEMLOCAL's 823: **+62**, equal to the program saving (no new variable). `MeasureExit.ps1` still asserts the old YELMARK marker and reports its own assertion failure after capturing the screen; the harness is unchanged. |

Harness notes: the pointer cannot be located with `AimAt` while a menu or popup is waiting (the main loop that updates the pointer position is not running), so those steps use the raw calibration directly. The marked-popup check accepts line 815 or 1022 because the wait moved by design.

Not run: `y1` and `y2` (marking and page highlighting, not touched by these changes), SETUP and INFO round trips (not touched), the horizontal menus (unchanged), simultaneous conflicting key-plus-pointer input (cannot be timed reliably in VCC; protected by test order, see C1), timing on hardware, and any hardware test. The expected hardware `?MEM` is 62 above the matching MEMLOCAL reading (for example 830 → about 892 after the same light use); that is a prediction, not a measurement.

## Physical test checklist

1. Boot; the BASIC marker after exit reads `FOG-261215.3`.
2. Open the file menu on a `.BAS`/`.BIN` (all rows live), a text file (Execute disabled) and a picture. Walk Up and Down past both ends: the highlight wraps, skips the blank and disabled rows, clicks once per move. Try the arrow keys and the mouse/joystick, and both together.
3. With files marked: the menu (Clear in the bottom row, Rename disabled) walks and wraps the same way.
4. Release and re-open the menu repeatedly: the highlight starts on the first usable row.
5. Marked-file list popup: dismiss by key and by mouse button.
6. Provoke a file-operation error if practical (View a non-picture file named `.PM3`): "File operation error" waits for a key or click, then returns to the listing.
7. Rename, Copy, Info, Help, SETUP round trip behave as before.
8. Clean exit with Q and with X, light use and after marking 24 files; record `?MEM`.
