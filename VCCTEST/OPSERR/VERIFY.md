# OPSERR — English error description in the FOGOPS file-operation dialog

FOGOPS-261213.1 on top of RENDRV (db8b622, hardware accepted). Unpromoted. FOG.BAZ (FOG-261213.4) is unchanged,
so resident FOG stays 17,810. Only FOGOPS.BAZ differs; CFUTILS.DSK and the native and INFO payloads are identical
to RENDRV (BUILD.json compared). Two builds gave one hash. OPSERR.DSK SHA-256 `82c24fbd30c823a4214b205269641e9e0c96e9517dd3a1f0c36475b7f63ebb0b`.

Rebuild: `node SRC512/build.cjs --candidate OPSERR VCCTEST/POLISH <outdir>`.

## Existing architecture

ERRCODE.DAT on HOME holds 51 records of 22 bytes; the record for an error is ERNO+1 (28 = "Disk Full").
SETUP (1001) and MOD (1000) read it with OPEN "D",#1,"ERRCODE.DAT",22 : GET#1,E+1 : INPUT#1,T$ after DRIVE HD.
FOGOPS printed numbers only: line 850 (marker, E, L) -> 849 -> 851/852 dialog "File operation error / ERR n line L".
Line 849 is also reached from the font handler (616), so the lookup covers that path as well.

## Change (FOGOPS.BAZ only)

    846 POKE&HADEB,189:PRINTERNO"in"ERLIN::CLOSE:GOTO848
    847 CLOSE:T1$="File operation error":V=PEEK(235):ONERRGOTO846:DRIVEHD:OPEN"I",#1,"ERRCODE.DAT":CLOSE#1:OPEN"D",#1,"ERRCODE.DAT",22:GET#1,E+1:INPUT#1,T1$:CLOSE#1
    848 POKE&HFF40,0:DRIVEV:ONERRGOTO850:GOTO851
    849 IF FT THENFT=0:KILL"FOGNEW.TMP":GOTO847ELSE847
    852 T2$="ERR"+STR$(E)+" line"+STR$(L):T3$="Press a key":GOSUB15     (T1$ literal moved to 847)

- E and L are saved at 850 (and 615) before any lookup; 852 still shows `ERR n line L` beneath the English title.
- The raw marker and its text-screen log at 850 are untouched. The lookup's own failure handler (846) restores
  189, logs its own marker line, closes files and continues, so a failed lookup never re-enters 850 and cannot
  overwrite E/L or loop.
- The title is preset to "File operation error"; INPUT assigns T1$ only on success, so every failure mode
  (missing file, unreadable HOME, record past the end, bad data) leaves the numeric dialog.
- `OPEN "I"` first: Disk BASIC creates a missing file on OPEN "D", so a missing ERRCODE.DAT would otherwise leave
  a stray empty file on HOME. The check costs 26 bytes.
- V holds the DOS current drive (PEEK(235)) before DRIVE HD and is restored afterwards, with the motor-off
  POKE&HFF40,0. V is unused elsewhere in FOGOPS.

## Memory (FOGOPS loads in place of FOG and has its own arena)

| Build | FOGOPS tokenized |
|---|---|
| RENDRV / RENTY | 8,093 |
| OPSERR | **8,258** (+165) |
| Same without the OPEN "I" check (measured, not kept) | 8,232 (+139) |

FOGOPS replaces the 17,810-byte resident FOG while it runs, so it is not under the resident ceiling; the 165 bytes
are small beside the roughly 9,500 bytes that FOG's program occupies and FOGOPS does not. It is not otherwise
constrained, but it runs with its own variables, so the module loads and runs as before (VCC below).

## VCC (2.1.9.3, unthrottled, disposable media; part `full` in harness/, Make-Full.cjs fills the free granules)

Single COPY of FILE05.TXT from the SD source image to a full HOME image.

| Case | Dialog |
|---|---|
| Control, RENDRV FOGOPS, HOME full | `File operation error` / `ERR 28 line 120` / `Press a key` |
| OPSERR, HOME full, ERRCODE.DAT present | `Disk Full` / `ERR 28 line 120` / `Press a key`; E=28, L=120 intact; V=1 |
| OPSERR, ERRCODE.DAT missing and HOME full | `File operation error` / `ERR 28 line 120`; no error loop; no ERRCODE.DAT created |

After the dialog a key returns to FOG. The return to the HOME listing (instead of the source context) is the
established error-return behavior: the control shows the same result, so the part's context comparison reports
the same differences for control and candidate.

Not covered: a Group Move (the same line 120 and handler), the font handler path (616), an unreadable
(not merely missing) HOME disk, and a failure of the OPEN "D" step after a successful "I" check.
A test without the OPEN "I" check on a full disk did not create a file (inconclusive, the disk had no room);
the check is kept because Disk BASIC creates a missing file on OPEN "D".

## Physical checklist

1. Group Move (or Copy) of files to a full destination: the dialog title reads "Disk Full" with `ERR 28 line 120`.
2. Any other file operation error that reaches the dialog shows its description when HOME has ERRCODE.DAT.
3. With HOME's ERRCODE.DAT temporarily absent (disposable copy), the numeric dialog appears and no ERRCODE.DAT is created.
4. After dismissing the dialog FOG returns as before and the drive state is correct.
5. Record FOGOPS ?MEM if convenient.
