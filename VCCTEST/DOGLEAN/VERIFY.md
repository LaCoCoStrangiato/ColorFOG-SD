# DOGLEAN build record (compacted integrated candidate; physically accepted 2026-12-24)

DOGFIN plus Codex's resident FOG compaction (seven changes and the optional line 1021 wording, all approved by Robert). Only `FOG.BAZ` differs from DOGFIN; `CFUTILS.DSK` is byte-identical to DOGFIN's. DOGFIN stays intact as the functional reference (`VCCTEST/DOGFIN/`, source snapshot `DOGFIN/FOG.BAZ.source`), with DOGKEY and DOGCMP as earlier checkpoints.

Rebuild (repository root): reproduce the DOGFIN source (see `VCCTEST/DOGFIN/VERIFY.md`), run `node VCCTEST/DOGLEAN/tools/compact-edits.cjs`, then `node SRC512/build.cjs --candidate DOGLEAN VCCTEST/POLISH <empty dir>`. Three builds were identical.

| | |
| --- | --- |
| DOGLEAN.DSK | `<repo>\VCCTEST\DOGLEAN\DOGLEAN.DSK`, SHA-256 `7181945730ce0bd46b1ee4df2ecd3178e7bc26c7fbceebf58e32d725ed08af0f` |
| CFUTILS.DSK | `<repo>\VCCTEST\DOGLEAN\CFUTILS.DSK`, SHA-256 `725f898c379a41238e4eefe4bfbbe811d0e432457b6f855fa5c78d5a525f2d78` |
| Free granules | HOME 4, CFUTILS 44 (unchanged) |
| Markers | FOG-261224.8; unchanged FOGLoader-261224.2, DISKOPS-261224.2, SETUP-261224.1, THEME-261224.1, FOGOPS-261223.3, GROUP-261201.1, HELP-261209.1, INFO-261205.1, UTIL-261222.2, FHEDIT-261224.1 |
| Resident FOG.BAZ | **18,046** tokenized bytes, 8 granules (DOGFIN 18,145) |

## Actual tokenized savings (measured edit by edit with decb)
| Change | Lines | Saved (Codex estimate) |
| --- | --- | ---: |
| FNX/FNY inlined, both DEFs removed | 28, 505, 515, 750, 760, 980 | 26 (26) |
| DISKOPS hand-over without the GL poke | 1156 | 24 (24) |
| Retired `D$(10)=""` | 931 | 10 (10) |
| `F=SGN(FC):RETURN` | 79 | 8 (7) |
| One `RK=0` for new keys | 1398-1400 | 13 (6) |
| `V=DN` removed | 1161 | 5 (5) |
| `Q=1-HD` in the SD HOME branch | 1311 | 3 (3) |
| "File operation error" -> "File error" | 1021 | 10 (10) |
| **Total** | | **99** (91 + 8 more in lines 79 and 1398-1400) |

The two removed DEF FN records also free 14 bytes of live BASIC storage (not measured separately; included in the clearance below).

## Focused VCC evidence (VCC 2.1.9.3, real-time speed, new behavior only)
- **Joystick menu paths:** the file menu (505/515) selection followed the pointer (S 3 -> 4 -> 3); the Yes/No popup (750/760) followed it (S 1 -> 2 -> 1); No returned the same context. Pointer initialization (28) is exercised by every pointer-aimed step; its mapping was already shown by the Ctrl+I Close return.
- **Keyboard dispatch:** tap/hold arrows, Shift+Up/Down paging, Shift+Left/Right, plain Q (twice) inactive, Ctrl+Enter marking, X confirmation and No, F2 menu, Ctrl+Q immediate exit: all pass as in DOGFIN. Plain I does nothing; Ctrl+I opens Disk Information and Close returns to the same file, page and three marks.
- **Utilities shortcut (1311):** key 6 listed CFUTILS (UTIL.BAS first) with HOME in slot 1 (mounted in drive 0) and with HOME in slot 0 (mounted in drive 1).
- **DISKOPS hand-over (1156):** DISKOPS loaded; while it ran GL was 01000001 (state 1, palette bit preserved) and Close restored FOG with marks intact.
- Test-script corrections along the way (not product defects): the popup test started with the pointer at the right edge (CX=319) and compared frames that included the moved pointer.
- Not repeated: any DOGFIN, DOGCMP, KEYRPT or DISKOPS test beyond the above.

## Memory (diagnostic build, `COLORFOG_ENTRY_STACK=1`; min S $732C minus ARYEND)
| State | DOGFIN | DOGLEAN |
| --- | ---: | ---: |
| idle | 350 | 463 |
| source | 329 | 442 |
| file5 | 301 | 414 |
| popup | 294 | 407 |
| marked | 287 | **400** |
| paging | 287 | 400 |
| Disk INFO window and after Close | 287 | 400 |
| after Help (4 pages, Enter to return) | not sampled | 400 |

Lowest sampled **400 bytes**: 144 above the 256 native guard, 16 above the 384 planning margin, 8 above Codex's 392 projection. Resident 18,046 is above the 17,800 ceiling, which is not a requirement for this release.

## Physical acceptance

**DOGLEAN PHYSICAL ACCEPTANCE** (report by Robert Emery, December 24, 2026; acceptance authority: Robert Emery)

- Marker: FOG-261224.8
- HOME: VCCTEST/DOGLEAN/DOGLEAN.DSK
- SHA-256: `7181945730ce0bd46b1ee4df2ecd3178e7bc26c7fbceebf58e32d725ed08af0f`

1. PASS: Cold boot: confirm FOG-261224.8, normal HOME listing and four free granules.
2. PASS: Joystick/mouse file menu navigation.
3. PASS: Exit popup: pointer selection and right-click cancellation.
4. PASS: Directional keys: single taps and held repeat.
5. PASS: Shift+Up/Down paging; Shift+Left/Right endpoints.
6. PASS: Drive digits and Ctrl+Enter marking.
7. PASS: Plain I inactive; Ctrl+I opens Disk INFO.
8. PASS: Disk INFO Close preserves selection, page, marks and LIST button.
9. PASS: Disk INFO on SD, physical floppy and OS-9.
10. PASS: Backup and Format popup appearance and wording.
11. PASS: Utilities shortcut with SD HOME.
12. OTHER: Utilities shortcut with physical floppy HOME. Waived test.
13. PASS: FHEDIT launches from CFUTILS.
14. PASS: Recoverable File error popup and diagnostics.
15. PASS: Plain Q inactive; X confirmation; Ctrl+Q immediate exit.
16. PASS: Clean exit to BASIC without unexpected line 999 stops.

- **Result: 15 PASS, 0 FAIL, 1 OTHER (waived).**
- **Clean-exit `?MEM`: 499 bytes.**
- **Observations:** Overall great. "Not new behavior, but when I hit Shift+Left, even if I'm on the first page, the whole directory is refreshed."

Context recorded by the project (not part of the report): the minimum measured native-entry clearance was **400 bytes** (the diagnostic VCC sweep above; hardware has no equivalent probe). FHEDIT launching on hardware (item 13) was its first run after the message cleanup and the new builder entry; VCC had only tokenized it.

The accepted checkpoint is tagged `doglean-261224.8-hw-accepted`. Resident FOG (FOG-261224.8, 18,046 bytes) is **frozen for the initial public release**, except for genuine release-blocking defects. The 17,800-byte planning ceiling was not a requirement for this release; the measured clearance of 400 bytes (256-byte guard unchanged) is the acceptance basis.

### Deferred optimization (recorded, not changed)
Shift+Left re-reads and redraws the directory even when the selection is already at the first entry (Robert's observation above, existing behavior). A future review should avoid that refresh when the selection is already at the requested endpoint, and should consider the equivalent Shift+Right case at the last entry. No code was changed. See ROADMAP item 47.
