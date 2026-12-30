# DOGKEY build record (integrated reference checkpoint; not hardware tested)

> Status: reference checkpoint, not hardware tested. Its FOG.BAZ (FOG-261224.6) and the later DISKOPS, Ctrl+I, Loader/SETUP/THEME/FHEDIT cleanup were integrated into DOGFIN and DOGLEAN (accepted 2026-12-24). The "PRINT is a no-op" wording was corrected below.

`DOGKEY.DSK` (HOME) and `CFUTILS.DSK` integrate Codex's hardware-accepted DOGPOL (`16b4168`, Disk Information) and KEYRPT (`2a4124d`) with the Ctrl+Q follow-up (`a0943ee`, branch `codex/keyrpt`) into the OPSREC/MasterCFG tree (`75a1d70`), plus a small resident message cleanup (extended in the sources afterwards, see below). It supersedes the unaccepted DISKINT candidate (its pie-click hand-over is replaced by DOGPOL's). Rollback media: the accepted `KEYRPT.DSK` and `DOGPOL.DSK` in Codex's checkout, and `VCCTEST/OPSREC`.

Rebuild (repository root): extract Codex's four files unchanged from `a0943ee` (`SRC512/FOG.BAZ`, `SRC512/FOG.BAS`, `SRC512/DISKOPS.BAZ`, `SRC512/WORK/FOG.HLP`) into a directory, run `node VCCTEST/DOGKEY/tools/apply-edits.cjs <dir>` (every input pinned by SHA-256; `STAGE=1` stops before the cleanup), then `node SRC512/build.cjs --candidate DOGKEY VCCTEST/POLISH <empty dir>`.

| | |
| --- | --- |
| DOGKEY.DSK SHA-256 | `922e3307808ae618a2c933e0ab9dcd584b7390d8116850028522961700b8b5da` (three builds identical) |
| CFUTILS.DSK | unchanged, byte-identical to OPSREC's (`c8b5b146…df58`), 44 free granules |
| HOME free granules | **3** (DISKINT 4: DISKOPS now needs 8 granules) |
| Markers | `FOG-261224.6`, `FOGLoader-261224.1`, `DISKOPS-261224.1`, `FOGOPS-261223.3`; unchanged `SETUP-261220.10`, `THEME-261220.16`, `HELP-261209.1`, `INFO-261205.1`, `GROUP-261201.1`, `UTIL-261222.2` |
| Sizes (tokenized bytes / granules) | FOG.BAZ 18,094 / 8; FOG.BAS 8,621 / 4; DISKOPS.BAZ 16,248 / 8; SETUP 16,121 / 7; THEME 9,841 / 5; FOGOPS 8,482 / 4; GROUP 7,999 / 4; INFO 4,542 / 2; HELP 2,118 / 1 |
| FOG.HLP | Codex's KEYRPT text (same length 6,882), installed through a new `help` pin in `WORK/POLISH.json` |
| FOG.CFG | the MasterCFG seed, byte-identical |

## Integration
Against `75a1d70` the Codex FOG.BAZ differs only in the DOGPOL lines (pie click 200/820, hand-over 1156, bevel helper 56/1167-1172) and the KEYRPT/Ctrl+Q input lines (132-140, 200, 500, 1399-1414); the OS-9 and OPSREC lines were already identical. The integrated FOG.BAZ is therefore Codex's file plus the cleanup below. `FOG.BAS` (Loader frame cache, lines 47 and 150-154) and `DISKOPS.BAZ` are Codex's, unchanged. The README keyboard text in this tree already describes Ctrl+Q and was not touched.

## Message cleanup
**Correction.** An earlier version of this record said PRINT is a no-op under `POKE44523,57`. That is wrong: the POKE only stops automatic BREAK polling. PRINT output goes to the text screen, which serves as an activity log while HSCREEN2 is displayed.

The cleanup removes only repetitive module-handoff and configuration-read announcements. Kept in every module: the line 2 marker, ERNO/ERLIN and other error context, create/generate/write progress, cold-boot progress in the Loader, banners, the standalone font-load notices (DISKOPS line 92, UTIL line 8, Loader line 30) and the intentional text-mode launch messages (FOG 665-666, GROUP 134). `tools/apply-edits.cjs` (FOG.BAZ) and `tools/message-cleanup.cjs` (the other modules) are the generators.

| Module | Removed (line) | Tokenized bytes before -> after | Saved | New marker |
| --- | --- | --- | --- | --- |
| FOG.BAZ | Loading SETUP/FOGOPS/GROUP (7), FOG.BAS (9), FOG.CFG (680), loading T$ (900), FOG.DAT (930) | 18,171 -> 18,094 | 77 | FOG-261224.6 |
| FOG.BAS (Loader) | Loading T$ (200), Loading FOG.BAZ/SETUP/FOGOPS/GROUP/THEME (310, 320, 340, 350, 360), Reading FOG.CFG (400) | 8,621 -> 8,465 | 156 | FOGLoader-261224.2 |
| SETUP.BAZ | Loading FOG.BAS (4, 399), Reading FOG.CFG theme (480), Loading THEME.BAZ (612), Reading FOG.CFG (700), Loading T$ (900), Reading FOG.DAT (920, 950) | 16,121 -> 15,943 | 178 | SETUP-261224.1 |
| THEME.BAZ | Loading FOG.BAS (4), Reading FOG.CFG themes (611), Reading FOG.CFG source (612, line deleted), Reading FOG.DAT (621), Loading SETUP.BAZ (905) | 9,841 -> 9,704 | 137 | THEME-261224.1 |
| FHEDIT.BAZ | Reading FOG.HLP (204), Reading FOG.DAT (480), Reading FOG.CFG (710), Loading CF$ (902) | 12,262 -> 12,180 | 82 | FHEDIT-261224.1 |
| DISKOPS.BAZ, UTIL.BAS, FOGOPS, GROUP, HELP, INFO | none | unchanged | 0 | unchanged |

Reviewed and kept (not repetitive handoffs): Loader cold-boot lines 6, 364-366 and 30; SETUP 486, 530, 550, 570, 584, 910 and its error prints; FHEDIT 3, 260 and its error prints; all DISKOPS and UTIL prints (Format/Backup diagnostics, HOME errors, "ended" and "stopped" messages, standalone font notices).

**State of the media.** `DOGKEY.DSK` in this folder was built before this second cleanup: it has FOG.BAZ cleaned (FOG-261224.6) but the Loader, SETUP and THEME as in the accepted sources, and no FHEDIT change (FHEDIT lives on CFUTILS, which the builder does not rebuild from source). The sources in `SRC512/` now include the cleanup. No new candidate has been built, by instruction, until Codex's findings (KEYNAV optimizations, Ctrl+I, the Disk INFO return artifact) are relayed. The edits were checked by tokenization and diff only; no VCC run was made on them.

## Focused VCC evidence (VCC 2.1.9.3, 512K, SDC, private copies)
Keyboard part (throttled; unthrottled emulation turns a 120 ms key hold into seconds of emulated time and triggers repeat): tap Right moved exactly one entry; held Right repeated (+6); Shift+Down held paged (7 -> 34); Shift+Left -> first, Shift+Right -> last; plain Q twice changed nothing (frame, selection, marks identical); drive digits selected HOME and source; Ctrl+Enter marked; X opened "Exit FOG / Are you sure?" and N returned unchanged; F2 opened the file menu and right click cancelled it; **Ctrl+Q left FOG at line 999 with no dialog**. Disk Information: pie click on a mounted image loaded DISKOPS (16,248 bytes) and showed the window (name, geometry, granules, used/free, Backup, Format, Close); Close returned to the same file, page and three marks. Not repeated here: Backup/Format writes, Help, Setup, Copy/Move/Kill (hardware accepted in DOGPOL/KEYRPT/OPSREC; the OPSREC FOGOPS and all other modules are unchanged).

## Memory (diagnostic build, `COLORFOG_ENTRY_STACK=1`, word at physical $32F0)
Native-entry clearance (min S $732C minus ARYEND): idle 401, source 380, file5 352, popup 345, marked 338, paging 338, DISKOPS window and Close 338. Lowest sampled **338 bytes** (OPSREC control 631). Above the 256 native guard by 82, below the 384 planning margin. The Help/Setup sweep of the control run was not repeated (see above); resident FOG is 18,094 against the 17,800 planning ceiling.

## Observation inherited from DOGPOL (not an integration regression)
After Close with marked files the status row shows "Ret" (the start of DISKOPS's "Returning to FOG...") where the LIST icon was, because FOG's return rewrites the status text only from column 4. The same disk image shows it identically on Codex's `DOGPOL.DSK`. No change made.

## Physical acceptance checklist
1. Boot `DOGKEY.DSK`; Loader shows the cached frame, FOG marker `FOG-261224.6`; HOME lists normally (3 free granules).
2. Keyboard: tap vs held arrows, Shift+Up/Down paging, Shift+Left/Right, digits, Ctrl+Enter marking, F1/H/?/Slash Help (BREAK leaves Help), S Setup, F2 menu.
3. **Plain Q does nothing; X opens the Exit confirmation; Ctrl+Q quits immediately.**
4. Pie click on an SD image, a physical disk and an OS-9 disk: Disk Information; SD folders and unmounted images ignore the click; Close, Esc and right click return with marks kept; Backup/Format as in DOGPOL.
5. Help text on the first FOG page mentions held arrows and Ctrl+Q.
6. Clean-exit `?MEM` (KEYRPT 363, this build should be about 77 higher).
