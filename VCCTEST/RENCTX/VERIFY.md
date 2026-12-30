# RENCTX: global FN recovery and RENAME context preservation

Build FOG-261213.1 from RENFN. RENFN, BTNDSP and all earlier checkpoints are
unchanged. Not promoted.

## 1. FN recovery moved into the global handler (Codex's proposal)

The ROM keeps the ON ERR destination after a trap and resets the stack, so
no local handler is needed. Line 1000, after the EX guard, now recognises the
RENAME filename error:

    1000 POKE&HADEB,189:IFEX THEN1090ELSEEC=ERNO:EL=ERLIN:IFEC=31ANDEL=638THENPLAYP0$:POKE&HADEB,57:GOTO626
    638  RENAME F$(R) TO T$:POKE&HFF40,0:S=1:GOTO790       (original again)

Line 639 and both ON ERR switches at 638 are gone. EX is not set on this
path (1008 is skipped), so later errors still reach the handler normally.
Disk BASIC remains the only filename validator; the approved BACKSPACE
correction (line 888) is kept.

## 2. Successful RENAME keeps the browsing context

Cause: only RENAME takes the `S=1` branch of line 791 (every other caller
uses `S=0`), and that branch ran `OF=0:F=1:BX=6:BY=62` before re-reading the
directory (`GOSUB70`, which also sets `F=1:OF=0`). Fix, reusing the existing
re-read (121) and redraw (1170) routines:

    791 ...IFS=0THEN125ELSEIFFF THENGOSUB57:GOTO125ELSEV=F:K=OF:GOSUB70:F=V:OF=K:GOSUB1170:GOTO125

- `V` and `K` are scratch variables not touched by the 70/1170 chain; no new
  variable. `BX`/`BY` (the selection box) are no longer reset, so they keep the
  position of the selected row.
- RENAME renames the directory entry in place, so the file keeps its index;
  restoring `F` and `OF` re-selects the same file on the same page.
- The cancel path (`S=0` to 125) is unchanged. The native SD presentation
  (HM) path is unchanged.
- The mounted-disk (`FF`) path re-draws from its swap listing without a
  re-read, as before; it now keeps page and selection too. That listing was
  not exercised (see limits).

## Size (resident FOG, tokenized)

| Build | Resident | Change |
|---|---|---|
| BTNDSP | 17,703 | |
| RENFN | 17,789 | +86 vs BTNDSP |
| 1. global-handler consolidation only | 17,747 | -42 vs RENFN (Codex estimated 17,748) |
| 2. plus context correction (RENCTX) | 17,759 | +12 for the context fix |

RENCTX: +56 against BTNDSP, -30 against RENFN. File payload 17,762. Only
FOG.BAZ differs from RENFN; CFUTILS.DSK and the native payloads are identical.
Two builds give one hash.

- RENCTX.DSK SHA-256 abb69031608cfd0bb04d11160c9a92dd3e416a1778cf387c6d467ed825b5afb9
- CFUTILS.DSK SHA-256 d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092

Rebuild: `node SRC512/build.cjs --candidate RENCTX VCCTEST/POLISH <outdir>`

## VCC verification (2.1.9.3, disposable media, focused)

Disposable 50-file SD-mounted image made by `harness/Make-ManyFiles.cjs`
(F01.TXT to F50.TXT) as slot 0; 30 Down presses put the selection on
F49.TXT (F=49, OF=36, a later page). Directory read back from the image.

| Check | Result |
|---|---|
| Control (RENFN), rename F49 to `AB/TXT` | selection reset to F=1, OF=0 (defect reproduced) |
| RENCTX, `LATOR.BINDDR`, `A.B.C`, `A/B/C` (three FN errors in a row), then `AB/TXT` | each refused with tone, editor kept with text; then renamed; F=49, OF=36 unchanged; directory entry 49 is `AB      TXT` |
| RENCTX, `ABCDEFGH.TXT` | accepted; displayed name in row 13 is `ABCDEFGH.TXT`; F=49, OF=36 |
| `A.B.C`, `.TXT` then cancel (later page) | complete context unchanged (all fields compared); name unchanged |
| Duplicate name `F02.TXT` | ERNO 33 at line 638 goes to the normal global handler (stop screen), not the editor |
| One BACKSPACE tap (every run) | removes one character |

Limits:
- The selection box position was not inspected visually; `BX`/`BY` are kept
  rather than recomputed, and `F`/`OF` were verified.
- The mounted-disk (`FF`) listing and the native SD presentation (HM) path
  were not exercised. The `FF` path no longer resets `F`/`OF` but still draws
  from its swap listing, which this change does not refresh.
- Esc did not cancel in VCC in these runs; cancel used the empty-name path
  (the same `S=0` return). BREAK on hardware is in the checklist.
- Floppy directory read-back is not possible in VCC (known limitation).

## Physical checklist

1. On a disk with more than 24 files, move to a later page, select a
   non-first file, RENAME to a valid name: the new name shows, and the page,
   selection and drive/button are unchanged.
2. Several invalid names in a row (`LATOR.BINDDR`, `A.B.C`, `A/B/C`): each
   plays the tone and returns to the editor with the text; then a valid
   name succeeds.
3. Cancel (BREAK or empty name) on a later page: nothing changes.
4. Rename to an existing name: ends in the normal error screen, as before.
5. Rename on a physical floppy, an SD slot image and a mounted disk (check
   the mounted-disk listing shows the new name and note any difference).
6. One BACKSPACE tap deletes one character.
7. Clean exit: note ?MEM.
