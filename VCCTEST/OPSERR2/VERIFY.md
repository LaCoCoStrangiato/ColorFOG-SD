# OPSERR2 — cleanup and drive qualification for the FOGOPS error lookup

FOGOPS-261213.2 on top of OPSERR (d175274). Unpromoted. FOG.BAZ (FOG-261213.4) is unchanged: resident FOG 17,810.
CFUTILS.DSK, the native and INFO payloads are identical to RENDRV. Two builds gave one hash.
OPSERR2.DSK SHA-256 `39dd553b3841a90531ebfd92a126b68b01a834097a14cb347ef9244a4b8ef669`. Rebuild: `node SRC512/build.cjs --candidate OPSERR2 VCCTEST/POLISH <outdir>`.

Codex found two problems in OPSERR: the leading CLOSE ran under the normal handler (850) and could overwrite E and L or
loop, and PEEK(235) is the last I/O drive, not BASIC's default drive, so restoring it with DRIVE changed the default.

## Change against OPSERR (FOGOPS.BAZ lines 846-848 only)

    846 POKE&HADEB,189:PRINTERNO"in"ERLIN::GOTO848
    847 T1$="File operation error":ONERRGOTO846:CLOSE:T2$="ERRCODE.DAT:"+CHR$(48+HD):OPEN"I",#1,T2$:CLOSE#1:OPEN"D",#1,T2$,22:GET#1,E+1:INPUT#1,T1$:CLOSE#1
    848 POKE&HFF40,0:ONERRGOTO850:GOTO851

- The fallback title is set first, then the temporary handler is installed, then the first CLOSE. A failure anywhere in
  847 goes to 846, which logs the secondary error with the raw marker and continues to 848 and the numeric dialog.
  It does no disk operation, so it cannot re-enter itself. E and L are only read (GET#1,E+1) and are never reassigned.
- ERRCODE.DAT is qualified with the HOME drive in both OPENs (T2$ is reassigned at 852). DRIVEHD, DRIVEV and V are gone:
  the BASIC default drive and the last I/O drive are never set by the lookup.
- The OPEN "I" existence check is kept, so a missing file is not created. Motor-off (848), 189 on entry to 846 and
  the reinstated ONERRGOTO850 are retained. The post-acknowledgment CLOSE at 854 is unchanged and closes any
  channel left open by a failed lookup.

## Size

| Build | FOGOPS tokenized |
|---|---|
| RENDRV / RENTY | 8,093 |
| OPSERR | 8,258 |
| OPSERR2 | **8,248** (+155 against RENDRV, -10 against OPSERR) |

## VCC (2.1.9.3, unthrottled; part `full`, now also `OPS_WHAT=move`)

Copy or Move of FILE05.TXT from the SD source image to a full HOME image. Dialog text, E, L, the DOS default drive
($095A) and the last I/O drive (235) were read at the dialog.

| Case | Dialog | E / L | Drives |
|---|---|---|---|
| Control, RENDRV FOGOPS | `File operation error` / `ERR 28 line 120` | 28 / 120 | default 1, last I/O 1 |
| OPSERR2, ERRCODE.DAT present | `Disk Full` / `ERR 28 line 120` | 28 / 120 | 1 / 1 |
| OPSERR2, ERRCODE.DAT absent | `File operation error` / `ERR 28 line 120`; no ERRCODE.DAT created on HOME | 28 / 120 | 1 / 1 |
| OPSERR2, Move to the full disk | `Disk Full`; FILE05.TXT still present on the source image | 28 / 120 | 1 / 1 |
| HOME in slot 0: control, OPSERR, OPSERR2 | control numeric; both candidates `Disk Full` | 28 / 120 | 0 / 0 in all |

Limitations to carry into physical acceptance:

- In every VCC run the default drive and the last I/O drive were the same HOME drive, so the "last I/O differs from
  the default" case could not be reproduced. By construction the lookup now contains no DRIVE statement.
- A failing CLOSE (a dirty buffer on write-protected media) was not reproduced in VCC. The handler change removes
  any disk operation from 846; a physical write-protected HOME test is the remaining check.
- The Group Move path was exercised through the same FOGOPS COPY and Move menus (single file); a marked-group Move
  was not run. The font handler path (616 to 849) was not run.
- The return to the HOME listing after the dialog is inherited behavior (the control does the same); it is ROADMAP item 15.

## Physical checklist

1. Group Move or Copy to a full destination: title `Disk Full`, `ERR 28 line 120`; the source files remain.
2. Same with HOME's ERRCODE.DAT temporarily absent (disposable HOME copy): numeric dialog, no ERRCODE.DAT created.
3. Write-protected HOME, then an operation that errors: the dialog still appears and FOG returns after a key.
4. BASIC's default drive after leaving FOG matches RENDRV.
5. Record FOGOPS ?MEM if convenient.
