# RENTY: RENAME context saved in TY, not K

Build FOG-261213.2 from RENCTX. RENCTX and all earlier checkpoints are
unchanged. Not promoted. The global FN handler (approved) is unchanged.

## Finding (Codex review of RENCTX)

RENCTX held `OF` in `K` across `GOSUB70` at line 791. When a disk image was
mounted through FOG, the saved-path caption (line 53) calls through 174/175,
and line 175 sets `K=PEEK(32736)` (the native operation status, normally 0).
`OF` was then restored as 0 with `F` still a later-page index.

TY is written only at line 194 (drive transition, before it is read at 225)
and initialised at 910; nothing in the 70, 57/80/81/63-67, 20, 53, 174/175,
1170 chain touches it. Its meaning at 194/225 is re-established by 194 on
every use.

## Change (line 791)

    RENCTX: ...ELSEV=F:K=OF:GOSUB70:F=V:OF=K:GOSUB1170:GOTO125
    RENTY:  ...ELSEV=F:TY=OF:GOSUB70:F=V:OF=TY:GOSUB1170:GOTO125

Only that and the line 2 marker (.1 to .2) changed. Preserved: the existing
directory reread and redraw.

## Size

| Build | Resident |
|---|---|
| BTNDSP | 17,703 |
| RENCTX | 17,759 |
| RENTY | 17,761 (+2 against RENCTX, +58 against BTNDSP) |

The two bytes are the extra character in each of the two `TY` references.
File payload 17,764. Only FOG.BAZ differs from RENCTX; CFUTILS.DSK and the
native payloads are identical. Two builds give one hash.

- RENTY.DSK SHA-256 7ee96cf4ad8b824f170105c2ab74f8d83251568c951861a512d2abe4103d0c65
- CFUTILS.DSK SHA-256 d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092

Rebuild: `node SRC512/build.cjs --candidate RENTY VCCTEST/POLISH <outdir>`

## VCC verification (2.1.9.3, disposable media, focused)

A disposable 50-file image (`harness/Make-ManyFiles.cjs`, F01.TXT-F50.TXT)
sits at the SD card root as MANY.DSK. After startup the harness mounts it
through FOG's SD browser (key 8, Right, Right, Enter), then presses Down 30
times to reach F49.TXT (F=49, OF=36, later page). Part `rename` with
`RN_MOUNT=1 RN_DOWN=30`.

| Check | Result |
|---|---|
| Saved mounted-image path present | yes: DR 0, saved path length 47, path starts `MANY.DSK` |
| Control, RENCTX (K scratch), rename F49 | fails: Error 8 at line 126 after RENAME (OF restored as 0) |
| RENTY, `LATOR.BINDDR` then `ABCDEFGH.TXT` | FN refused with the editor kept, then renamed; F=49, OF=36 unchanged; row 13 shows `ABCDEFGH.TXT`; directory entry 49 = `ABCDEFGHTXT` |
| RENTY, `AB/TXT` | renamed; F=49, OF=36; row 13 shows `AB.TXT` |
| Selection bevel | pixel hash of the bevel top and bottom lines before and after is identical (BX 6, BY 126) |
| RENTY, `A.B.C` then cancel | complete context unchanged |

Not repeated, per instruction: the global FN handler matrix. The FF and HM
paths are not part of RENAME (FF collections and HM native browsing do not
reach it). Esc did not cancel in VCC; cancel used the empty-name path.

## Physical checklist

1. Mount a multi-page disk image from the SD browser, go to a later page,
   select a non-first file, RENAME it: the new name appears in the same
   slot; page, selection and bevel unchanged.
2. Repeat on a physical floppy and an image mounted before startup.
3. Invalid names (`LATOR.BINDDR`, `A.B.C`, `A/B/C`) then a valid one.
4. Cancel on a later page changes nothing; duplicate name still ends in the
   normal error screen.
5. Clean exit: note ?MEM.
