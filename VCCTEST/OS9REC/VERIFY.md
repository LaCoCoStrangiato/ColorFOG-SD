# OS9REC verification

Candidate pair `OS9REC.DSK` (HOME) and `CFUTILS.DSK` (Utilities), against UTLFLOP (`1e4eecc`). Changed: `SRC512/FOG.BAZ` only (patch `logs/OS9REC-FOG.BAZ.patch`, generator `tools/apply-edits.cjs`). SETUP, THEME, UTIL.BAS, the Loader, native code, CFG and the Utilities disk are unchanged (`CFUTILS.DSK` is byte-identical to UTLFLOP's).

| | |
| --- | --- |
| OS9REC.DSK SHA-256 | `ae73709ab28a8b41d3faef236732a952091372cb1590f03b9ecb66a1b09e894e` (two builds identical; tested disk = final disk) |
| CFUTILS.DSK SHA-256 | `c8b5b1460f47f7a0d8963c9a4a7019411d2b3f4233fe23ffec63968c9ed5df58` (unchanged) |
| Markers | `FOG-261222.1` (was `.5`; earlier OS9REC builds `.6`, `.7`, `.8`, `.9` were never accepted); unchanged `UTIL-261222.2`, `THEME-261220.16`, `SETUP-261220.10` |
| Resident FOG.BAZ | 17,836 bytes (UTLFLOP 17,737, +99) |
| HOME / CFUTILS | 11 free granules / 44 free granules, unchanged |

## Changes
1. **Recognition (line 50).** A disk is OS-9 when LSN0 (track 0, sector 1) has DD.TKS (offset 3) equal to the low byte of DD.SPT (offset 18, 1-based; 17 0-based) and in 8..63. The old test read sector 4 for `OS9`, which missed `OS9BOOT.DSK` (no `OS9Boot` entry) and produced a Disk BASIC listing of directory bytes. Across the 13 distinct images examined the rule matches exactly the three OS-9 disks and no DECB or blank disk.
2. **Volume name (lines 50, 52).** DD.NAM is at offset 31 (0-based), which is `MID$(T1$,32,...)` (1-based). The old code used 31 (one byte early, showing a stray first character). 26 characters are taken, the last has bit 7 set (the line 52 loop strips it).
3. **Volume name on row 5 (lines 52, 126).** On hardware row 4 shows the SD image path, because for an SD-mounted image the native code replaces `N$` with the path (line 53). Line 52, which only OS-9 disks reach, saves the trimmed name in `V$` (and again after the loop for a name that uses all 26 characters). On an OS-9 disk the selected-entry line (row 5) prints it: `IFD$="OS9"THENHPRINT(1,5),LEFT$(V$+" ",26):GOTO128`, with no type/drive fields (a 26-character name ends exactly before `Grans:`; the blank and cut keep HPRINT from an empty string). Line 79 clears 26 columns (was 15) so nothing is left behind. `V$` is written only when an OS-9 disk is read; it keeps the last OS-9 name during later Disk BASIC browsing (Codex confirmed; harmless, row 5 only prints it when `D$="OS9"`). Retained after review: no existing string variable is safe (T1$-T5$ and U$ are FIELD buffers and popup captions, F$(0) is the blank-selection sentinel, F$(2..24) are listing cells). VCC does not reproduce the path replacement (row 4 shows the name there), so the row 4 / row 5 difference is for hardware to confirm.
4. **Label (line 58).** `OS-9 disk` at (27,4) when the first entry is `*DOS*`.
5. **`*DOS*` on every recognized OS-9 disk (line 80).** `IFD$="OS9"THENRETURNELSEGOSUB93` stops line 81 refilling the entry from the native cache (the cause of the stale `FOG.BAS` entry). No bootability check; Execute goes to the existing line 668 (`DOS`).
6. **Blocked file operations.** Line 30: Ctrl+click marking refused on OS-9 (`OR D$="OS9"`). Line 550: the marked-files (Group) menu also greys Copy/Move/Rename/Kill on OS-9; the single-file menu already did (line 555). Keyboard audit: FOG has no Copy/Move/Rename/Kill key shortcuts (the C-dispatch maps B/C/E to no-ops); marking is Ctrl+click only; file operations are reachable only through the Enter/right-click popup. Marks are cleared by a drive change (FS=0 observed), so line 550 is defensive. Info on `*DOS*` is refused by the existing line 1150 test.
7. **OS-9 to no disk (lines 70, 50), from the Codex review.** `D$=""` moves from line 50 (after the first `DSKI$`) to the start of line 70, ahead of `PEEK(330+DR)`, `FREE` and `DSKI$`, so a no-disk error can no longer leave the previous OS-9 flag set for line 126 to redraw the old name (net 0 bytes).
8. **Return from Help on an OS-9 disk (line 1167), from the Codex review.** The launch clears row 5 and `LOAD` discards `V$`. Line 1167 now does `IFLPEEK(Q+10)THENGOSUB37:GOTO120`, the same mounted refresh the other return path uses: 70, 50-52 rebuild `D$`, `N$`, `V$`, the `*DOS*` entry and the label, and 125/126 redraw row 5. The return packet is unchanged (the flag at Q+10 is still written by line 304), and the hand-built restore (`D$="OS9":GOSUB78:GOSUB65:GOTO1169`) is gone, 15 bytes smaller than the previous build.

## VCC (unthrottled unless noted; SD slot 0 holds the image, HOME in slot 1)
- Mode `O` on `OS9SYSMR.DSK`, `OS9BOOT.DSK`, `KORONIS.DSK` (logs/mode-O-*.txt): recognized, exact name (`Color Computer 3  OS-9 LII`, `xxx` for KORONIS), `V$` holds it, `*DOS*` listed (FC=1), Ctrl+click marking refused, menu greys Copy/Move/Rename/Kill (ME=124), return to HOME lists the 22 normal files with `D$` empty. Screenshot `logs/os9-row5.png`.
- Mode `DR` (MIXED.DSK in slot 0): not OS-9, 35 files listed, marking works, menu not greyed, HOME normal afterwards.
- Mode `OD` (OS9SYSMR, then button 5 = side 1 of a single-sided floppy, HOME is a copy of this candidate with the FLOPCFG config): `D$` is empty, row 5 reads `no disk`, no old name (logs/mode-OD.txt, `os9-nodisk.png`).
- Mode `OI`, throttled (`OPS_FAST=0`): Help button on an OS-9 disk. Variables are unavailable while HELP loads; after returning, `D$=OS9`, `V$` holds the name, `*DOS*` is listed, and row 5, row 4 and the label are redrawn (logs/mode-OI.txt, `os9-help-return.png`).
- Execute on `*DOS*` (OS9SYSMR, earlier build): FOG leaves its screen and BASIC variable memory is overwritten within a second, consistent with the OS-9 boot taking over (logs/mode-O-execute-dos.txt, `os9-execute-dos.png`). A completed OS-9 boot is not confirmed in VCC.

## Not exercised
- An actual boot on hardware (DOS and OS-9 take responsibility once started); no bootability check by design.
- The SD path replacement of `N$` (row 4 vs row 5), which VCC does not reproduce.
- A real floppy OS-9 disk (rule verified on 630-sector SD images only).
- Help return was observed with the OS9SYSMR image only; the OS9BOOT and KORONIS runs covered the listing paths.

## Physical acceptance checklist
1. Boot `OS9REC.DSK`; marker `FOG-261222.1`; HOME lists normally (22 files, 11 free granules).
2. Mount `OS9SYSMR.DSK`, `OS9BOOT.DSK` and `KORONIS.DSK` in turn: row 4 shows the SD path as before, row 5 shows the volume name (not the path) with the pointer on `*DOS*`, `OS-9 disk` at the right, one `*DOS*` entry, no Disk BASIC listing.
3. From an OS-9 disk click a drive with no disk: row 5 shows `no disk`, not the old volume name.
4. From an OS-9 disk click Help and return: the volume name, label and `*DOS*` entry are back.
5. Ctrl+click on `*DOS*` does not mark; Enter/right-click shows Execute enabled and Copy, Move, Rename, Kill greyed.
6. Execute on `*DOS*` on a bootable disk (OS9SYSMR, KORONIS) boots OS-9.
7. A normal Disk BASIC disk and HOME still list, mark and operate normally after visiting an OS-9 disk.

## Physical acceptance

Robert physically accepted the OS9REC pair (OS9REC.DSK SHA-256 `ae73709ab28a8b41d3faef236732a952091372cb1590f03b9ecb66a1b09e894e`, CFUTILS.DSK SHA-256 `c8b5b1460f47f7a0d8963c9a4a7019411d2b3f4233fe23ffec63968c9ed5df58`; marker `FOG-261222.1` confirmed). Results: OS9SYSMR volume name PASS; OS9BOOT volume name PASS; KORONIS volume name PASS; SD path and OS-9 disk label PASS; return to Disk BASIC PASS; Help and return PASS; empty-drive transition WAIVED. Operator: "No notes... the screenshot speaks for itself." The earlier successful physical OS-9 boot and operation-restriction evidence from FOG-261220.6 is retained. Resident FOG 17,836 bytes. Not exercised: a real floppy OS-9 disk and the empty-drive transition on hardware.
