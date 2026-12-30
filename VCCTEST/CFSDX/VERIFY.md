# CFSDX — rename SDCX.BIN to CFSDX.BIN (FOG-261220.2)

**Status: hardware-accepted by Robert (see [Physical acceptance](#physical-acceptance)). Unpromoted, unpushed.** Baseline: hardware-accepted MEMLEAN, commit `5bed54087d9981145bd15978d64089c49cfd0081` (FOG-261220.1).

**Reason.** SDC Explorer already uses the filename `SDCX.BIN`. Color FOG's independently developed package gets its own name. Only the name changes: the binary is byte-identical and the SDC Explorer disk `SDCX.DSK` was not touched (no such disk is in this repository's tracked files and none was read or written).

## Candidate

| Item | Value |
| --- | --- |
| `VCCTEST/CFSDX/CFSDX.DSK` | SHA-256 `7ebd4b19026ec33669af6de66f0ac8da7ef79e018d476ca57b56fe26d4ed4dce` (two builds identical) |
| `VCCTEST/CFSDX/CFUTILS.DSK` | `d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092`, byte-identical to MEMLEAN, UTLHOME and POLISH |
| Build marker | FOG `FOG-261220.2` (FOG.BAZ line 1) and Loader `FOGLoader-261220.2` (FOG.BAS line 2) |
| Build | `node SRC512/build.cjs --candidate CFSDX VCCTEST/POLISH <empty dir>`; [BUILD.json](BUILD.json) |
| Source change | [cfsdx.patch](cfsdx.patch) |
| MEMLEAN.DSK | unchanged (`4a4b0ef2…fa6`) |

## What changed

| File | Change |
| --- | --- |
| `SRC512/FOG.BAS` (Loader) | Line 365: `PRINT"Loading CFSDX.BIN...":LOADM"CFSDX":EXEC&H6C00:…`; marker on line 2 |
| `SRC512/FOG.BAZ` | Marker only (same length) |
| `SRC512/build.cjs` | HOME image: `{ 'SDCX.BIN': 'CFSDX.BIN' }` passed as `renames`. The existing (previously unused) rename step now runs after payload replacement, because the native build still produces the resource under the seed's name `SDCX.BIN`. The built-file inventory check already mapped renamed names. |
| `docs/Color FOG Unravelled.txt`, `docs/STANDALONE.md`, `SRC512/ML/README.txt` | Current-name references updated, with one note each that the file was named `SDCX.BIN` before this candidate |

## Audit of references to `SDCX`

Active, changed: Loader line 365 (the only `LOADM` of the binary and the only on-screen mention), the build rename, and the three current documents above. No other BASIC module, native source, or build script names the file (`grep -a` over `SRC512/*.BAS`, `*.BAZ` and `ML/SRC` finds none).

Deliberately retained (historical or seed inputs, not active names):

- `SRC512/pathtail.cjs` reads the seed image's `SDCX.BIN` (`files['SDCX.BIN']`) and emits the resource under that name. `POLISH.DSK` is a pinned, hash-checked seed that holds the old name; build.cjs renames the result.
- `SRC512/BRANCH.json`, `WORK/SEED.json`: archived accepted-baseline manifests and the seed disk inventory (hash-pinned, describe the earlier disks).
- `SRC512/RES/`, `SRC512/BASE/**`: archived installed binaries and disks.
- `docs/CHECKPOINTS.md`, `docs/HISTORY512.md`, `docs/RECON.TXT`, `docs/Color FOG Unravelled - 2026-12-13.txt`, `docs/evidence/*`, `archive/`, `backups/`, earlier `VCCTEST/*` records: historical.
- `VCCTEST/AUTOMATION/fixtures/PHYS.DSK`: test fixture disk.

## Binary identity and sizes ([logs/compare-disks.log](logs/compare-disks.log), [tools/compare-disks.cjs](tools/compare-disks.cjs))

- `CFSDX.BIN` (CFSDX.DSK) and `SDCX.BIN` (MEMLEAN.DSK): payload SHA-256 `e6f503c5433068ae280fa9bce7e3b9cfa8ff64a3ae7f6ebf0d7b7a624ac62e69`, 6,340 bytes, type 2, binary, 3 granules, **identical**. Only the directory entry differs.
- Every other file on the HOME disk is byte-identical to MEMLEAN except the Loader (`FOG.BAS`) and the marker in `FOG.BAZ`. Free space is unchanged (6 granules, 13,824 bytes). CFUTILS.DSK is byte-identical.

| Item | MEMLEAN | CFSDX | Change |
| --- | ---: | ---: | ---: |
| Resident FOG (`FOG.BAZ` BASIC bytes) | 17,778 | 17,778 | 0 (marker is the same length) |
| Loader (`FOG.BAS`, payload) | 8,228 | 8,230 | **+2** (one extra character in each of the two string literals on line 365; resident Loader 8,225 to 8,227) |
| SETUP, FOGOPS, GROUP, THEME, INFO, HELP | | | 0 (byte-identical) |
| `CFSDX.BIN` file / loaded image | 6,340 | 6,340 | 0 (the name is not part of the LOADM image) |

The Loader is the only module the longer name affects: it exists in BASIC memory only while it runs (start and each module return) and the +2 bytes were not otherwise assessed against a limit; the Loader loaded and ran in every VCC step above. The Loader token comparison shows exactly two lines differ (2 and 365).

## Verification (proportionate)

Unthrottled VCC, fixture-local ini, the same scenario `S` ([harness/scenario.ps1](harness/scenario.ps1), [run_pair.sh](harness/run_pair.sh)) run on MEMLEAN (baseline) and on CFSDX in parallel; both `SUMMARY failures=0` ([baseline](logs/S-baseline-MEMLEAN.log), [CFSDX](logs/S-CFSDX.log)). About 5 minutes per run.

| Check | Result |
| --- | --- |
| Packaged filename | `CFSDX.BIN` in the directory; no `SDCX.BIN` on the HOME disk (`decb dir`) |
| Binary identity | payload hashes equal (above) |
| Obsolete active references | none (audit above) |
| Cold start from SD HOME slot 1 | Loader `LOADM"CFSDX"` ran; FOG reached its main screen; SDC services status 0, signature `S`,`R`,2, ready 15 (`$7FE0`, `$7FF0-$7FF3` in bank `$3B`); 26 HOME files listed; identical state to MEMLEAN |
| Slot 0 and HOME switch | listing and state identical to MEMLEAN (the slot-0 frame hash is also identical) |
| Module reload through the Loader (Info and back) | selection, page and listing restored; services still ready afterwards. Loader line 4 takes the warm path (`THEN367`) when the services are resident, so module returns never `LOADM` this binary again; only a cold start loads it |
| Clean-exit free memory | 786 on both builds |
| Frame hashes | identical except the HOME-listing frames. The cold-start frames differ in 137 bytes inside one 7-pixel-high listing row (x 112-183, y 96-102), and a crop of both frames reads `SDCX.BIN` against `CFSDX.BIN` in the file list, as expected from the renamed directory entry |

The first complete run is the same result as the second; the second added the cold-start RAM snapshot used for the frame comparison.

## Not run

A broad regression suite (not requested). Hardware only: physical cold start from the CoCo SDC. The CoCo 3 BASIC `LOADM` of a 5-character name is unremarkable, but the physical check below covers it.

## Physical acceptance

**Accepted by Robert on 2026-12-20: all nine physical checks passed, with no failures and no unexpected behaviour.** Candidate `VCCTEST/CFSDX/CFSDX.DSK`, marker `FOG-261220.2`. Clean-exit `?MEM` 774. `UTIL.BAS` exits to BASIC as expected and `RUN"FOG:1"` resumes successfully. No further builds or VCC testing were required.

## Physical acceptance checklist (as issued)

1. Boot from the SD card with HOME in its configured slot. The Loader screen shows `Loading CFSDX.BIN...` and then FOG starts normally (no `?FM ERROR`, no "SDC initialization failed").
2. Check the build marker after exit: `FOG-261220.2`.
3. In the HOME file list, the binary appears as `CFSDX.BIN`; there is no `SDCX.BIN`.
4. Browse and mount an image, open Info and return to the same file (module reload), open Utilities and SETUP and return.
5. Clean exit and `?MEM`: expect the same as MEMLEAN for the same workload (the resident program is unchanged).
