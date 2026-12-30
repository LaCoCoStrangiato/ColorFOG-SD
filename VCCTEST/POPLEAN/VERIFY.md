# POPLEAN — shared popup artwork routine, Colors button state, "Loading Themes..." message

**Physically accepted by Robert (see Physical acceptance below).** Unpromoted, unpushed. Baseline: hardware-accepted DRAWLEAN, commit `44f1734`. Only `SRC512/SETUP.BAZ` and `SRC512/THEME.BAZ` changed ([poplean.patch](poplean.patch), reproducible with [tools/apply-edits.cjs](tools/apply-edits.cjs)). Resident FOG, the Loader, native code, `FHEDIT.BAZ`, the CFG format, HELP records and Utilities are untouched.

## Candidate

| Item | Value |
| --- | --- |
| **Physical acceptance disk** | `<repo>\VCCTEST\POPLEAN\POPLEAN.DSK` (SHA-256 `101c4067ff8e7edc16ee8c700cf5087a208a1bcb0c04d76079e445763653e2e6`, two builds identical) |
| Companion | `VCCTEST/POPLEAN/CFUTILS.DSK` (`d8de9d8c…1092`, byte-identical to MEMTRIM, THEMEMOV and DRAWLEAN) |
| Markers | `SETUP-261220.6` (SETUP.BAZ line 2), `THEME-261220.8` (THEME.BAZ line 2); resident FOG `FOG-261220.3` unchanged (17,664) |
| Build | `node SRC512/build.cjs --candidate POPLEAN VCCTEST/POLISH <empty dir>`; [BUILD.json](BUILD.json) |

## Sizes

| | DRAWLEAN | POPLEAN | Change |
| --- | ---: | ---: | ---: |
| SETUP.BAZ (BASIC bytes) | 15,992 | **16,059** | **+67** |
| THEME.BAZ | 9,914 | **9,892** | **−22** |

Granules (ToolShed `decb dir`): SETUP **7**, THEME **5** (unchanged; SETUP has about 66 bytes left below the 7-granule limit); HOME disk free 7 granules (16,128 bytes). Speed was preferred to size for the popup routine.

## Source changes

| Change | Detail |
| --- | --- |
| Shared popup routine (SETUP 840–843) | One routine; `R` (from 962) selects the work: `R=0` shade only (routine not called), `R=1` MC only, `R=2/3` BC changed. For each popup: if `R>1` the background and shadow are built with the existing `HPRINT` fill and `HDRAW` (the MC rectangle is no longer in the strings), otherwise the existing artwork is `HPUT` from its buffer; then `HLINE` draws the MC border box and `HGET` stores it back. Same page switching (`GOSUB19`/`GOTO16`), coordinates and alternate buffers (#3 tall, #2 wide). The exposed desktop corners are index 14 from `HCLS14` (rebuild) or from the `HPUT`, never redrawn. The initial artwork is still built by the Loader. |
| 962 | `R=-(MC<>U(8))-2*(BC<>U(10))`. 952 is unchanged (`IFR THENGOSUB840`). |
| 626 | `R=2` before the rebuild (the No-Save exit path always rebuilds fully). |
| Loop variable | `L` replaces `N`, so the `R=N` / `N=R` save is gone. `L` is not live at either call site: at 952 it was a finished `FORL` loop and line 123 assigns it afresh; 626 runs from 398 straight into the FOG load. `N` and the `R` flag are not touched. |
| Border colour | `HDRAW`'s `C` command persists as the foreground (as the existing `C=TC;` / `C=MC;` string endings show), and the tall template ends in `C0`. Both strings therefore end `C=MC;`, and the non-rebuild path keeps the `HCOLORMC` set at the top of 840, so `HLINE` always draws in MC. |
| Colors button (THEME 38, 665) | `HCOLOR TT-(TT-8)*ES,11`: theme text colour when `ES=0`, grey 8 while an edit session is open; the palette-11/palette-8 contrast guard is gone. `GOSUB38` added at 665 so it greys as soon as an edit session starts. Save redraws it through 659 → 630 → 20 → 28 → 38. The selected-theme guard at 837 is kept. |
| Loading message (SETUP 608) | `Loading Themes...` at column 13 (was `Loading Theme Editor` at column 10). |

Simulation (`HDRAW` interpreter, before the build): the new strings plus the `HLINE` box give 0 pixel differences against the previous routine in both templates, also when drawn over a template with a different border colour.

## VCC (unthrottled; fixture-local ini; harness (retained privately), traces in logs (retained privately))

Mode **T** (`POP3=1`), `SUMMARY failures=0`. The popup checks read the alternate HBUFF page (bank `$37`, `$C000–$DAFF` view) and the `Save changes?` popup region (64,68)-(249,108). Baselines are the DRAWLEAN-routine values recorded in `logs/T-interim-colors-and-loading-baseline.trace`.

| Check | Result |
| --- | --- |
| **BC change** (Plum, menu background 9 → 3, Use): full reconstruction | alternate page `67190CD75B70E59C` and popup region `EEF3E0822CE9BC1F`, both identical to the baseline |
| **MC-only change** (menu text/border → 5, Use): `HPUT`, `HLINE`, `HGET` | alternate page `29496D26C5EC46C8` and popup region `9DD36E1E60FFE373`, identical to the baseline; this is the first real `HLINE` rendering and it draws the border in MC |
| **Shade-only change** (highlight shade 40, Use): no reconstruction | shade table `40,61,5,57,25,9` changed; alternate page `29496D26C5EC46C8`, popup region `9DD36E1E60FFE373` and the SETUP frame `DA3BB55BBA9D47EB` unchanged |

The Colors-button transitions (enabled at entry, grey while editing and after an Apply cancel, enabled after Save and after Use, enabled after leaving and re-entering) passed on the interim build `.scratch/interim-POPLEAN.DSK`, which differed only in the popup routine; they were not repeated, apart from the same pass in this run's first rows. See `logs/T-interim-colors-and-loading-baseline.trace`.

Notes and limits:
- A matching hash does not by itself show which branch ran; the MC-only and shade-only results follow from the `R` values in 962 and the unchanged artwork, and the `HPUT` path is exercised whenever `R=1`.
- Not run: the No-Save path (626, `R=2`) under VCC, the failed write on real media, Ctrl+Help, and the other THEMEMOV/DRAWLEAN scenarios.
- The capture mode `P` (read-only popup corner pixels) and `T` are in this harness copy; the accepted DRAWLEAN harness is unchanged.

## Physical acceptance checklist

1. Boot `POPLEAN.DSK`; markers `SETUP-261220.6`, `THEME-261220.8`. From SETUP's Color Theme row, the message under the title reads `Loading Themes...`, 3 columns further right than before.
2. In THEME the **Colors** button is in the normal theme text colour; it greys as soon as you start editing a user theme (Ctrl+Enter, Yes) and stays grey through Apply and Apply-Cancel; after Save it is normal again; after leaving THEME and coming back it is normal.
3. Edit the menu background (B), Use, then in SETUP open a popup (for example X, or the drive count): the popup looks as before, with the new background.
4. Edit only the menu text/border (M), Use, and open a popup: only the border changes, the drop shadow and corners look unchanged.
5. Edit only a shade (H, D or L), Use: popups look unchanged and the colours follow the new shades.
6. In FOG, open a menu or popup after each adoption: same appearance as in SETUP.

## Physical acceptance

Robert physically accepted POPLEAN.DSK (SHA-256 `101c4067ff8e7edc16ee8c700cf5087a208a1bcb0c04d76079e445763653e2e6`; SETUP-261220.6 16,059 bytes, THEME-261220.8 9,892 bytes, FOG-261220.3 unchanged at 17,664). Both markers confirmed and all seven checks passed; Robert reports the graphical response feels much smoother overall. SETUP 7 granules and THEME 5, unchanged. Against DRAWLEAN SETUP is 67 bytes larger and THEME 22 smaller (the shared popup routine trades a little size for speed). Limits as recorded above: the No-Save path (626, `R=2`) was not run under VCC.

Separate issue found by Robert during acceptance, not part of POPLEAN: Cancel during an edit session exits THEME to SETUP; it should discard the edits and return to theme selection (ROADMAP item 31).
