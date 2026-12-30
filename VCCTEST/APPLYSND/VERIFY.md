# APPLYSND verification

Candidate `APPLYSND.DSK`: simpler Theme Manager Apply and consistent SETUP sound routing, against SNDFDBK (`2aee301`). Changed: `SRC512/SETUP.BAZ`, `SRC512/THEME.BAZ`
(generator `tools/apply-edits.cjs`, patch `applysnd.patch`). Resident FOG, Loader, native code, CFG format and HELP records are unchanged.

| | |
| --- | --- |
| SHA-256 | `ae931ec8de9b24a66df5d0927a12b3d73d4ea9f649504238970609631690a666` (two builds identical; the tested disk is the final disk) |
| Markers | `SETUP-261220.8`, `THEME-261220.13`, `FOG-261220.3` |
| SETUP.BAZ | 16,119 bytes (SNDFDBK 16,106, +13), 7 granules (limit about 16,125, about 6 bytes of headroom left) |
| THEME.BAZ | 9,943 bytes (SNDFDBK 10,076, -133), 5 granules |
| HOME | 7 free granules; resident FOG unchanged 17,664 |

## THEME
- The button reads `Apply` in browsing and editing (line 38 prints a constant); `A` is still its shortcut.
- Browsing: Apply adopts the previewed theme and returns to SETUP, unchanged.
- Editing: Apply (key, or the box) accepts a pending typed value (651; an out-of-range value is rejected as before) and falls straight into the name editor (652 now only clicks, then 653). The Save confirmation popup in rows 4-6 is gone; Cancel, BREAK and Ctrl+C in the name editor still discard the edit (910). Saving a slot (ES=1, 625-659) and adopting a theme (ES=0, 900) stay distinct.

## SETUP: reject only actual controls that are unavailable
- Silent (130): blank rows, empty space, header space, header cells beyond the configured drives (the cells under the blank drive icon), the cell beyond the last, and drive keys for buttons that are not drawn: 0 and 1 (fixed labels, not selectable), 8 and 9 (do not exist) and keys above the configured drives.
- Reject (`PLAY P0$`, 506): a drive icon row that says `None` (an absent drive), the Default Font row (text, but not a control), and the current drive's own button (225, unchanged).
- Line 205 keeps the `T>16` test on its own because BASIC's `OR` does not short-circuit (`S$(17)` would be a bad subscript); row 7 needs no test (its `S$` is empty).

## VCC (mode AP): 26 PASS, failures=0, run throttled (OPS_FAST=0)
A reject runs `PLAY P0$` in line 506/648/649 and PLAY blocks BASIC, so a background sampler of the current line number detects it; the throttled speed makes PLAY last long enough to catch (unthrottled it finished between samples). Positive controls confirm the probe: the Default Font row, the `None` row and an out-of-range Apply each gave 60-70 samples; every silent case gave 0.
- SETUP: blank row, below-list, header space, absent buttons (both rows, and the next cell), keys 9, 8, 0, 1, 7 and a valid row click are silent; Default Font and `None` rows reject.
- THEME: a field letter keeps the Apply label unchanged; Apply with no active parameter shows the name editor (no popup, `PF=0`), a typed name saves (`PlumQ`) with the colours unchanged and normal controls restored; Apply with a typed value accepts it and opens the name editor, and Cancel then discards it; Apply with an out-of-range value rejects and stays in the field; Cancel still discards edits; the Apply box while editing opens the name editor; the Apply box while browsing returns to SETUP.

## Not exercised
- The sounds themselves (audible check is Robert's), the current-drive button rejection (needs a drive above 1 in use), a failing Save on real media.
- Pressing Apply with a parameter active and nothing typed leaves that parameter's label on row 6 until the name entry ends; not tested.

## Physical acceptance checklist
1. Boot `APPLYSND.DSK`; markers `SETUP-261220.8`, `THEME-261220.13`.
2. SETUP: blank rows, empty header space, the cells under a blank drive icon, and keys 0, 1, 8, 9 make no sound. A `None` drive row, the Default Font row, and the current drive's button play "no". Valid rows and buttons click as before.
3. THEME: the button reads Apply before, during and after editing. With a theme in edit mode, Apply (or `A`, or the box) goes straight to the name field with no prompt; Enter saves; BREAK discards the edit.
4. Apply with a typed out-of-range value plays "no" and stays in the field; a valid value is accepted and then named.
5. Browsing Apply still adopts the previewed theme and returns to SETUP; Cancel and parameter editing behave as before.

## Physical acceptance

Robert physically accepted APPLYSND.DSK (SHA-256 `ae931ec8de9b24a66df5d0927a12b3d73d4ea9f649504238970609631690a666`; SETUP-261220.8 16,119 bytes and THEME-261220.13 9,943 bytes, both markers confirmed; FOG-261220.3 unchanged; SETUP 7 granules, THEME 5, HOME 7 free). All five physical checks passed. Not exercised: the current-drive button reject and a failing Save on real media.
