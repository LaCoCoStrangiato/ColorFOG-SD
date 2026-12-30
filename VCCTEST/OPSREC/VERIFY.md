# OPSREC verification

Revision 3 (`FOGOPS-261223.3`) corrects the spelling of the Move progress title (`Moveing`): line 116 is now `T1$=LEFT$(AC$,LEN(AC$)+(OP=2))+"ing "+&`, which gives Copying, Moving. Revision 3 was checked in VCC only (`dupmoveskip`, throttled, `logs/vcc-results-rev3.txt`: all checks and disk checks pass, completion popup unchanged); the title itself was not sampled on screen. Revision 2 (`FOGOPS-261223.2`). Physical testing of revision 1 (`261223.1`) passed for duplicate Skip, disk-full recovery, source-file preservation, return context and normal operations, but active-batch cancellation (the Cancel button and its C/Enter/click polling during a batch) did not work on hardware: the batch simply continued. Revision 2 removes it instead of trying to make it asynchronous; see "Revision 2" below.

Candidate pair `OPSREC.DSK` (HOME) and `CFUTILS.DSK` (Utilities), against OS9REC (`ca08949`). Changed: `SRC512/FOGOPS.BAZ` only (patch `logs/OPSREC-FOGOPS.BAZ.patch`, generator `tools/apply-edits.cjs`). Resident `FOG.BAZ` is byte-identical to OS9REC's (FOG-261222.1, 17,836 bytes); SETUP, THEME, UTIL.BAS, the Loader, native code and `CFUTILS.DSK` are unchanged.

| | |
| --- | --- |
| OPSREC.DSK SHA-256 | `d513045221ae7eff0d07b6770d7627be588354728206da7e5cca638aa2f37f59` (two builds identical; tested disk = final disk) |
| CFUTILS.DSK SHA-256 | `c8b5b1460f47f7a0d8963c9a4a7019411d2b3f4233fe23ffec63968c9ed5df58` (unchanged) |
| Markers | `FOGOPS-261223.3` (was `261213.2`; `261223.1` and `261223.2` were earlier revisions, both physically tested); unchanged `FOG-261222.1`, `UTIL-261222.2`, `THEME-261220.16`, `SETUP-261220.10` |
| FOGOPS.BAZ | 8,482 bytes (OS9REC 8,248, +234; revision 1 was 8,588, revision 2 8,463), still 4 granules |
| Resident FOG | 17,836 bytes, unchanged |
| HOME / CFUTILS | 11 free granules / 44 free granules, unchanged |

## Revision 2: no active-batch cancellation, completion popup
- **Removed:** the progress popup's Cancel button and its polling: `GOSUB700` at 124 and 212, the routine 700-704, and the `CA` flag (112, 204). The progress text is `Please wait...` (116, 208) in the same popup.
- **Completion:** every batch (Copy, Move and Kill) ends with the same popup reporting `Copy complete`, `Move complete` or `Kill complete` and `N of M file(s)` (skipped files are not counted, `SK` is incremented at 841), with one `OK` button through the existing menu routine 750 (Enter, space, a click or a right click). Line 126 is `IFN<CT THEN113`; 127 is the completion popup and also ends the Kill loop (`214 NEXTN:GOTO127`); `AC$="Kill"` is set at 200.
- **Kept:** Skip and Cancel in the duplicate dialog (841), the disk-full stop (843/845), the error routing at 850, the selection rules and the source-context restoration through 800-803. Cancel at the duplicate dialog and the disk-full stop still set ST=1.
- **Cost:** FOGOPS 8,463 bytes (revision 1 8,588, -125); resident FOG unchanged.

## Findings that shaped the design
1. **COPY checks before it writes.** Disk BASIC's COPY looks for an existing destination file (`AE`, error 33) and for enough free granules (`DF`, error 28) before the first PUT, after reading the first chunk of the source. Neither case leaves a partial destination file or an open COPY file (verified: no file on the destination in the disk-full runs).
2. **COPY begins with CLOSE ALL.** FSET.SWP (`#1`) is closed by every COPY, which is why line 120 ends with `GOSUB29`. The error handlers therefore reopen it (`GOSUB29`) before using `#1`. The batch position is the BASIC variable `N`, not anything read back from FSET.SWP, and record `N+1` is read again from the reopened file (VCC: the files after the skipped one are processed correctly).
3. **ON ERR GOTO resets the stack.** The Super Extended BASIC error trap executes `LDS FRETOP` and re-enters the main loop, so every FOR/NEXT and GOSUB frame is lost when the handler runs; ON ERR itself stays armed. The batch loop is therefore an explicit counter (lines 113 and 126), not FOR/NEXT. The handler's own GOSUB/RETURN pairs are unaffected.

## Changes (FOGOPS.BAZ)
- **113 (new), 114, 126:** `N=N+1`, `GET#1,N+1…`, `IFN<CT THEN113ELSEST=0:GOTO800` replace `FORN=1TOCT … NEXTN`.
- **850:** `IFL=120ANDE=33THEN841ELSEIFL=120ANDE=28THEN843ELSE…` ahead of the unchanged tests. The raw `ERNO in ERLIN::` marker and `POKE&HADEB,189` stay first. Every other error keeps the existing dialog and return.
- **841 (duplicate destination):** `GOSUB29`, motor off, popup `File already exists` / file name, the existing menu routine 750 with ` Skip ` and `Cancel`, Cancel preselected (`S=2`, keys S and C, Enter/space take the highlighted button, Esc or right click cancel). Skip restores `POKE&HADEB,57` and goes to 126, so the Move `KILL` at 122 is never reached and the source stays. Anything else sets ST=1 and goes to 800 (cancel).
- **843 and 845 (full destination):** `GOSUB29`, popup `Destination disk full` / `Stopped at NAME` / `Press a key`, then a key or click sets ST=1 and goes to 800. Nothing is deleted.
- **Return (existing 800-803, unchanged):** the tag-75 packet restores the source drive, button and selection. Copy keeps its marks on Cancel or disk full (ST=1) and clears them when the batch completes, including after Skips; Move always clears marks and refreshes the source directory.

## VCC (unthrottled; SD source image in slot 0, HOME in slot 1; `harness/`)
Revision 1 results are in `logs/vcc-results-rev1.txt`. Revision 2 (`logs/vcc-results-rev2.txt`) re-ran `dupskip`, `dup2`, `dupmoveskip`, `dupcancel`, `fullmove`, `killbatch` and the inherited `copy` part: all failures 0, disk checks 0. The harness now presses Enter at the completion popup and checks its text (`Copy complete` / `2 of 3 files` after one skip, `Move complete` / `2 of 3 files`, `Copy complete` / `2 of 4 files`, `Kill complete` / `3 of 3 files`; screenshot `logs/ops-complete-popup.png`). A throttled run of `dupskip` saw `T3$="Please wait..."` while the batch ran. `dupmovecancel` and `fullcopy` were not re-run in revision 2 (their paths are unchanged apart from the shared loop edits tested above).
Revision 1 table:

| Part | Result |
| --- | --- |
| `dupskip` | Copy 1,2,3 with FILE02 already at the destination: dialog `File already exists` / `FILE02.TXT` (E=33), Skip; FILE01 and FILE03 copied, FILE02 untouched; marks cleared; source drive, button, selection and list unchanged |
| `dup2` | Copy of four files with two duplicates (FILE02, FILE03), Skip twice: FILE01 and FILE04 copied; the counter loop and the handler survive repeated errors |
| `dupmoveskip` | Move 1,2,3 with FILE02 at the destination, Skip: FILE01 and FILE03 moved (gone from the source), **FILE02 still on the source** (the KILL is not reached); marks cleared; refreshed source lists FILE02 |
| `dupcancel` | Copy, Enter on the default Cancel: FILE01 copied, FILE03 never copied, **marks kept (FS=3)**, source context unchanged |
| `dupmovecancel` | Move, Cancel: FILE01 moved, FILE02 and FILE03 stay on the source, marks cleared, source refreshed |
| `fullmove` | HOME with one free granule, Move 1,2,3 (mark order 2,3,1): FILE02 moved, dialog `Destination disk full` / `Stopped at FILE03.TXT` (E=28, line 120); FILE03 and FILE01 stay on the source, no file on the destination; marks cleared, source refreshed |
| `fullcopy` | The same as Copy: FILE02 copied, dialog as above, **marks kept (FS=3)**, source context unchanged, nothing partial on the destination |
| `killbatch` | Regression: a Kill batch (untouched loop) still completes, source refreshed, marks cleared |
| `copy` (OPSERR2 part) | Regression: two single Copies (both pages) and a batch Copy return to the unchanged source context, content verified on the disk |

The inherited `kill` part asserts that killed entries stay listed as `?NAME`; with the current mounted-directory refresh they are dropped (FC falls by the number killed). OS9REC (`ca08949`) gives the identical result in the same run, so that assertion is stale and not a regression; `killbatch` above checks the actual behaviour.

## Not exercised
- Physical media: a real nearly-full floppy, an SD image full of files, and SDC-DOS on hardware.
- Duplicate or full-disk errors in the font, collection (group view) and SETUP routes of FOGOPS, and errors raised outside line 120 (write-protect, I/O): unchanged, they keep the generic dialog and the HOME listing return (ROADMAP item 15).
- The disk-full error raised later than COPY's pre-check (for example a full directory); it takes the same line 120 / error 28 path but was not separately provoked.

## Physical acceptance checklist (revision 2)
1. Boot `OPSREC.DSK`; marker `FOGOPS-261223.2` (visible in the program size/listing, FOG marker unchanged `FOG-261222.1`).
2. Copy and Move of one file and of a marked batch: the popup reads `Copying n/m` or `Moving n/m` with `Please wait...` and no Cancel button; at the end the same popup reads `Copy complete` (or `Move complete`) with `N of M file(s)` and an OK button; OK returns to the source context (marks cleared after a completed Copy; Move refreshed).
3. Kill of a marked batch: `Killing n/m`, `Please wait...`, then `Kill complete` and OK.
4. Duplicate destination: Skip and Cancel still work as before (Cancel is the default); after Skip the completion count excludes the skipped file.
5. Disk full: `Destination disk full` / `Stopped at NAME` as before.

## Physical acceptance

Robert physically accepted OPSREC on `FOGOPS-261223.2` (6 of 6 PASS): build marker confirmed; batch Copy progress and removal of Cancel; Copy completion count and OK; duplicate Skip with the correct completion count; batch Move completion and directory refresh; batch Kill completion and directory refresh. Revision 1 (`FOGOPS-261223.1`) had already passed duplicate Skip, disk-full recovery, source-file preservation, return context and normal operations on hardware. One cosmetic defect was reported (`Moveing` for `Moving`); it is corrected in `FOGOPS-261223.3` (OPSREC.DSK SHA-256 `d513045221ae7eff0d07b6770d7627be588354728206da7e5cca638aa2f37f59`, CFUTILS.DSK `c8b5b1460f47f7a0d8963c9a4a7019411d2b3f4233fe23ffec63968c9ed5df58`), which Robert accepted without further hardware testing. Not exercised: duplicate and full-disk errors in the font, collection and SETUP routes.
