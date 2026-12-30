# MEMLEAN — Streamlining increment 1 (FOG-261220.1)

**Status: hardware-accepted by Robert and independently reviewed by Codex (see [Physical acceptance](#physical-acceptance)). Unpromoted, unpushed.** Baseline: hardware-accepted UTLHOME (`2187021`), preserved unchanged. Only `SRC512/FOG.BAZ` changed ([memlean.patch](memlean.patch)). VCC verification was completed in two sessions (the first, then the remaining pass approved by Robert); no source changes were made after the build.

## Candidate

| Item | Value |
| --- | --- |
| `VCCTEST/MEMLEAN/MEMLEAN.DSK` | SHA-256 `4a4b0ef2ff12597a8c1eba758196c065f66af7c3db8d267847e008c6e7ae3fa6` (two builds identical) |
| `VCCTEST/MEMLEAN/CFUTILS.DSK` | byte-identical to UTLHOME (`d8de9d8c…`) |
| Resident FOG | **17,778** (17,903 − 125); `FOG.BAZ` file 17,781 |
| Other payloads | Loader, SETUP, THEME, GROUP, FOGOPS, HELP, INFO, SDCX, SDCGUI, CFG, DAT, HLP byte-identical to UTLHOME (compared with `decb`) |
| Build | `node SRC512/build.cjs --candidate MEMLEAN VCCTEST/POLISH <empty dir>`; [BUILD.json](BUILD.json) |

## Savings by item (measured with `decb`, [tools/measure-savings.cjs](tools/measure-savings.cjs), [logs/savings.log](logs/savings.log))

| Item | Lines | Alone | Notes |
| --- | --- | ---: | --- |
| Drop the VAL range tests | 221 | −24 | Dead: B$(0–7) is blank, " 0 ".." 3 " (SETUP/FOG validation at 686); `Utl` at D=6 is caught at 220 |
| Reuse the 195 tail | 249, 260 | −24 | `D=Q:GOTO195`, `D=V:GOTO195` |
| Unused empty-directory assignments | 79 | −39 | `F$(0)="blank disk"`, `FA(0,2)`, `FA(0,1)` |
| FNX arithmetic | 980 | −7 | `X*5+6` |
| Obsolete `F$(0)` copy | 1162 | −15 | |
| Variable reuse | 235–242 | −5 | `NV`→`W`, `OL$`→`T$` |
| Shared HDRAW routine | 26, 300, 395, 990 | −11 | `HDRAW"A2;XD$(6);A0":RETURN`; sound unchanged (395 stays silent) |
| **Total** | | **−125** | sum of items = combined (disjoint lines) |

**Sizing-script baseline (Codex correction).** The script tokenizes scratch text copies with `decb`, and its printed absolute base, `base payload (scratch tokenization) 17900`, is **3 bytes below** the shipped UTLHOME resident payload of 17,903. The difference is the tokenizer's handling of the source tail (the trailing `0 ` line and pad byte), which a scratch copy does not reproduce. It is not a source difference. Every item and the combined figure are differences between two scratch tokenizations made the same way, so the −125 delta is unaffected. The absolute figures are the built ones: UTLHOME 17,903, MEMLEAN **17,778** (`FOG.BAZ` file 17,781), both measured from the built disks, not from the script.

**Estimate reconciliation (Robert):** the combined estimate was about 131 and the measurement is 125; the difference is entirely line 79 (estimated 45, measured 39). Every other itemised estimate matched. **Scalar storage:** `NV` and `OL$` no longer exist (−14). They were created only when the assignment dialog first ran, so the 14 bytes return only after a dialog use (measured below); without a dialog the `?MEM` gain is exactly the program saving.

## Source checks (equivalence)

- **221:** D is 0–7 (mouse column/row arithmetic at 220); `B$(D)` is always one of the five validated forms (686 rejects anything else, 242 stores `STR$(0–3)`, 704 `STR$(I)`, 1164 restores a stored copy). `VAL` is never below 0 or above 3.
- **249/260:** SETUP forces `B$(0)=" 0 "`, `B$(1)=" 1 "` at lines 535, 590 and 711 and stores only buttons 2–9 (552/630); FOG never assigns `B$(0)` or `B$(1)` (assignment is `K>1`, 240–243 use V≥2; 700 writes `STR$(D)` for D<2). Factory `FOG.CFG` holds the same strings. Every existing path that reaches 195 from buttons 0/1 already relies on this. In 260, `V` is Q or `U`, and `U` is chosen by `VAL(B$(U))=K=Q`, so `DR=VAL(B$(V))=Q`.
- **79:** the only callers are 70 via 121 and 791, each followed by `GOSUB1170`, which always reaches 63 (`F$(0)=" "`) after 79 (HM is 0 on these paths). `F$(0)` was therefore always overwritten before 126 printed it; `FA(0,1)` and `FA(0,2)` have no reader (126 and 83 read `FA(R,…)` with R≥1; the native binder starts at `F$(1)` and `FA(1,…)`, `GUIBIND.ASM:189`, `GUIFMT.ASM:204`). The `F=0`/`F=1` assignment, which is used, is kept.
- **1162:** after the copy only `GOSUB27`, `GOSUB28`, `GOTO128` follow; `F$(0)` is read only as `F$(R)` with `R=F-OF`, and this path (HM excluded at 1160) always has `R` in 1–24. The identical copy at **1169** is untouched (out of scope).
- **980:** `JOYSTK` returns an integer 0–63; `INT(X*10/2)` is `X*5` exactly. FNX is called only with `JOYSTK` values (28, 135, 750, 760).
- **235–242:** `GOSUB750` returns before `W`/`T$` are assigned; 240–242 call nothing that uses either (`GOSUB95` runs after `STR$(W)`); `W` is a launch-created scratch (clobbered by every 750 menu), `T$` is not live in the dialog.
- **HDRAW helper:** same string and the same `X` set by the caller; 300 and 990 keep `PLAYP1$` after it, 395 has none.

## VCC (unthrottled, fixture-local ini, one session of four scenario runs)

The same scenarios ran on UTLHOME and MEMLEAN; each step prints selection state, button labels, the pointer position and a hash of the whole frame ([harness/scenario.ps1](harness/scenario.ps1), traces in [logs](logs)). First session about 27 minutes of emulator time (the two `M` runs were started in parallel and stopped by my own 700 s limit after the assignment steps; their completed steps are listed here).

| Check | Result |
| --- | --- |
| Blank DECB media (non-HOME slot): select by key, HOME, again, Right arrow, Enter with no file (`BL`) | 7 steps, **identical state and frame hashes** on both builds; FOG stays alive |
| Joystick/pointer: 7 fixed positions including both clamps (319, 6) | CX/CY and frames identical |
| Normal drive transitions by key: 0, 1, 2 (no disk), 4, 1; SD browser key 8 (line 249) and back; hold of key 0 | identical. **Correction (Codex):** the VCC hold-key step did **not** reach line 260 (the alias-hold branch), so the VCC pass does not cover that line. The line 249 path was exercised. Line 260 was covered by physical testing (below). |
| Mouse transitions: buttons 0, 1, 4, 0 | identical |
| Assignment dialog: Ctrl+click button 4, choose drive 2 (swap: labels `2`/`3` exchanged, `T$` path), choose drive 0 (no swap), None on button 2 | identical; swap and assignment assertions PASS |
| Comparable memory (`BL` workload, clean exit, `?MEM`-equivalent `FRETOP−ARYEND`) | UTLHOME 626, MEMLEAN **751 (+125)** = the program saving |

## Remaining pass (approved; modes `R` and `D`; [scenario.ps1](harness/scenario.ps1), [run_rest.sh](harness/run_rest.sh), [run_dlg.sh](harness/run_dlg.sh))

Run on UTLHOME and MEMLEAN in parallel with a 1,500 s harness limit (the first session's limit was my own 700 s). One assignment-dialog use (drive 2 for button 4) precedes the steps so that the dialog variables exist. State and frame traces are diffed: [R baseline](logs/R-baseline-UTLHOME.trace) against [R MEMLEAN](logs/R-MEMLEAN.trace) differ only in the sampled SETUP load line (`line=130` against `132`), a timing sample of the unchanged SETUP module.

| Check | Result |
| --- | --- |
| Utilities, normal startup: `Utl` drawn on Button 6, click mounts `/FOG/CFUTILS.DSK` into the non-HOME slot (DR=0), tracked in the slot record, HOME slot record empty, listing shows UTIL/FOGDAT/ERRCODE; HOME again afterwards | PASS, identical on both builds |
| Info return (Enter, Up, Enter, wait, Enter): F, OF, FC, FS, DR, DN and Files restored (line 1162 path) | PASS, identical on both builds |
| Help button flash (line 300), one second after the click, button region hash `8838CBBE1DACE45B`; Help round trip returns | identical hash and return state |
| Exit button (line 990): button region `9DA5000F1DC9FDFF`, dialog popup `DBBBB20FD3DF7551`; answer No restores | identical |
| SETUP button flash (line 395), region `CF2A2F87CB39BC88`; SETUP loads (18,842 bytes), exit dialog, return to FOG | identical |
| Post-dialog memory (`D`, no module round trip; free = FRETOP − ARYEND; scalar entries) | UTLHOME 661 → 633 after the dialog, 67 → **71** scalars, `NV`/`OL$` present. MEMLEAN 786 → 772, 67 → **69** scalars, `NV`/`OL$` absent. Same workload: **+125 before and +139 after** the dialog (125 program + 14 scalar storage) |
| Clean-exit `?MEM` after the full workload (the SETUP round trip reloads FOG, so no dialog variables remain) | UTLHOME 647, MEMLEAN 772 (**+125**) |

**Info return and button labels.** An unsaved assignment made in the dialog does not survive an Info round trip: FOG restarts from the saved configuration, so `B(2)` and `B(4)` return to the saved `2` and `3`. This was established for **Info only** (Codex correction); the Help round trip was not checked for it. UTLHOME behaves the same for Info, so the Info check compares selection, page and listing only (my first attempt also compared labels and failed identically on both builds; that was my assertion, not a defect).

## Why `W` rather than `Z` for the dialog value (E6, for review)

`Z` is not assigned during a normal start (it first appears at line 931 only with `FF`, or in the 252/304/1166/1171 paths), so using it in the dialog would create a 7-byte variable on first use and return only 7 of the 14 bytes. `W` is created at every start (line 106, UI build) and is pure scratch, so reusing it creates nothing. Lifetime in 235-242:

- `W` is live only in the directory reader (`W=0` at 71, page counter at 72/75, both re-initialised on every read), in 1300-1304 (assigned immediately before use), at startup (106/108), and in the `GOSUB750` menu (`W=LEN(M$(1))+1`), which already overwrites it on every menu.
- `GOSUB750` returns before `W=VAL(M$(S))` (235). The loop at 240 and `STR$(W)` at 242 call nothing, and `GOSUB95` runs after `STR$(W)` is evaluated and does not use `W`.
- `T$` (for `OL$`) exists at start (line 93), is not live while the dialog is open (it is the file-extension and FIELD scratch used after a file is chosen), and is not read after line 240.
- The dialog is entered only from the button handlers (190, 222), never during a directory read.

The post-dialog measurement confirms it: 69 scalars after the dialog against 71 on UTLHOME.

## Not run

Hardware only: audible feedback, timing, operator interaction. Line 1169 is unchanged by design. The alias-hold branch at line 260 was not reached by the VCC hold step; it was covered physically.

## Physical acceptance

**Accepted by Robert on 2026-12-20: 16 PASS, 0 FAIL, 0 not tested.** Candidate `VCCTEST/MEMLEAN/MEMLEAN.DSK` (marker `FOG-261220.1`), baseline UTLHOME `2187021`. Codex's independent review completed before acceptance, and its verification-note corrections are incorporated above (line 260 coverage, Info-only label reset, sizing-script baseline).

Passed:

- Cold startup with HOME in slot 1.
- Logical drive 0 assignment and hold-key transitions between the SDC and the floppy alias (the line 260 transition the VCC step missed).
- Label swap and an active None assignment.
- Native SD image mount, destination listing and bevel.
- Blank DECB directory and unavailable-drive recovery.
- Return HOME.
- Info return from a later page, preserving selection, page and bevel.
- Help, SETUP and Exit pressed appearance and expected sound behaviour.
- Pointer movement to the screen edges.
- Clean exit.

| Physical `?MEM` | Bytes |
| --- | ---: |
| Cold boot, immediate exit | 781 |
| After the full acceptance workload | 767 |

Resident BASIC 17,778 bytes, 125 below UTLHOME. The two physical readings are different workloads and are not a controlled comparison against UTLHOME's 615.

## Physical test checklist

1. Boot, check the marker `FOG-261220.1` at the BASIC prompt after exit.
2. Buttons: keys 0, 1, 2, 4 and 8; mouse on buttons 0, 1, 4; hold 0 with an aliased floppy.
3. Ctrl+click assignment of a floppy button to a drive another button holds; None.
4. Blank disk image in the non-HOME slot; drive with no disk.
5. Utilities button 6 (HOME in either SD slot); Help, SETUP and Exit buttons (pressed look and sound); Info then return to the same file.
6. Pointer across the whole screen; clean exit `?MEM` (expect +125 against UTLHOME for the same workload, +139 if the assignment dialog was used).
