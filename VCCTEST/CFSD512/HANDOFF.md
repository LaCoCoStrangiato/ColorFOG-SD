# CFSD512 reference-build handoff (for Codex and Claude App)

For the final technical documentation review. Evidence: [VERIFY.md](VERIFY.md), [BUILD.json](BUILD.json), [inventory.txt](inventory.txt). Status: **physically accepted by Robert Emery on December 27, 2026** (operator-reported 8 PASS, 0 FAIL, 0 Other; initial `?MEM` 22824, final 499, different initialization states). Annotated tag `cfsd512-261227.4-hw-accepted` on `886d004a16aa74b72109b14563406eb7e6871451`. Technical acceptance is not licensing clearance (PAL.BIN permission unresolved) and not publication authorization; nothing has been pushed or published.

## Identity

- Source commit `886d004a16aa74b72109b14563406eb7e6871451` (`candidate/cfgtrim`); build command `node SRC512/build.cjs --candidate CFSD512 VCCTEST/POLISH <empty directory> --omit-config`.
- `CFSD512.DSK` `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7` (HOME, no FOG.CFG, 22 files, 4 free granules).
- `CFUTILS.DSK` `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` (13 files, 44 free; the name must stay, FOG.BAZ and FONTS.FOG link `/FOG/CFUTILS.DSK`).
- `BLANK.DSK` `f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa` (0 files, 68 free; ship read-only; used directly, write-protected, as the Backup source).
- Markers: FOGLoader-261227.4, FOG-261224.8, SETUP-261225.2, THEME-261225.2, GROUP-261201.1, FOGOPS-261223.3, HELP-261209.1, INFO-261224.1, DISKOPS-261227.1; CFUTILS: UTIL-261222.2, FHEDIT-261225.2.
- HELP text `FOG.HLP` `565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`.

## Lineage

NOFMT (`nofmt-261226.2-hw-accepted`, Format disabled everywhere) → INFODRAW (Disk INFO draws its frame directly; Robert's Loader splash and credits) → INFODRW2 (shorter Loader delay; **physically accepted December 27, 2026**, HOME `72bbfedd…9878`, kept unmodified) → CFSD512 (INFODRW2 sources + Robert's verified HELP text + final Loader acknowledgment). Final differs from INFODRW2 only in `FOG.BAS` lines 2 and 505 and `FOG.HLP` record 70.

## For the documentation

- **Format is unavailable** on every target (notice "Format not available. / Use BACKUP with / BLANK.DSK instead."); to prepare a destination, run Backup with the write-protected `BLANK.DSK` onto an already sector-formatted, expendable floppy or Gotek image. It does not low-level format raw media. The README line that says CoCo DOG can format supported targets needs reconciling.
- **Memory map:** the Disk INFO artwork cache is removed; banks `$2B–$2D` (`$56000–$5BFFF`, 24 KiB) are unallocated and were observed unchanged. DISKOPS 15,719 tokenized bytes, Loader 8,114, resident FOG 18,046 (unchanged). Final `?MEM` after a clean exit was 499 on SD (hardware, INFODRW2) and in the emulator.
- **Loader:** the post-selection delay ends after 86 polls (about 2 s); F2 or right-click opens the module chooser (FOG, Setup, Restart); Space or left-click skips the delay. Space may need a second press (INKEY$ is evaluated twice per poll).
- **Accepted release limitations:** Ctrl+F1 HELP editing is unsupported with a physical-floppy HOME (FC errors at SETUP line 300 and FOG line 309, even with CFUTILS mounted in SDC drive 0) and terminates FOG when CFUTILS is not mounted; public documentation must state that HELP editing requires SD HOME and CFUTILS already mounted in the other SDC drive (ROADMAP item 51). Deferred GUI improvements: ROADMAP item 60.
- **Open, separate from this build:** PAL.BIN redistribution permission (unresolved; adapted from The Rainbow, January 1987, no redistribution terms found); FOG.USR is not in any release image but is present in the private build seed and in earlier tracked images; the SDC firmware write-protect status bug (Darren Atkinson) and the VCC Backup/Verify mismatch and the physical Format wrong-target defect are unrelated to each other (ROADMAP items 56 and 57).
- **Items for a deliberate decision:** acknowledgment and licence wording; the read-only attribute on `BLANK.DSK` in the release ZIP; a `LICENSE` file (the Loader splash states the MIT licence).

## Physical acceptance coverage

Reported and passed: first launch with automatic Setup, leaving Setup to a Magic desktop, HELP page 1 (release date and record 70) with return, Disk INFO (rendering, information, return, Magic highlighting), the Format notice, a Ctrl-forced Loader launch with the revised scrolling acknowledgments and normal splash, a warm start without reset, and a clean exit. **Not reported on this image:** Backup cancel, F2/right-click chooser and Space/left-click bypass (accepted earlier on INFODRW2, code unchanged), a physical-floppy HOME run, FHEDIT, hardware timings, other HELP contexts. The Space-press timing finding was not tested on hardware. The accepted HELP header line `ColorFOG SD            12/31/2026` is existing record content. See VERIFY.md.
