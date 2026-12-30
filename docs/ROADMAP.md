# Outstanding work

1. Preserve NOFMT.DSK with its byte-identical CFUTILS.DSK and the separate read-only BLANK.DSK as the latest
   hardware-accepted release checkpoint (DISKOPS-261226.2, integrated at bc296e3; only DISKOPS.BAZ differs from
   FACTORY; HOME 4 free granules, no FOG.CFG; item 55). Previous checkpoint: FACTORY.DSK (tag factory-261225.2-hw-accepted).
   [NOFMT record](../VCCTEST/NOFMT/VERIFY.md#physical-acceptance)
   Previous development checkpoint: INFADR.DSK with the DOGLEAN CFUTILS.DSK (INFO-261224.1 with FOG-261224.8 unchanged; 9 PASS, 0 FAIL;
   HOME 3 free granules; HOME disk SHA-256 24183e7a...). Only INFO.BAZ differs from DOGLEAN.
   [INFADR acceptance](../VCCTEST/INFADR/VERIFY.md#physical-acceptance)
   Previous checkpoint: DOGLEAN.DSK with its matching CFUTILS.DSK (FOG-261224.8 resident 18,046 bytes, DISKOPS-261224.2, FOGLoader-261224.2,
   SETUP-261224.1, THEME-261224.1, FHEDIT-261224.1; 15 PASS, 0 FAIL, one waived, clean-exit ?MEM 499,
   minimum clearance 400; HOME 4 free granules, CFUTILS 44; tag doglean-261224.8-hw-accepted).
   Resident FOG is frozen for the initial public release except release-blocking defects.
   [DOGLEAN acceptance](../VCCTEST/DOGLEAN/VERIFY.md#physical-acceptance)
   Previous checkpoint: OPSREC.DSK with its matching CFUTILS.DSK (FOGOPS-261223.3, FOG-261222.1 resident 17,836 bytes,
   UTIL-261222.2, THEME-261220.16, SETUP-261220.10; batch Copy, Move and Kill recovery
   from duplicate destinations and full disks, Please wait... and completion popups;
   HOME 22 files and 11 free granules, CFUTILS 44).
   [OPSREC verification](../VCCTEST/OPSREC/VERIFY.md#physical-acceptance)
   Its baseline OS9REC.DSK (FOG-261222.1; OS-9 recognition, volume name on row 5, *DOS* launch item).
   [OS9REC verification](../VCCTEST/OS9REC/VERIFY.md#physical-acceptance)
   Before that UTLFLOP.DSK (FOG-261220.5 resident 17,737 bytes; the Utilities button
   selects the opposite side of a physical floppy HOME, FOG.USR no longer built).
   [UTLFLOP verification](../VCCTEST/UTLFLOP/VERIFY.md#physical-acceptance)
   Before that UTLPOL.DSK (FOG-261220.4 resident 17,688, UTIL-261222.2; integrated
   Utilities launch keeping the graphics screen, FONTS.FOG, SD banner).
   [UTLPOL verification](../VCCTEST/UTLPOL/VERIFY.md#physical-acceptance)
   Before that, UTLQUIT.DSK (UTIL-261222.1; Utilities Quit to BASIC or FOG, font
   distribution; five physical checks passed).
   [UTLQUIT verification](../VCCTEST/UTLQUIT/VERIFY.md#physical-acceptance)
   Before that, SETFIN.DSK (SETUP-261220.10 16,121, THEME-261220.15 9,841; SETUP heading
   at column 10, THEME button artwork clean, IBM.FNT as the default font in every polish
   candidate; three physical checks passed).
   [SETFIN verification](../VCCTEST/SETFIN/VERIFY.md#physical-acceptance)
   Before that, SETLAY.DSK (SETUP-261220.9 16,120, THEME-261220.14 9,816;
   SETUP lower pane re-ordered, drive-button sounds, Ctrl+Enter removed from THEME;
   five physical checks passed).
   [SETLAY verification](../VCCTEST/SETLAY/VERIFY.md#physical-acceptance)
   Before that, APPLYSND.DSK (SETUP-261220.8 16,119, THEME-261220.13 9,943;
   THEME Apply stays Apply and goes straight to name entry while editing; SETUP
   absent controls silent; five physical checks passed).
   [APPLYSND verification](../VCCTEST/APPLYSND/VERIFY.md#physical-acceptance)
   Before that, SNDFDBK.DSK (SETUP-261220.7 16,106, THEME-261220.12 10,076;
   click for valid navigation, selection and activation, `PLAY P0$` for rejected
   actions; seven physical checks passed).
   [SNDFDBK verification](../VCCTEST/SNDFDBK/VERIFY.md#physical-acceptance)
   Before that, THMLABEL.DSK (SETUP-261220.6 16,059, THEME-261220.11 9,793;
   Theme Manager title, active parameter letter in palette 13, edit label on row 6,
   key hints, names greyed on first edit entry; six physical checks passed).
   [THMLABEL verification](../VCCTEST/THMLABEL/VERIFY.md#physical-acceptance)
   Before that, THMEDIT.DSK (SETUP-261220.6 16,059, THEME-261220.10 9,658;
   Cancel discards edits, dimmed selection controls, Save replaces Apply while editing;
   eight physical checks passed).
   [THMEDIT verification](../VCCTEST/THMEDIT/VERIFY.md#physical-acceptance)
   Before that, THMLOAD.DSK (SETUP-261220.6 16,059, THEME-261220.9 9,694;
   THEME opens FOG.CFG once for the theme scan; loading about 10 s against 11 s).
   Before that, POPLEAN.DSK (SETUP-261220.6 16,059, THEME-261220.8 9,892;
   shared popup artwork routine, Colors button enabled/greyed by edit state,
   `Loading Themes...` message; seven physical checks passed, graphics feel
   much smoother).
   [POPLEAN verification](../VCCTEST/POPLEAN/VERIFY.md#physical-acceptance)
   Its baseline DRAWLEAN.DSK (SETUP-261220.5 15,992, THEME-261220.7 9,914;
   resident FOG unchanged at 17,664; 152 bytes below THEMEMOV and 1,216
   below MEMTRIM across SETUP and THEME; redundant drawing removed; F1
   restored in SETUP; ten physical checks passed).
   [DRAWLEAN verification](../VCCTEST/DRAWLEAN/VERIFY.md#physical-acceptance)
   Its baseline THEMEMOV.DSK (SETUP-261220.4, THEME-261220.6; theme selection,
   preview, editing and the Colors chart now live in THEME; SETUP 16,119 and
   THEME 9,939, 1,064 bytes below MEMTRIM combined; 22 functional and six visual
   physical checks passed).
   [THEMEMOV verification](../VCCTEST/THEMEMOV/VERIFY.md#physical-acceptance)
   Its baseline MEMTRIM.DSK (FOG-261220.3; resident FOG 17,664, 114 below CFSDX; 11
   physical checks passed with one inherited OS-9 limitation, item 7;
   clean-exit `?MEM` 916 first, 832 final).
   [MEMTRIM verification](../VCCTEST/MEMTRIM/VERIFY.md#physical-acceptance)
   Its baseline CFSDX.DSK (FOG-261220.2; nine physical checks passed; the
   SDC kernel package is renamed `CFSDX.BIN`; clean-exit `?MEM` 774) and
   its baseline
   MEMLEAN (FOG-261220.1; 16 checks; resident FOG 17,778, 125 below
   UTLHOME; clean-exit `?MEM` 781 and 767) remains accepted. Preserve
   UTLHOME, FOLCLICK, HOMELIST, and all earlier disks and verification
   records. Retest the exact release package before explicit promotion.
   [CFSDX verification](../VCCTEST/CFSDX/VERIFY.md#physical-acceptance),
   [MEMLEAN verification](../VCCTEST/MEMLEAN/VERIFY.md#physical-acceptance)
   UTLHOME remains the prior accepted baseline
   ([UTLHOME verification](../VCCTEST/UTLHOME/VERIFY.md#physical-acceptance)).
   Further streamlining recommendations remain out of scope until
   separately authorized.
2. Finish the hardware observations separately. Recreating the font
   collection fixed the tested Install failure. The supplied original
   FONTS.FOG used a root-relative image reference where /FOG/CFUTILS.DSK
   was expected. The initially reported mount symptom remains distinct.
   Physical testing of HOMELIST confirmed both .FOG file INFO and
   alias INFO, with the original drive, page and selection restored.
   The previously reported INFO discrepancy did not recur.
   [Physical acceptance record](../VCCTEST/HOMELIST/VERIFY.md#physical-coco-3-acceptance)
   Defer both drive-button highlight observations. Robert will try
   to capture the drive 0 / active drive 2 mismatch on video.
   Track the batch COPY return to HOME separately.
   DRVKEY2 passed hardware acceptance. Physical observations: RENAME
   returns to the same drive and file selection, KILL returns to HOME,
   and COPY returns to HOME rather than the source or destination.
   Design requirement (Robert): the source browsing context is always
   the preferred return path. COPY and KILL restoration will be
   addressed together in a later assignment.
   DRVSEL passed hardware acceptance (18 of 18). Outstanding functional
   correction, separate commit and acceptance candidate from the FOGOPS
   restoration: while browsing logical drive 3 with button 4, Robert
   assigned logical 3 to button 3. Button 4 was correctly unmapped, but
   FOG tried to return to button 4, giving an I/O error and no highlighted
   button. Desired: after a successful assignment, select the newly
   assigned button through the existing drive-selection transition and
   browse that drive, with DN, DR, DX, DY, BASIC's default drive and the
   listing agreeing. Also decide what assigning None to the currently
   selected button should do. Never browse an unassigned button. Preserve
   cancellation and HOME protection.
   [Separate hardware observations](../VCCTEST/SDPAINT/VERIFY.md#separate-hardware-observations)
   [Quit and LIST investigation](evidence/SDPAINT-quit-list-audit.md)
   The December 10 review reproduced a mixed physical-button drive state
   and traced successful COPY to its discarded return packet. Both
   corrections await approval.
   [Drive-state and transition review](evidence/HOMELIST-final-optimization-reconciliation.md)
   Preserve the FSET source-drive check and on-disk selection reset pending
   targeted interrupted-operation recovery tests.
   OPSRET passed hardware acceptance (20 of 20, 2026-12-12) and is the
   latest hardware-accepted development checkpoint. COPY, Move and KILL
   return to the source browsing context. Codex's audit also passed.
   Remapping logical 3 between buttons 4 and 3 no longer reproduced the
   I/O error. Confirmed defect: assigning None to the active drive button
   clears it but refreshes the listing with the unmapped drive. Desired:
   return to HOME through the existing HOME path. None on an inactive
   button and cancel keep the browsing context. ASSIGN.DSK (ff09828)
   implements this; Codex's audit then found a physical-HOME regression
   (HOME on logical 2 or 3), keyboard assignment ordering and CTRL matrix
   defects, and SD context loss on opening the dialog. ASSIGN2.DSK revises
   it (17,680 resident bytes), VCC verified; physical acceptance and Codex
   review pending; superseded by ASSIGN3, which fixes a bad B$(D) subscript at line 192 ([ASSIGN3 verification](../VCCTEST/ASSIGN3/VERIFY.md)). The unthrottled right-click release opening the file popup
   is documented separately. [ASSIGN2 verification](../VCCTEST/ASSIGN2/VERIFY.md)
   ASSIGN3 passed hardware acceptance (24 of 25; physical HOME on logical
   drive 3 waived). EMPTYB.DSK lets keyboard Ctrl+digit assign an empty
   configured button; it passed hardware acceptance (8 of 8, ?MEM 801)
   ([verification](../VCCTEST/EMPTYB/VERIFY.md)). BTNADR.DSK makes Ctrl+2..7
   address explicit button positions ([verification](../VCCTEST/BTNADR/VERIFY.md)); superseded by BTNRNG, which
   limits the range check to button-addressed keys; it passed hardware acceptance
   (7 of 7) ([verification](../VCCTEST/BTNRNG/VERIFY.md)). BTNDSP.DSK simplifies the
   keyboard dispatch (-30 bytes) ([verification](../VCCTEST/BTNDSP/VERIFY.md)).
   Performance observation, not investigated: opening a .FOG collection
   with a single entry takes over 20 seconds from SD or floppy alike. The
   similar delay on both suggests fixed processing overhead, a hypothesis
   only. Investigate before closing the performance optimization phase.
   BTNADR, BTNRNG and BTNDSP passed hardware acceptance; BTNDSP is the latest
   accepted checkpoint. Drive-selection and assignment development is complete.
   Pending minor rendering correction (not investigated): when mounting a
   disk image from an SD folder by keyboard, the mouse pointer can stay
   visible during the mount transition; a mouse click does not show it.
   Check later whether the keyboard path bypasses the pointer-erase routine
   (GOSUB8) or its equivalent. No compensating redraw is to be added.
   RENAME: the BACKSPACE defect, invalid filenames and the reset of page and
   selection after a successful RENAME are corrected in RENTY.DSK (supersedes
   RENCTX.DSK, RENFN.DSK and RENAME8.DSK), VCC verified and hardware accepted
   ([verification](../VCCTEST/RENTY/VERIFY.md)). Two follow-ups are assigned:
   trailing field padding in the editable name of an extensionless file
   (`LOTUS.   `), and a duplicate-name RENAME (Error 33 at line 638) that
   stops FOG instead of returning to the editor. Both are corrected in RENDRV.DSK
   (supersedes RENDUP.DSK; VCC verified and hardware accepted,
   [verification](../VCCTEST/RENDRV/VERIFY.md)).
   Group Move to a full destination (Error 28 at FOGOPS line 120) now shows
   "Disk Full" in OPSERR2.DSK (physical acceptance pending).
3. SDPAINT passed hardware acceptance. Robert reported noticeably
   smoother SD keyboard browsing, with mounted browsing still faster.
   Keep the two guarded calls and the Paint-only experiment.
   The combined-call implementation is suspended pending architectural review.
   Review the measured residual latency and a coherent validation
   policy before broadening the experiment. PathText, selection-only
   numeric publication, conditional footer redraw and further mounted
   allocation changes remain separate.
   [SDPAINT verification](../VCCTEST/SDPAINT/VERIFY.md)
   [Combined-call proposal](evidence/SDLEAN-combined-call-proposal.md)
   [Mounted browsing profile](evidence/SDLEAN-mounted-browsing-profile.md)
4. Keep the interactive decoder in Utilities. The built-in recoverable FOG
   error reporter should offer default OK on the existing recovery path
   and Info to show the saved error description in place. Scope the initial
   design to standard BASIC errors from HOME's 22-byte ERRCODE.DAT records.
   Preserve EC/EL, reuse the existing background capture and HPUT, and keep
   OK available if the lookup fails. ERRCODE.BAS generates the table.
   Preliminary estimate is 160–230 resident token bytes. Implementation
   and hardware verification still need approval.
5. Finish release compatibility, licensing, runtime Help, and clean media
   smoke testing per RELEASE512.md.

6. Ship only COCO3.FNT and FOG.FNT as font files on the final HOME disk.

7. OS-9 disk recognition: DONE (OS9REC, physically accepted 2026-12-22, FOG-261222.1; see item 44). Original scope retained below.
   Investigate OS-9 disk recognition. The Disk BASIC directory renderer
   currently shows garbage on affected OS-9 disks. Robert also observed
   a stale filename from a recently browsed directory. Recognize the disk,
   show its volume name and the label "OS-9 DISK" in the top pane,
   suppress the Disk BASIC listing, and offer launch in the bottom pane.
   Run a readily identifiable BASIC loader when present. Otherwise,
   attempt DOS. When loading starts, hand control to the disk software.
   Limit this to recognition and launch. OS-9 filesystem browsing and
   modification, elaborate loader discovery, boot validation, retries
   and post-launch error detection are outside scope. Whole-disk BACKUP
   may be appropriate through the planned DISKOPS utility on the Utils disk.

   Physical testing of MEMTRIM (2026-12-20) confirmed the problem is
   inherited: with the same disk images, CFSDX and MEMTRIM behave
   identically, and both interpret some OS-9 disk contents as DECB
   directory entries. Scope additions:
   - Investigate and restore reliable OS-9 identification, using the
     original Color FOG v1.0 implementation as the reference.
   - Display the disk name and the OS-9 identification.
   - Prevent inappropriate DECB file operations on recognized OS-9 disks.
   - Retain Robert's previously established OS-9 boot policy.

8. Restore the vertical operation popup for SD .DSK images. Discuss the
   design of INFO, Copy/BACKUP, Boot/DOS and other actions separately.

9. Revisit HELP module naming and the updated ten-line page format.

The following ideas are for investigation. Implementation awaits approval.

10. **Deferred: alphabetic filename navigation.** KEYNAV (`a617b61`)
    remains an experimental checkpoint for first-letter jumps in mounted
    Disk BASIC directories. Native SD searches beyond the visible window
    and .FOG collection searches still need a practical design.
    KEYRPT is the preferred keyboard implementation (integrated in DOGLEAN).
    Revisit filename navigation separately from the established desktop
    shortcuts.

11. Consider showing the entry count in INFO for a .FOG collection file.
    Prefer a count already available during existing processing. Keep
    the INFO response time close to the current behavior.

12. Investigate consistent right-click behavior. Right-clicking a visible
    entry should select it if necessary and open its applicable operation
    popup. Reconcile mounted files, SD directories, SD disk images and
    collection entries. Coordinate this work with the vertical SD image
    popup in item 8.
13. Review the error-handling architecture for overzealous trapping. This is
    a future investigation, not authority to change unrelated handlers.
    Consider recoverable user errors that unnecessarily terminate FOG, traps
    that duplicate what the ROM already provides, redundant ON ERR setup and
    restoration, and defensive checks for conditions that cannot realistically
    occur. Look for ways to simplify recovery paths without reducing
    reliability. Separate genuine hardware and filesystem failures from
    hypothetical or emulator-specific conditions. The text screen is the
    diagnostic log: keep the raw ERNO/ERLIN marker and drive information.
    Known cases for the review: RENAME on write-protected non-HOME media
    (a floppy or image in another drive) raises Error 30 at FOG.BAZ line 638,
    which the global handler recovers only for errors 31 and 33, so FOG
    stops. Also unconfirmed: whether a failed PUT or CLOSE on a dirty
    random-file buffer leaves the buffer dirty, so that the later CLOSE
    retried by a handler (FOGOPS 854, GROUP 95 and 553, SETUP 1000) fails
    again and loops. Settle it with a physical test: flip HOME's
    write-protect tab at the FOGOPS "to which drive?" prompt, then answer.

14. Restore English error messages. FOGOPS (proposal D) is implemented in OPSERR2.DSK (supersedes OPSERR.DSK; VCC verified, physical acceptance pending); resident FOG (proposal C) is still deferred. Reuse HOME's
    ERRCODE.DAT and the SETUP/MOD lookups. The lookup must never raise a
    second error when HOME or the file is inaccessible. Evaluate resident
    FOG and the swapped FOGOPS separately; this also covers the Group Move
    Error 28 dialog.

15. Restore the source context after a file-operation error. (Partly done by OPSREC, item 45: a duplicate destination and a full destination now return to the source context; other errors still return to HOME.) After the FOGOPS
    error dialog (for example Copy or Move to a full destination) FOG returns
    to the HOME listing instead of the source drive, page and selection. This
    is inherited behavior, identical in RENDRV, and was left unchanged by the
    error-message work. A successful Copy, Move or Kill already restores the
    source context (OPSRET); the error path through lines 850-858 does not.

16. Add a system-requirements check to the final Color FOG Loader. The Loader
    should verify the requirements before it loads resident FOG: CoCo 3
    compatibility, 512K RAM, CoCo SDC presence, compatible SDC-DOS, writable
    HOME media and sufficient HOME working space. Investigate whether the
    existing FDRV.SWP initialization (FOG.BAS lines 26-29, a cold-start
    write to HOME) can serve as the writability check; a write-protected HOME
    currently stops the cold start at line 29 with `Error 30 in line 29`.
    Report each unmet requirement in clear English. Reuse the existing startup
    checks (CPU and RAM probes, SDC and DOS detection) instead of duplicating
    them, and keep the checks in the Loader, outside resident FOG, wherever
    practical. This is a future Loader assignment, not authorization for
    immediate implementation. A write-protected HOME (cold start, marking files)
    is a consequence of this requirement and needs no separate correction. The
    inventory of files FOG writes to HOME is kept in [HOME-WRITES](HOME-WRITES.md)
    for the User Guide.

17. Performance: .FOG collection open. Robert has moved this ahead of the remaining
    error-handling and rendering work. Investigation results and a ranked set
    of options are in [PERFOPEN](../VCCTEST/PERFOPEN/README.md). A physical
    timing probe (TIMEPRB, diagnostic only, [instructions](../VCCTEST/TIMEPRB/VERIFY.md))
    is built for the hardware measurements. The warm-return analysis for GROUP,
    FOGOPS, INFO and HELP is in [WARM-RETURN](../VCCTEST/TIMEPRB/WARM-RETURN.md);
    nothing is implemented. Physical results (SD HOME 9.4 s, floppy HOME 16.4 s, stopwatch
    about 20 s) and the ranked reassessment are in
    [PHYSICAL-RESULTS](../VCCTEST/TIMEPRB/PHYSICAL-RESULTS.md). Investigation only. A second diagnostic probe (TIMEPR2, [instructions](../VCCTEST/TIMEPRB2/VERIFY.md))
    splits the job-ticket step and times an INFO round trip; the mailbox and tag-82
    reassessment is in [ANALYSIS](../VCCTEST/TIMEPRB2/ANALYSIS.md). SD HOME is a User Guide
    performance recommendation, not a Loader requirement; floppy HOME stays supported.
    Concluded: TIMEPR2 floppy results (FDRV.SWP read 0.87 s, FSET.SWP write 0.53 s, open about 23 s by
    stopwatch) are recorded in TIMEPRB2/VERIFY.md. Robert: floppy HOME is not a primary target. All
    collection-opening optimizations are shelved; the diagnostic builds and evidence are preserved.

18. Mounted-directory string allocation (complete; ALLOCC hardware-accepted). Line 126 allocates about 50 bytes
    per selection move; a collection every 17 moves adds a visible pause. Grouped drive suffix alone: -5 resident bytes,
    -5 bytes per move; with capped name padding: +5 net resident, about 30 bytes per move (frames identical in VCC).
    See [ALLOCSTR](../VCCTEST/ALLOCSTR/README.md). Variant C approved and built as ALLOCC (FOG-261213.7, 17,815; [record](../VCCTEST/ALLOCC/VERIFY.md)); physical
    acceptance passed (8/8, ?MEM 709) and Codex audit passed. Directory-navigation optimization phase complete.

19. Keyboard mount pointer erasure (PTRERA, FOG-261213.8, 17,821, +6). The pointer was never erased on a mount; the
    mouse path hid it only because the click lands in the wiped list area. One shared `GOSUB8` at line 130 fixes the
    keyboard path. See [record](../VCCTEST/PTRERA/VERIFY.md). Its correction was exercised in MARKONE's 14/14 physical testing. Codex's independent review of PTRERA was completed as part of its MARKONE review, explicitly covering lines 2 and 130, the keyboard and mouse mount paths, pointer-erasure timing and artifact verification.

20. Initial file marking (MARKONE, FOG-261214.1, 17,835). Ctrl+click and Ctrl+Enter now mark the selected file, so a
    one-file disk can contribute to a Group; see [record](../VCCTEST/MARKONE/VERIFY.md). Hardware-accepted (14/14 physical checks; ?MEM 661/710/654).
    Codex review completed before physical acceptance. Deferred enhancements (visual marking and deselection work): yellow filename highlighting for marked files;
    individual deselection (Ctrl+click on a marked file removes it). It needs the in-memory
    list entry removed, later FSET records shifted with GET/PUT, the header count rewritten, and the count text refreshed
    (GOSUB38 when it reaches zero). Robert's decisions after the investigation: individual deselection is deferred; colour 4 (yellow) is intentional and
    shared with .FOG files (marked files and collections are visually related; BANK.ASM: BAS 6, BIN 7, FOG 4, FNT 3,
    graphics 5, killed 1, default 15); clearing may redraw the whole page from the existing directory cache; no disk reread
    to restore colours. The hand-tokenized design before YELMARK used the page rebuild (line 82) to set
    FA(R,0)=4 for marked ordinals on the page, marking sets it and reprints the one name, and clearing redraws with GOSUB62.
    Estimated about +120 resident bytes (105-140); about +95 if marking redraws the whole page. FA is a display copy rebuilt
    from the native directory cache on every page build, so no original colour is lost. Deselection estimates, for the
    record: about +220 general, about +85 pop-last-only.
    Usability observation from physical testing: there is no obvious keyboard way to clear all marks without changing
    drives. Investigate a Clear List action in the bottom file-operation menu position when FS>0, reusing GOSUB38 and
    the existing restoration path. The Clear action was built separately as CLEARSEL (item 21) and yellow highlighting
    as YELMARK (item 22). Individual deselection remains deferred.

21. Clear marks from the menu (CLEARSEL, FOG-261214.2, 17,872, +37 against MARKONE). With FS>0 the bottom menu item reads
    Clear and runs `GOSUB38`, then returns to browsing with selection, page, bevel and pointer unchanged; cancelling
    leaves the marks. See [record](../VCCTEST/CLEARSEL/VERIFY.md). Hardware-accepted (8/8 physical checks, "no notes... smooth"; clean-exit ?MEM 624 and 666, workload not recorded). Codex independent review completed with no source blockers.

22. Yellow marked filenames (YELMARK, FOG-261214.3, 17,988, +116 against CLEARSEL). Preserved as a reproducible
    checkpoint with VCC functional and timing evidence. The Codex blocker (subroutine at line 43 interrupting the line 42 to 45
    HCLS restoration) was corrected by moving it to line 41; physically accepted by Robert on 2026-12-15 (8 pass, 0 fail, 2 not tested: cancelled Copy and 24 marks/25th rejection; hardware clean-exit ?MEM 564; "Beautiful and smooth! I LOVE the highlighting! Worth the hundred odd bytes!"). Codex's independent review completed with no remaining source blockers. Physical responsiveness was satisfactory, so no further highlighting optimization is requested; the measured per-mark overhead (about 44-46 ms per mark per page build, about 1.1 s extrapolated at 24 marks, not measured) stays in the engineering record. Palette index 4 for marked filenames is intentional: it shares the colour of .FOG files because marked selections can become Groups. Individual deselection remains deferred and the inherited duplicate-mark mismatch stays a separate known issue. The [record](../VCCTEST/YELMARK/VERIFY.md) includes the timing limitations and links to the
    separately tracked inherited duplicate-mark selection/bevel mismatch.

23. Duplicate-mark selection correction (DUPSEL, FOG-261214.4, 17,992, +4 against YELMARK). Robert judged the inherited
    mismatch minor; the investigation found a straightforward reorder (`F=N` moved to the accepted paths of lines 30 and 34).
    The same early assignment affected every mouse rejection at line 30 (duplicate, 25th mark, flagged file) and the staging
    validation rejection return (`SE`, drive number above 3; not a disk write failure, since actual OPEN/PUT/CLOSE errors keep the
    inherited fatal handler). One focused VCC check passed. Physically accepted by Robert on 2026-12-15 (6 pass, 0 fail; hardware
    ?MEM 490 after marking 23 files and exiting with Q; "no notes... it's not too easy to accidentally clear your hard-clicked
    list. I like it."). Codex's independent review completed with no source blockers. The inherited selection/bevel issue is
    resolved; the YELMARK record is unchanged. Unquantified observation, not investigated: exiting with X seems to leave slightly more free memory. See the
    [record](../VCCTEST/DUPSEL/VERIFY.md). Individual deselection remains deferred.

24. Resident memory recovery (MEMTIDY, FOG-261215.1, 17,834, -158 against DUPSEL). Investigation of the resident program measured
    about 400 bytes of savings with the real tokenizer. Group A (authorized) only changes how the source is written: hex
    constants as decimal, unnecessary unquoted spaces and stray colons; quoted strings, padding and behavior are untouched.
    Group B (local rewrites including `LEFT$(CL$,n)` padding at lines 79, 126, 882 and 1016, where the extra blank cell at
    line 126 is acceptable if adjacent graphics and fields are unaffected, the drive-button and POKE-pair routines, `IF FS THEN`
    tests, the Setup loader) and Group C (menu up/down unification, line 1016 reuse of line 78, shared module loader,
    variable reuse) remain not authorized. The two-space popup strings and their centering are to be preserved. See the
    [record](../VCCTEST/MEMTIDY/VERIFY.md) and the [HPRINT design note](HPRINT-Padding-Design-Note.md).
    Group A is physically accepted (8 pass, 0 fail; hardware ?MEM 704 early, 644 after 24 marks with Q, 655 with X; the Q/X difference is
    observed, cause unestablished) and Codex-reviewed with no blockers.
    Group B is implemented as MEMLOCAL (FOG-261215.2, 17,715, -119) and physically accepted on 2026-12-16 (10 pass, 0 fail;
    hardware ?MEM 830 after light use, 795 after 24 marks with Q) and Codex-reviewed with no source blockers. Cumulative resident
    recovery from DUPSEL is 277 bytes (MEMTIDY -158, MEMLOCAL -119). See the [record](../VCCTEST/MEMLOCAL/VERIFY.md).
    Group C was reassessed selectively: C1 (vertical menu only) and C4 (shared wait-for-key) are implemented as MEMSHARE
    (FOG-261215.3, 17,653, -62), physically accepted on 2026-12-16 (8 pass, 0 fail, 1 inconclusive on simultaneous
    directional-input priority; hardware ?MEM 823 after light use, 843 after 24 marks with Q) and Codex-reviewed with no source
    blockers; see the [record](../VCCTEST/MEMSHARE/VERIFY.md). Robert's possible slight Ctrl+click sluggishness is subjective and
    unmeasured. One unreproduced first-run lockup during multi-file selection is recorded for observation only (the focused
    source review found no credible link to C1 or C4; watch for recurrence, no investigation under way). The resident-memory
    recovery phase is closed: DUPSEL 17,992 to MEMSHARE 17,653, 339 bytes in total (MEMTIDY -158, MEMLOCAL -119, MEMSHARE -62).
    C1 deliberately keeps 4 extra bytes to preserve the idle-poll cost. C2 is
    deferred (it adds a colour assignment, couples the no-disk error path to the OS9 placeholder routine and needs a stack
    investigation); C3, C5 and the horizontal menu remain deferred. Audible click feedback (item 25) and `CLEAR3000` are untouched.

25. Audible click feedback (deferred usability request from Robert; not started, not investigated). Robert requests a click sound when
    a file or folder is clicked. To examine later: the existing ROM click routine (Robert recalls an EXEC address around 43345, **not
    verified**), its current uses in FOG, and the feasibility of sharing its address through a variable. Weigh both tokenized program
    savings and runtime variable cost against the added call sites. Existing rejection sounds must be preserved.
    SD folder navigation portion CLOSED 2026-12-17: entering an SD folder (mouse or keyboard) and successful parent navigation now click, via
    the native FOLCLICK change (FOG-261216.1; HGP1 +12 bytes, resident BASIC unchanged). Physically accepted by Robert (seven of seven;
    hardware ?MEM 847) and Codex-reviewed with no source blockers; see the [record](../VCCTEST/FOLCLICK/VERIFY.md). Audible feedback in
    other modules remains deferred until their respective functional reviews.

26. CLOSED. Omit deleted DECB directory entries from the normal listing (LIVEFILE, FOG-261216.1, resident 17,663, +10): physically
    accepted by Robert on 2026-12-16 (seven of seven; hardware ?MEM 854 and 850; physical-floppy Rename and Kill verified on hardware)
    and Codex-reviewed with no source blockers. Net resident recovery since DUPSEL is 329 bytes. See the [record](../VCCTEST/LIVEFILE/VERIFY.md).
    Robert confirms that showing deleted entries was an intentional original design accommodation for a possible undelete module, not an original programming defect. Undelete will
    not be part of resident FOG; any future utility resides on CFUTILS (item 27). Normal enumeration should match Disk BASIC DIR.
    Findings: native ReadDir (BANK.ASM, `$7F00` gate) serves physical floppies (DSKCON) and SDC-mounted images alike, parses all
    eight entries per sector, stops at first byte `$FF`, and returns first byte `$00` as a record named `?...` with colour
    attribute 1 (no other file class uses 1). Killed entries therefore currently take a Files count, a cache record and a page
    position; strings exist only for the 24 displayed names, so they use no extra string memory. Selection is already refused for
    `?` names (lines 30 and 502). Implemented: one extra test in FOG.BAZ line 73 (`OR ASC(T3$)=1`, about 10 resident token bytes,
    no native change, no new variable), skipping the cache write exactly as the existing FOG.SWP, FSET.SWP, FPATH.SWP and
    FDRV.SWP filter does. Filtering in native ReadDir is not recommended: it changes the checksummed legacy bank, and a sector
    of eight deleted entries would return COUNT=0 with DONE=0, which line 72 (`IFC=0THEN79`) treats as end of directory. The
    on-disk directory is never written; file operations address records by cache index and name, not by directory slot.
    The now-redundant `?` tests (lines 30 and 502) are retained; they may be retired later, after verification.

27. Future development concept: a CFUTILS undelete utility. It would be a project in its own right, is not planned or scheduled,
    and has no design work started. It would restore deleted entries that normal FOG listing omits (item 26).

28. Utilities and SETUP follow-ups, deferred after UTLHOME acceptance.

    - DONE (UTLFLOP, physically accepted 2026-12-22): for physical floppy HOME, Utl selects the opposite side of the same physical floppy by toggling bit 6 of the drive-table value.
    - Investigate reusing existing text-entry code for Home Path.
    - Validate Home Path in SETUP by mounting `CFUTILS.DSK`. Warn in advance that the image in the non-HOME slot will be replaced. Trap invalid-path errors and offer **Try Again**.
    - DONE (THEMEMOV, physically accepted 2026-12-20):     - Move theme selection entirely into THEME. Keep SETUP's current Theme line as the module launcher and remove its theme buttons, labels, and associated loading and selection code. Preserve the button positions in THEME and enable keyboard navigation.
    - Consider replacing `Utl` with `U`, an asterisk, or a compact HDRAW combination-wrench icon.

29. F1 in SETUP: DONE in DRAWLEAN (physically accepted 2026-12-21; first dispatch target of line 130 is now 300). Still open: decide
    whether the Ctrl+Help (FHEDIT) path in THEME is obsolete after the earlier removal of the FHEDIT shortcut; it has not been
    exercised in THEMEMOV or DRAWLEAN acceptance, and removal is not authorised.

30. DONE in POPLEAN (physically accepted 2026-12-21): cleanup requested by Robert after DRAWLEAN acceptance.
    - The THEME Colors button is still drawn grey although it works. Restore the normal enabled appearance when available and keep
      the disabled look during editing; review the old dynamic grey-background contrast logic (THEME 38, 837), which Robert believes
      is no longer needed.
    - Simplify the SETUP popup artwork update after theme adoption: reuse the existing artwork and repaint only a changed border,
      redrawing the background only if its colour changed; shade-only changes need no reconstruction.

31. THMEDIT: DONE (physically accepted 2026-12-21; THEME-261220.10, eight checks). Requirements as approved 2026-12-21: These supersede the earlier proposal (dirty-state comparison, Z variable, Save-inactive guard and the
    TN<>SN exception are dropped).
    - Cancel during editing discards the pending changes and returns to normal theme selection inside THEME; Cancel in selection mode
      still returns to SETUP. Field-level BREAK is unchanged. Saving a slot stays distinct from adopting a theme into SETUP.
    - While editing, the theme-selection swatches and the Colors button are disabled and dimmed. The Apply button reads Save during
      editing and stays enabled even when no colour has changed; the existing name editor remains part of Save, so renaming, copying
      and modifying a theme all work. No extra name shortcut or hit box. Save and Cancel both restore the normal controls.
    - Keyboard legend: the Apply/Cancel text on line 6 is removed; the variable-editing label moves from line 4 to line 6 and is
      cleared when the edit is accepted or cancelled, leaving no stale label. Keyboard shortcuts stay; confirmation wording follows
      the active button labels (Save).

33. THMLABEL: DONE (physically accepted 2026-12-22; THEME-261220.11, six checks): THEME title, parameter-letter highlight, row 6 edit label,
    key hints and first-entry dimming (see item 1).

35. SNDFDBK: DONE (physically accepted 2026-12-22; SETUP-261220.7, THEME-261220.12, seven checks): audible navigation feedback in SETUP and THEME.

36. APPLYSND: DONE (physically accepted 2026-12-22; SETUP-261220.8, THEME-261220.13, five checks): THEME Apply simplified, SETUP sound routing.

37. SETLAY: DONE (physically accepted 2026-12-22; SETUP-261220.9, THEME-261220.14, five checks): SETUP lower-pane layout, drive-button sounds, THEME polish.
    Ctrl+Enter was removed; Ctrl+click is kept as the mouse edit entry (destination slot, first field, no prompt).

38. SETFIN: DONE (physically accepted 2026-12-22; SETUP-261220.10, THEME-261220.15, three checks): heading column, THEME button artwork, IBM default font
    built into every polish candidate (docs/STANDALONE.md).

39. DONE in UTLQUIT: the THEME editing hint is ` Up/Dn Ent Brk (Sh)` (19 columns).

40. DOCUMENTATION CONSOLIDATION (Robert, 2026-12-22): incorporate into the final Markdown edition of the Unraveled Guide the section "SD references in a .FOG
    collection" and the revised "User .FOG group" entry added to docs/Color FOG Unravelled.txt (entry layout, the absolute-path validation rule, exact-match
    reuse of tracked mounts, Utl's <Home Path>CFUTILS.DSK, and the manual Group rebuild for a Home Path other than /FOG/). Alternative Home Path support
    stays a documented manual Group operation: no new path-resolution code and no relocation utility for this release. The font
    distribution (HOME keeps FOG.FNT and FONT.FOG; CFUTILS.DSK carries the eight original fonts) is described under "Font distribution" in the same file.

41. UTLQUIT: DONE (physically accepted 2026-12-22; UTIL-261222.1, five checks): Utilities Quit to BASIC or FOG, font distribution (HOME FOG.FNT and
    FONT.FOG only; eight fonts on CFUTILS.DSK; builder removals/additions with pinned payloads).

42. UTLPOL: DONE (physically accepted 2026-12-22; FOG-261220.4, UTIL-261222.2): integrated Utilities launch, UTIL startup keeps the graphics screen,
    FONTS.FOG rename, SD banner.

43. UTLFLOP: DONE (physically accepted 2026-12-22; FOG-261220.5): Utl for a physical floppy HOME (opposite-side convention, see docs/STANDALONE.md and the architecture
    text) and FOG.USR removed from the distribution builder. Physical HOME side 1 was waived at acceptance (side 0, SD HOME, keyboard and mouse passed).

44. OS9REC: DONE (physically accepted 2026-12-22; FOG-261222.1): OS-9 recognition (DD.TKS = low byte of DD.SPT, 8..63), volume name on row 5 (`V$`), `OS-9 disk` label, `*DOS*` on every recognised OS-9 disk with no bootability check, marking and file-operation menus blocked, `D$` cleared before the first disk access, Help return through the mounted refresh. The empty-drive transition was waived at acceptance. A floppy OS-9 disk was not tested. See the architecture text, "OS-9 disks".

45. OPSREC: DONE (physically accepted 2026-12-23; FOGOPS-261223.2, spelling corrected in 261223.3): FOGOPS batch recovery for a duplicate destination (Skip or Cancel, Cancel default) and a full destination (graceful stop), active-batch cancellation removed (it did not work on hardware) in favour of `Please wait...` and a completion popup with OK, explicit counter loop because ON ERR GOTO resets BASIC's stack. A future enhancement may treat the marks as an outstanding-work list (keep only skipped and unprocessed files); deferred until after release. Replace and automatic partial-file cleanup were deliberately not implemented. See the architecture text, "FOGOPS batch operations".

46. DOGLEAN: DONE (physically accepted 2026-12-24; FOG-261224.8): integration of Codex's accepted work. DOGPOL Disk Information (pie click, HELP-style frame, banked artwork, Backup/Format through DISKOPS, tag-68 hand-over), KEYRPT held-arrow repeat, Ctrl+Q for immediate quit (plain Q inactive, X keeps the confirmation), Ctrl+I for Disk Information, compacted DISKOPS-261224.2, the routine text-message cleanup (Loader, FOG, SETUP, THEME, FHEDIT; FHEDIT now built from source), the updated Help page 1, and Codex's resident compaction (99 tokenized bytes, minimum clearance 287 to 400). Fifteen checks passed, none failed, the physical-floppy HOME Utilities shortcut was waived, FHEDIT launched on hardware, clean-exit ?MEM 499. See ../VCCTEST/DOGLEAN/VERIFY.md. The Codex records are in ../VCCTEST/DOGPOL, KEYRPT and DOGCMP.

47. Deferred optimization (recorded 2026-12-24, no code change): Shift+Left re-reads and redraws the whole directory even when the selection is already at the first entry or first page (Robert, DOGLEAN acceptance: "not new behavior"). In a future review, skip the refresh when the selection is already at the requested endpoint, and consider the equivalent Shift+Right case at the last entry. Resident FOG is frozen for the initial public release, so this waits unless it proves release-blocking.

48. INFADR: DONE (physically accepted 2026-12-24; INFO-261224.1): compact INFO shows Disk BASIC BIN load, end and execution addresses on row 14 by walking the validated FAT chain through the mounted binary machine-language file path (unsupported or malformed headers show "BIN addresses unavailable"; sector I/O errors use the existing INFO handler). Five approved compactions recover 83 tokenized bytes; the walker adds 699 (net +616: INFO 4,542 -> 5,158 bytes, 2 -> 3 granules, HOME free granules 4 -> 3). No resident FOG change; handoff stays tag 73 launch and tag 82 return. Nine checks passed. Implemented and recorded by Codex (69a5837, c105b1a); see ../VCCTEST/INFADR/VERIFY.md.

49. Deferred until after the December 31 release (Robert, 2026-12-25): Up/Down keyboard navigation between the three THEME action buttons (Chart, Apply, Close). Not implemented in the RELPOL polish candidate; mouse and the existing letter keys (A applies and stays, Enter applies and returns, C closes) are unchanged.

32. THMLOAD: DONE (physically accepted 2026-12-21): THEME opens FOG.CFG once for the theme scan (about 11 s to 10 s on hardware).

Dormant observation: an intermittent double render after Ctrl+Right has been reported by Robert but not seen recently. Its cause and
resolution are unconfirmed; no investigation or corrective code is requested.

50. RELPOL and RELFIN: DONE (physically accepted 2026-12-25; THEME-261225.1, SETUP-261225.1, FHEDIT-261225.1, FOG-261224.8 resident unchanged): release polish on INFADR. THEME shows a solid colour sample between L and T while a colour is edited, Apply (A or click) applies and stays in THEME, Enter applies and returns, Cancel is now Close (it never undoes an applied theme) and Colors is now Chart; Magic is the default and top-left theme (slots 1-4 are named by the DATA line compiled into THEME, SETUP and FHEDIT, Grey moved to slot 12); Robert's FOG.HLP. RELPOL: 15 PASS, 0 FAIL, 0 OTHER, ?MEM 499 to 518. RELFIN (Limey and Blues swapped, updated Help, data files only): 6 PASS, 0 FAIL, 0 OTHER, ?MEM 527 to 499. See ../VCCTEST/RELPOL/VERIFY.md and ../VCCTEST/RELFIN/VERIFY.md.

51. Deferred until after the December 31 release (Robert, 2026-12-25): make Ctrl+F1 reuse Button 6's Utilities mounting logic before launching FHEDIT, preserving the originating Help context and the HOME disk, so it no longer needs CFUTILS to be mounted beforehand (without it the launch fails with Error 20; documented in the architecture text, "Utilities button"). Not implemented. Scope broadened (Robert, 2026-12-27, INFODRW2 physical testing; the text above is preserved unchanged; the identifier "O19" given for the original evidence was not found in the tracked files, so this item, the only Ctrl+F1 and CFUTILS record, carries the addition): Ctrl+F1 HELP editing is unsupported when HOME is on a physical floppy. FC errors were observed at SETUP line 300 and FOG line 309, and they persisted with CFUTILS accessible on the opposite physical side and mounted in SDC drive 0, although Utl browsing of that side works. With SD HOME and CFUTILS not mounted, Ctrl+F1 from FOG terminates the program rather than recovering gracefully (reported as observed; not reconciled with the Error 20 recorded above). Root cause unverified. Future work: validate that FHEDIT is available and return safely to the calling module when it is not. Accepted release limitation; no fix is implemented. Public documentation must state that HELP editing requires SD HOME and CFUTILS already mounted in the other SDC drive.

52. Deferred until after the December 31 release (Robert, 2026-12-25): skip the unnecessary lower-pane redraw in THEME after Apply (lines 920-921 clear and redraw rows 8-23). Not implemented; the behaviour is physically accepted.

53. CLOSED, not a defect (Robert, 2026-12-25): the missing MC/BC inversion in the keyboard button highlighting was physically confirmed to come from his theme's colour combination, not from the code. No change is planned.

54. FACTORY: DONE (physically accepted 2026-12-25; source commit aff4bf4, tag `factory-261225.2-hw-accepted`; SETUP-261225.2, THEME-261225.2, FHEDIT-261225.2, FOG-261224.8 resident unchanged): the distribution HOME image ships without FOG.CFG (`build.cjs --omit-config`). The first cold start loads SETUP automatically and SETUP regenerates the complete factory configuration from its compiled DATA: all twelve GOLD themes (four built-in and eight custom, Magic default with TC=0 and MC=15), zero floppy drives, SD buttons 0 and 1, IBM.FNT font record; no save is required to enter FOG. SETUP +172 tokenized bytes (7 granules, 8 spare), THEME and FHEDIT +2. Ten checks passed, none failed; final ?MEM 492 (the initial 22824 was taken in a different reservation state). Not covered: physical-floppy HOME and write-protected HOME. See ../VCCTEST/FACTORY/VERIFY.md.

55. NOFMT: DONE (physically accepted by Robert 2026-12-26 after Codex's hardware test; integrated at bc296e3 from Codex's 6ce634a; DISKOPS-261226.2, everything else byte-identical to FACTORY): Format is disabled on every target through the shared DOG entry (line 430 branches to the notice at line 408: "Format not available. / Use BACKUP with / BLANK.DSK instead."). The physical Format code remains in the source behind the guard. The release ships NOFMT.DSK `af5cbf48e895c368ac70ac5c7c4e22ae8447990deda7d5b63e3cf1b8c2bf9c03`, the byte-identical FACTORY CFUTILS.DSK `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` and, as a separate image, BLANK.DSK `f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa` (read-only; Git does not record the attribute, so the release packaging must set it). Release wording: Format is unavailable; to prepare a destination, run Backup with the write-protected BLANK.DSK itself as the source (no writable copy is needed) onto an **already sector-formatted**, expendable floppy or Gotek image (it replaces the destination contents and cannot lay down tracks on raw media or repair unreadable sectors). Preserved unchanged: FACTORY, its tag and its acceptance record, and SDFMT (branch candidate/sdfmt, VCCTEST/SDFMT) as a separate historical candidate. Codex's complete physical acceptance report is recorded in ../VCCTEST/NOFMT/VERIFY.md (10 Pass, 0 Fail, 1 Other counted from its table; initial ?MEM 22,824 and final 485, different runtime states; the one Other is the exact drive-mode and LUT bytes, selection and marks, which were not logged on hardware and were covered in VCC). The canonical builder is repinned to the NOFMT module: `node SRC512/build.cjs --candidate CFSD512 VCCTEST/POLISH <dir> --omit-config` writes CFSD512.DSK and CFUTILS.DSK byte-identical to the accepted NOFMT.DSK and CFUTILS.DSK (asserted by `acceptedBuilds` in WORK/POLISH.json, content guards on the marker, line 430 and the refusal notice; see docs/STANDALONE.md). FACTORY is historical, superseded and unsuitable for release, and still reproducible from its tag; the patch-in-place procedure in ../VCCTEST/NOFMT/BUILD.json gives the same bytes. In the distribution the HOME image is named `CFSD512.DSK` (Robert, 2026-12-26); NOFMT is the internal checkpoint name, annotated tag `nofmt-261226.2-hw-accepted` on bc296e3. See ../VCCTEST/NOFMT/VERIFY.md.

56. Deferred engineering investigation (recorded 2026-12-26; after the initial release): physical Format erased the wrong device. With HOME in SDC slot 1, Format of logical drive 2 (the real floppy) erased the Gotek on logical 3 and left the real floppy intact; reproduced on distinguishable media and also with the Gotek unmapped in FOG. Cause unresolved (the isolated ROM RESTORE and READ ADDRESS probes establish neither a ROM defect nor a hardware cause). NOFMT disables Format everywhere instead. Any further work needs a separately authorized, write-inhibited hardware trace from DSKINI RESTORE through WRITE TRACK on expendable media; no further destructive test and no physical Format promotion follow from this item. See ../VCCTEST/SDFMT/DEFECT.md. Author-confirmed observation and design requirement (Robert, 2026-12-26), a GUI accessibility issue separate from the wrong-target defect: during physical testing Robert encountered an IBM-formatted DSDD floppy. Color FOG reported an I/O error and "No disk", displayed neither the pie chart nor disk statistics, and provided no GUI route to attempt Format. When Format is eventually restored, access to the operation must not depend on successfully reading the destination's existing directory or allocation structures: formatting an unformatted or incompatibly formatted disk is a fundamental purpose of the operation. Resolving the wrong-target defect does not resolve this accessibility issue, and resolving this one does not resolve the defect. Documentation only; no implementation or further testing is requested.

57. Deferred engineering investigation (recorded 2026-12-26): unresolved VCC Backup/Verify discrepancy. In VCC 2.1.9.3, Backup of BLANK.DSK to an emulated floppy reports completion on both NOFMT and FACTORY, and Verify then reports "Data mismatch / Track 13 sector 1"; the two resulting floppy files are byte-identical (221,952 bytes, SHA-256 2f3274b0b37bf4a37714963c944220bd5b856a13e492b7ac89840fca49df173c), 227 sectors in the 35-track range differ from the source, and the first wrong byte is in zero-based sector 216. The SD source and the extended-memory source buffer matched BLANK.DSK. The failure already occurs with FACTORY, so it is not caused by NOFMT, and the cause is not established (it may be an emulation limit). On hardware the write-protected BLANK.DSK Backup to a Gotek verified all 35 tracks and a CFUTILS Backup to the real floppy verified, with no track 13 sector 1 mismatch on either, so the VCC result did not reproduce on hardware. The hardware results do not establish full-sector preservation of non-target media or cover physical I/O-error recovery. See ../VCCTEST/NOFMT/VERIFY.md.

58. Loader scrolling-text revision: DONE (Robert's text, authorized and delivered with item 59; FOGLoader-261227.3, physically accepted 2026-12-27). The resident FOG (FOG-261224.8) stays frozen for the initial public release except release-blocking defects.

59. INFODRW2: DONE (physically accepted by Robert 2026-12-27; Codex commit `fe36f5aa725ed6d8dbe607ef91fd3b477e3234d6` on INFODRAW `8119e0a589fc8d5c7468bf7e8da7cdb0344f0192`, integrated at `33b4d4c` and `dc9db05`; DISKOPS-261227.1, FOGLoader-261227.3; focused tally 18 PASS, 0 FAIL before the optional FHEDIT limitation investigation): Disk INFO draws its frame directly instead of building an eagerly generated artwork cache at startup, which frees artwork banks `$2B–$2D` (24 KiB, left unallocated), and the Loader splash delay is shorter (86 polls; F2 and right-click open the chooser, Space and left-click skip). It also carries Robert's revised Loader splash and scrolling credits. Format stays unavailable (the NOFMT guard is token-identical). The canonical build of these sources (commit `ebd9d2d`, HOME `915a5430…842f`) matched the accepted `INFODRW2.DSK` (`72bbfedd…9878`) in every file payload, chain, directory entry and the FAT and differed only in 606 after-EOF bytes (residue in the accepted image, 0xFF from the builder); CFUTILS is byte-identical (`a584441d…a10f`). The final release image is item 61. NOFMT's accepted images are rebuilt by commit `92cb9cc`. Physical benchmarks (Robert, counted manually, about ±0.25 s; video not yet analyzed), SD HOME / physical floppy HOME: configured cold startup ~25 s / ~45 s, warm startup ~8.5 s / ~14 s, fully populated Disk INFO ~6 s / ~13 s, Setup entry ~9 s / ~18 s, clean-exit ?MEM 499 (observed twice) / 492 (different configurations, not a memory-loss comparison). Release basis (Robert, 2026-12-27): the canonical builder's clean HOME image; the 606 after-EOF differences are acceptable; Codex's accepted INFODRW2.DSK and its hash stay as historical evidence; the final release image is item 61. See ../VCCTEST/INFODRW2/VERIFY.md and ../VCCTEST/INFODRAW/VERIFY.md.

60. Deferred GUI improvements (recorded 2026-12-27 from INFODRW2 physical testing; not implemented): (a) selected and unselected button colors can both appear white under certain themes; (b) the BACKUP and FORMAT selection popups retain hover detection, so restore Robert's original interaction method and remove the unnecessary hover code; (c) consider returning to Disk INFO after canceling BACKUP instead of returning directly to browsing; (d) consider an absolute record-range indicator beneath Help and Exit in FHEDIT; (e) consider consistent HELP cancellation using the standard cancellation controls. See ../VCCTEST/INFODRW2/VERIFY.md.

61. CFSD512 final release assembly: DONE and **physically accepted by Robert Emery on December 27, 2026** (operator-reported 8 PASS, 0 FAIL, 0 Other; initial ?MEM 22824, final 499, different initialization states; annotated tag `cfsd512-261227.4-hw-accepted` on `886d004a16aa74b72109b14563406eb7e6871451`). Robert authorized the build identity earlier the same day (HOME `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7`); that authorization was not hardware acceptance. Technical acceptance is not licensing clearance (PAL.BIN) or publication authorization. Inputs: the physically accepted INFODRW2 sources, Robert's verified `FOG.HLP` (`565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`, record 70 only; evidence in `VCCTEST/HELPEDIT`) and `FOGLoader-261227.4` (acknowledgment now "ChatGPT, Codex, Claude and Claude Code"); source commit `886d004a16aa74b72109b14563406eb7e6871451`; the builder's `acceptedBuilds.CFSD512` carries the new hash and keeps the previous canonical (`915a5430…842f`) and the physically accepted INFODRW2 (`72bbfedd…9878`) hashes as historical evidence; all NOFMT guards are retained. The three release images (`CFSD512.DSK`, `CFUTILS.DSK` `a584441d…a10f`, `BLANK.DSK` `f763549c…8caa`) are in `VCCTEST/CFSD512/`, verified file by file and reproducible from clean extractions. Focused VCC verification passed (details and limits in ../VCCTEST/CFSD512/VERIFY.md; not tested there: physical-floppy HOME, FHEDIT, hardware timing, the initial ?MEM). Finding: Space bypass in the Loader may need a second press because line 105 evaluates INKEY$ twice per poll (unchanged since NOFMT). Hardware coverage reported: first launch and automatic Setup, Magic desktop after Setup, HELP page 1 (release date and record 70), Disk INFO, the Format notice, a Ctrl-forced Loader launch with the revised scrolling acknowledgments, a warm start and a clean exit; not reported on this image: Backup cancel, the chooser and bypass shortcuts, a physical-floppy HOME run, FHEDIT, hardware timings (the Space-press finding stays untested on hardware). The HELP header line `ColorFOG SD            12/31/2026` was part of the accepted page. The checklist and record are in VERIFY.md. Open and separate: PAL.BIN redistribution permission, README/LICENSE/acknowledgment wording, release packaging (BLANK.DSK read-only attribute, FOG.USR in the private seed).
