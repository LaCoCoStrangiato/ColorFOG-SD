# CFSD512 (final canonical release candidate)

**Status: physically accepted by Robert Emery on December 27, 2026** (operator-reported: 8 PASS, 0 FAIL,
0 Other; see "Physical acceptance record" below). The build identity had been authorized the same day;
that authorization was not hardware acceptance. INFODRW2 is the physically accepted historical
candidate this build is based on; CFSD512 adds Robert's verified HELP text and the final Loader
acknowledgment. Technical acceptance is not third-party licensing clearance or publication authorization.

Evidence labels: **S** source or file inspection, **O** observation in the owned VCC emulator,
**P** operator-reported physical hardware result, **N** not checked. Emulator observations are not hardware results.

## Identity

| Item | Value |
| --- | --- |
| HOME image | `VCCTEST/CFSD512/CFSD512.DSK`, SHA-256 `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7` |
| Utilities image | `VCCTEST/CFSD512/CFUTILS.DSK`, SHA-256 `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` (byte-identical to NOFMT, INFODRAW and INFODRW2) |
| Blank image | `VCCTEST/CFSD512/BLANK.DSK`, SHA-256 `f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa` (byte-identical to `VCCTEST/NOFMT/BLANK.DSK`; read-only attribute set on this copy, which Git cannot store) |
| Source commit identity | `886d004a16aa74b72109b14563406eb7e6871451` on `candidate/cfgtrim` (all build inputs); records and harness follow it |
| Input commits | INFODRAW `33b4d4c` (cherry-pick of Codex `8119e0a589fc8d5c7468bf7e8da7cdb0344f0192`), INFODRW2 `dc9db05` (cherry-pick of Codex `fe36f5aa725ed6d8dbe607ef91fd3b477e3234d6`), HELP `a9aca0b`, Loader `8736b22`, identity pin `886d004` |
| Modules (line 2 markers) | FOGLoader-261227.4, FOG-261224.8 (resident), SETUP-261225.2, THEME-261225.2, GROUP-261201.1, FOGOPS-261223.3, HELP-261209.1, INFO-261224.1, DISKOPS-261227.1; CFUTILS: UTIL-261222.2, FHEDIT-261225.2 |
| HELP asset | `FOG.HLP` SHA-256 `565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b` (6,512 bytes, 176 records of 37 bytes), from Robert's `HELPEDIT.DSK` (`8559e2f7…4551`); evidence in `VCCTEST/HELPEDIT/` |
| Build | `node SRC512/build.cjs --candidate CFSD512 VCCTEST/POLISH <empty directory> --omit-config`; record: [BUILD.json](BUILD.json), inventory: [inventory.txt](inventory.txt) |

Historical identities kept: physically accepted INFODRW2 HOME `72bbfedd8b985276d62045c6028383777885ad78cfc95a30707d048a80959878`
(`VCCTEST/INFODRW2/INFODRW2.DSK`, unmodified); previous canonical build `915a5430154061bbe3fa277d6a3cc62ad8285a1b0f9ad42a89ce834803b2842f`
(commit `ebd9d2d`); NOFMT `af5cbf48e895c368ac70ac5c7c4e22ae8447990deda7d5b63e3cf1b8c2bf9c03` (commit `92cb9cc`).

## What differs from the physically accepted INFODRW2 (S)

Only two files differ in payload (`tools/verify-release.cjs`, [inventory.txt](inventory.txt)):

- `FOG.BAS`: tokenized lines 2 (marker `FOGLoader-261227.4`) and 505 (acknowledgment wording) only; 110 tokenized lines in both, program 8,105 bytes before and 8,114 after, 4 granules, 1,099 bytes spare in the allocation. The rest of the scrolling text, the splash, the copyright, the MIT line and the Rush tribute are unchanged.
- `FOG.HLP`: record 70 only (FOG module 10, page 1, line 4, now `0-9: Select a drive or button`); 176 records of 37 bytes in both.

The other 20 of 22 HOME files are identical in payload, type, ASCII flag and cluster chain; the FAT and the four free granules (1, 4, 6, 7) are identical. The raw HOME differs from INFODRW2 in the two files above and in 606 after-EOF bytes in the last granule of FOG.BAS and DISKOPS.BAZ (the accepted image keeps residue of earlier versions, the builder holds 0xFF; accepted by Robert).

### Memory map (S from Codex's INFODRAW record, O from the emulator)

- The Disk INFO artwork cache is gone. DISKOPS-261227.1 draws the HELP-style frame directly (line 711) and the Loader no longer builds the cache (its lines 47 and 150–154 are removed). Artwork banks `$2B–$2D` (`$56000–$5BFFF`, 24 KiB) stay unallocated. **O:** those 24,576 bytes (12,288 × `$00`, 12,288 × `$FF`) have the same hash (`917F37C306E42CE0`) at cold FOG idle, with Disk INFO open, with the Backup popup open, with the Format notice shown, after Close and after HELP.
- Ordinary popups keep their original HBUFF backgrounds (Backup popup observed).
- Resident FOG (18,046 tokenized bytes) is unchanged. DISKOPS 15,719 bytes (NOFMT 15,970), Loader 8,114 (NOFMT 8,465).

## Source verification (S, file inspection)

| Check | Result |
| --- | --- |
| Three release-named images | `CFSD512.DSK` and `CFUTILS.DSK` built by the canonical builder; `CFUTILS.DSK` and `BLANK.DSK` byte-identical to the previously verified assets |
| HOME inventory | 22 files; no FOG.CFG, FOG.USR or TAPEXFER.BIN; 4 free granules; payloads, directory entries, chains, free granules and markers listed in [inventory.txt](inventory.txt) |
| CFUTILS | 13 files, 44 free granules |
| BLANK | 0 files, 68 free granules |
| NOFMT guards | The builder passed its marker, line 430 and line 408 guards; a scratch copy with line 430 reverted was refused with the Format message; a wrong expected hash is refused |
| Reproducibility | Identical hashes from the working tree, from a clean `git archive` extraction with LF endings and from one with autocrlf endings, and from a second working-tree build |
| Previous commit | `92cb9cc` still rebuilds NOFMT `af5cbf48…9c03` |

## Emulator verification (O)

Owned VCC 2.1.9.3, 6809, 512K, throttled, SDC-DOS 1.75, private fixture per run (HOME in SDC slot 1, CFUTILS in the SD card tree, a disposable floppy image). Harness: harness/ (retained privately) (derived from the maintained FACTORY harness); raw logs: [logs/](logs/). The session reads the live emulator RAM; values are BASIC variables and screen RAM, not photographs.

Two images were run: the exact `CFSD512.DSK` (first launch, no FOG.CFG), and the exact `CFSD512.DSK` plus a `FOG.CFG` file (832 bytes, the build's release configuration seed `bf4552b8…2ccd5`) added with `decb copy` for the configured runs, so the configured fixture differs from `CFSD512.DSK` only by that one file.

| Check | Observation |
| --- | --- |
| First launch without FOG.CFG, automatic Setup | PASS. The loader reached the joystick detection, input was selected, the post-selection interval ran, SETUP opened automatically on Magic (P=0, MM=1, ND=0) with no input, and Setup left to FOG with X then F. ([first-launch.log](logs/first-launch.log)) |
| Loader splash | The splash picture (screen rows above the scrolling text) has the same hash (`AF4D7F1C1E3DED7C`) as the physically accepted INFODRW2 loader run under the same harness ([control-infodrw2.log](logs/control-infodrw2.log)). The picture itself was not inspected by eye. |
| Complete scrolling acknowledgments | PASS. The scrolling string T$ was sampled every step (277–297 changes, no gaps) until the whole 548-character text from the source (`FOG.BAS` DATA lines 500, 505, 510, without the `^` markers) appeared contiguously, including `Special thanks to ChatGPT, Codex, Claude and Claude Code, which made this update possible in my lifetime.` and the Rush line. The same harness on the accepted INFODRW2 image fails both text checks (old wording), so the check discriminates. This is the text stream, not a frame-by-frame look at the screen. |
| Post-selection interval | The counter ends at 86 (threshold `D>85`). The measured span from the first sampled poll (D≈10) to the end, extrapolated to 86 polls, is about 2.1 s in this throttled harness (24–26 ms per poll; Codex measured 1.918 s with a different sampling method). The sampling error is several polls, so treat it as about 2 s. |
| F2 module chooser | PASS. The chooser (`Choose module:`) appeared; R (Restart) returned to the joystick detection. One run needed two key presses. |
| Right-click module chooser | PASS. Same chooser; Restart returned to the detection. |
| Space bypass | PASS in all successful runs, but unreliable per press: the counter jumped to 151 (skip) after one or two presses in the final runs, and several single presses were missed in earlier runs. Space needed repeating; see "Findings". FOG browsing followed 13–18 s after the key. |
| Left-click bypass | PASS. The click began at D=14; the counter jumped to 151 and FOG browsing followed 14 s later. |
| Disk INFO | PASS. Ctrl+I opened DISKOPS (15,719 bytes) at its popup loop; the frame background pixel at (30,68) equals the theme BC (13 with Magic MC=15); Close (C) returned to browsing with the same drive, file, page and screen frame as just before opening. |
| BACKUP cancel | PASS. The destination popup opened (`Backup from drive 1 / Choose formatted disk / 35 tracks, one side`); X cancelled and browsing returned with the same drive, file and page. No transfer ran. |
| FORMAT guard | PASS. F in the Disk INFO popup showed `Format not available. / Use BACKUP with / BLANK.DSK instead.` (observed in T1$, T2$ and T3$); Enter returned to browsing. |
| HELP, updated text and record 70 | PASS. F1 opened the HELP module (2,118 bytes); while the page was drawn the fast sampler observed the line `0-9: Select a drive or button`, and never the earlier wording `0-9: Select a drive button`; F2 returned to FOG. Page 1 was drawn; the other three HELP contexts were not opened (Robert reviewed them). |
| Setup entry and return | PASS. The Setup button opened SETUP-261225.2 (Magic active); X then F returned to FOG. |
| Clean exit | PASS. Ctrl+Q reached FOG's exit path (line 999) and held, and `PRINT MEM` printed **499** at the BASIC prompt after the first-launch run, after the configured run and after the warm run. |
| Warm launch | PASS. `DRIVE1:RUN"FOG"` after a clean exit, with no reset, went straight to FOG browsing about 12 s after the command (no joystick detection was shown); a second clean exit again printed 499. |
| Artwork banks `$2B–$2D` | PASS (unchanged across every state, see above). |

### Memory readings (O)

`FRETOP − end of arrays` read from RAM, and `PRINT MEM` typed at the prompt. These are different runtime states, not a leak comparison.

| State | FRETOP − end of arrays |
| --- | ---: |
| Setup idle, first launch | 3,094 |
| FOG browsing idle | 518 |
| Disk INFO idle | 4,207 |
| Setup idle, configured | 3,192 |
| BASIC prompt after a clean exit (arithmetic) | 511 |
| BASIC prompt after a clean exit, typed `PRINT MEM` | 499 |

The initial `?MEM` after a reset was **N** (the emulator harness starts typing the run command after a fixed delay). The typed 499 equals the final `?MEM` Robert recorded on hardware for the SD HOME runs.

### Findings and limits

- **Space bypass depends on timing.** Loader line 105 evaluates `INKEY$` twice per poll (the F2 test, then the Space test), so a freshly pressed Space is consumed by the first call; the Space test sees only a press whose edge falls between the two calls. This is from reading the source (**S**), not a trace. The line is unchanged from NOFMT, and Robert physically accepted Space bypass on INFODRW2; expect that a second Space press may be needed.
- **HELP header.** The first HELP page of the FOG context carries a line `ColorFOG SD            12/31/2026` (existing record content, not changed by this build). It is worth a deliberate decision before release.
- **Harness defects found while writing this verification** (all fixed in the harness, none in the product): PowerShell 5.1 has no `-Encoding Latin1`; a held Space tap at the detection leaked into the interval and skipped it; full-RAM sampling was too slow to catch HELP lines; and FOG's exit leaves line 999, not 65535. The earlier failing runs are not kept as evidence.
- **Not tested here (N):** physical-floppy HOME, hardware timing and display, the physical Backup and verify of this exact image, FHEDIT (Ctrl+F1) and its limitations, HELP contexts other than FOG page 1, every theme, drive-light behavior, and the initial `?MEM`. The VCC timings are not comparable with Robert's hardware timings.

## Hardware acceptance request (as issued)

Files are in `<repo>\VCCTEST\CFSD512\`:

| File | SHA-256 |
| --- | --- |
| `CFSD512.DSK` | `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7` |
| `CFUTILS.DSK` | `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` |
| `BLANK.DSK` | `f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa` |

Source commit `886d004a16aa74b72109b14563406eb7e6871451`. Use `CFSD512.DSK` as the writable HOME and `CFUTILS.DSK` as the companion. The Loader and DISKOPS behavior was physically accepted on INFODRW2, so this list covers only what changed (the acknowledgment line, the HELP line) and a short regression pass. It is not a repeat of the INFODRW2 suite. No Format writes are expected.

Initial `?MEM` after a cold reset **22824**. Final `?MEM` after a clean exit to BASIC **499**. These are different initialization states, not a memory-loss comparison. No floppy `?MEM` was reported.

| Check | Pass / Fail / Other | Comments |
| --- | --- | --- |
| 1. Cold reset, then `RUN` the Loader from `CFSD512.DSK` (no FOG.CFG). The splash shows the revised copyright and MIT line; after input selection Setup opens by itself with Magic. | PASS | Operator report 1 (first launch and automatic Setup). The report does not separately mention the splash copyright and MIT line. |
| 2. Let the Loader scroll run during the joystick detection until the acknowledgment line passes: `Special thanks to ChatGPT, Codex, Claude and Claude Code, which made this update possible in my lifetime.` The rest of the scroll (Rush line included) is unchanged. | PASS | Operator report 6 (revised scrolling acknowledgments and normal splash behavior). The report describes the Loader launch as "Ctrl-forced". |
| 3. Leave Setup to FOG without saving (X, then F). Browse HOME normally. | PASS | Operator report 2 (exit Setup without saving; factory Magic theme and normal desktop entry). |
| 4. Press F1 for HELP. Page 1 line 4 reads `0-9: Select a drive or button`. Leave HELP and return to browsing. | PASS | Operator report 3 (HELP page 1 release date, revised record 70 and normal return). The header line `ColorFOG SD            12/31/2026` was part of what was checked. |
| 5. Open Disk INFO (click the pie): the frame appears promptly and the information completes; Close returns to the same selection. Open Backup and cancel. Select Format and confirm the notice `Format not available. / Use BACKUP with / BLANK.DSK instead.`, then OK. | PASS (Disk INFO, Format notice); Backup cancel not reported | Operator reports 4 (Disk INFO rendering, information population, normal return; button highlighting correct under Magic) and 5 (FORMAT unavailable notice and safe acknowledgment). No report mentions the Backup cancel in this row. |
| 6. Reset and cold-start once more with a saved or existing configuration. During the delay press F2 and choose FOG; on another cold start press Space during the delay (tap it again if the first press is not taken) and confirm the delay is skipped. | Not reported | The report has no F2 chooser, Space bypass or second cold-start result. Report 6 covers a Ctrl-forced Loader launch instead. The Space-timing finding was not tested on hardware. |
| 7. Exit FOG cleanly to BASIC and read `?MEM`. Run `DRIVE n:RUN"FOG"` without a reset and confirm FOG comes up; exit again. | PASS | Operator reports 7 (warm startup without reset) and 8 (clean exit). The report does not say whether the warm launch used `DRIVE n:RUN"FOG"` or a second clean exit. |
| 8. Optional (physical-floppy HOME): Backup `CFSD512.DSK` from SD to the floppy, verify, cold-start from it, check F1 HELP (record 70) and Disk INFO there, exit cleanly. | Not performed | Optional; no physical-floppy result was reported. |

## Physical acceptance record (December 27, 2026)

Operator-reported physical results (Robert Emery), received December 27, 2026, for `CFSD512.DSK`
SHA-256 `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7`, source commit
`886d004a16aa74b72109b14563406eb7e6871451`. They were reported as eight numbered checks; the report's own numbering differs from the checklist above, so the table maps them and says where nothing was reported.

| Report | Result | Reported check |
| --- | --- | --- |
| 1 | PASS | First launch and automatic Setup |
| 2 | PASS | Exit Setup without saving; factory Magic theme and normal desktop entry |
| 3 | PASS | HELP page 1 release date, revised record 70 and normal return |
| 4 | PASS | Disk INFO rendering, information population and normal return; button highlighting also correct under Magic |
| 5 | PASS | FORMAT unavailable notice and safe acknowledgment |
| 6 | PASS | Ctrl-forced Loader launch, revised scrolling acknowledgments and normal splash behavior |
| 7 | PASS | Warm startup without reset |
| 8 | PASS | Clean exit |

Total as reported: **8 PASS, 0 FAIL, 0 Other**. Initial `?MEM` 22824, final `?MEM` 499 (different initialization
states; the emulator `PRINT MEM` at the prompt after a clean exit also printed 499).

**Coverage actually reported.** Not reported, and therefore not claimed: the Backup cancel in Disk INFO on this image; the F2 and
right-click chooser and the Space and left-click bypass on this image (accepted earlier on INFODRW2, code unchanged); the
Space-press timing finding; a physical-floppy HOME run (optional check 8), FHEDIT, hardware timings, and HELP contexts other than FOG
page 1. The emulator results above remain emulator results. The earlier INFODRW2 acceptance (18 PASS, 0 FAIL) still stands for what
it covered.

**Decision on the HELP header.** The report lists "HELP page 1 release date" as passed, so the existing line
`ColorFOG SD            12/31/2026` is recorded as accepted for this build.

Technical acceptance is not third-party licensing clearance (PAL.BIN redistribution permission remains unresolved) and is not
publication authorization. No push or publication has occurred.

Annotated tag `cfsd512-261227.4-hw-accepted` marks the accepted source commit `886d004a16aa74b72109b14563406eb7e6871451`.
