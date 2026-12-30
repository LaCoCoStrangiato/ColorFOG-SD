# YELMARK — Yellow marked filenames (FOG-261214.3)

Unpromoted, unpushed. **Physically accepted by Robert on 2026-12-15** (see "Physical acceptance"). Codex's independent review is complete with no remaining source blockers. The previous hardware-accepted baseline is CLEARSEL (`6d0923f`, acceptance record `78984a8`). Codex's review blocker (the highlighting subroutine at line 43 interrupted the line 42 to 45 HCLS restoration) was verified and corrected by relocating the subroutine to line 41; see "Source finding and correction".

## Physical acceptance (2026-12-15)

Robert accepts YELMARK.DSK, FOG-261214.3, commit `5055ef5`. Eight passes, zero failures, two not tested.

| # | Check | Result |
| --- | --- | --- |
| 1 | Ctrl+click and Ctrl+Enter highlighting | PASS |
| 2 | Highlight persistence across directory pages | PASS |
| 3 | Marked-list popup round trip | PASS |
| 4 | HELP round trip with marks active | PASS |
| 5 | Cancelled Copy | NOT TESTED |
| 6 | Clear from a later page, preserving selection and bevel | PASS |
| 7 | Ordinary click clears highlighting | PASS |
| 8 | Drive change clears highlighting | PASS |
| 9 | 24 marks and rejection of the 25th | NOT TESTED |
| 10 | Clean exit after substantial marked-list browsing | PASS |

Hardware `?MEM`: **564 bytes** (VCC clean-exit reading was 550).

Robert's observations, verbatim: "Beautiful and smooth! I LOVE the highlighting! Worth the hundred odd bytes!"

Physical responsiveness was satisfactory. No further highlighting performance optimization is requested. The measured overhead and its extrapolation below remain in the engineering record unchanged.

**Evidence tiers.** (1) Original-build VCC: the full functional and timing batches below, gathered on the first build (subroutine at line 43). (2) Corrected-build VCC: the focused HCLS/highlight route check and the clean-exit memory reading, on the line-41 build. (3) Physical acceptance: the table above, on the corrected build. The tiers are not interchangeable; checks 5 and 9 have VCC evidence only (original build, `y5c` and `y3`).

**HCLS coverage, corrected.** The corrected-build check sampled `$E6E2/$E6E7` at six points (drive listing, marking, marked-list popup, popup close, HELP return, menu Clear). It did not exercise every `GOSUB42` caller; the picture return (line 307) and module returns other than HELP were not sampled. The reasoning for the rest is structural: line 41 ends in RETURN and follows the line 40 `GOTO45`, so lines 42 to 45 run in sequence for every caller.

**Marked colour.** Marked filenames deliberately use palette index 4 (yellow), the colour of .FOG files, because a marked selection can become a Group. Individual deselection stays deferred; the [inherited duplicate-mark mismatch](KNOWN-ISSUE.md) stays a separate known issue.

## Build and reproduction

From the repository root at this checkpoint, with the existing ToolShed `decb` on PATH, build to a fresh scratch directory.

```powershell
node SRC512/build.cjs --candidate YELMARK VCCTEST/POLISH .scratch/yelmark-rebuild
```

| Artifact | SHA-256 |
| --- | --- |
| `YELMARK.DSK` | `7e8487eca9662fbcb33b6218233a2d422d83f25f257c5ed38e80f3b60b2c9cb4` |
| `CFUTILS.DSK` | `d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092` |
| Embedded `FOG.BAZ` | `4d8bd598e9c58aec21808f1c79a5458b2198ec477daef9459c9495563fc18f74` |

The first YELMARK build (subroutine at line 43, `YELMARK.DSK` `73bf226e…`, embedded `FOG.BAZ` `85cdff84…`) was superseded by the corrected build above; the blocker evidence below was captured on it.

Both saved builds matched for both disk images. The disk inventory, file attributes and all payloads except `FOG.BAZ` match CLEARSEL. This includes FOGOPS, the native payloads and the companion Utilities disk. The `FF` tokenized file header declares 17,988 resident bytes (17,991 on disk including the header), up 116 from CLEARSEL's 17,872. The source changes exactly lines 2, 30, 34, 41, 82 and 1150 (`yelmark.patch`); resident size is unchanged by the relocation. `BUILD.json` reports the builder's pinned seed sizes. The comparison above uses the hardware-accepted CLEARSEL media.

## Implementation and source finding

- Line 34 sets the successfully marked filename's display color to 4 and reprints it. The existing mark bookkeeping and FSET write precede the repaint.
- Line 82 calls the overlay at line 41 after loading normal colors. The loop maps banked mark ordinals to page-relative rows using `OF`, affecting visible names and the unused display row at index zero for off-page marks. The work scales with the total mark count on each page rebuild.
- A plain click on another file at line 30 and the menu Clear at 1150 use the existing mark clear at 38 and repaint from the directory cache via 62. Menu Clear goes to 791 because 62 has already repainted the directory. The wide saved menu background restored by 790 would overwrite part of the repaint.
## Source finding and correction

- **Review blocker (Codex), verified.** CLEARSEL line 42 (`POKE&HE6E2,&H46:HCLS14`) ends without a jump and fell through to line 45, which restores the normal HCLS operands at `$E6E2/$E6E7`. The first YELMARK build inserted its subroutine as line 43, so `GOSUB42` returned from line 43 without executing 45. Callers include drive selection at 229, picture return at 307, the marked-list popup at 810 and module returns at 1162/1166.
- **Reproduced on the first build.** Reading the HCLS operands from RAM (physical `0x7E6E2`/`0x7E6E7`): after the marked-list popup (line 810 `GOSUB42`) `$E6E2` stayed `46` (normal `20`) through the popup close, the HELP return and the menu Clear ([hcls-blocker-build.log](logs/hcls-blocker-build.log)). The CLEARSEL control reads `20/A0` at every point, which validates the address mapping.
- **Correction.** The subroutine moved to line 41, which follows line 40 (ends `GOTO45`) and ends with `RETURN`, so lines 42 to 45 are contiguous again. Line 82 now reads `NEXT:ONSGN(FS)GOSUB41:GOTO68`. Size is unchanged (17,988). Original HCLS behavior is preserved.
- **Verified on the corrected build** ([hcls-fixed.log](logs/hcls-fixed.log), 8/8 PASS): `$E6E2/$E6E7` are `20/A0` after the drive listing, marking, the marked-list popup, closing it, the HELP return and the menu Clear; marking turns the two names yellow, the HELP return keeps FS=2 with both names yellow, and menu Clear gives FS=0 with no yellow. The final drive-change reading in that run was cut off by the harness time limit. The earlier full functional evidence below was gathered on the first build; only the subroutine's line number changed, so it was not repeated (focused re-verification as requested).
- See [Unravelled, memory map](../../docs/Color%20FOG%20Unravelled%20-%202026-12-13.txt) for the HCLS patch ownership.

The [inherited duplicate-mark selection/bevel mismatch](KNOWN-ISSUE.md) is tracked separately.

## Existing VCC functional evidence

| Evidence | Observed result |
| --- | --- |
| `y1`, `y1b` | Ctrl+click and Ctrl+Enter highlighted only the intended names, including a default-color file. Duplicate Ctrl+Enter kept one mark. Menu Clear with four marks and a plain click on a different file with two marks restored normal colors and removed the yellow. The sampled outside regions, bevel and pointer checks passed. |
| `y2` | Highlights followed the visible ordinals on overlapping pages in both directions. A mark added on the second page stayed out of the first page. All four page assertions passed before a later harness exit with no End-key result. |
| `y3` | Twenty-four real keyboard marks, all yellow on the first page. The 25th file remained unmarked after another attempt. Twelve prior marks were visible on page two. |
| `y4` | Switching drives cleared the marks. Returning to the original drive showed no carried-over highlight. |
| `y5h`, `y5c` | Returning from Help and cancelling Copy restored the two yellow names and the sampled bevel pixel count. |
| `y6` | With marks, the picture file menu offered Group. After Clear, View was available and the restored directory was pixel-identical to its pre-view listing. |
| `y7` | The VCC DSKCON parameter watch detected activity for a real mark and for Clear. It saw no changes on the two sampled page movements with three marks. This is consistent with the mounted-directory cache path for those movements. |

The existing functional output is preserved in [functional.log](logs/functional.log). It was gathered on the first build; the corrected build was verified by the focused HCLS and highlight route above.

## Existing VCC timing evidence

These are observed 1x VCC input-to-browse busy intervals, measured from the browse loop being left to its observed return. They include the full page redraw and harness sampling effects. One CLEARSEL zero-mark transition timed out and is excluded from its mean. The phase labelled `FS12` contained **11 actual YELMARK marks** and **12 actual CLEARSEL marks**.

| Marked count, CLEARSEL / YELMARK | CLEARSEL mean | YELMARK mean | Observed difference |
| --- | ---: | ---: | ---: |
| 0 / 0 | 2,350 ms (5) | 2,302 ms (6) | −48 ms |
| 3 / 3 | 2,292 ms (6) | 2,429 ms (6) | +137 ms |
| 12 / 11 | 2,238 ms (6) | 2,722 ms (6) | +485 ms |

The two marked phases are consistent with roughly **44–46 ms per mark** of added page-build work in this setup. A linear extrapolation gives **about 1.1 seconds at 24 marks**. The 24-mark result above was functional. There was no 24-mark timing measurement. The loop is unchanged.

**Marking latency is inconclusive.** The YELMARK mark timings of 673, 501 and 3 ms, despite all three marks being observed, show that the browse-loop detector did not give a reliable full-operation interval. The CLEARSEL values of 82, 86 and 80 ms do not establish a valid comparison.

An earlier YELMARK menu Clear at three marks recorded 3,156 ms and passed the functional assertions. Attempts at twelve marks did not yield a completed Clear timing. The CLEARSEL Clear control was interrupted before a timing result. No Clear timing or control timing was rerun. See [timing.log](logs/timing.log).

## Clean-exit memory measurement

VCC 2.1.9.3, unthrottled, with a disposable copy of YELMARK as HOME on SDC drive 1. The harness enters the directory normally, uses the Exit button and confirms with Y, then types `?MEM` at the BASIC prompt. The text buffer was captured with `FOG-261214.3`, the command, the numeric result and the following `OK` on screen. These readings describe free memory at the BASIC prompt after exit. Runtime low-water memory and physical CoCo measurements remain unmeasured for YELMARK.

| Workload | `?MEM` |
| --- | ---: |
| Launch to HOME and immediate clean exit (`F=1`, `OF=0`, `FS=0`), first build | 550 bytes |
| Same, corrected build (line 41; [memory-fixed.log](logs/memory-fixed.log)) | 550 bytes |

The marked-session memory run did not complete and is not claimed.

To repeat a measurement, select `cold` or `marked` and use a fresh scratch directory. `marked` enters twelve marks, makes three page round trips and opens and closes the marked-file list before exiting. The harness checks the selected ordinals, page offsets, mark count and candidate build marker.

```powershell
$env:DRV_SCEN = 'MeasureExit.ps1'
$env:YM_MEM_MODE = 'cold'
$env:OPS_FAST = '1'
$work = '.scratch/yelmark-memory-' + [guid]::NewGuid().ToString('N')
& VCCTEST/YELMARK/harness/Run.ps1 -HomeDisk VCCTEST/YELMARK/YELMARK.DSK `
    -Utils VCCTEST/YELMARK/CFUTILS.DSK -HomeSlot 1 -FogBytes 17988 -Work $work
```
