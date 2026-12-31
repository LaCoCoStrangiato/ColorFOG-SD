# Color FOG Programming Philosophy

**Simplify, then add lightness.**

Bob Emery conceived Color FOG as a “Disk Basic Ease Of Use” project. It made directories, file operations, and drive assignments approachable on the CoCo 3. Color FOG SD brings the CoCo SDC into that experience. The target is a real 512K CoCo 3 with a 6809 and an original CoCo SDC. Keep the machine responsive and the user oriented. Use AGENTS.md (retained privately) for working rules and Color FOG Unravelled (retained privately) for the mechanisms behind them. Original author’s notes (retained privately)

## Eliminate work first

- Don’t reread information already in memory.
- Don’t redraw information already on screen.
- Don’t recalculate values that haven’t changed.

Before tuning a routine, ask what changed, who owns the result, and which parts of it the next operation actually needs. Reuse proven code at the smallest useful entry point. Preserve the behavior users depend on, including cancellation, recovery, and the feedback they see and hear. Every resident byte must earn its keep.

**Navigation is a good test.** On an unchanged directory page, the old bevel, new bevel, and selected-entry details are the work. The cached listing, path header, and scrollbar are already available. The archived CFGTRIM3 instruction traces measured roughly 343–363 ms for two mounted-disk moves and 698–703 ms for four SD folder and image moves. Earlier profiling found no SD controller access during same-page movement. Trace all the way back to input polling before blaming the controller or rewriting the bevel. Look for repeated publication, binding, and paint. A page change, successful mount, or directory edit can still require a refresh. CFGTRIM3 timing samples (retained privately) · Roadmap (retained privately)

## Spend bytes where they make a difference

Measure installed tokenized BASIC, including line-record overhead and the program ending. Source length can mislead. Keep the spaces Color BASIC needs to recognize a keyword after a variable. CFGTRIM Stage A caught this when `FFTHEN` kept `THEN` from tokenizing. Compare token savings with runtime cost. A shorter expression that builds a fresh string for every directory entry can be a poor trade. CFGTRIM audit and measurements (retained privately)

Keep clear control flow and recovery in BASIC when they fit. Use 6809 code where measured work, such as directory processing, benefits from it and where ownership is explicit. Count the entire cost of a native call, including binding, bank switches, and publishing results back to BASIC. Know who owns each bank, buffer, and descriptor. Rebind BASIC data when its lifetime changes, including after garbage collection when a descriptor would be stale. Check minimum live stack clearance against the active BASIC array end. Post-Quit `?MEM`, conventional BASIC headroom, and live 6809 stack clearance describe different things. INFOSPD sampled 257 bytes of live clearance on a warmed physical-switch route in VCC against a 256-byte guard. That leaves little room for seemingly small additions. Memory measurements (retained privately)

**SPLIT1 made the trade visible.** Separating the mounted browser from FOGSD yielded a 9,774-byte SD browser, while the mounted browser saved 273 tokenized bytes versus DRIVE4. In normal-speed VCC, mounted FOG to SD input-ready still took 9.68–10.08 seconds, and mounting an SD image back into FOG took 10.07 seconds. The separate browser gained room, but common navigation paid for loads and initialization. Keep SPLIT1 as evidence and revisit the integrated browser first. Look for ways to remove warm-path disk reads, loads, redraws, or MMU switches while preserving buffer ownership and the return state. [SPLIT1 checkpoint and evidence](CHECKPOINTS.md)

## Trust the writer and follow the recovery path

Trace internally generated data from writer to consumer. CFGTRIM followed the bounds imposed by SETUP and THEME and removed repeated palette, icon, and PLAY checks whose consumers already had bounded behavior or existing BASIC errors. The two configuration passes reduced resident FOG from 18,233 to 18,010 bytes. The file format and version checks, hardware-routing bounds, and HOME protection still have jobs. Likewise, the FSET source-drive check and on-disk selection reset remain useful across interrupted operations, where in-memory marks and durable state can diverge. An artificial corrupt record can show what a check does. It takes a credible writer, media, hardware, or recovery path to show why the check belongs in the normal flow. Recovery dependencies and measured savings (retained privately)

Let the existing error path handle real failures. Preserve the original error number, line, recovery destination, and BREAK escape. The planned English reporter follows this approach. The existing popup can use Info to show the current error’s description in place, with OK continuing the established recovery. Utilities already serves interactive lookup of other numbers. Error reporter design (retained privately)

## Preserve the experience

Keep the three-column bevels, fonts, theme colors, button click and confirmation sounds, and familiar mouse and keyboard gestures. Prefer palette 13 for desktop text highlights. Use the popup’s MC/BC and SC/MC color roles. Keep routine progress on status row 6 where it fits, preserve the heading, and use a dialog when the user needs to decide or acknowledge something. Hide controller routing and bank changes behind ordinary drive and file actions. That lets newer storage feel like Color FOG.

**Look at the screen during the operation.** Stage B removed Rename’s second background capture via line 10 and inadvertently lost the draw at line 15 that followed it. Rename still changed the filename, and Cancel still restored the screen. The visible dialog had lost its border, title, and prompt. The fix kept line 545’s HGET and the existing HPUT on dismissal, called the renderer directly, and retained the filename reuse. Corrected FOG occupies 17,753 tokenized bytes, 257 below CFGTRIM2. VCC matched all 7,626 popup pixels to CFGTRIM2. Physical verification of the fix remains pending. [Visual comparison and test results](evidence/STANDALONE-VERIFICATION.md)

## Keep the work small and the record durable

Change one behavior at a time. Use a branch for an experiment and disposable media in `.scratch/`. Record the source commit, image hashes, before-and-after token and timing measurements, visible behavior, and recovery results for checkpoints worth keeping. VCC makes regressions repeatable. Bob’s physical CoCo establishes hardware acceptance, and publication requires his explicit approval. Preserve the original Version 1 archive, accepted media, and rollback points. Label emulator findings, hardware observations, estimates, and historical assumptions so the next reader can tell what each establishes. [Checkpoint policy and status](CHECKPOINTS.md)

The **squirrel enclosure** is the place in the roadmap for an appealing idea that has wandered into the current task. Give it a short note with its purpose, evidence, and what would justify reopening it. Alternative SD layouts and future storage support can wait there while the current release earns its acceptance. Keep the idea and finish the work in front of you.
