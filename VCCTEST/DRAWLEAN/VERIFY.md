# DRAWLEAN — redundant drawing removed from SETUP and THEME, F1 restored

**Physically accepted by Robert (see Physical acceptance below).** Unpromoted, unpushed. Baseline: hardware-accepted THEMEMOV, commit `5c798c2`. Only `SRC512/SETUP.BAZ` and `SRC512/THEME.BAZ` changed ([drawlean.patch](drawlean.patch), reproducible with [tools/apply-edits.cjs](tools/apply-edits.cjs)). Resident FOG, the Loader, native code, `FHEDIT.BAZ`, the CFG format, HELP records and Utilities are untouched.

## Candidate

| Item | Value |
| --- | --- |
| **Physical acceptance disk** | `<repo>\VCCTEST\DRAWLEAN\DRAWLEAN.DSK` (SHA-256 `7234ac40623531bd597cd8b4f8bed2cf3baa3b420f8294d78b19ff2a64a6c641`, two builds identical) |
| Companion | `VCCTEST/DRAWLEAN/CFUTILS.DSK` (`d8de9d8c…1092`, byte-identical to MEMTRIM and THEMEMOV) |
| Markers | `SETUP-261220.5` (SETUP.BAZ line 2), `THEME-261220.7` (THEME.BAZ line 2); resident FOG `FOG-261220.3` unchanged (17,664) |
| Build | `node SRC512/build.cjs --candidate DRAWLEAN VCCTEST/POLISH <empty dir>`; [BUILD.json](BUILD.json) |

## Sizes

| | THEMEMOV | DRAWLEAN | Change |
| --- | ---: | ---: | ---: |
| SETUP.BAZ (BASIC bytes) | 16,119 | **15,992** | **−127** |
| THEME.BAZ | 9,939 | **9,914** | **−25** |
| Both modules against MEMTRIM (SETUP 18,842, THEME 8,280) | −1,064 | **−1,216** | −152 |

Granules (ToolShed `decb dir`): SETUP **7**, THEME **5** (unchanged); HOME disk free 7 granules (16,128 bytes).

## Source changes

| Item | Change |
| --- | --- |
| F1 | SETUP 130: first `ON INSTR(C$,K$) GOTO` target 130 → 300. C$, the CFG format and the Ctrl+Help/FHEDIT code (line 300) are unchanged. |
| 1 | THEME 630: `SW=0:` removed, so a selection change repaints the swatch content only; the fixed frame and bevels stay. 385 (Help return) and 1005 (failed write) keep their own `SW=0`. |
| 1a | THEME 656: Enter in the name editor only blanks the editor field; the redundant `HPRINT(16,13),name` (which would leave a stray first letter without the full blank) is gone, 630 repaints the name. |
| 2 | THEME 40: the shade registers (PALETTE 10–12) are written only when a shade field changes; colour-role edits no longer write them (line 20 wrote them again anyway). |
| 3a | SETUP 100 split: `100 HCLS14`, `101 POKE&HADEB,57:T=14:…`. The warm entry (959) still enters at 100. The cold start and Colors return (972) enter at 101, because 934 already cleared the screen while the palettes were hidden. 934 is kept: without it the old screen would flash when the palettes are restored. |
| 3b | SETUP 953: the `HCOLORTC,14` and rows 4–6 clear before 100's HCLS14 removed. |
| 3c | SETUP 800: the rows 8–15 clear is **deleted**, not relocated. The existing bounded clear in 390 already covers rows 8–15 (test below), so the Help return needs nothing added. |
| 5 | SETUP 962: popup artwork is rebuilt only when MC or BC changes (it is drawn in pixel indices `C=BC`/`C=MC`/`C0`, so a shade change recolours it through the palette). |
| 6 | THEME 830/831: `830 N=1`, `831 HCOLORTC,14:FORN=N TO3…`; launch calls `GOSUB834:N=2:GOSUB831`, so the first grid row is not pasted over the artwork 834 just drew. 385 and 659 still call 830. |
| 8 | SETUP 120: `HGET(CX-6,CY)-(CX,CY+4),1` removed; every path into the main loop reaches line 85 first (125 → 70 → 85), and 123 → 608 leaves SETUP. |
| 9 | SETUP 1190 deleted (unreachable; its target 878 no longer exists in SETUP). |

Not changed, by decision: item 4 (SETUP 790 reprint) and item 7 (THEME 659 partial update), for cost against benefit.

## VCC (unthrottled; fixture-local ini; harness (retained privately), traces in logs (retained privately))

One combined scenario, mode **G**, run on the accepted THEMEMOV disk (baseline, `logs/G-THEMEMOV-baseline.trace`) and on DRAWLEAN (`logs/G-DRAWLEAN.trace`); both `SUMMARY failures=0`. The checks compare screen hashes between the two builds, so any residue or missing repaint shows as a difference. Every hash is identical (the only difference between the traces is the two F1 lines, which the baseline cannot run).

| Area | Result |
| --- | --- |
| SETUP cold entry | Lower pane (rows 8–23) and top-left hashes identical to the baseline |
| `/` Help, exit | Help opens (line 350); after exit the lower pane and top hash equal the cold-entry hashes, with the rows 8–15 clear deleted: the bounded clear in 390 covers them (3c) |
| **F1** (DRAWLEAN only) | Help opens (line 350); after exit the screen equals the cold entry |
| THEME entry | Whole-frame hash identical to the baseline (no residual SETUP text or grid artefact) |
| Swatch selection | Six arrow moves (right at the edge, down, left, up, right, down), whole-frame hash identical after each, so frame, bevels and content match a full repaint; returning to slot 8 reproduces the entry hash |
| Name editing | Ctrl+Enter, Yes, Apply, Apply, Backspace ×4, `Z`: the editor frame, the frame after the save and the frame after a following move are identical (name `Plum` → `Z`: no residual letters); `F$(8)="Z"`, `ES=0` |
| Colors chart round trip (SETUP 931 path) | Returns to THEME with `SN=TN=8`; frame identical to the baseline |
| Shade-only adoption (Plum → Lime, same `MC=15`, `BC=9`, different shades) | `P=2`, `SV=1`; SETUP frame identical; the `Save changes?` popup region (64,68)-(249,108) hash `E8180817FD290C64` equals the baseline's, which rebuilt the artwork |

## Not exercised, and notes

- Not run on this build: the failed write on real media, Ctrl+Help (unchanged code), the Apply/Cancel mouse boxes, right-button cancel and the other THEMEMOV scenarios (X, Y, Z, Q, R, S). Their code is untouched except line 40 (palette writes): mode G does not edit any colour field, so line 40 was **not** exercised under VCC; its logic only moves the three PALETTE statements into the shade branch.
- Item 2 changes timing only on the field-edit paths; hardware check: edit a shade (H/D/L) and a colour role and watch the swatch.
- The hash comparison cannot see palette register values; check on hardware that the swatch and desktop colours look as before after selection changes and after the Colors return.

## Physical acceptance checklist

1. Boot `DRAWLEAN.DSK`; markers `SETUP-261220.5`, `THEME-261220.7`. Enter SETUP: it looks as before (note the load/redraw speed).
2. Press **F1** in SETUP: Help opens as with `/`; leaving it restores SETUP completely. Ctrl+F1 still loads FHEDIT (CFUTILS mounted); `?`, `/` and the mouse (Help button) still work.
3. Enter the theme row: THEME opens as in THEMEMOV, with no erase or redraw flicker of the swatch or grid.
4. Arrow through the grid quickly: the swatch frame and bevels do not flicker, only the content changes.
5. Edit a user theme: change a shade (H, D or L) and a colour role (T, M, S, P, B) and watch the swatch follow; rename it to a shorter name and save: no leftover letters in the swatch.
6. Open the Colors chart and return; Help in THEME and return.
7. Use a theme that differs only in shade (for example Plum to Lime), then open a popup (Save changes?, drive count): the popup artwork looks as before.

## Physical acceptance

Robert physically accepted DRAWLEAN.DSK (SHA-256 `7234ac40623531bd597cd8b4f8bed2cf3baa3b420f8294d78b19ff2a64a6c641`; SETUP-261220.5 15,992 bytes, THEME-261220.7 9,914 bytes, FOG-261220.3 unchanged at 17,664). All ten hardware checks passed. SETUP 7 granules and THEME 5, unchanged. Against THEMEMOV the two modules are 152 bytes smaller (1,216 below MEMTRIM combined). F1 now opens Help in SETUP; Ctrl+Help/FHEDIT is unchanged and still not authorised for removal.

Follow-up observations for a later cleanup candidate (not implemented; see ROADMAP item 30): the Colors button is still drawn grey although it works; popup artwork refresh after theme adoption could be reduced to a border-only update.
