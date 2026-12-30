# Files Color FOG writes to HOME

Source-inspection record (OPSERR2 tree, FOG-261213.4 / FOGOPS-261213.2), kept for the future User Guide.
No VCC or hardware verification. HOME must be writable media (see ROADMAP item 16).

## Inventory

| File | Written by | When |
|---|---|---|
| `FDRV.SWP` | `FOG.BAS` 28-29 (cold start); `SETUP` 584-586 | every cold start; every configuration save |
| `FSET.SWP` | `FOG.BAZ` 86-89 (mark a file) and 94 (clear marks); `FOGOPS` 112 and 801 (job header) | marking files; starting Copy, Move or Kill from the popup; start and finish of each job |
| `FOG.SWP` | `GROUP` 31-40 | opening a `.FOG` collection (staging copy that FOG then browses) |
| `<name>.FOG` | `GROUP` 62-72 | creating a group |
| `FOG.CFG` | `SETUP` 486, 550-560; `THEME` 625-628; `FOGOPS` 609 | creating or saving configuration; saving a theme; installing a default font |
| `FOG.FNT`, `FOGNEW.TMP`, `FOGOLD.TMP` | `FOGOPS` 606-608 | default-font install |
| `FOG.HLP` | `FHEDIT` (Utilities) | Help editing |

`FPATH.SWP` appears only in FOG's hidden-name filter and has no producer. Browsing, drive assignment, INFO, HELP,
temporary font loading (`LOADM`) and reading a `.FOG` listing do not write to HOME. Drive assignments reach disk only
through a SETUP save (`FOG.CFG` and `FDRV.SWP`).

## Expected behavior on write-protected HOME (source inspection)

- Cold start stops at `FOG.BAS` 29 with `Error 30 in line 29`.
- Marking files, and Copy, Move or Kill from the popup, stop FOG at `FOG.BAZ` 89 (`Error 30 in FOG 89`).
- A SETUP save reports `Write Protect error in n` and returns to SETUP; a THEME save exits to BASIC (`THEME ERR 30`).
- Default-font install, and errors inside FOGOPS, reach the FOGOPS error dialog.
- Opening a `.FOG` collection reaches the GROUP error handler ("Group operation stopped").
All of these are consequences of the writable-HOME requirement, not separate defects.

## Limitations carried forward

- Error 30 (`Write Protect`) is assumed for a protected disk; an SD-mounted HOME image may report protection differently.
- Whether a failed `PUT` or `CLOSE` on a dirty random-file buffer can be retried by a later `CLOSE` is unconfirmed.
  See ROADMAP item 13.
