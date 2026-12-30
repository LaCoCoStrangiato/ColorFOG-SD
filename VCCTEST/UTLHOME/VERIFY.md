# UTLHOME — Configured Home Path

Hardware-accepted by Robert on 2026-12-19. The implementation was developed from UTLSHARE. UTLHOME is the accepted development checkpoint and remains unpromoted.

| Item | Result |
| --- | --- |
| Candidate | `VCCTEST/UTLHOME/UTLHOME.DSK` |
| Candidate SHA-256 | `6c1bb65a42511a96b108f0992a112778d49066d608c9826dec802ccab8ca81a5` |
| Matching Utilities | `VCCTEST/UTLHOME/CFUTILS.DSK`, SHA-256 `d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092` |
| Build markers | `FOGLoader-261219.4`, `SETUP-261219.3`, `FOG-261219.4` |
| Resident FOG | 17,903 bytes, byte-identical to UTLSHARE |
| Loader | 8,225 bytes, down 2 from UTLSHARE |
| SETUP | 18,842 bytes, up 1,093 from UTLSHARE |
| Other payloads | All unchanged from UTLSHARE, including native, factory CFG and Utilities |

Two `node SRC512/build.cjs --candidate UTLHOME VCCTEST/POLISH <empty-output-directory>` builds produced identical disk hashes. The contents were compared to UTLSHARE, whose HOME image is SHA-256 `24967d3dde5a2b251dd82f18bae8dd509bc2acd7d2d3f094a91931a273e88d35`. Only `FOG.BAS` and `SETUP.BAZ` changed. [Build manifest](BUILD.json) · [Source delta from UTLSHARE](utlhome.patch)

## Configuration and UI

Home Path uses 64-byte CFG record 13 at byte offset 768. Bytes 0–3 are `CF`, `1`, `13`, with the last two stored as bytes. Byte 4 is the length of the normalized absolute path. The path starts at byte 5. The five fixed 64-byte records, the twelve 32-byte theme records, and optional font provenance in 64-byte record 12 retain their existing layouts. The shipped 704-byte CFG exercises the legacy default `/FOG/` until SETUP writes the new record. Line 564 initializes record 12 with spaces when it was absent. This avoids exposing stale bytes in the skipped record and leaves an existing font record intact.

SETUP uses the available row 15, above Color Scheme. The row shows a short preview. The existing popup shows the complete path on two lines. Enter accepts an absolute path with up to 30 characters before the final slash. Repeated final slashes collapse to one, including root `/`. BREAK or F2 cancels. Use the existing Save command to persist the edit. The editor leaves directory lookup to the eventual Utilities mount. Popup frame from VCC (retained privately)

The Loader reads the setting while HOME's `FOG.CFG` is open. It publishes the length last at physical 8000 and up to 31 path bytes at 8001–8031. Cold starts and Loader entry into FOG after SETUP use the same parser. The previous SDC directory discovery calls are removed. Physical HOME leaves the published length zero. SETUP's temporary unsaved path uses `Q-32` through `Q-1` under the existing tag-84 Theme handoff. The overlay is shared with the mark table under FOG's separate packet tags. The published session path comes from the saved configuration.

## Focused VCC checks

The first editor and root checks used `SETUP-261219.1`, SHA-256 `b6e44365672edb72eb8c07a06bf32350035958918f350893cbcd524c4ef4e048`. The [initial factory-save test](logs/factory-before-padding.log) showed that Disk BASIC could expand to record 13 while leaving stale bytes in the former gap. `SETUP-261219.2` added the guarded pad at line 564. Its factory-save test hit Error 6 at line 750 when opening the return dialog. The capture had 105 bytes between array end and the reserved string boundary during recovery, and about 2,211 bytes referenced by live heap strings. `SETUP-261219.3` gives 150 bytes of SETUP's string reservation back to the BASIC stack and variable arena by changing `CLEAR2700` to `CLEAR2550`. The Loader and resident FOG bytes are identical across these builds. [Stack failure log](logs/save-stack-failure.log)

- **HOME 1, legacy CFG with font provenance, controller starting in `/PROBE`.** The Loader and SETUP defaulted to `/FOG/` and the shortcut mounted `/FOG/CFUTILS.DSK` into slot 0. The editor accepted 30 characters plus the normalized slash, rejected 31 characters without a trailing slash, normalized `////` to `/`, and preserved the value on F2 cancellation. Keyboard and mouse opened the editor. Saving `/ALT` through SETUP and returning to FOG published `/ALT/` and mounted `/ALT/CFUTILS.DSK`. Directory read-back found the saved value in record 13, with the entire theme area and font record byte-identical. Fixed records used the ordinary SETUP writer. [Editor and save log](logs/editor-save.log)
- **HOME 0, configured root.** Cold startup published `/`, and Button 6 mounted and recorded `/CFUTILS.DSK` in slot 1. SETUP also displayed `/`. The subsequent Ctrl+click stayed in SETUP's palette preview. The Theme round trip later passed on hardware. [Root and Theme attempt](logs/root-theme.log)
- **Final build, HOME 1, unextended 704-byte factory CFG.** Repeated the editor boundary, root normalization, cancellation, save, graphical return and Utilities mount checks with the controller in `/PROBE`. All passed. The return dialog opened with a measured 262 bytes between array end and the reserved string boundary. The saved CFG is 832 bytes. Read-back found 64 spaces in record 12, `/ALT/` in record 13, and the theme area byte-identical to the input. [Final VCC log](logs/final-editor-save.log)

The [preserved scenario](harness/scenario.ps1) uses the tracked FOLCLICK helper library. The original VCC run used the UTLSHARE copy, which additionally captures RAM if a wait times out.

## Physical acceptance

Robert approved acceptance on 2026-12-19. Eight planned checks passed and Robert waived the alternate valid Home Path test. The additional nonexistent Home Path test passed. Clean exit `?MEM` was **615 bytes**.

| # | Physical CoCo 3 check | Result |
| --- | --- | --- |
| 1 | Cold launch | PASS |
| 2 | Navigation independence | PASS |
| 3 | SETUP display | PASS |
| 4 | Cancel editing | PASS |
| 5 | Alternate valid Home Path | N/T, explicitly waived by Robert |
| 6 | Theme Editor round trip | PASS |
| 7 | Restore default | PASS |
| 8 | Persistence | PASS |
| 9 | Clean exit | PASS |
| Additional | Configure a nonexistent Home Path and recover from the mount error | PASS |
