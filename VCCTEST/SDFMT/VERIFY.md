# SDFMT verification

**Pending Robert Emery's physical acceptance.** SDFMT is an isolated candidate. It has not been promoted or published.

## Media and provenance

- HOME is `VCCTEST/SDFMT/SDFMT.DSK`, marker `DISKOPS-261226.1`.
- Companion is `VCCTEST/SDFMT/CFUTILS.DSK`, byte-identical to FACTORY's Utilities image.
- Reference is frozen FACTORY source `aff4bf4`, `factory-261225.2-hw-accepted`. Its original physical acceptance record is `9c5e70a`.
- [BUILD.json](BUILD.json) gives full hashes, the module file sizes and the changed tokenized lines. [sdfmt.patch](sdfmt.patch) is the source diff. [DEFECT.md](DEFECT.md) records the later physical Format failure separately.

The candidate is created by copying the pristine FACTORY HOME image and running:

```powershell
decb copy -0 -b -t -r SRC512/DISKOPS.BAZ VCCTEST/SDFMT/SDFMT.DSK,DISKOPS.BAZ
```

Two independent copies of the input produced identical SDFMT hashes. Read-only image inspection verified that only DISKOPS.BAZ changed on HOME. SDFMT still omits FOG.CFG for first-launch Setup. Resident FOG, Loader, all native files and other modules are identical to FACTORY.

## Implementation review

- Both input paths retain the Format caption, button dimensions and positions. Disabled Format uses palette slot 8, matching the existing disabled menu style in FOG. Arrow navigation skips it. The converged activation paths ignore clicks and the Format shortcut before any pressed-border drawing. Standalone redraws the label on drive changes and moves focus off Format if the new route cannot use it.
- The only Format entry is line 430, reached by standalone menu, integrated Disk Information and tag-68 operation 2. FNF accepts only slot 0 or 1 with SD image mode and the SD media selector. A low-numbered slot routed to a physical drive is rejected too. Unknown and DriveWire routes are excluded. The existing protected destination checks run for eligible routes.
- Integrated Format still queries the mounted-image geometry. Standalone also reads sector 1 of track 0 to establish that the SD image is present. An unavailable image errors before the confirmation or write. The two sector strings are cleared after the probe.
- Line 434 checks live routing again after Proceed and before write state or remapping. The refusal uses the ordinary popup and return path. Both Format entry points use the same guard. The ROM format statement, borrowed-slot routine, cleanup and native Backup and Verify routines remain token-identical.
- Static review and token comparison covered the changed keyword boundaries, guard reachability, packet return fields, legacy physical Format routine and payload scope. SDFMT blocks the affected Format route. The cause of the wrong-target write remains unresolved.

## Size and allocation

| Measure | FACTORY | SDFMT | Difference |
|---|---:|---:|---:|
| Tokenized DISKOPS | 15,864 | 16,207 | +343 |
| Installed bytes | 15,867 | 16,210 | +343 |
| DISKOPS granules | 7 | 8 | +1 |
| Unused bytes in allocated DISKOPS granules | 261 | 2,222 | |
| Free HOME granules on the package before first launch | 4 | 3 | −1 |
| Resident FOG | 18,046 | 18,046 | 0 |

SDFMT is 82 installed bytes over the seven-granule boundary. The module still uses its existing 2,200-byte string reservation.

The comparable VCC samples below were taken from the BASIC workspace at the integrated Disk INFO idle loop. FRE(0) is the free space between the end of arrays and the bottom of the reserved string area. These readings describe the loaded DOG module. The physical clean-exit `?MEM` readings are still pending.

| Integrated idle, HOME selected | FACTORY | SDFMT | Change |
|---|---:|---:|---:|
| Simple-variable area | 413 | 427 | +14 |
| Array area | 243 | 243 | 0 |
| Reserved string area | 2,200 | 2,200 | 0 |
| FRE(0) | 4,062 | 3,705 | -357 |

The 357-byte reduction in integrated free space accounts for 343 tokenized program bytes and 14 simple-variable bytes. At standalone idle, FRE(0) fell from 4,016 to 3,666. Its simple-variable area increased from 427 to 434 bytes and the array area stayed at 275 bytes. The standalone read probe uses the existing sector strings and clears them after a successful read. Loading resident FOG again reclaims the DOG workspace.

## VCC results

VCC 2.1.9.3 ran with private HOME, target and floppy images. The fixture used a valid CFG with two configured floppy units and logical drive 2 routed to a disposable floppy image. The distributed images were never mounted for testing. The standalone fixture supplied the existing named-launch stamp before running DISKOPS.BAZ.

| Check | Result |
|---|---|
| HOME in slot 1, target in slot 0 | HOME refused. Cancel was the default and preserved the selected file, page and mark. Proceed formatted only slot 0. Return refreshed the empty directory and cleared the marks. |
| HOME in slot 0, target in slot 1 | Same assertions passed for the reverse routing. |
| Integrated Disk INFO on physical drive 2 | Format click and F were inert. Left arrow skipped Format. Backup still opened with default Cancel and cancellation returned to the same drive and file. |
| Direct tag-68 operation 2 on physical drive 2 | The shared path showed `SD images only` and `Disk unchanged`. Write state stayed zero, HOME mode and LUT stayed intact, and FOG resumed on drive 2 without a forced refresh. This test alone used a disposable FOG fixture configured to send operation 2 directly. The loaded DOG was the packaged binary. |
| Standalone DOG | Drive 2 was in floppy mode. Format click and F were inert, Down skipped Format, and selecting the SD HOME drive made the ordinary destination-protection dialog available. |
| Standalone with slot 0 unmounted | Attempting Format reported `Can't format drive 0` after the read probe at line 431. Write state stayed zero and acknowledgement returned to the desktop. |

Host-side checks after the two successful SD Formats found an empty directory, 68 free granules and the same full-image SHA-256 for both targets, `7732cd06c2e371699425c08ff15345a01de7d8742cf3ea7b1bd17ca5be099612`. The attached floppy fixture remained byte-identical. The initialized HOME copies differed only inside FDRV.SWP or FSET.SWP, where browsing and marking update runtime state. These checks were taken before the disposable fixtures were reused.

An early harness click opened the FOG file menu instead of Disk INFO. The focused physical-route rerun and direct-dispatch rerun passed after removing that click. VCC verifies the stated routing, media changes and return state. Real SDC hardware and its MPI/controller behavior remain the responsibility of the physical acceptance checks below.

## Physical acceptance

Use disposable copies of SDFMT HOME and the test target. Keep the accepted FACTORY media and original floppy/Gotek media aside. Record the candidate marker and both disk hashes before testing. To check for collateral writes, use distinguishable expendable media in any attached physical drives, including the Gotek. Check target and non-target media independently after each Format. For HOME compare against the initialized state, accounting for ordinary FOG startup work-file writes.

- Candidate confirmed by Robert: __________
- DISKOPS marker: __________
- HOME SHA-256: __________
- Utilities SHA-256: __________

| Configuration | Initial `?MEM` after reset, before launch | Final `?MEM` after clean exit to BASIC | Comments or reservation state |
|---|---|---|---|
| HOME in SDC slot 1 | | | |
| HOME in SDC slot 0 | | | |

| # | Check | Result (Pass / Fail / Other) | Comments |
|---|---|---|---|
| 1 | With HOME in **SDC slot 1**, confirm SDFMT starts normally. On a physical floppy, Format is dimmed, skipped by navigation, and inert on click and keyboard shortcut. Disk INFO and Backup selection still open. Cancel Backup. | | |
| 2 | With HOME in **slot 1**, try Format on HOME. It must be refused before the destructive confirmation. | | |
| 3 | With HOME in **slot 1**, select an expendable image in **slot 0**. Check default Cancel and independently confirm no change. Reopen, confirm Format, then independently verify that slot 0 has an empty, readable Disk BASIC directory and 68 free granules. Compare the non-target media before and after, accounting for ordinary HOME swap-file changes. | | |
| 4 | With HOME in **slot 0**, confirm SDFMT starts normally and Format on HOME is refused. | | |
| 5 | With HOME in **slot 0**, select an expendable image in **slot 1**. Check default Cancel and independently confirm no change. Reopen, confirm Format, then independently verify that slot 1 has an empty, readable Disk BASIC directory and 68 free granules. Compare the non-target media before and after, accounting for ordinary HOME swap-file changes. | | |
| 6 | Standalone DOG dims Format on a floppy and reenables it on the configured SD image route. Check normal navigation and return to FOG or BASIC. | | |
| 7 | After both slot arrangements, confirm drive modes and LUT are intact, the selected SD listing refreshes on Format, and the clean BASIC exit succeeds. | | |

Physical-floppy Format remains deferred. Do not attempt a physical Format as part of this checklist. There is no authorized write-inhibited trace in this increment.
