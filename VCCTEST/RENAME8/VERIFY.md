# RENAME8: RENAME editor corrections

Build FOG-261212.8 from BTNDSP (hardware accepted, e39b6d9). BTNDSP and all
earlier checkpoints are unchanged. Not promoted.

## Trace

The editor is `FOG.BAZ` lines 880-898 (key loop at 885). RENAME (line 625)
calls it and line 638 runs `RENAME F$(R) TO T$`. Only line 625 calls this copy.
`MOD.BAZ` (default font name, line 450) has its own copy of the routine, and
the `GOSUB880` in `FOGOPS.BAZ` line 114 is an unrelated FOGOPS routine.
So no other dialog shares this code. MOD's copy already carries the
BACKSPACE correction (`K=0:` in its line 888); FOG's copy did not.

### 1. BACKSPACE
With no key waiting, line 885 reaches `ELSEELSE`; the second ELSE acts as a
REM and execution falls to line 888 with the previous key code still in `K`.
After one BACKSPACE (`K=8`), every empty poll re-ran line 888 and deleted
another character until the field was empty. Fix: clear `K` after the
deletion, exactly as MOD.BAZ does:

    888 IFK=8ANDT$<>""THENT$=LEFT$(T$,LEN(T$)-1):K=0:GOTO885

Held-key behaviour is whatever INKEY$ delivers for repeated keys, as in MOD.

### 2. 8.3 validation
The input accepts any 12 printable characters except quote and colon, so
`LATOR.BINDDR` fits but gives an FN error in Disk BASIC. Line 898 now checks
the structure before returning to RENAME, and on failure plays the existing
error tone (`P0$`) and returns to the key loop with the text kept:

    898 IFT$=""THENS=0:RETURNELSEL=INSTR(T$+".","."):IFL>1ANDL<10ANDLEN(T$)-L<4THENRETURNELSEPLAYP0$:GOTO885

`L` is the position of the first dot (or one past the end when there is none).
Valid: name 1-8 characters, extension 0-3 characters. Nothing else is
imposed (no character-set rules; `ZZ.` with a blank extension is accepted by
Disk BASIC in VCC and stays accepted). `L` is the editor's blink toggle,
rewritten on the next blink, so no new variable is used. `Q` was avoided
because FOG.BAZ keeps `Q=432575` as a persistent pointer. An empty name still
cancels, and BREAK still cancels.

## Size

| Build | Resident FOG | File payload |
|---|---|---|
| BTNDSP | 17,703 | 17,706 |
| RENAME8 | 17,757 (+54) | 17,760 |

A first version with a separate line and a zero-dot fix-up cost +70; folding
the dot into `INSTR(T$+".",".")` and one line gave +54 (the `K=0:` fix is
+4). Only FOG.BAZ differs from BTNDSP; CFUTILS.DSK and native payloads are
identical. Two builds give one hash.

- RENAME8.DSK SHA-256 a2b064398263ac11ee5b2b278e1d03b30721fa424ecc9bbdb82134767c06c990
- CFUTILS.DSK SHA-256 d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092

Rebuild: `node SRC512/build.cjs --candidate RENAME8 VCCTEST/POLISH <outdir>`

## VCC verification (2.1.9.3, disposable media, focused)

Part `rename` in `harness/scenario-assign.ps1` (`RN_KEY`, `RN_NAMES`). VCC does
not update the emulated floppy's directory (known, see DRVKEY/VERIFY.md), so
the rename was run on the SD-mounted utilities image (slot 0) and the
directory read from the image afterwards.

| Check | Result |
|---|---|
| Control (BTNDSP), one BACKSPACE tap | field emptied (defect reproduced) |
| RENAME8, one BACKSPACE tap on `UTIL.BAS` | `UTIL.BA`, one character |
| `LATOR.BINDDR`, `ABCDEFGHI`, `.TXT`, `A.B.CD` | refused, editor stays open, text kept |
| `NEWA.TXT` | accepted; directory shows `NEWA    TXT`; drive, button and file selection unchanged |
| `ZZ.` | accepted; directory `ZZ` with blank extension (Disk BASIC accepts it) |
| `ABCDEFGH.TXT` (12 characters) | accepted; directory `ABCDEFGHTXT` |
| Refused name then cancel | original name `UTIL    BAS` kept; browsing context unchanged |

Not covered: BREAK on hardware (the harness Esc cancelled in one run and not
in an earlier one; the cancel check used the same routine either way), floppy
directory result (VCC limitation, see checklist), timing, other dialogs.
The MOD font-name and FOGOPS paths were not changed or tested.

## Physical checklist

1. RENAME: one BACKSPACE tap deletes one character; holding it behaves as
   you expect from other dialogs.
2. Type `LATOR.BINDDR` and Enter: refused with the error tone, text stays,
   no FN error screen.
3. Also try a 9-character name without a dot and `A.B.CD`: refused.
4. Rename a file on a physical floppy to a valid name (for example
   `NEWA.TXT`, then `ABCDEFGH.TXT`): succeeds; drive, selection and listing
   position preserved.
5. Cancel (BREAK or empty name) leaves the original name and browsing context.
6. Rename on SD slot images and mounted disks still works.
7. Clean exit: note ?MEM.
