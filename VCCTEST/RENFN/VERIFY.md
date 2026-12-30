# RENFN: RENAME relies on Disk BASIC's own filename validation

Build FOG-261212.9 from RENAME8. BTNDSP, RENAME8 and all earlier checkpoints
are unchanged. Not promoted.

## Audit findings on RENAME8

Codex approved the BACKSPACE correction (line 888, `K=0:`), kept here.
RENAME8's line 898 validator was wrong in two ways: `A.B.C` passed (the ROM
rejects the second separator) and the slash separator was not supported
(Disk BASIC accepts `.` or `/`).

## Question: can the ROM's validation be reused?

Yes. Before this change line 638 had no local handler: a bad name reached
the global handler (line 1000), whose line 1015 sends an error at line 638 to
1090 ("FOG STOPPED"). The error is `ERNO` 31, measured in VCC with
`LATOR.BINDDR` (EC=31, EL=638).

### Design

    625 R=F-OF:T$=F$(R):...:HCOLORMC,BC:GOSUB15           (editor call split off)
    626 GOSUB880:IFS=0THEN790
    638 ONERRGOTO639:RENAME F$(R) TO T$:ONERRGOTO1000:POKE&HFF40,0:S=1:GOTO790
    639 POKE&HADEB,189:IFERNO<>31THEN1000ELSEPLAYP0$:ONERRGOTO1000:POKE&HADEB,57:GOTO626
    898 IFT$=""THENS=0:RETURNELSERETURN                      (original)

- Line 625 is split so the error handler can re-enter the editor at 626
  without resetting `T$` or redrawing the dialog (+ one line).
- The local handler is active only around RENAME. On success 638 restores
  the global handler. On a handled FN error 639 restores it too.
- Entry follows the project rules: `POKE&HADEB,189` first; `57` restored
  when control returns to the GUI editor. Any error other than 31 goes to the
  global handler 1000, which still records `EC=ERNO:EL=ERLIN` (ERLIN is still
  638), so non-FN errors behave as before.
- Re-entering the editor keeps the typed text; cancel, empty name and
  success paths are unchanged.

## Size comparison (resident FOG, tokenized)

| Build | Resident | vs BTNDSP |
|---|---|---|
| BTNDSP | 17,703 | |
| RENAME8 (one-separator validator, wrong) | 17,757 | +54 |
| Validator with both separators and repeat rejection (measured, not kept) | 17,823 | +120 |
| **RENFN: local FN recovery** | **17,789** | **+86** (+32 vs RENAME8, -34 vs the validator) |

The validator measured here converted `/` to `.` in a FOR loop and added an
INSTR for a second separator. It is larger, duplicates ROM rules, and would
still need updating if Disk BASIC rules were misread. RENFN is smaller and
uses the ROM as the authority. File payload 17,792. Only FOG.BAZ differs from
BTNDSP; CFUTILS.DSK and the native payloads are identical. Two builds give one hash.

- RENFN.DSK SHA-256 41ccec757a0ae11ff871b969e553e6e99dd6dd7359163596a1134a92bbc567c4
- CFUTILS.DSK SHA-256 d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092

Rebuild: `node SRC512/build.cjs --candidate RENFN VCCTEST/POLISH <outdir>`

## VCC verification (2.1.9.3, disposable media, focused)

Run on the SD-mounted utilities image (slot 0); the directory was read from
the image afterwards. (The emulated floppy directory does not update in VCC;
see DRVKEY/VERIFY.md.) Tests ran on the build before the marker-only
`.8` to `.9` change; the final file differs by that one digit.

| Name typed | Result | Directory |
|---|---|---|
| `LATOR.BINDDR`, `A.B.C`, `A/B/C`, `A.B/C`, `ABCDEFGHI`, `.TXT` | refused by ROM, tone, back in the editor with the text intact | unchanged |
| five refusals in a row, then a valid name | all recover (no stack or handler leak seen) | |
| `ABCDEFGH.TXT` (maximum length) | accepted | `ABCDEFGHTXT` |
| `ABCDEFGH` (extensionless) | accepted | `ABCDEFGH   ` |
| `ZZ.` and `ZZ/` (blank extension, both separators) | accepted | `ZZ         ` |
| `AB/TXT` (slash separator) | accepted | `AB      TXT` |
| refusals then cancel | original name kept; browsing context unchanged | `UTIL    BAS` |

Accepted renames kept drive, button and file selection. The BACKSPACE check
from RENAME8 is unchanged code (line 888) and was not rerun here.

Notes:
- The editor holds 12 characters, so a 13-character name cannot be typed;
  excessive lengths are the 9-character name and the long extension forms.
- The one-character-too-long extension case (`ABCDEFGH.TXTX`) could not be
  typed for that reason; `LATOR.BINDDR` covers a long extension.
- Not tested: a non-FN RENAME error (for example a duplicate name) still
  reaching the global handler; this follows from `IFERNO<>31THEN1000`, but no
  test provoked one. Please include it on hardware if convenient.

## Physical checklist

1. `LATOR.BINDDR`: error tone, back in the editor with the text; edit it
   to a valid name and press Enter: renamed.
2. `A.B.C` and `A/B/C`: refused the same way.
3. Valid names: `ABCDEFGH.TXT`, `ABCDEFGH`, `ZZ.`, and `AB/TXT` (becomes
   `AB.TXT`).
4. Rename on a physical floppy, an SD slot image and a mounted disk: drive,
   selection and listing position preserved.
5. After a refusal, cancel (BREAK or empty name): original name and browsing
   context intact; another RENAME and other operations still work.
6. Optional: rename to an existing name on the same disk (not FN): ends in
   the existing error handling, not in the editor.
7. Clean exit: note ?MEM.
