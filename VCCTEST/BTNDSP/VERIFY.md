# BTNDSP: keyboard dispatch simplification

Build FOG-261212.7 from BTNRNG (hardware accepted, d4c9889). BTNRNG and all
earlier checkpoints are unchanged. Not promoted. A simplification only; the
intended behaviour is identical to BTNRNG.

## Change (Codex's proposal)

CTRL is read once, at line 190. A modified digit goes to a short branch that
checks the configured range and HOME protection, then opens Assign floppy.
Line 192 no longer repeats the CTRL read or the HOME-label comparison.

    BTNRNG 190: IFK>1ANDK<8THENIF(PEEK(342)AND64)=0ORK>3THENIFK>ND*2+1THEN130ELSEIF(PEEK(342)AND64)=0THEN192ELSEIFB$(K)="   "THEN130
    BTNDSP 190: IFK>1ANDK<8THENIF(PEEK(342)AND64)=0THENIFK>ND*2+1THEN130ELSEIFB$(D)=STR$(HD)+" "THEN192ELSEGOSUB8:V=D:GOTO230ELSEIFK>3THENIFK>ND*2+1ORB$(K)="   "THEN130

    BTNRNG 192: GOSUB8:IFK<2ORK>7THEN194ELSEIF(PEEK(342)AND64)=0ANDB$(D)<>STR$(HD)+" "THENV=D:GOTO230ELSE194
    BTNDSP 192: GOSUB8:GOTO194

Equivalence reasoning:
- CTRL with 2-7: out of range goes to 130; the HOME button goes to 192, then
  194 (select), as before; any other button runs GOSUB8 then the dialog
  (230), as before.
- Plain 4-7: out of range or blank goes to 130, otherwise falls to 191 and
  192, then 194.
- Plain 2 and 3: skip line 190 and resolve through the 191 lookup.
- Other keys (0, 1, 8, 9) and the mouse route to 191/192 unchanged; 192 is
  now just GOSUB8:GOTO194, which is what it did for them.
- Line 243 (K=HD:GOTO191, after None on the active button): the button found
  by the lookup always holds the HOME label, so the removed CTRL test could
  not have opened a dialog there either.

## Size

| Build | Resident FOG | File payload |
|---|---|---|
| BTNRNG | 17,733 | 17,736 |
| BTNDSP | 17,703 (-30) | 17,706 |

Codex estimated about 22 bytes; the measured saving is 30. Only FOG.BAZ
differs from BTNRNG; CFUTILS.DSK and the native payloads are identical. Two
builds give one hash.

- BTNDSP.DSK SHA-256 4ed169ba3654e4586502d022ea4cfa49b048cb0de4abe05286a7dab6d2352c26
- CFUTILS.DSK SHA-256 d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092

Rebuild: `node SRC512/build.cjs --candidate BTNDSP VCCTEST/POLISH <outdir>`

## VCC equivalence testing (2.1.9.3, disposable media, focused)

Same parts and fixtures as BTNRNG, `-FogBytes 17703`, all with 0 failures:

- Zero, one and two floppies (`nd`, scratch images from `harness/Make-Nd.cjs`):
  plain 2/3 logical, plain 4-7 numbered and blank rejected, Ctrl past the
  range rejected, Ctrl+3 assign.
- `btn3`, `btnun`, `btnhome` (HOME on button 2 by HD poke: Ctrl+2 selects, no
  dialog), `kbd5` (blank button), `kbd7` (unconfigured).
- `rootd` (SD Root after D=128, then Up-level), `sd-none` (SD context).
- `none-active`, `none-active-2` (HOME key path through 243/191) and `diff`
  (assignment to a blank button).
- Ctrl+3 then Cancel at 1x: context unchanged.

Harness note: `kbd5` hung once in the harness shell (VCC left running); I
stopped my own VCC and background task and reran it, and it passed. Not
repeated: full matrix, DRVSEL, mouse routes (lines 220-222 untouched).

## Physical checklist

1. Plain 2 and 3 follow logical drives; plain 4-7 select configured,
   non-blank buttons only; blank and unconfigured are ignored.
2. Ctrl+2-7 open Assign floppy for that button, including blank configured
   buttons; Cancel leaves the browsing context unchanged; assignment lights
   and browses the button.
3. Ctrl on the HOME button selects it, no dialog. Ctrl past the configured
   buttons does nothing.
4. SD Root and Up-level keys (8, 9) work; Ctrl-click assignment by mouse works.
5. Active None returns to HOME.
6. Clean exit: note ?MEM.
