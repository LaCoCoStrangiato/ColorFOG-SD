# EMPTYB: Ctrl+digit assignment on an empty configured button

Build FOG-261212.4 from ASSIGN3 (hardware accepted, c70619d). ASSIGN3 and all
earlier checkpoints are unchanged. Not promoted.

## Finding

Mouse Ctrl-click already reached Assign floppy for an empty configured
button: line 221 sets `K=1` for any non-HOME, non-SD button, and line 220
already rejects positions past `ND*2+1`. The keyboard route did not. Line 190
sent every empty button (`B$(K)="   "`) to 130 before line 192 could test the
modifier, so Ctrl+4..7 on an empty button did nothing.

## Change

One test in line 190, plus the line 2 marker:

    before: IFK>3ANDK<8THENIFK>ND*2+1ORB$(K)="   "THEN130
    after:  IFK>3ANDK<8THENIFK>ND*2+1ORB$(K)="   "AND(PEEK(342)AND64)<>0THEN130

An empty button is rejected only when CTRL is not held (bit 6 set; same mask
line 192 uses). With CTRL held the key falls into 192, which already opens
the dialog unless the button is HOME. No new handler. Unconfigured positions
(`K>ND*2+1`) stay rejected either way. Keys 2 and 3 are logical drives, not
buttons, and are unchanged.

## Size

| Build | Resident FOG | File payload |
|---|---|---|
| ASSIGN3 | 17,686 | 17,689 |
| EMPTYB | 17,702 (+16) | 17,705 |

Only FOG.BAZ differs from ASSIGN3 (the other 25 files, including the native
payloads and CFUTILS.DSK, are identical). Two builds give one hash.

- EMPTYB.DSK SHA-256 0b041b62f3403120cc3335b4b7c5eaf464a81feb505f811c791ac29a98bb604d
- CFUTILS.DSK SHA-256 d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 (same as ASSIGN3)

Rebuild: `node SRC512/build.cjs --candidate EMPTYB VCCTEST/POLISH <outdir>`

## VCC verification (2.1.9.3, disposable media, focused)

Fixture: logical 2 on button 2 (no disk), button 3 and 5 blank, button 4 =
logical 3, HOME = 1. Run with `DRV_SCEN=scenario-assign.ps1`, `-FogBytes 17702`.

| Scenario | Result |
|---|---|
| kbd5: browsing button 4, plain `5` | rejected, nothing changed |
| kbd5: Ctrl+5 | dialog opens; assigning logical 2 lights and browses button 5 (DN 5, DR 2), labels consistent |
| kbd (KBD_CTRL=53) at 1x: Ctrl+5 then Cancel | dialog opens with context unchanged; Cancel leaves DR 3, DN 4 |
| kbd7: Ctrl+7 (unconfigured position) | no dialog, nothing changed |
| diff (existing mouse/key assignment to blank button 5) | pass |

Not repeated: the ASSIGN3 matrix, SD context, HOME variants, DRVSEL.
Not covered: HOME protection by keyboard is unchanged code (line 192 still
tests `B$(D)<>STR$(HD)+" "`); plain digit on HOME is not exercised here.
Cancel ran at 1x because of the known unthrottled right-click release artifact.

New parts `kbd5` and `kbd7` are in `harness/scenario-assign.ps1`.

## Physical checklist

1. Ordinary digit on an empty button (e.g. 5): nothing happens.
2. Ctrl+digit on an empty configured button: Assign floppy opens; the
   browsing drive, page, selection and marks are unchanged behind it.
3. Cancel (right click or the dialog's cancel): browsing context unchanged.
4. Choose a drive: the existing committed transition runs; that button is lit
   and browsed, any old button for that drive is blank.
5. Ctrl+digit for a position past the configured buttons: nothing happens.
6. Ctrl+digit on the HOME button: still protected (no assignment).
7. Ctrl-click on an empty button still opens Assign floppy.
8. Clean exit: note ?MEM.

## Separate observation, not investigated

Opening a .FOG collection with one entry takes over 20 seconds from SD or
floppy. Recorded in docs/ROADMAP.md for investigation before the performance
phase closes. No collection code was touched.
