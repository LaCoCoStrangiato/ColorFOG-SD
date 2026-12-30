# NOFMT verification

**Physically accepted by Robert Emery on December 26, 2026 (see the Integration record and Codex's physical report below).** NOFMT restricts Format on every target. The Format button, its pressed border and its navigation remain available.

## Source and media checks

- Baseline is frozen FACTORY `aff4bf4`, tag `factory-261225.2-hw-accepted`. Its acceptance record `9c5e70a` remains intact. SDFMT `e60672d` remains a separate candidate.
- FACTORY dispatches integrated Format at line 402, standalone Format at line 170, and direct tag-68 operation 2 at line 97. All three still enter line 430. Its first statement now branches to line 408. The notice saves the popup background, fills the three normal text fields and runs the existing standard OK and return path at lines 482–487 or 497–499.
- The notice never reaches the old confirmation, remap, Format write or read-back. The old line 430 statements follow the unconditional branch. All remaining Format code, the FOG handoff and the Backup and Verify engine are byte-identical to FACTORY.
- The only tokenized lines changed are 2, 408 and 430. The exact source diff is in [nofmt.patch](nofmt.patch). The only changed file payload on the HOME image is DISKOPS.BAZ. FOG remains FOG-261224.8. The HOME seed still omits FOG.CFG for first-launch Setup. CFUTILS is byte-identical to FACTORY.
- DISKOPS-261226.2 is 15,970 tokenized bytes, up 106 from FACTORY. With the three-byte file header, it occupies 15,973 bytes across seven granules. Unused allocation is 155 bytes. HOME has four free granules before first-launch configuration.
- Two independent packages made from the FACTORY HOME disk had the same SHA-256. BLANK.DSK is a standard 161,280-byte Disk BASIC image with 35 tracks, 18 sectors per track, 256 bytes per sector, an empty directory and 68 free granules. Full hashes and the build procedure are in [BUILD.json](BUILD.json).

The on-screen notice reads:

```text
Format not available.
Use BACKUP with
BLANK.DSK instead.
```

## VCC results

VCC 2.1.9.3 ran with private copies of all writable media and a seeded test CFG. The three images in the candidate package were never mounted for testing. The standalone fixtures supplied the existing named-launch stamp. The direct fixture changed only the operation selector in its private FOG payload to enter tag 68 with operation 2.

| Case | Result |
|---|---|
| Direct tag-68 operation 2 on physical drive 2 | The notice had the exact three lines and the standard OK control. Write state stayed zero and the live drive modes and LUT matched entry. OK returned to the same drive and file without a forced refresh. |
| Standalone on SD and on a physical route | F on the SD launch disk and clicking Format on logical 2 both produced the same notice and OK. The desktop retained the Format selection after acknowledgement. The live mode bytes and drive LUT were preserved. |
| Integrated Disk INFO, physical drive | Mouse Format gave the same notice. OK restored the drive, selected file, page and mark with the original routing and ordinary warm-return mode. |
| Integrated Disk INFO, SD image | The left arrow still selected Format. Enter gave the same notice on mounted BLANK.DSK. OK returned to that image with no forced refresh or routing change. |
| Backup destination protection | With BLANK.DSK selected, choosing HOME as the Backup destination was refused before writing. Selecting the physical fixture correctly identified logical drive 2 and defaulted to Cancel. |
| BLANK.DSK to emulated floppy | Backup reported completion on NOFMT and FACTORY. Verify then reported **Data mismatch / Track 13 sector 1** on both. The NOFMT harness had been waiting for `35 tracks verified`, so it timed out with the real mismatch dialog visible. The FACTORY control captured and acknowledged the mismatch and returned with the original route. |

Both runs left the SD source byte-identical, and all 161,280 bytes in the extended-memory source buffer matched BLANK.DSK. The two resulting emulated floppy files were byte-identical to each other (221,952 bytes, SHA-256 `2f3274b0b37bf4a37714963c944220bd5b856a13e492b7ac89840fca49df173c`). The first wrong destination byte was in zero-based sector 216, matching the displayed track and sector. Within the original 35-track range, 227 sectors differed from the source. The initialized NOFMT HOME differed from its starting image only in 12 FSET.SWP bytes used by the marking test.

The comparison establishes that this VCC failure already occurs with FACTORY. Its cause remains unresolved. The BLANK.DSK-to-floppy workaround requires a passing physical Backup, Verify and independent destination read-back before release.

Host-side SHA-256 comparisons found all media byte-identical to their starting copies after the direct and standalone tests.

Standalone DOG idle `FRE(0)` was 3,910 bytes with the existing 2,200-byte string reservation. The comparable FACTORY sample from the SDFMT investigation was 4,016 bytes. The 106-byte difference equals the tokenized program increase. The integrated sample with a marked physical file had 3,949 free bytes by the same measure. Physical clean-exit `?MEM` is still pending.

## Physical acceptance

### Integration record (Claude Code, December 26, 2026)

- Robert accepted NOFMT after successful physical hardware testing by Codex and instructed integration of Codex's commit `6ce634ae51a60ae92abcbff883996f643453bce9` (DISKOPS-261226.2). It was cherry-picked unchanged onto `candidate/cfgtrim` as `bc296e3`; the SRC512 and VCCTEST/NOFMT trees equal the accepted commit byte for byte, and `SRC512/DISKOPS.BAZ` has the ASCII SHA-256 `a88e93dd&e61d` recorded in BUILD.json.
- The images were rebuilt from the integrated tree with the procedure in BUILD.json (pristine `VCCTEST/FACTORY/FACTORY.DSK`, `decb copy -0 -b -t -r SRC512/DISKOPS.BAZ`, a fresh `decb dskini`) and checked with `SRC512/diskcheck.cjs`. Every rebuilt hash equals the accepted one: NOFMT.DSK `af5cbf48e895c368ac70ac5c7c4e22ae8447990deda7d5b63e3cf1b8c2bf9c03` (22 files, 4 free granules, no FOG.CFG), CFUTILS.DSK `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` (unchanged from FACTORY, 13 files, 44 free granules) and BLANK.DSK `f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa` (0 files, 68 free granules). Against FACTORY.DSK only the DISKOPS.BAZ payload differs (15,867 to 15,973 bytes, seven granules each); the installed payload SHA-256 is `22a70811&4551`.
- FACTORY (`aff4bf4`, tag `factory-261225.2-hw-accepted`, acceptance record `9c5e70a`) and its evidence are untouched, and SDFMT (`e60672d`, branch `candidate/sdfmt`, VCCTEST/SDFMT) is preserved as a separate historical candidate.
- Robert's release clarifications (December 26, 2026): the distributed HOME image is named `CFSD512.DSK` (NOFMT is the internal checkpoint name), and the write-protected BLANK.DSK can be used directly as the Backup source, so the checklist wording below about mounting a copy of BLANK.DSK is Codex's precaution and not a release requirement. Annotated tag `nofmt-261226.2-hw-accepted` marks `bc296e3`.
- BLANK.DSK is a separate release image. Its read-only attribute is set on the working copy; Git does not record it, so the release packaging must set it again.
- The canonical builder now reproduces these images: `node SRC512/build.cjs --candidate CFSD512 VCCTEST/POLISH <dir> --omit-config` writes `CFSD512.DSK`, byte-identical to `NOFMT.DSK`, and `CFUTILS.DSK`. `SRC512/WORK/POLISH.json` pins the NOFMT `DISKOPS.BAZ` (LF-normalized SHA-256 `d900413e…d061`; the `a88e93dd…` hash above is the same source with CRLF line endings) and asserts the accepted hashes for the CFSD512 name only. See docs/STANDALONE.md.
- Codex's complete physical acceptance report was received on December 26, 2026 and is appended below, unchanged, as its own section. Its physical results are the hardware evidence. The VCC Backup and Verify mismatch recorded above is VCC evidence and did not reproduce on hardware. Both stay labelled as they are. The checklist and acceptance fields above stay as Codex issued them; the report did not fill them individually (it says mounted hardware copies and destinations were not hashed), so they are not completed here and nothing is inferred. Robert accepted NOFMT; the Format restriction is final for the initial release; the VCC mismatch is deferred as ROADMAP item 57 and the physical Format defect as item 56.

Use disposable copies of the three supplied images. Keep FACTORY, original work disks and the verified BLANK.DSK release master aside. The Backup destination must be an expendable **already sector-formatted** 35-track Disk BASIC-compatible floppy or Gotek image. Backup copies sectors and replaces the destination contents. It cannot lay down tracks on raw media or repair unreadable sectors.

For the workaround, mount **a copy of BLANK.DSK as the source** in the SDC slot other than HOME. Open Disk INFO for it, choose Backup, select the disposable physical destination, check the source and destination numbers, and approve the erase prompt. Choose Yes when offered Verify. Independently reopen the destination through its original mapping and inspect its directory and free granules.

| Acceptance field | Reading |
|---|---|
| Candidate HOME SHA-256 | |
| Companion CFUTILS SHA-256 | |
| BLANK.DSK source SHA-256 | |
| DISKOPS marker | |
| HOME slot and physical destination | |
| Initial BASIC `?MEM` | |
| Final clean-exit BASIC `?MEM` | |

| # | Check | Result (Pass / Fail / Other) | Comments |
|---|---|---|---|
| 1 | Confirm NOFMT launches and keeps the normal Disk INFO interface. On a mounted expendable SD image, activate Format with the mouse and keyboard. Check the exact notice and OK, with no erase prompt. Confirm normal return to the original drive and context. | | |
| 2 | On a mapped expendable floppy or Gotek, open Disk INFO and activate Format. Check the same notice via both ordinary input and OK acknowledgement. Verify the media and live routing remain intact. | | |
| 3 | Open Disk INFO on HOME and activate Format. Expect the same notice. Verify Backup still refuses HOME as a destination before any write. | | |
| 4 | With HOME in the usual slot, copy BLANK.DSK from the other slot to an expendable preformatted floppy or Gotek. Confirm the selected destination, default Cancel, and the normal Backup and Verify progress and completion. | | |
| 5 | Independently reopen the destination. Confirm an empty readable Disk BASIC directory and 68 free granules. Compare the source and other distinguishable media before and after. Account for ordinary HOME swap-file writes. Confirm correct drive modes and LUT and a clean exit to BASIC. | | |
| 6 | Run the standalone DOG entry on the test setup. Confirm Format gives the same notice and OK restores the original standalone desktop. | | |

Physical Format remains deferred. The wrong-target investigation and the future write-inhibited hardware trace are recorded in the separate SDFMT defect record.

## Codex physical acceptance report (received December 26, 2026)

*Appended unchanged from Codex. Its "Physical results" table is hardware evidence from Robert's test on the real CoCo 3. Its "VCC evidence" section and the VCC results at the top of this file are emulator evidence. The report's paths under `.scratch/nofmt` refer to Codex's checkout; the same files are in this directory. The heading below is demoted one level to nest under this section.*

### NOFMT physical acceptance report

Recommendation: accept NOFMT for the hardware paths Robert tested. The unconditional Format restriction passed, the write-protected BLANK.DSK-to-Gotek Backup verified all 35 tracks, and a separate CFUTILS Backup verified to the second side of the real floppy. The VCC track 13, sector 1 mismatch did not reproduce on either hardware Backup.

### Candidate and media

- Candidate commit: 6ce634ae51a60ae92abcbff883996f643453bce9
- Build markers: DISKOPS-261226.2 and unchanged FOG-261224.8
- DISKOPS allocation: 15,970 tokenized bytes, 15,973 installed bytes, seven granules, 155 bytes unused in that allocation
- Acceptance authority: Robert Emery

These are the package hashes I rechecked for the session. Robert reported using the candidate media. Separate hashes of the mounted hardware copies and post-test destinations were not recorded. Build manifest (.scratch/nofmt/VCCTEST/NOFMT/BUILD.json)

| Package image | SHA-256 |
|---|---|
| NOFMT.DSK (.scratch/nofmt/VCCTEST/NOFMT/NOFMT.DSK) | af5cbf48e895c368ac70ac5c7c4e22ae8447990deda7d5b63e3cf1b8c2bf9c03 |
| CFUTILS.DSK (.scratch/nofmt/VCCTEST/NOFMT/CFUTILS.DSK) | a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f |
| BLANK.DSK (.scratch/nofmt/VCCTEST/NOFMT/BLANK.DSK) | f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa |

### Physical results

| Test | Result | Robert’s report and evidence |
|---|---|---|
| Cold boot and first-launch Setup | Pass | Reset with Ctrl+Alt+Reset. “Setup ran, I set my disks and theme, resumed FOG browsing.” |
| Integrated Format refusal | Pass | “FORMAT is disabled on all drives.” The hardware report confirms refusal across the drives Robert tried. |
| Acknowledgement and return to browsing | Pass | Robert reported the guided checks passed and continued through Backup, directory browsing and normal exit. The exact acknowledgement input and file, page and mark state were not individually logged on hardware. |
| Write-protected BLANK.DSK to disposable Gotek | Pass | Robert confirmed BLANK.DSK was write-protected and used it as the Backup source. |
| Gotek Verify | Pass | “Verification complete / 35 tracks verified.” No track 13, sector 1 mismatch appeared. |
| Independent Gotek read-back | Pass | “All tests PASS. Formatted disks are blank, Home is the FOG disk.” The guided check included reopening the Gotek and checking for 68 free granules. Robert confirmed the check in aggregate and did not separately transcribe the numeric reading. |
| HOME and BLANK.DSK preservation | Pass | HOME remained the FOG disk. Robert’s aggregate pass also covers reopening the write-protected BLANK.DSK. These were directory checks. |
| CFUTILS to real floppy /d0s2 | Pass | “The correct drive is lit up. Verify pass...” Independent directory read-back confirmed /d0s2 contained the CFUTILS copy. |
| Opposite-side preservation | Pass | /d0s1 still contained Donkey Kong. This establishes correct side selection and preservation of the recognizable directory on the opposite side. |
| Clean exit to BASIC | Pass | Final ?MEM was 485. |
| Exact drive-mode and LUT bytes, selection/page/marks, standalone and direct Format dispatch | Other | Hardware routing was confirmed by the actual destinations and directory read-back. The live bytes and exact selection state were not logged on hardware. Standalone and direct dispatch were covered in VCC. |

Initial ?MEM was 22,824 immediately after reset. Final ?MEM was 485 after a normal FOG exit. The readings came from different runtime states, so there is no comparable memory delta.

### VCC evidence and remaining limits

VCC verified the exact three-line notice and standard OK, preservation of the live drive modes and LUT, and return to the selected file, page and marks. It also verified the standalone and direct tag-68 routes and Backup’s refusal to write to HOME.

In the VCC BLANK.DSK-to-floppy test, both FACTORY and NOFMT reported the same Verify mismatch at track 13, sector 1 and produced byte-identical incorrect destination files. The staged source matched BLANK.DSK in both runs. The cause remains open. The physical results establish successful Backup and Verify on the tested Gotek and real floppy. They do not establish full-sector preservation of non-target media or cover physical I/O-error recovery. The BLANK.DSK workaround requires an already sector-formatted destination. Physical Format remains deferred. VCC verification record (.scratch/nofmt/VCCTEST/NOFMT/VERIFY.md#vcc-results)

### Handoff for ChatGPT and Claude Code

Use the exact NOFMT media above and carry forward only the accepted DISKOPS.BAZ change when Robert authorizes integration. The release ZIP should include the verified BLANK.DSK as a separate image. Describe Format as unavailable and document Backup from BLANK.DSK for already sector-formatted media. CFUTILS is byte-identical to FACTORY.

Preserve FACTORY aff4bf4, its acceptance tag and original evidence, and SDFMT e60672d as separate historical checkpoints. This report is ready to attach to NOFMT’s acceptance record. No repository files or history were changed, and no merge, promotion or publication was performed. Integration handoff (.scratch/nofmt/VCCTEST/NOFMT/HANDOFF.md)
