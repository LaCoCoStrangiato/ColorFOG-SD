# DUPSEL — Rejected mark leaves the selection intact (FOG-261214.4)

Unpromoted, unpushed. **Physically accepted by Robert on 2026-12-15** (see "Physical acceptance"). Codex's independent review is complete with no source blockers. Baseline: YELMARK (`5055ef5`, accepted in `415029f`), preserved unchanged.

## Physical acceptance (2026-12-15)

Robert accepts DUPSEL.DSK, FOG-261214.4, executable commit `34c5e7d`. Six passes, zero failures.

| # | Check | Result |
| --- | --- | --- |
| 1 | Duplicate mouse-mark rejection, sound, bevel and highlighting | PASS |
| 2 | Enter following duplicate rejection | PASS |
| 3 | Space following duplicate rejection | PASS |
| 4 | Actual 24 marks across pages and rejection of the 25th mouse mark | PASS |
| 5 | Ordinary click clears marks and restores colors and bevel | PASS |
| 6 | Clean exit with correct build marker | PASS |

Hardware `?MEM`: **490 bytes** after marking 23 files and exiting with Q.

Robert observes that exiting with X appears to leave slightly more free memory. This is an unquantified observation, not an established difference; no investigation is requested.

Robert's remarks, verbatim: "no notes... it's not too easy to accidentally clear your hard-clicked list. I like it."

The 24-mark and 25th-mouse-rejection scenarios, which the VCC check below did not run, are covered by this physical test (check 4).

**Resolution.** The inherited selection/bevel mismatch recorded in [YELMARK/KNOWN-ISSUE.md](../YELMARK/KNOWN-ISSUE.md) is resolved by this candidate. The YELMARK verification record and known-issue text remain as written; they describe the accepted YELMARK build.

## Build and reproduction

- Resident FOG **17,992 bytes (+4 against YELMARK)**. Only `SRC512/FOG.BAZ` lines 2, 30 and 34 changed ([dupsel.patch](dupsel.patch)). Companion Utilities disk byte-identical to YELMARK's (`CFUTILS.DSK` SHA-256 starts `d8de9d8c`).
- `DUPSEL.DSK` SHA-256 `07eeada70a56c347a4363b7a4ec213a8ee1cb762fe27d673f9490fb77dcf3411`. Two builds were identical (only the scratch output path inside `BUILD.json` differs).
- Build: `node SRC512/build.cjs --candidate DUPSEL VCCTEST/POLISH <empty output directory>`.

## Investigation

Origin: the mismatch was found during YELMARK review and is inherited (same control flow in CLEARSEL); see [YELMARK/KNOWN-ISSUE.md](../YELMARK/KNOWN-ISSUE.md). Robert reproduced it on YELMARK: Ctrl+click on an already-marked, unselected file gives the double-no sound, the file stays yellow, the bevel stays on the last valid selection, then Enter clears the marks (bevel unchanged) while Space still opens the menu.

Trace of a Ctrl+click on a different, already-marked file (CLEARSEL/YELMARK source):

1. Click handler 295 sets `CO,RO` from the pointer; 298 computes `N` (clicked ordinal) and calls `GOSUB30`.
2. Line 30 erased the old bevel (`GOSUB8`) and then **assigned `F=N` before the marking restrictions were tested**.
3. Line 32 found the duplicate and returned through `PLAYP0$+P0$:RETURN`, so line 36 (`BX,BY` from `CO,RO`) never ran.
4. 298 continued to 125/126: file information follows `F` (the rejected file) while `GOSUB27` redraws the bevel from the unchanged `BX,BY` (the old file).
5. Enter (line 180) recomputes `CO,RO` from the bevel and calls 298 with `N` = the old selection, but `F` is the rejected file, so `N<>F`; the plain-click branch ran and cleared the marks. Space went to 500 on `F`, which is why it appeared normal.

**Shared paths.** Every rejection at line 30 shares the defect when it comes from a mouse click on another file: the 25th-mark limit (`FS=24`), a `?` name, FF/status flags and `FA(...,2)>128`. The same early-`F` assignment also affected the `SE` return at line 34. `SE` is set by the staging validation in line 84 (the file's drive number is above 3, so it cannot be staged); it is a validation rejection, **not** a disk write failure. Actual `OPEN`, `PUT` or `CLOSE` errors in the FSET write keep the inherited fatal-handler behavior and are not changed by this candidate. The keyboard path (Ctrl+Enter) never showed it because the keyboard moves `F` and the bevel together.

## Correction

Reorder only; no new variable, state or redraw:

- Line 30: removed the leading `F=N:`; the plain-click branch now begins `ELSEF=N:IFFS>0THEN…` (same order as before, `F` set before any page rebuild clobbers `N`).
- Line 34: `…PLAYP0$:RETURNELSEF=N:LPOKE…` assigns `F` only once the mark is accepted, after the `SE` check and before line 36 sets `BX,BY`.

A rejected mark now returns with `F`, `BX`, `BY`, `OF` and the marks untouched, and the existing rejection sound is unchanged. Accepted marks, highlighting (`FA(R,0)=4`), FSET writes and plain-click behaviour use the same instructions in the same order. Stale `CO,RO` after a rejection are harmless: the pointer path (295) and the Enter path (180) always recompute them, and 173 recomputes them from `F` for keyboard moves.

## Focused VCC verification

One run, unthrottled, of the existing `yd2` step from the YELMARK harness (mark files 1, 2, 3, mark file 5, Ctrl+click file 3 again, Enter), HOME = the 6-file directory. Output in [logs/duplicate-click-dupsel.log](logs/duplicate-click-dupsel.log); the YELMARK control is [YELMARK/logs/duplicate-mark.log](../YELMARK/logs/duplicate-mark.log).

| State | YELMARK (control) | DUPSEL |
| --- | --- | --- |
| before duplicate click | `F=5 BX=110 BY=78 FS=4` | `F=5 BX=110 BY=78 FS=4` |
| after duplicate click | `F=3`, bevel at 110/78 (mismatch) | **`F=5`**, bevel at 110/78, `FS=4`, "4 files selected" |
| after Enter | `FS=0`, marks cleared | menu opened (line 530), **`FS=4`** kept |

Not run, by design (minor correction, no extended batches): the 25th-mark and other rejection variants by mouse (same line-30 path by trace), the sound, drive, page and Clear scenarios. Highlighting and FSET code are unchanged. No timing, memory or hardware measurements were made. Clean-exit `?MEM` for 17,992 resident is not measured.

## Physical test checklist

1. Mark files 1, 2, 3 and 5 (Ctrl+click). Ctrl+click file 3 again: double-no sound, file 3 stays yellow, bevel stays on file 5, file information shows file 5.
2. Press Enter: the menu opens for file 5 with all four marks kept; Space does the same.
3. Cancel the menu; Ctrl+click an unmarked file: it is marked and selected as before.
4. With 24 marks, Ctrl+click an unmarked file with the mouse: rejected, bevel and information unchanged.
5. Ordinary click on another file still clears the marks and moves the selection; Clear, page changes and drive change behave as in YELMARK.
6. Clean exit and `?MEM`.
