# DOGFIN build record (integrated functional reference; superseded by accepted DOGLEAN)

> Status: functional reference. Superseded by DOGLEAN (physically accepted 2026-12-24), which differs only by the resident FOG compaction (FOG-261224.8). DOGFIN itself was not separately hardware tested; its FOG.BAZ source is kept as `FOG.BAZ.source`.

`DOGFIN.DSK` (HOME) and `CFUTILS.DSK`. Reference checkpoints kept unchanged: `VCCTEST/DOGKEY/DOGKEY.DSK` (`922e3307…`, FOG-261224.6) and Codex's `.scratch/coco-dog/VCCTEST/DOGCMP/DOGCMP.DSK`; hardware-accepted rollback: `KEYRPT.DSK` and `DOGPOL.DSK` in Codex's checkout.

Rebuild (repository root): `node VCCTEST/DOGKEY/tools/apply-edits.cjs <Codex a0943ee inputs>`, `node VCCTEST/DOGKEY/tools/message-cleanup.cjs`, `node VCCTEST/DOGFIN/tools/finish-edits.cjs <dir with DISKOPS.BAZ from codex/dogcmp 33f5f7d>`, then `node SRC512/build.cjs --candidate DOGFIN VCCTEST/POLISH <empty dir>`. Every Codex input and the pins in `WORK/POLISH.json` (`diskops`, `help`, `configSeed`) are SHA-256 checked. Three builds were identical.

| | |
| --- | --- |
| DOGFIN.DSK SHA-256 | `36e3b5499ad3cfe6f5b9034e405c578dd86b82eee2cdc87ddd1b85651ee08f9a` |
| CFUTILS.DSK SHA-256 | `725f898c379a41238e4eefe4bfbbe811d0e432457b6f855fa5c78d5a525f2d78` (FHEDIT.BAZ rebuilt; was `c8b5b146…` in DOGKEY/OPSREC) |
| Free granules | HOME **4**, CFUTILS 44 |
| FOG.CFG | the MasterCFG seed, byte-identical |

## Markers and tokenized sizes
| Module | Marker (line 2) | Bytes | Granules | Change since DOGKEY |
| --- | --- | ---: | ---: | --- |
| FOG.BAZ | FOG-261224.7 | 18,145 | 8 | +51: Ctrl+I (line 1398, HM guard on 820) |
| FOG.BAS | FOGLoader-261224.2 | 8,465 | 4 | −156 message cleanup |
| DISKOPS.BAZ | DISKOPS-261224.2 | 15,864 | 7 | −384 Codex (DOGCMP 33f5f7d) |
| SETUP.BAZ | SETUP-261224.1 | 15,943 | 7 | −178 cleanup |
| THEME.BAZ | THEME-261224.1 | 9,704 | 5 | −137 cleanup |
| FOGOPS.BAZ | FOGOPS-261223.3 | 8,482 | 4 | none |
| GROUP.BAZ | GROUP-261201.1 | 7,999 | 4 | none |
| INFO.BAZ | INFO-261205.1 | 4,542 | 2 | none |
| HELP.BAZ | HELP-261209.1 | 2,118 | 1 | none |
| FOG.HLP | (data) | 6,882 | 3 | page 1 text, same length |
| UTIL.BAS (CFUTILS) | UTIL-261222.2 | 11,208 | 5 | none |
| FHEDIT.BAZ (CFUTILS) | FHEDIT-261224.1 | 12,180 | 6 | −82 cleanup, now rebuilt by `build.cjs` (new `FHEDIT.BAZ` entry) |

## Changes in this step
- **DISKOPS-261224.2** installed unchanged from Codex (`codex/dogcmp` 33f5f7d, source hash pinned). Not re-tested here beyond the integration checks below.
- **Ctrl+I** (restored from Codex's KEYNAV `a617b61`): `1398 IF(K$="I"ORK$="i")AND(PEEK(342)AND64)=0THENRK=0:GOTO820` and line 132 now sends a keystroke to 1398 first (falls through to the Ctrl+Q test at 1399). Line 820 is the existing Disk Information handler; it gains the `HM` guard (`IFHM ORFF OR…`) so the key does nothing in the SD browser, a collection view or an empty drive. Plain I does nothing. Ctrl+Q, X and the KEYRPT repeat lines are untouched.
- **Help (page 1 of FOG Help)**: "Ctrl+I: Disk information" added; "Right-click, F2, or BREAK / cancels most menus." merged into "Right-click, F2, BREAK: cancel". Record count, length and pointers unchanged.
- **Message cleanup** carried from the sources (FOG.BAZ, Loader, SETUP, THEME, FHEDIT); DISKOPS and UTIL keep their prints.
- **Builder:** `FHEDIT.BAZ` entry in the CFUTILS modules; `diskops` and `help` pins updated.

## Focused VCC evidence (new behavior only; VCC 2.1.9.3, real-time speed)
- **Ctrl+I:** plain I changed nothing; Ctrl+I loaded DISKOPS (15,864 bytes), showed Disk Information; Close returned to the same file, page and three marks (FS 3 -> 3). The return snapshot shows the LIST button and no "Ret" remnant (Codex's artifact fix, confirmed in the integrated build).
- **Edited handoff lines:** FOG -> SETUP (FOG 900), SETUP -> THEME (SETUP 612) with THEME's reads, THEME Cancel -> SETUP (THEME 905), SETUP exit -> FOG (SETUP 399, Loader 310/400) returned to a ready FOG with the same drive and listing. Every run also starts through the edited Loader.
- **Not run (by instruction):** Codex's DOGCMP tests, KEYRPT/Ctrl+Q/X/Q behavior (untouched code), Help, Copy/Move/Kill, Backup/Format. FHEDIT was not launched in VCC; its build is pinned and tokenized only.
- Test-script errors found and fixed along the way (not product defects): Theme is SETUP row 9, the exit popup answers `F` for FOG.

## Memory (diagnostic build, `COLORFOG_ENTRY_STACK=1`)
Native-entry clearance (min S $732C minus ARYEND): idle 350, source 329, file5 301, popup 294, marked 287, paging 287, DISKOPS window and Close 287. **Lowest sampled 287 bytes** (DOGKEY 338, OPSREC control 631): 31 above the 256 native guard, 97 below the 384 planning margin. Resident FOG 18,145 against the 17,800 planning ceiling. The Help sweep was not sampled. Ctrl+I itself costs 51 resident bytes.

## Physical acceptance checklist
1. Boot `DOGFIN.DSK`; cold start shows the Loader progress; `FOG-261224.7`; HOME lists, 4 free granules.
2. Keyboard (KEYRPT behavior unchanged): tap and held arrows, Shift+Up/Down paging, Shift+Left/Right, digits, Ctrl+Enter marking, F1/H/?// Help, S Setup, F2 menu. **Plain Q does nothing; X asks first; Ctrl+Q quits immediately. Ctrl+I opens Disk Information; plain I does nothing; Ctrl+I in an SD folder or empty drive does nothing.**
3. Help page 1 lists Ctrl+I and the merged cancel line; later pages unchanged.
4. Disk Information (pie click and Ctrl+I) on an SD image, a floppy and an OS-9 disk; Close, Esc and right click keep the marks and the LIST button; Backup and Format popups fit (21 characters), default Cancel; HOME protection still refuses Format.
5. SETUP, THEME (Color Theme row), Save and Exit to FOG; Setup return; FOGOPS Copy/Move/Kill batches; Group view. Utilities button, then FHEDIT (Help editor) from Utilities: opens, shows and returns.
6. Text screen after a quit (Ctrl+Q): the activity log has no repeated Loading/Reading lines but keeps error numbers and launch messages.
7. Clean-exit `?MEM`: KEYRPT 363 with a 18,126-byte FOG; this FOG is 19 bytes larger (18,145), so expect roughly 344.
