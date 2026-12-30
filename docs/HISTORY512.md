# Color FOG SD development history reconciliation

INFOSPD is the accepted 512K release baseline. This historical comparison ends at DIETFIN, checkpointed in Git at `65af30e`. The archived disks were read in place and the BAS/BAZ modules were extracted to scratch. Each adjacent pair was compared by numbered token contents, excluding BASIC link addresses. The changed lines were also split into statements outside strings and comments to trace operations that moved between lines or modules. Separate checks covered file placement, resource payloads and the native binaries. The maintained sources for all installed modules, UTIL and the Help generator retokenized to the DIETFIN statements. FOGDAT and ERRCODE on Utilities are the existing disk wrappers and were compared as installed.

## Remaining findings before any correction

| Finding | History and current behavior | Assessment |
| --- | --- | --- |
| Native INFO can lose the selected filename on a directory lookup failure. | Through RECON, INFO 12 printed the name at `(3,9)` before lookup and the Drive row at `(3,11)`. DIET removed both initial writes. DIETFIN INFO 13 restores the Drive row, but `DT<0` still branches to 60 before line 15 prints the filename. The error pane can retain the temporary pane logo in the filename area. | A source-confirmed omission on this branch. A focused follow-up should exercise stale directory entries and retain the original filename on failure while avoiding a second write on the normal path. |
| The short heading reads **Color** in FOG, SETUP and THEME Help. | The first records of every page in contexts 10, 11 and 21 begin with a full module-specific label. Through RECON, the per-page first record was the heading. DIET adopted the requested first-word heading and repeated the full record in the body. DIETFIN keeps that rule at HELP 13, SETUP 310, THEME 305 and FHEDIT 205â€“206. The module name remains visible in the first body row. | The implementation follows the explicit first-word rule. A distinct short title would require clarification of the intended heading. |
| SETUP Help preflight moved behind the button feedback. | GATEFIXC and RECON ran SETUP 298 before drawing the pressed Help button. DIET moved it to the inline branch and let Ctrl+Help dispatch straight to FHEDIT. DIETBG restored the button draw ahead of 298, so a missing Help file follows the SETUP error path after the button has changed. | The early Ctrl handoff is intentional. Test the missing-file case on a disposable copy before deciding whether the ordinary branch needs a smaller ordering correction. |
| HELP and INFO now reread the logo vectors on entry. | DIETBG moved the GATEFIXC draw into the destination modules. HELP 7 and INFO 11 read extra `FOG.DAT` fields for the temporary pane logo. DIETFIN preserves the GATEFIXC draw order. The success-path text clears that temporary logo. INFO already needed the file for its cursor vector. | A tradeoff of keeping the old paint sequence outside resident FOG. Measure on hardware before changing the first visible draw or either disk-read path. |

FHEDIT's existing return feedback is a separate, inherited issue. Line 902 still prints `Returning to ...` on the same row as the Help Editor heading, and THEME 901â€“905 retains its earlier transition placement. Those statements stayed constant throughout this comparison. The ordinary Help button restoration fix should remain independent of any later transition-feedback cleanup.

## Adjacent revisions

| Revision | Statement changes and evidence |
| --- | --- |
| **INFOSPD â†’ SELBNK** | FOG 32, 34, 38, 305, 600â€“601, 810, 871, 910, 980 and 1165 move selection ordinals from `S(24)` to packed physical-bank storage. The Help packet still transfers only active ordinals. All other installed files match. |
| **SELBNK â†’ GATEFIX** | No BASIC changes. Only `SDCX.BIN` changes. The restored-mapping integrity test compares the complete `SDC1` signature. The 256-byte gateway stack guard remains. |
| **GATEFIX â†’ GATEFIXC** | FOG 109â€“110 split the palette restore and guard it with `IFPA$<>""`. FOG 300/309, SETUP 300/305 and THEME 300/304 latch Ctrl before drawing and route FHEDIT to Utilities. SETUP changes its transient logo anchor from `BM76,73` to `BM32,73` and revises the prompt. FHEDIT moves to Utilities and adds context 21 at line 8 and the initial `JOYSTK(0)` scan at 115. HELP 90 and INFO 902 revise cleanup messages. Hardware Help, CFG and FSET.SWP differ. |
| **GATEFIXC â†’ RECON** | Six installed runtime modules change build markers only. The original five-program `CFUTILS.DSK` supplies FHEDIT and the old generator. The staged `HLP261130/CFUTILS.DSK` differs in the generator payload only. RECON installs FOGHELP 261130.1, verified previously to produce the authoritative 186 records, and takes CFG and FSET.SWP from INFOSPD to avoid carrying over hardware-session settings. |
| **RECON â†’ DIET** | FOG 300â€“302 and 1152 give pane drawing to the destinations. FOG 70/71/77 drops tracing and 225/228 and 930â€“931 reduce temporary data. Help geometry and hitboxes change across HELP, SETUP, THEME and FHEDIT. The HPRINT/HDRAW fill is replaced by filled HLINE. The pressed Help border draw disappears from FOG and SETUP. INFO 12 changes the divider and initial header, and 65/75 add joystick scan priming. The default font moves to HOME `FOG.FNT` with the same STYLE payload. Loader and UTIL distinguish cold and warm font use, SETUP removes its old picker, and FOGOPS gains the native Default transaction. |
| **DIET â†’ DIETBG** | HELP 8â€“9, INFO 110â€“111, FHEDIT 252â€“253, SETUP 302â€“305 and THEME 302â€“304 restore the original HPRINT/HDRAW fill and bevel. FOG and SETUP 300 restore the pressed-button draw. SETUP 380 explicitly sets `X=247`. FOG 308 and SETUP 300 move loading feedback to row 6. FOG 1162/1166 clear that feedback and restore the selection count where applicable. |
| **DIETBG â†’ DIETFIN** | HELP 9/30 and SETUP 305/340 restore the `Y=87` divider and row 9 page counters. Heading writes return to row 9 and the 31-column clearing span. Rows 11â€“20 display all ten records with FHEDIT hit testing and redraw adjusted to match. INFO restores the native Drive row and retains `Y=83`. THEME keeps its original logo-free header and gains the shared Help divider. Its preview reuses HPRINT clears and skips the fixed bevel on refresh. External Help, INFO and FHEDIT replace the row 6 loading text with their titles. |

## Retained behavior and verification boundaries

- The two verified DIET regressions were the slow filled HLINE pane and the lost Help button coordinate. Archived VCC captures show the SETUP border changed pixels on DIET and returned pixel-identically on DIETBG and DIETFIN. DIETFIN also corrects the row 8 heading and counter overlap left by DIETBG. The GATEFIXC transient logos retain their original draw anchors in HELP, INFO and SETUP. The 31-column heading write clears the temporary logo as the original full heading did. FHEDIT retains its single original editor logo and page controls.
- FOG 109â€“110 still contains the hardware palette guard. Ordinary FOG Help and INFO continue to load on HOME and restore the previous active drive through their distinct return packets. FOG, SETUP and THEME still latch Ctrl first. FHEDIT uses HOME for data and retains the tested `JOYSTK(0)` read. THEME Ctrl+Help returns to SETUP as it did on GATEFIXC. Ordinary SETUP and THEME Help remain inline.
- DIETFIN's resident FOG is 17,998 bytes excluding the three-byte disk header, 207 bytes below RECON. Its exact FOG payload matches DIETBG. The 3,000-byte FOG string reserve, banked selection, native binaries and 256-byte stack guard remain. The 410-byte warm root clearance is the existing DIETBG measurement with the same FOG and native payloads, without a fresh timing or stack measurement in this audit.
- The GATEFIX native binary remains byte-identical through DIETFIN. GATEFIXC's authoritative `FOG.HLP` and RECON's regenerated generator remain byte-identical in their later images. No BASIC statement, disk image or accepted release artifact changed during this audit. The failure-path findings above are based on source tracing and still need reproduction where indicated.

See DIETFIN validation and disk hashes (retained privately), [DIET memory and stack measurements](DIET.TXT), RECON provenance (retained privately) and [INFOSPD acceptance](BASE512.TXT).

## Maintained line through HOMELIST, December 2026

This continuation leaves the earlier adjacent-image comparison intact.
The accepted release baseline remains INFOSPD. Later candidate disks and
source-only checkpoints have their own acceptance status.

| Period | Change and retained evidence |
| --- | --- |
| DIETFIN to LINKFIX | Integrate the SD browser, preserve SD INFO and collection behavior, and generate native cross-module import addresses instead of retaining old absolute operands. Mounted Mount and Up-Level were verified after the binding fix. |
| CFGTRIM2/3 to 97a8d44 | Remove redundant configuration work and consolidate resident routines. Preserve FSET drive and reset protections. Restore the Rename popup after Stage B's visible regression. Physically accepted 97a8d44 included empty drives and physical floppy Delete and Move. |
| SDHEAD and SDLEAN | Reuse the same-page selection entry, skip an unchanged path-row redraw and selected-name allocation, then keep the padded visible name and writable footer across moves. Physical acceptance passed on both disks. |
| MNTNAME and SDPAINT | Display the mounted array name directly, remove dead menu/row conditions, confine entry-stack sampling to diagnostics, and retain full-width carries while removing unreachable rollover handling. The HGP1 Paint checksum omission measured 41.25–41.38 ms in matched VCC inputs. SDPAINT passed all 14 targeted physical checks. |
| HOMELIST | Restore the LIST footer boundary and marked HELP behavior, then initialize resident plain RUN from HOME after deliberate Quit. All 18 physical checks passed, including collection file and alias INFO. Clean-exit ?MEM readings were 814, 800 and 818. |

HOMELIST.DSK (FOG-261209.3, d88600f) is the latest hardware-accepted
checkpoint and remains unpromoted. The combined call remains suspended.
See the checkpoint records for exact builds and the memory reference
for the current planning budget.
[Checkpoint index](CHECKPOINTS.md) · [HOMELIST verification](../VCCTEST/HOMELIST/VERIFY.md) · [Memory reference](MEMORY512.md)
