# Standalone build and VCC

Run from the authoritative ColorFOG workspace root in Windows PowerShell.
The verified host uses Git, Node.js 24.19.0, ToolShed DECB 2.2, LWTOOLS
4.25 and VCC 2.1.9.3 with 6809, 512K and CoCo SDC-DOS 1.75 plus
FD-502 through the emulator MPI. Use compatible licensed or user-provided
ROMs and controller DLLs from the local emulator installation. Use
PATH for decb and lwasm or set COLORFOG_DECB and COLORFOG_LWASM to their
executable paths. The maintained runner takes an explicit VCC path.
The standalone workspace uses its own inputs and fixtures.
[Standalone verification](evidence/STANDALONE-VERIFICATION.md)

## Reproduce from pinned inputs

    node SRC512/build.cjs --candidate LOCALCHK VCCTEST/POLISH .scratch/build-local
    powershell.exe -NoProfile -File VCCTEST/AUTOMATION/VerifyRename.ps1 -Build .scratch/build-local

### Distribution build without FOG.CFG (--omit-config)

    node SRC512/build.cjs --candidate <NAME> VCCTEST/POLISH <empty output directory> --omit-config

With the explicit `--omit-config` option the HOME image ships without FOG.CFG: the file is removed from the
seed copy and its freed granules are scrubbed to 0xFF (`decb kill` frees granules but leaves their data, so a
stale copy of the configuration would otherwise stay on the image). `configSeed` and `factory` in WORK/POLISH.json
are not applied and BUILD.json records `omitConfig: true`. On first launch the loader finds no valid FOG.CFG, FOG.BAZ
fails its record check and loads SETUP, and SETUP regenerates the complete factory file (twelve themes from its compiled
DATA, Magic default, zero floppy drives, buttons 0 and 1, default font IBM.FNT, Home Path /FOG/); no save is required.
Without the option the build still seeds FOG.CFG from `configSeed` (development and test builds).

Testing a regenerated configuration needs a freed granule that holds no stale data. When a test deletes FOG.CFG from a
disk image, scrub the granules the file occupied to 0xFF before the run; otherwise an unwritten theme unit can come back
as the old data and look correct (VCCTEST/FACTORY/VERIFY.md, "Verification defects").

### Canonical release build: CFSD512 (hardware accepted)

    node SRC512/build.cjs --candidate CFSD512 VCCTEST/POLISH <empty output directory> --omit-config

This is the release build. It writes `CFSD512.DSK` (the distributed HOME image) and `CFUTILS.DSK`. **Status: physically accepted by Robert Emery on
2026-12-27** (operator-reported 8 PASS, 0 FAIL, 0 Other; annotated tag `cfsd512-261227.4-hw-accepted` on `886d004a16aa74b72109b14563406eb7e6871451`). The build identity had been authorized earlier the same day, which was not hardware acceptance. Technical acceptance is not licensing clearance or publication authorization. A build run under the name CFSD512 must reproduce `CFSD512.DSK`
`bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7` and `CFUTILS.DSK`
`a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` (these are `acceptedBuilds.CFSD512` in
`SRC512/WORK/POLISH.json`; the builder stops before writing anything if the build differs or runs without `--omit-config`).
Its inputs are the physically accepted INFODRW2 sources (Codex commit `fe36f5aa725ed6d8dbe607ef91fd3b477e3234d6`, integrated at
`33b4d4c` and `dc9db05`), Robert's verified `FOG.HLP` (`565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`,
record 70 only) and `FOGLoader-261227.4` (line 505 acknowledgment). The source commit identity is
`886d004a16aa74b72109b14563406eb7e6871451`. Other candidate names build freely, so a new candidate never has to touch the
reference hashes; advance the CFSD512 entry only on Robert's authorization and record hardware acceptance separately.

Historical identities, kept in `WORK/POLISH.json` and the records: the physically accepted INFODRW2 HOME `72bbfedd…9878`
(`VCCTEST/INFODRW2/INFODRW2.DSK`, unmodified; it differs from the build in 606 after-EOF bytes in the last granule of
`FOG.BAS` and `DISKOPS.BAZ`, where the patched-in-place image keeps residue and the builder holds 0xFF; every file payload,
chain, directory entry and the FAT are identical apart from the two files changed above); the previous canonical build
`915a5430…842f` (commit `ebd9d2d`); and NOFMT `af5cbf48…9c03` (rebuilt by commit `92cb9cc`). Verification of the three release
images and the emulator record are in `VCCTEST/CFSD512/VERIFY.md`; `VCCTEST/CFSD512/tools/verify-release.cjs` compares images
file by file.

`SRC512/DISKOPS.BAZ` is pinned to the INFODRW2 module (marker `DISKOPS-261227.1`, which keeps the NOFMT guard token for token). The pin is the SHA-256 of the LF-normalized
text (`36ce33d9a2d1030c574fdd70a21620787e29113a576a632e4692aa14f6ec9bbd`), so a Windows autocrlf checkout, whose working file is
CRLF, hashes the same; the tokenized result is identical either way. Besides the hash, the builder checks the content: line 2
must carry the pinned marker, line 430 must begin `GOTO408:` (every Format entry, at lines 97, 170 and 402, reaches line 430)
and line 408 must hold the three-line refusal notice. Repointing the pin at FACTORY's source therefore still fails, so a
later build cannot restore physical Format by accident.

BLANK.DSK is not produced by the builder. It is the verified standard image `VCCTEST/NOFMT/BLANK.DSK`
(`f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa`, from `decb dskini`: 35 tracks, empty directory, 68 free
granules) and ships as a separate release image. Git does not store the read-only attribute, so set it on the release copy
and in the release package where the archive format supports it; the write-protected image works directly as the Backup
source. The workaround applies to already sector-formatted destinations and does not low-level format raw media.

### FACTORY (historical, superseded, not for release)

FACTORY (tag `factory-261225.2-hw-accepted`, DISKOPS-261224.2) stays reproducible from its own tagged source and build
configuration, but it is superseded by NOFMT and must not be released: its Disk Operations still carries physical Format,
which erased the wrong device on hardware (`VCCTEST/SDFMT/DEFECT.md`, ROADMAP item 56). The current builder refuses its
DISKOPS source. To reproduce FACTORY, extract the tag with LF line endings (that tag pins the LF blob hash, and `git archive`
applies autocrlf conversion unless it is switched off) and build in the extracted tree:

    git -c core.autocrlf=false archive factory-261225.2-hw-accepted SRC512 VCCTEST/POLISH | tar -x -C <empty directory>
    cd <empty directory> && node SRC512/build.cjs --candidate FACTORY VCCTEST/POLISH out --omit-config

The result is `FACTORY.DSK` `ae333a2c0280ff1963945c690506ea7cb9f16d92ba10ecb0c1b211bbca1b3d71` and `CFUTILS.DSK`
`a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f`, as recorded in `VCCTEST/FACTORY/BUILD.json` and
re-checked on December 26, 2026.

Run a second build into a different scratch directory with the same
source, mode and image label to verify reproducibility. Compare disk
hashes and relate the build marker to the source commit and disk hash.
With no arguments the builder selects a fresh scratch path. It checks
both POLISH seed hashes, verifies BASIC token rows and native call
targets, checks the disk inventory and emits BUILD.json. Earlier
verification flags check their archived inputs. The --linkfix option
uses historical seeds in a disposable output tree. The normal current
build uses the POLISH pair.

| Output | Maintained source and inherited inputs |
| --- | --- |
| HOME BASIC | build.cjs retokenizes the installed module list from SRC512. Matching token rows retain the pinned payload. Changed files replace payloads on a seed copy with the same type and framing. Line 2 identifies each modified maintained BASIC module. |
| CFSDX.BIN | Named SDCX.BIN before FOG-261220.2; the rename changes only the directory entry (contents identical). The seed image still holds it as SDCX.BIN, so build.cjs renames it on the HOME disk after the payload replacement. pathtail.cjs reassembles HOST16, HGA1, INSTALL and the Up-Level slot with generated import equates. The remaining legacy bank, bootstrap and resident gate body come from the pinned package. The gate's expected checksum operands are updated from the assembled package. |
| SDCGUI.BIN | Reassembles HGP1 and SORTER, checks fixed entries and cross-bank call operands, and packs the result into the existing staging layout. |
| HOME data | Takes FOG.DAT, FOG.HLP, configuration and other support bytes from the seed. **Configuration seed:** `configSeed` in `WORK/POLISH.json` pins `RES/FOG-MASTER.CFG` (SHA-256 `baae6586e2ae6012eb2c644e43f4519f4b5041ea59ac96c9f5f015acb66d06a3`), the FOG.CFG extracted unchanged from `references/MasterCFG.DSK` (never modified), which replaces the HOME seed's FOG.CFG. It has 13 records: the settings, colour, drive (button 3 = logical drive 0 is intentional: it exercises HOME protection and reaches the second side of physical drive 0), tone and 12 theme records (themes 5-12 are the eight composite themes), record 12 (default font `IBM.FNT`) and record 13 (Home Path `/FOG/`). The build asserts the hash, 13 records, records 12 and 13 and the default font name and writes it as is, so the 704-byte seed rules and the record 12 append below apply only without `configSeed`. The normal build changes the specified physical button assignment in the copy of FOG.CFG. Every polish candidate also makes IBM.FNT the default font and distributes the fonts: build.cjs copies the seed's IBM.FNT over FOG.FNT (same type and flags, payload verified), removes COCO3.FNT, IBM.FNT, HIR.FNT, KAT.FNT and FOG.USR (no program reads it; kept in the historical seed and RES) from HOME, adds FONTS.FOG (RES/FONTS.FOG: the eight fonts as SD links to /FOG/CFUTILS.DSK, generated by VCCTEST/UTLPOL/tools/make-fonts-fog.cjs) and appends FOG.CFG record 12 (64 bytes: `CF`, 1, 12, length, `IBM.FNT`, space padded), which is reference metadata only; the font data is FOG.FNT. The seed FOG.CFG must be 704 bytes (the build asserts it) and the pinned POLISH.DSK is never modified. BUILD.json records `defaultFont` and `fontDistribution`. A Home Path other than /FOG/ needs FONTS.FOG rebuilt with the Group function; no code relocates the links. Other resources retain their seed bytes. |
| CFUTILS.DSK | The polish candidate rebuilds UTIL.BAS from SRC512/UTIL.BAS and adds the eight original fonts (COCO3, DIGITAL, HIR, IBM, ITALICS, KAT, NEWAVE, STYLE; pinned payloads in SRC512/RES, 8 granules). The other Utilities payloads stay byte-identical. A change to another loose Utilities source requires its own packaging decision and test. |
| Utilities from a floppy HOME | Opposite-side convention: with HOME on a physical floppy (logical drive 2 or 3), the Utl button selects the other side of the same physical floppy, which holds the Utilities files. FOG reads HOME's drive-table byte (`PEEK(55453+HD)`), takes the button of the opposite side (bit 6 of the byte, the same pair rule FOG uses to configure floppy buttons) and browses it through the existing button path. Nothing is searched or verified, and a side that is not configured as a button is ignored. With a single-sided drive, run the Utilities manually from another configured drive. SD HOME is unchanged (the Utilities image next to HOME, mounted from the configured Home Path). |

The pinned inputs and hashes are in SRC512/WORK/POLISH.json. INFOSPD is
the accepted 512K release baseline, with inventory and resource hashes
in SRC512/BRANCH.json. The ML README records the earlier ALOAD3-era
kernel provenance, including AR261105 END1106 and its padding/install
script. Those scripts are preserved under archive/handoff/VCCTEST-archive.
The build has proved reproducibility with pinned bytes. Reconstructing
every stage and payload without the seed images remains separate work.
[POLISH seed manifest](../SRC512/WORK/POLISH.json) · [INFOSPD provenance](BASE512.TXT) · [Native source/build notes](../SRC512/ML/README.txt)

## Verify a change end to end

1. Start from the recorded control commit and disk. Inspect the
   numbered BASIC lines, assembly callers, handoff and recovery paths.
   Update line 2 only in the modified maintained BASIC modules.
2. For source sizing, use ToolShed raw tokenization in scratch. For
   example, run decb copy -t -r with the scratch .BAZ and a new host
   output file. Compare numbered token contents apart from their
   link addresses. BASIC disk framing adds a three-byte header. Report
   program bytes separately from file bytes and granule counts.
3. Build into a new scratch path for integration and keep exact disk
   hashes. Use BUILD.json plus LWASM symbols for region sizes and
   call targets. For a BASIC-only change compare both native payloads
   byte-for-byte against the control. COLORFOG_ENTRY_STACK=1 selects
   separate diagnostics and appears in native.entryStack. Use normal
   diagnostics settings for candidate verification.
4. Use the maintained VCC launcher with a fixture-local INI and
   disposable controller media. VerifyRename exercises a visual
   check, editable input, cancellation and a real file change. Use
   RunVcc.ps1 plus a focused scenario for the feature under test.
   Check the ready state, screen, cancellation and restoration as
   well as normal completion. For drive changes exercise both HOME
   slots and physical labels that differ from GUI slot numbers.
5. Record tool settings, local media prerequisites, measured program
   size, live stack and any differences requiring hardware checks.
   Close the private emulators. Keep reusable assertions with the
   maintained automation and temporary RAM/screenshots in scratch.
   Discard fixture media after preserving unique work and relevant
   evidence.
6. A checkpoint record names the .DSK, embedded build ID, source
   commit, paired image, hashes, sizes and tested routes. Reproduce
   the pair from the recorded source and seed manifest. Robert decides
   physical acceptance, promotion and publication separately.

[Private VCC setup and tracing](../VCCTEST/AUTOMATION/README.md) · [Memory and sizing](MEMORY512.md) · [HOMELIST example](../VCCTEST/HOMELIST/VERIFY.md)

## Remaining handoff gaps

The host supplies the emulator, ROMs, controller DLLs and any media
needed to reproduce a route. Tracing relies on the VCC version and
selection of ROM and assembly start/stop addresses. Several one-off
feature scenarios survive as reports. Preserve a new focused scenario
when it demonstrates a hard-to-reproduce route. Start physical checklists
with the controls in the HOMELIST record, then add the appropriate
media, HOME mapping, cancellation and exit checks for that change.

Release-media composition, the final two-font HOME inventory,
licensing and clean-media verification remain roadmap work.
[Roadmap](ROADMAP.md)
