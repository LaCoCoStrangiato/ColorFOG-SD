# BTNADR: Ctrl+digit addresses the explicit button position

Build FOG-261212.5 from EMPTYB (hardware accepted, d214cb2). EMPTYB and all
earlier checkpoints are unchanged. Not promoted.

## Finding

With CTRL held, keys 2 and 3 still went through the logical-drive lookup in
line 191. Ctrl+3 with logical drive 3 on button 4 therefore opened button 4,
and Ctrl+2 or Ctrl+3 with that logical drive unmapped did nothing, so buttons
2 and 3 could not be configured independently of their mappings.

## Change

Modifier dispatch now happens before the logical-drive lookup, in line 190
(no new line, handler or variable). Line 191 (lookup) and line 192 (dialog,
HOME test, existing modifier test) are unchanged.

    before: IFK>3ANDK<8THENIFK>ND*2+1ORB$(K)="   "AND(PEEK(342)AND64)<>0THEN130
    after:  IFK>1ANDK<8THENIFK>ND*2+1THEN130ELSEIF(PEEK(342)AND64)=0THEN192ELSEIFK>3THENIFB$(K)="   "THEN130

For keys 2-7: an unconfigured position is rejected; with CTRL held, go to 192
with D=K (the button itself); otherwise keys 4-7 reject an empty button and
fall through to 191 as before, and keys 2 and 3 fall through to the logical
lookup. Keys 0, 1, 8, 9 are untouched. 192 still keeps HOME protection:
Ctrl on the HOME button selects it instead of opening the dialog. Keys 2 and 3
cannot exceed `ND*2+1`, so the new range test never rejects them.

## Size

| Build | Resident FOG | File payload |
|---|---|---|
| EMPTYB | 17,702 | 17,705 |
| BTNADR | 17,718 (+16) | 17,721 |

Only FOG.BAZ differs from EMPTYB; CFUTILS.DSK and all native payloads are
identical. Two builds give one hash.

- BTNADR.DSK SHA-256 222b072e6a1bf48e748e448cfa51241e441c456111990cc09786fa051e20cc2f
- CFUTILS.DSK SHA-256 d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092 (same as EMPTYB)

Rebuild: `node SRC512/build.cjs --candidate BTNADR VCCTEST/POLISH <outdir>`

## VCC verification (2.1.9.3, disposable media, focused)

Fixture: logical 2 on button 2 (no disk), buttons 3 and 5 blank, button 4 =
logical 3, HOME 1. `DRV_SCEN=scenario-assign.ps1`, `-FogBytes 17718`. New
harness parts `btn3`, `btnun`, `btnhome`.

| Scenario | Result |
|---|---|
| btn3: browsing button 4, Ctrl+3 | dialog opens; assigning 3 lands on button 3 (DN 3, DR 3), button 4 becomes blank |
| btn3: plain 3 afterwards | follows logical 3 to button 3; plain 4 now rejected (blank) |
| btnun: logical 3 and 2 unmapped via None | Ctrl+3 and Ctrl+2 each open the dialog; plain 2 and 3 rejected while unmapped |
| btnun: Ctrl+2, assign 2 | button 2 assigned, lit and browsed |
| btnhome (HD poked to 2): Ctrl+2 | no dialog; button 2 selected (DN 2, DR 2) |
| kbd5 (Ctrl+5 blank, plain 5), kbd7 (Ctrl+7 unconfigured) | pass, unchanged from EMPTYB |
| Ctrl+3 then Cancel, 1x | dialog opens, context unchanged after Cancel |

Not repeated: full matrix, SD context, DRVSEL, mouse routes (line 220-222
untouched). Physical HOME is simulated by poking HD, as before. Cancel ran
at 1x (known unthrottled right-click release artifact).

## Physical checklist

1. Ctrl+3 while logical 3 sits on button 4: Assign floppy opens for button 3.
   Cancel leaves drive, page, selection and marks unchanged.
2. Unmap logical 2 and 3 (None). Ctrl+2 and Ctrl+3 still open their buttons;
   plain 2 and 3 do nothing while unmapped.
3. Assign through Ctrl+2/Ctrl+3: new button lit and browsed (committed
   transition); remapped floppy reads the right unit.
4. Plain 2 and 3 follow logical drives; plain 4-7 select numbered buttons and
   ignore blank ones.
5. Ctrl+4-7 on a blank configured button opens the dialog (EMPTYB behaviour);
   past the configured buttons nothing happens.
6. Ctrl+digit on the HOME button does not open the dialog.
7. Ctrl-click (mouse) still works on mapped and blank buttons.
8. Clean exit: note ?MEM.
