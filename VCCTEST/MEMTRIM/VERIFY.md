# MEMTRIM — resident streamlining increment 2 (FOG-261220.3)

**Status: hardware-accepted by Robert and independently reviewed by Codex (see [Physical acceptance](#physical-acceptance)). Unpromoted, unpushed.** Baseline: hardware-accepted CFSDX, commit `2230199` (FOG-261220.2). Only `SRC512/FOG.BAZ` changed (memtrim.patch (retained privately)); no native, FOGOPS, SETUP or Loader change.

## Candidate

| Item | Value |
| --- | --- |
| `VCCTEST/MEMTRIM/MEMTRIM.DSK` | SHA-256 `eb08c5aabb74902dc46753ff2769cecc3766aba3c3db754cf650b3b14df42bfa` (two builds identical) |
| `VCCTEST/MEMTRIM/CFUTILS.DSK` | `d8de9d8c…1092`, byte-identical to CFSDX |
| Build marker | `FOG-261220.3` (FOG.BAZ line 1) |
| Resident FOG | **17,664** (CFSDX 17,778, **−114**); `FOG.BAZ` file 17,667 |
| Other payloads | the other 25 files on the HOME disk are byte-identical to CFSDX (Loader, SETUP, FOGOPS, THEME, GROUP, INFO, HELP, `CFSDX.BIN`, SDCGUI, data); free space unchanged (6 granules) |
| Build | `node SRC512/build.cjs --candidate MEMTRIM VCCTEST/POLISH <empty dir>`; BUILD.json (retained privately) |

## Savings by proposal (tools/measure-savings.cjs (retained privately), tools/items.cjs (retained privately), logs/savings.log (retained privately))

Each proposal was tokenized alone with `decb` against the CFSDX source, then all accepted ones together (scratch base 17,775, 3 below the built figure for the same source-tail reason as in MEMLEAN; the deltas are what matter). The accepted items touch separate statements, so the sum equals the combined measurement.

| # | Proposal | Lines | Alone | Decision |
| --- | --- | --- | ---: | --- |
| 1 | Share the blank-directory init | 77 (new), 78, 1016 | **−26** | **Accepted** |
| 2 | Menu captions by DATA/READ | 3, 504, 505 | **−44** | **Accepted** (placement and quoting below) |
| 3 | Selected-count text | 310 | **−11** | **Accepted** |
| 4 | Menu quantization without the final multiplication | 505, 515, 750, 760 | **−12** | **Accepted** |
| 5 | Shared `POKEGL` sequence | 876, 1156, 1157, 1200 | −11 | Rejected |
| 6 | Shared startup module-load string | 7 (+ tail line) | −8 | Rejected |
| 7 | Eliminate `SE` | 34, 84, 86, 600, 601, 871 | **−21** | **Accepted** |
| | **Combined (accepted)** | | **−114** | sum of items = combined |

**Scalar storage.** `SE` no longer exists: 7 more bytes after the first marking or file operation (it was created at first use, like `NV` and `OL$` in MEMLEAN). Measured in VCC: same workload, clean-exit free memory **723 → 844 = +121** (114 program + 7 scalar).

### Accepted changes (the code)

1. **Blank-directory init (77/78/1016).** New line 77 holds the shared tail `FA(1,1)=6:FA(1,2)=6:FORN=2TO24:F$(N)=" ":NEXT:RETURN`. Line 78 (OS-9 media, called from lines 70 and 1167) becomes `FC=1:F$(1)="   *DOS*":FA(1,0)=2:GOTO77`, so its `RETURN` still returns to the caller. Line 1016 (no disk) calls `GOSUB77` after `F$(1)="no disk"`; its `IFPEEK(230)=2` I/O-error colour and text are untouched and `FA(1,0)` is still not assigned there, as before. The unrolled drawing is not involved (this is initialisation only). Line 77 had no other reference.
2. **Menu captions (3, 504, 505).** Line 504 is `RESTORE:FORN=1TO9:READM$(N):NEXT` (RESTORE immediately before the READ loop, as Robert recommended), line 505 continues with `GOSUB550`, which still overwrites `M$(1)` and `M$(9)` afterwards. The nine captions are one `DATA` statement appended to **line 3**: `…THEN9:DATA Execute," ",Copy   ,Move   ," ",Rename ,Kill   ," ","Info   "`. Reasons for the placement: a first `READ` after `RESTORE` scans the program text from its first line for the `DATA` token, and line 3 is the second line of the program, so the scan is a few dozen bytes. At line 506 the same scan would cross almost all of lines 3-505 on every menu open (an estimated few hundred milliseconds, so this is the responsiveness risk of the DATA approach). The statement is never executed: line 3 either branches (`THEN9`) or `IF` skips the rest of the line. The two space-only captions are quoted (an unquoted blank is read as empty) and so is the last (trailing blanks at a line end are fragile in an editor); the others are unquoted, which relies on trailing blanks being kept, and the menu frames below confirm that. **No other `DATA`, `READ` or `RESTORE` exists in resident FOG** (searched; the other modules are separate programs). The variants measured: DATA on its own line 506 all quoted −31, unquoted −42, line 3 as built −44.
3. **Selected-count text (310).** `T$=STR$(FS)+" file"+MID$("s selected",1-(FS=1))` gives `" 1 file selected"` for one and `" N files selected"` otherwise (`LEFT$` form measured −9). Line 311 and the `HPRINT` padding are unchanged.
4. **Menu quantization (505, 515, 750, 760).** The final `*15` and `*16` are removed: `TY`, `JY`, `TX` and `JX` now hold the bin index, and they are only compared with one another in the same menu loop (`JY<TY`, `JY>TY`, `JX<TX`, `JX>TX`, `TY=JY`, `TX=JX`). `TX` and `TY` are also scratch for the button grid (194, 225, 228) and `JX`/`JY` for the pointer (135-138): each is assigned before use on every path (the menus assign them at 505, 515, 750 and 760; 194 reassigns `TX`/`TY` before 225 and 228 on every key and mouse route), so the changed scale cannot leak. The bin boundaries are exactly the old ones (`INT(…/15)` is unchanged).
5. **`SE` (34, 84, 86, 600, 601, 871).** `GOSUB83` now reports failure in `D`: it is the existing drive value (set at line 83, never changed on the success path; 84 already tests `D>3`, which was the only way `SE=1` was set besides line 86). The `D>3` failure keeps `D>3`; the swap-file source mismatch at 86 sets `D=4` before `DRIVEDR:RETURN`. Callers test `IFD>3` where they tested `IFSE`, and the `SE=0` resets are gone. No caller reads `D` after the call: line 34 returns to line 30 and then to the redraw at 125 (which uses `DR`, not `D`), and 600 and 871 go to 601/602 or 876. The success path already left `D` as the drive scratch, so only the unreachable-in-VCC mismatch path now leaves `D=4` instead of the drive. Line 601 is reached from 600 (fall through) and from 871 (`THEN601`) with `D` still set. The swap file (`FDRV`/`FSET`-style record at 86-89) and the `FS` count handling are untouched, so the operation state is unchanged.

### Rejected

- **#5 `POKEGL`:** −11 with the offset carried in `M` (the `+M`, `+3+OP`, `+1+8*FF`, `+2` expressions become `M=…:GOSUB1199`). The saving is small, the shared scratch would be `M` (the menu count and operation selector used by the surrounding menu and operation code), and it touches the module hand-off path. Not meaningful enough for the risk.
- **#6 shared module-load string:** −8 on the startup dispatch (line 7) only; it needs a new tail line plus three `GOTO`s, and the other `LOAD` sites already pass through line 900 (`HBUFF0:PRINTT$:LOADT$,R`) or differ in HBUFF and display behaviour, so no further sharing is possible without changing what is shown or when HBUFF0 runs.
- **Variant of #4:** `INT(JOYSTK(J+1)/5)` for `INT(FNY(JOYSTK(J+1))/15)` measures another −10 and is mathematically the same quotient, but it was not verified on the target's floating-point division for all 64 values, so it is left as a follow-up for separate approval.

## VCC (unthrottled, fixture-local ini; baseline CFSDX and MEMTRIM in parallel; about 30 minutes of emulator time across the runs, at the stopping point rather than the 15-20 minute target)

harness/scenario.ps1 (retained privately) modes `O`, `T` and `F`. Each step prints the program state, selection, button labels, the menu-region hash and the whole-frame hash; the traces are diffed (logs (retained privately): `bO`/`mO`, `bT`/`mT`, `bF`/`mF`, all `SUMMARY failures=0`).

| Check | Result |
| --- | --- |
| **#1** OS-9 media in slot 0 (line 78 path: `FC=1`, `*DOS*` entry), no-disk drive 2 (line 1016 path), HOME again, repeated | states and frames **identical** on both builds at all 7 steps |
| **#2/#4** file menu: open, Down, Down, Up, Down (rows 3-4 skip the disabled items), pointer at seven vertical positions, cancel | all 12 states, menu-region hashes and frames identical (menu text, padding and highlight match the assignment version, so the unquoted trailing blanks are kept) |
| **#4** horizontal assignment menu: open by Ctrl+click, five pointer positions, Right, Right, Left, cancel | selection and region hash identical at every step (S=4,1,2,3,2 then 3,4,3) |
| **#3** marks: Ctrl+Enter once, twice, three times | FS 1/2/3 and frames identical; the singular and plural rows are in the traces (`rows mark-1`, `rows mark-2`) |
| **#7** marking in slot 0 after a drive switch; single-file Move from the file menu through line 600 | states identical; the Move path reached FOGOPS (8,248 bytes) on both builds |
| Clean-exit free memory, OS-9 and no-disk workload | CFSDX 737, MEMTRIM 851 (**+114**) |
| Clean-exit free memory, menu, marks and dialog workload | CFSDX 723, MEMTRIM 844 (**+121** = 114 program + 7 for `SE`) |

Two notes for the reviewer. (1) In the first run of mode `O` the candidate's frame hash at the first OS-9 step differed from the baseline's (state identical); the assertion also failed because of my wrong expectation for the names array. The corrected run repeated the same steps and every frame matched on both builds; the earlier hash was not reproduced and is not explained beyond a transient redraw sample. (2) My first draft of the mismatch check assumed marks survive a drive switch; they do not (`FS` returns to 0 and marking in slot 0 starts at 1), so the swap-file source-mismatch rejection at line 86 (`D=4`) **was not exercised**. It is shared in form with the `D>3` rejection that is tested only by code reading, and the VCC runs cover the success paths of callers 34 and 600 only (871 and the failure branch at 601 are not exercised).

## Runtime

Not timed in VCC. By inspection: the `READ` of nine captions replaces nine assignments (a few milliseconds per menu open at most; the line 3 placement keeps the `DATA` search short); the menu polling loops lose two multiplications per poll (slightly faster); everything else is neutral. No new allocation: string captions in `DATA` are not copied (the exit-memory deltas above are exactly the program and scalar savings).

## Not run

Line 871 (BIN Ctrl+Enter), the 601 failure branch, the swap-file drive-mismatch rejection, the OS-9 call from line 1167, and hardware-only items (timing, sound). `CLEAR3000`, HPRINT padding, the unrolled directory drawing, HBUFF, themes and all other modules are unchanged.

## Physical acceptance

**Accepted by Robert on 2026-12-20: 11 checks passed, with one inherited limitation.** Candidate `VCCTEST/MEMTRIM/MEMTRIM.DSK`, marker `FOG-261220.3`, resident BASIC 17,664 (114 below CFSDX). Independent Codex review: no source blockers.

- **Clean-exit `?MEM`:** 916 for the first exit and 832 for the final exit. The CFSDX physical session ended at 760. These are different workloads, not a controlled comparison.
- **Inherited limitation (OS-9 presentation):** Robert used the same disk images under CFSDX and MEMTRIM and saw identical behaviour. Both incorrectly interpret certain OS-9 disk contents as DECB directory entries. This is existing behaviour, not a MEMTRIM regression, and is recorded in the roadmap under the OS-9 recognition item (identification, disk name display, no DECB file operations on recognized OS-9 disks, and the established OS-9 boot policy retained).
- **Not included:** the additional 10-byte joystick simplification (`INT(JOYSTK(J+1)/5)`) measured in this record was deliberately left out of the accepted candidate.

## Physical test checklist (as issued)

1. Boot; confirm the marker `FOG-261220.3` after exit and that `CFSDX.BIN` loads as before.
2. Open the file menu on a file: captions `Execute`, `Copy`, `Move`, `Rename`, `Kill`, `Info` look and align as before; with files marked the bottom item reads `Clear` and `Group`. Move with keys and mouse; open and cancel it several times (no delay or leftover text).
3. Mark one file, then two or more: the status text reads `1 file selected` and `N files selected` (the same padding as before); Clear.
4. Ctrl+click a drive button: the assignment menu moves with keys and mouse as before; choose a drive and None.
5. A drive with no disk and an OS-9 disk if you have one: the `no disk` / `*DOS*` listings look as before.
6. Single-file Copy, Move and Kill still ask for the destination and work; Info returns to the same file.
7. Clean exit `?MEM`: expect +114 against CFSDX for the same workload (+121 if files were marked or operated on).
