# BTNRNG: range check only for button-addressed keys

Build FOG-261212.6 from BTNADR. BTNADR, EMPTYB and all earlier checkpoints are
unchanged. Not promoted.

## Finding (Codex audit of BTNADR)

BTNADR's line 190 applied `K>ND*2+1` to every key 2-7. Plain 2 and 3 are
logical-drive keys, not button addresses, so the check should not apply to
them; they belong to the lookup at line 191.

Zero-floppy boundary: with `ND=0`, `K>ND*2+1` is true for key 2, so BTNADR
rejected plain 2 before the lookup. Without the check, line 191 runs
`FORD=2TO1`, and Color BASIC executes the body once, so a label retained in
`B$(2)` would resolve. That label cannot arise normally: SETUP line 426 blanks
`B$(2*Q+2)` and `B$(2*Q+3)` whenever it reduces the floppy count, and the
factory default (line 530) is `ND=0` with blank labels. Only a hand-edited
FOG.CFG could hold that state, so no guard was added. With blank labels the
single pass finds nothing (`VAL("   ")` is 0, never 2 or 3) and falls to 130.
I did not reproduce BTNADR's behavior with a retained label; this is from
reading the code and the SETUP path.

## Change (line 190 only, plus marker)

    BTNADR: IFK>1ANDK<8THENIFK>ND*2+1THEN130ELSEIF(PEEK(342)AND64)=0THEN192ELSEIFK>3THENIFB$(K)="   "THEN130
    BTNRNG: IFK>1ANDK<8THENIF(PEEK(342)AND64)=0ORK>3THENIFK>ND*2+1THEN130ELSEIF(PEEK(342)AND64)=0THEN192ELSEIFB$(K)="   "THEN130

Routing: only button-addressed input (CTRL held with 2-7, or plain 4-7) is
range-checked, then CTRL goes to 192 and plain 4-7 reject blank. Plain 2 and 3
skip the block and reach 191. Lines 191 and 192 are unchanged.

## Size

| Build | Resident FOG | File payload |
|---|---|---|
| EMPTYB | 17,702 | 17,705 |
| BTNADR | 17,718 | 17,721 |
| BTNRNG | 17,733 (+15 vs BTNADR) | 17,736 |

Only FOG.BAZ differs from BTNADR; CFUTILS.DSK and the native payloads are
identical. Two builds give one hash.

- BTNRNG.DSK SHA-256 85bfcecef794ecb12e2d031893aedc38d09e951ccca2c9984c5fa6950e45cb37
- CFUTILS.DSK SHA-256 d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092

Rebuild: `node SRC512/build.cjs --candidate BTNRNG VCCTEST/POLISH <outdir>`

## VCC verification (2.1.9.3, disposable media, focused)

`DRV_SCEN=scenario-assign.ps1`, `-FogBytes 17733`. Zero- and one-floppy HOME
images are scratch copies made by `harness/Make-Nd.cjs`, which rewrites the
FOG.CFG drive count and blanks removed buttons as SETUP does (not archived).
New part `nd` (env `ND_COUNT`).

| Floppies | Scenario | Result |
|---|---|---|
| 0 | plain 2, 3, 4; Ctrl+2, Ctrl+4 | all rejected, no dialog, nothing changed |
| 1 | plain 2 | follows logical 2 to button 2 |
| 1 | plain 3 (unmapped), plain 4; Ctrl+4 | rejected; Ctrl+4 past range, no dialog |
| 1 | Ctrl+3, assign 3 | dialog opens, button 3 lit and browsed |
| 2 | plain 2; plain 4 | logical 2, numbered button 4 (drive 3) |
| 2 | Ctrl+3 with logical 3 on button 4, assign 3 | button 3 assigned |
| 2 | HOME on button 2 (HD poked), Ctrl+2 | no dialog, button selected |
| 2 | logical 2/3 unmapped, Ctrl+2/3; plain 2/3 | Ctrl opens dialog, plain rejected; assign works |
| 2 | Ctrl+5 blank / plain 5; Ctrl+7 unconfigured | opens and assigns / rejected; inactive |
| 2 | Ctrl+3 then Cancel, 1x | context unchanged |

Not repeated: full matrix, SD context, DRVSEL, mouse routes.

## Physical checklist

1. Plain 2 and 3 follow logical-drive mappings; plain 4-7 select configured,
   non-blank buttons only.
2. Ctrl+2-7 open Assign floppy for that button position, including blank
   configured buttons; Cancel leaves the browsing context unchanged.
3. Ctrl+digit past the configured buttons does nothing.
4. Ctrl on the HOME button selects it, no dialog.
5. After an assignment the committed transition runs (button lit, browsed).
6. If a spare setup allows, repeat 1-3 with 0 and 1 floppies configured in SETUP.
7. Clean exit: note ?MEM.
