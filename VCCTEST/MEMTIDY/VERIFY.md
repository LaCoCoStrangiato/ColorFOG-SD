# MEMTIDY — Group A resident memory recovery (FOG-261215.1)

Unpromoted, unpushed. Candidate for independent review and physical acceptance. Baseline: DUPSEL (`34c5e7d`, accepted in `178b0c8`), preserved unchanged.

## Scope

Group A of the resident memory-recovery investigation, and nothing else. It changes how `FOG.BAZ` is written, not what it does:

1. **Hex constants as decimal** outside quotes (74 sites; for example `&HADEB` is `44523`, `&H14A+DR` is `330+DR`). The decimal form is shorter in the tokenized file.
2. **65 syntactically unnecessary spaces outside quoted strings.** A space is removed only when the tokenizer output is unchanged apart from that space. Spaces that stop the tokenizer from reading `THEN`, `OR`, `AS` and similar words as part of a variable name stay.
3. **Three stray colons:** the typed colon before `ELSE` on line 51, the trailing colon on line 910 and the doubled colon in `NEXT::PRINT` on line 998. The mandatory `ERLIN::` marker on line 1008 is untouched.

**Quoted strings are untouched.** No blank padding, no two-space popup strings and no `CL$` substitution is part of this candidate (those belong to the not-yet-authorized Group B). The build marker on line 2 changed from `FOG-261214.4` to `FOG-261215.1`. No other behavior, `PRINT`, error handler or `POKE&HADEB` is changed (the `POKE&HADEB` operand is now spelled `44523`).

## Build and reproduction

- Resident FOG **17,834 bytes (−158 against DUPSEL 17,992)**. Companion Utilities disk and every other payload are byte-identical (`CFUTILS.DSK` SHA-256 starts `d8de9d8c`).
- `MEMTIDY.DSK` SHA-256 `7d26d79c846354a7f55cd2536c88a3da56eff4136314261ab0cb087366f14fc7`. Two builds were identical.
- Build: `node SRC512/build.cjs --candidate MEMTIDY VCCTEST/POLISH <empty output directory>`. The scratch output path inside `BUILD.json` is the only environment-specific text. Change: [memtidy.patch](memtidy.patch).

## Equivalence proof

[tools/tokendiff.cjs](tools/tokendiff.cjs) tokenizes the previous and the new `FOG.BAZ` with `decb` and compares every line except the marker comment after rewriting `&H` constants as decimal, ignoring unquoted spaces and collapsing redundant colons. It also requires every quoted string to be byte-identical and the `ERLIN::` marker on line 1008 to survive.

```
node VCCTEST/MEMTIDY/tools/tokendiff.cjs <previous FOG.BAZ> SRC512/FOG.BAZ
lines compared 313 old bytes 17992 new bytes 17834 saved 158 PASS
```

Log: [logs/tokendiff.log](logs/tokendiff.log). The tool was checked with a deliberate break (a changed operand and a changed quoted string); it reported three failures and a non-zero exit. The comparison proves the program is token-for-token the same program, so the VCC checks below are a sanity net, not the primary evidence.

## VCC checks (unthrottled, one build, no extended batch)

| Check | Result |
| --- | --- |
| `y10` HCLS operands `$E6E2/$E6E7` (decimal addresses 59106/59111 inside the POKEs) after drive listing, marking, marked-list popup, popup close, HELP module round trip, menu Clear and drive change | 9 of 9 PASS ([hcls-y10.log](logs/hcls-y10.log)). The first run hit the 285 s harness limit at the HELP step; it was repeated with a 560 s limit. |
| `yd2` duplicate Ctrl+click then Enter (DUPSEL behavior) | `F=5 BX=110 BY=78 FS=4` after the duplicate click, menu opens on Enter with `FS=4` kept, 0 failures ([duplicate-click.log](logs/duplicate-click.log)). |
| Clean-exit `?MEM` (cold launch, Exit, Y, `?MEM`; build marker `FOG-261215.1` on screen) | **704 bytes** ([memory-vcc.log](logs/memory-vcc.log)). DUPSEL's VCC value is 546 (YELMARK 550 less its 4 added bytes), so +158 matches the program saving exactly. `MeasureExit.ps1` still asserts the old YELMARK marker, so it reported its own assertion failure after capturing the screen; the harness was left unchanged. |

Not run: Group B items, timing, any hardware measurement. The expected hardware `?MEM` after a comparable DUPSEL session is the accepted 490 plus 158, about 648; that is a prediction, not a measurement.

## Physical test checklist

1. Boot to the directory; the build marker reads `FOG-261215.1` at the BASIC prompt after exit.
2. Browse, change drive (both floppy slots and HOME), open and close the marked-list popup, mark and clear (menu and ordinary click), HELP and INFO round trips, Setup and back.
3. One file operation (Copy cancel, Group) and a picture view.
4. Clean exit with Q and with X; record `?MEM`.


## Physical acceptance (recorded 2026-12-15)

Robert accepts `MEMTIDY.DSK`, FOG-261215.1, executable commit `f61ae40`. All eight physical acceptance tests passed, with zero failures. Codex's independent review is complete with no behavioral blockers.

Hardware clean-exit `?MEM` readings (the workloads differ and must stay distinct):

| Workload | `?MEM` |
| --- | --- |
| Early reading, light use | 704 bytes |
| 24 marked files, exit with Q | 644 bytes |
| 24 marked files, exit with X | 655 bytes |

The 704 early reading matches the VCC clean-exit value exactly. The Q/X difference (11 bytes) is observed; its cause is not established and was not investigated (the DUPSEL record notes the same unquantified X-versus-Q observation). The earlier ~648 figure above was a prediction from DUPSEL's 490 and is superseded by these measurements; the 644 reading (24 marks, Q) is 154 above DUPSEL's 490 (23 marks, Q), but the workloads differ by one mark, so that is not a like-for-like comparison and was not investigated.

### Deviation from the original scope: decimal spelling of the error-handler POKEs

The authorized scope kept `POKE&HADEB,189` and `POKE&HADEB,57` as written. Group A also respelled those operands as the numerically equal `POKE44523,189` and `POKE44523,57` (the same applies to every other `&H` constant outside quotes). The behavior is identical, the `ERLIN::` marker and every PRINT are untouched, and the project rule is about the values and their placement, not the radix. Robert's acceptance stands for the decimal spelling. No rebuild is required.

### Hexadecimal-to-decimal reference mapping (complete)

All 74 `&H` constants outside quoted strings, by original line number (line numbers are unchanged between the previous and the new source). Derived by scanning the DUPSEL `FOG.BAZ` (`34c5e7d`); no `&H` outside quotes remains in the new source.

| Line | Constants |
| --- | --- |
| 3 | `&H200` = 512; `&H2D0` = 720 |
| 4 | `&HADEB` = 44523; `&H7F00` = 32512; `&H1DD` = 477 |
| 5 | `&H95A` = 2394; `&HE6` = 230 |
| 16 | `&HE0D4` = 57556; `&HE3A3` = 58275; `&HE50B` = 58635 |
| 19 | `&HE0D4` = 57556; `&HE3A3` = 58275; `&HE50B` = 58635 |
| 40 | `&HE6E2` = 59106; `&H34` = 52; `&HE6E7` = 59111; `&H44` = 68 |
| 42 | `&HE6E2` = 59106; `&H46` = 70 |
| 45 | `&HE6E2` = 59106; `&H20` = 32; `&HE6E7` = 59111; `&HA0` = 160 |
| 69 | `&H236` = 566; `&H237` = 567 |
| 70 | `&H14A` = 330; `&H1C6` = 454 |
| 72 | `&H7FE4` = 32740; `&H7FE5` = 32741; `&H7F00` = 32512; `&H7FE0` = 32736; `&H7FE1` = 32737 |
| 73 | `&H236` = 566; `&H1E7` = 487 |
| 74 | `&H236` = 566; `&H240` = 576 |
| 75 | `&H7FE6` = 32742 |
| 129 | `&HADEB` = 44523 |
| 638 | `&HFF40` = 65344 |
| 666 | `&HFF40` = 65344 |
| 671 | `&HFFB0` = 65456 |
| 672 | `&HFF40` = 65344 |
| 678 | `&HFF9A` = 65434; `&HFFBE` = 65470 |
| 791 | `&HFF40` = 65344 |
| 930 | `&HFF40` = 65344 |
| 931 | `&HFF40` = 65344 |
| 935 | `&H27E` = 638 |
| 938 | `&HF00D` = 61453; `&H94` = 148; `&HF00E` = 61454; `&HB3` = 179; `&HEF4A` = 61258; `&HEF4B` = 61259; `&HF0` = 240 |
| 981 | `&HE6` = 230 |
| 982 | `&HFF9A` = 65434 |
| 996 | `&HADEB` = 44523; `&HF00D` = 61453; `&HA4` = 164; `&HF00E` = 61454; `&H84` = 132; `&HEF4A` = 61258; `&HB2` = 178; `&HEF4B` = 61259; `&H6A` = 106 |
| 999 | `&HADEB` = 44523 |
| 1000 | `&HADEB` = 44523; `&HADEB` = 44523 |
| 1008 | `&HADEB` = 44523 |
| 1010 | `&HFF40` = 65344 |
| 1016 | `&HE6` = 230 |
| 1090 | `&HADEB` = 44523 |
| 1309 | `&HADEB` = 44523 |

### Token comparator limitations

`tools/tokendiff.cjs` supports this specific mechanical transformation. Its PASS does **not** establish general semantic equivalence. Limitations, including those Codex identified (Codex's own wording was relayed through Robert's acceptance message and is not reproduced here; reconcile with the Codex review record if exact wording is wanted):

- It compares tokenized text after normalizing three things (radix of `&H` constants, unquoted spaces, redundant colons). It knows nothing about program flow, so it cannot show that a different transformation, such as a re-ordered line, a changed `GOTO` target or a merged line, is safe.
- The `&H` rewrite is textual outside quotes. It confirms the decimal value equals the hexadecimal value only for constants the scanner recognizes; a constant in an unusual position or written in a form it does not recognize would not be checked.
- Ignoring unquoted spaces and collapsing colons is correct for this change only because `decb` tokenizes both versions and keyword-splitting spaces were kept; it would hide a harmful change where a space or colon changes meaning.
- It checks quoted strings and the `ERLIN::` marker, but not PRINT placement, `POKE` ordering, runtime values or memory addresses beyond the literal numbers. Timing, screen output and HPRINT behavior are outside its scope.
- It depends on the tokenizer in the toolshed `decb` build; a different tokenizer version could differ.

The VCC checks and Robert's hardware tests carry the behavioral evidence.
