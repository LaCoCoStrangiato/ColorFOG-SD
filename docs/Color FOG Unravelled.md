# Color FOG SD Unravelled

*How Color FOG SD works*

Color FOG by Robert Emery

Project: <https://github.com/LaCoCoStrangiato/ColorFOG-SD>. Questions, corrections and reports are welcome through GitHub Issues on the project page.

Copyright © 2002, 2004, 2026 Robert Emery. Color FOG's original software and documentation, including this guide, are released under the MIT License (see `LICENSE`). Third-party materials are not covered by the MIT License. They remain subject to their respective rights, licenses and attributions (see `ACKNOWLEDGMENTS.md`).

## Contents

- **Part I. Introduction**: what this guide is, a note on history, how to read this guide
- **Part II. Color FOG SD: what is different**
  - II.0 Design principles
  - II.1 The target and the release media
  - II.2 First launch and the default configuration
  - II.3 Logical drives and GUI positions
  - II.4 Utl and the Utilities disk
  - II.5 Help and the Help Editor
  - II.6 The disk tools: Disk Information, Backup and OS-9
  - II.7 Release building
  - II.8 Performance
- **Part III. Following the program**
  - III.1 Start at the desktop
  - III.2 Modules and shared state
  - III.3 The Loader
  - III.4 Browser line reference
  - III.5 One number, two possibilities
  - III.6 Directory browsing
  - III.7 The art of the Cursor
  - III.8 File operations, collections and Rename
  - III.9 Errors, BREAK and leaving FOG
  - III.10 SETUP, THEME and the other modules
  - III.11 CoCo DOG: Disk Information and Backup
- **Part IV. Disk files and record formats**
  - IV.1 File structures
- **Part V. Memory, strings and machine language**
  - V.1 What survives LOAD
  - V.2 The memory map at the workbench
  - V.3 BASIC strings and real memory costs
  - V.4 Machine-language calls
  - V.5 Installed native code and its checks
  - V.6 Variables and scratch space
- **Appendix A. BASIC variable index**
- **Appendix B. Support files and Utilities**
- **Appendix C. Limits you can run into**
- **Appendix D. Finding your way through a routine**
- **Appendix E. Disk INFO and CoCo DOG**
- **Appendix F. Looking up a POKE**
- **Appendix G. Reference Build and engineering evidence**
- **Appendix H. Bibliography**
- **Appendix I. Format deferred**
- **Appendix J. Historical editions and acceptance records**

## Part I. Introduction

### What this guide is

Color FOG SD Unravelled explains how Color FOG SD works: how the desktop is drawn, how the modules hand control to each other, where the data lives, and why the code is shaped the way it is. It is written for curious users and for programmers who want to read, learn from, modify or borrow from the program. It is not the user manual; start with the ReadMe and the built-in Help for that.

This guide describes **Color FOG SD 1.0**, the December 2026 release for the 512K Color Computer 3 with a CoCo SDC. The SD edition has its own version sequence, distinct from the original Color FOG 1.0 of 2004. Unless otherwise noted, the technical descriptions and BASIC line numbers refer to the final release. Historical performance and memory measurements retain their original build references. The reference build and supporting technical records are identified in Appendix G.

### A note on history

Color FOG was written by Robert Emery for the Tandy Color Computer 3. Originally developed for floppy-based systems, it evolved to support hard drives through HDB-DOS. Early versions received very limited publicity, with surviving disk images dating back to December 2002 and two known releases in 2003. Color FOG was also featured on the author's GeoCities website, portions of which survive through the Internet Archive's Wayback Machine.

The 2004 release of Color FOG 1.0 was accompanied by Robert's own account of how the program worked, titled *Color FOG Unravelled*. That document remains a useful introduction to many of the programming techniques and design principles carried forward into Color FOG SD.

### How to read this guide

Part II says what is different in Color FOG SD and how to use the main features. Parts III to V follow the program in detail, and the appendices are reference material.

**Line numbers.** BASIC line numbers in Parts II to V and the appendices refer to the final release source named in Appendix G, unless a passage says it is describing an earlier build. A line number is a pointer into one build, not a promise about later ones; where a statement matters more than its address, the text says what to look for. The variable index (Appendix A) and the POKE reference (Appendix F) were regenerated from the final tokenized programs.

---

## Part II. Color FOG SD: what is different

Color FOG SD keeps the structure of the original program (a Loader, modules that share a small set of global variables, and data files) and its look. What changed is the machine it runs on and the storage it talks to. This part says what you will notice as a user and why. Part III follows the code.

### II.0 Design principles

**Simplify, then add lightness.**

That is the guiding principle behind the whole project. Each change to the program is measured against it. The working practice that follows from it is short:

> Transplant the original implementation when moving a routine. Carry forward Bob's techniques, drawing order, geometry, and hardware workarounds. Use the existing code and conventions as the starting point for new features. When a different implementation is necessary, explain the reason and demonstrate its benefit. Check rendering quality and performance on the physical CoCo. Emulator runs can verify control flow and memory use.

The principles in more detail:

- **Eliminate work first.** Do not reread what is in memory, redraw what is on screen, or recalculate what has not changed.
- **Spend bytes where they make a difference.**
- **Trust established internal data, and provide recovery.** Follow the writer of internally generated data, and keep a recovery path for when the data is missing or invalid.
- **Preserve the experience.** Bevels, fonts, theme colors, sounds and familiar gestures are part of what Color FOG is.
- **Keep the work small and the engineering record durable.**

Cassette operations and their launch routes have been removed from FOG. Where this matters to the code (the shared cassette buffer, the drawing table, font installation), the relevant technical discussion says so: see "CASBUF" in section III.2, section IV.1 and section III.10.

### II.1 The target and the release media

Color FOG SD runs on a Color Computer 3 with 512K of RAM and a CoCo SDC, under **Disk BASIC 1.1**. Disk BASIC 1.0 is not compatible: its drive tables sit at different addresses and it has known bugs. Color FOG SD does not detect this automatically, so check which version you have before you start. Physical floppy operation also needs the appropriate disk controller and a Multi-Pak Interface (MPI).

The Loader has no dedicated hardware-compatibility screen. How it checks that its native helpers installed correctly is described with the Loader in section III.3. Hardware that does not meet the requirements may show errors or need a reset.

The release is three disk images:

- `CFSD512.DSK` is HOME, the Color FOG disk. It holds the Loader, the modules and the working files, and it ships **without** `FOG.CFG`.
- `CFUTILS.DSK` is the Utilities disk: the Help editor and the selectable fonts.
- `BLANK.DSK` is an empty, pre-formatted disk. It is read-only and is used as a Backup source.

Module sizes and build comparisons are recorded with the reference build in Appendix G.

### II.2 First launch and the default configuration

The release ships without `FOG.CFG`. On first launch the Loader opens it on HOME; because the file is missing, the open **creates an empty file** (so HOME must be writable). The Loader prints "No configuration data" and "using SETUP defaults" on the text screen and draws its splash. The initial Loader splash is blue, not the purple of the default Magic theme that Setup is about to generate.

FOG's configuration check then rejects the short file and loads SETUP. SETUP generates and writes the complete 832-byte configuration before you can do anything, so you may leave without saving, or go ahead and customize your setup as desired. These settings can always be changed later. A normal warm return from the Loader then brings up FOG with the defaults.

The default configuration assumes only a CoCo SDC with its permanent drive buttons 0 and 1. Up to three physical floppy drives, single- or double-sided, can be configured as desired.

The generated defaults are an RGB monitor, the Magic theme, `IBM.FNT` as the default-font name (stored as font metadata in the configuration) and the Home Path `/FOG/`. The numeric values and record layouts are in the technical reference (section IV.1).

**The twelve themes.** Magic, Blue Sky, Lime and Victory are protected. Rose, BlBonnet, Banana, Plum, Aqua, Blues, Limey and Grey are editable. Magic is the default. Each theme holds two separate sets of shades, an RGB triplet and a composite triplet (highlight, desktop and lowlight), plus one name and one set of five color roles (text, selected text, menu, pie and background) shared by both. Twelve themes with two shade sets each give 24 monitor-specific looks. The full table of default theme values is in section IV.1.

The monitor choice selects which triplet THEME previews and edits. It does not select a separate theme slot or a separate set of color roles. To define the composite side of an editable theme, switch Setup to Composite and edit the theme. The composite settings of Magic were tuned by eye with an RGB monitor and a composite television side by side, so that changing monitor type is nearly imperceptible, apart from red and grey swapping.

A theme-slot save in THEME and Setup's active-configuration Save are different writes, and cancelling the adoption of a theme does not undo an explicit slot save. Section III.10 explains the distinction.

### II.3 Logical drives and GUI positions

Disk BASIC has four logical drives, numbered 0 to 3. The desktop has ten GUI button positions, arranged like this:

```text
0  2  4  6  8
1  3  5  7  9
```

Positions 0 and 1 are the SDC pair. Positions 2 to 7 are the configurable floppy-side positions (up to three physical floppy drives, two sides each). Positions 8 and 9 are Root and Up-Level for SD browsing. The two numberings, logical drive numbers and button positions, are different things, and most confusion comes from mixing them.

**Keys 0 to 3 select logical drives**, checking physical assignments for all four numbers. When an SDC drive and a physical floppy share logical drive 0 or 1, repeated presses toggle between them. The selection is committed after the key has been released for approximately one second. An unassigned logical drive does not fall back to the button in the same position.

**Keys 4 to 7 select button positions directly**, including Utl where applicable. With fewer than three physical floppy drives configured, position 6 is Utl. Ctrl+2 to 7 or Ctrl+click selects the configured position, including an empty button; this is how you assign a drive to it.

**Keys 8 and 9** (or the Root and Up buttons) open the SD root and go up one level. The slash *key* opens Help; the slash-symbol *button* is SD Root.

A button position that carries HOME cannot be reassigned, nor can another physical floppy position be assigned HOME's logical drive number. If such an assignment exists in FOG.CFG, FOG automatically reassigns the conflicting floppy position when it starts. A return from another module restores the button labels saved in its packet instead, and a collection view restores its own saved labels. This explains why a drive number may appear to be missing or different from the assignment you saved in Setup.

Drive assignments made within FOG using Ctrl+number or Ctrl+click are temporary. SETUP establishes the default assignments stored in FOG.CFG.

Within an assignment, choosing None on the active button returns to HOME, and Cancel keeps the current context. A committed assignment reuses the ordinary drive transition. Lowering the floppy count in Setup clears the removed pairs, and Setup guards against dropping a physical HOME. Section III.5 follows the code.

### II.4 Utl and the Utilities disk

Utl gives you the Utilities disk without disturbing HOME.

- **SD HOME.** Utl mounts `CFUTILS.DSK` from the configured Home Path in the other SDC slot, replacing whatever image was mounted there. HOME stays mounted. If no Home Path is available, FOG reports that Utilities are unavailable.
- **Physical floppy HOME.** Utl selects the opposite side of the same floppy drive. It assumes the Utilities disk is there and does not search for it. A blank or unreadable partner side does nothing or shows no disk.

A Gotek ignores the Side Select signal, so selecting either side accesses the same disk image, even when the two sides are assigned different logical drive numbers.

The physical addresses and the drive-selection arithmetic are in the programming commentary (section III.5).

### II.5 Help and the Help Editor

Help is stored on HOME, and keyboard hints are shown at the bottom of the page. F1 opens context Help in FOG, SETUP and THEME. H, ? and / also work on the FOG and SETUP desktops, and ? works in THEME. The record layout is described in section IV.1 and the modules' use of it in section III.10.

From FOG, SETUP or THEME, pressing Ctrl+F1 launches the Help Editor (`FHEDIT.BAZ`) and opens that module's Help entry. Within the editor, you can navigate to other pages and modules, and even create new Help topics — though you'll also have to create a module to use them! The right mouse button returns you to the module you came from.

The editor lives on the Utilities disk, so `CFUTILS` must already be mounted in the other SDC slot (use Utl first). Color FOG never mounts it for you. Help editing needs an SD HOME.

Help editing from a physical-floppy HOME is not currently supported and will cause an error. Simply type `RUN"FOG` to restart Color FOG.

### II.6 The disk tools: Disk Information, Backup and OS-9

#### Disk Information

Ctrl+I, or a click on the pie chart, opens Disk Information for an inserted physical disk or a mounted SD image, including a recognized OS-9 disk. Info gives access to Backup (and eventually Format) by calling `DISKOPS.BAZ`. Appendix E follows the route from the pie to the window.

File INFO and BIN inspection belong with browsing and file operations. They are described with the modules that implement them (section III.10).

#### Backup and Format

Backup performs a whole-disk transfer with a separate verification pass. HOME is protected as a Backup **destination**: the HOME logical number, and for a physical HOME any alias on the same physical side. Two SD slots are not cross-checked for the same underlying file.

Format is not available in this release; its menu entry shows a notice (Appendix I explains why). `BLANK.DSK` provides an already formatted empty disk instead. Backing it up onto an already sector-formatted destination replaces that destination's contents with an empty disk. That does no low-level formatting and does not repair unreadable sectors.

#### OS-9 disks

The browser, not the Loader, recognizes a likely OS-9 disk by looking at track 0, sector 1 (section III.6 gives the test). It reads the volume name and shows it with a single `*DOS*` entry. Choosing Execute on that entry runs `WIDTH32:DOS`, the command that starts OS-9. Color FOG does not list OS-9 files, does not check that the disk can boot, and Disk Information withholds allocation and geometry for it. Nothing here implies OS-9 filesystem support.

Color FOG's primary use for OS-9 disks is archival, with Backup currently limited to 35-track disks. Support for 40- and 80-track disks is technically possible but has not been implemented. More extensive disk and file operations are best handled within OS-9 itself.

### II.7 Release building

The release HOME disk is built from the repository by a documented build procedure. Build instructions are kept with the repository's build documentation rather than in this guide; Appendix G records the command, the build identity and the hashes of the reference build.

### II.8 Performance

Color FOG SD is measured against **CFSDBETA**, the earlier SD beta. That is not the original 2004 release.

The real improvements show up in actual use: Color FOG SD completes everyday file operations considerably faster. 

Physical hardware test, copying the same 23 files to a Gotek: earlier SD beta 8 min 20 s; Color FOG SD v1.0 1 min 18 s, a 6.41× speedup (541% faster).

Much of what you perceive as responsiveness comes from eliminating unnecessary initialization and repeated work. A warm start, after a clean exit, takes roughly one third of the cold-start time on either medium. That is the benefit of the Loader's retained native code and low-memory state (section III.2). Disk INFO draws its page first and fills in the disk details afterward, which still gives good feedback during slow floppy access.

The startup, Disk INFO and Setup timings quoted here come from hand-timed records of an earlier candidate build, with its identifiers, in the evidence section of Appendix G, and the memory figures are discussed with the memory map in Part V. The 23-file comparison above is a separate, operator-reported result, and its original timing record is not part of that evidence.

---

## Part III. Following the program

### III.1 Start at the desktop

FOG stands for File Operations GUI. Its desktop puts the everyday Disk BASIC jobs under the mouse or keyboard: look at a disk, select a file, run a program, copy it, move it or remove it. It provides easy access to both sides of up to three physical floppy drives, with default and on-the-fly configuration of the Disk BASIC drive table. The CoCo SDC serves as both a HOME drive and a means of browsing SD card folders, mounting disk images and performing general file management.

Looking at the desktop, click Root (`/`) or press 8 to browse the SD card. Clicking a folder, or selecting it and pressing Space or Enter, opens that folder. You may see more folders and/or disk images. Disk images are mounted in the same way, without a popup menu. Once inside a disk image, selecting an individual file opens a context-sensitive popup menu. Click Up (`^`) or press 9 to return to the folder you came from.

Root and the folder operate on the SD card's directory. Clicking the image asks the SDC to mount it. The desktop then shows a Disk BASIC directory *inside* the image. A click in that new listing selects a CoCo file. Each step can use the same outline and pointer even though the bytes behind the display come from three different places.

The maintained version assumes a 512K CoCo 3 with a 6809 and a CoCo SDC (section II.1). A physical floppy also needs the appropriate drive, controller and routing. The known SDC-DOS and controller details are in the reference build notes (Appendix G). When reading older Color FOG source, check the machine and disk system first. This edition uses logical drive numbers 0 through 3 and the 512K memory map in section V.2.

#### A few reading conventions

- **BASIC line numbers** refer to the named module. For example, "FOG 125" means line 125 of `FOG.BAZ`.
- **CPU addresses** are hexadecimal and start with `$`. They describe the memory the processor sees at that moment. **Physical addresses** identify the actual bytes in the CoCo's RAM, including the parts outside the current 64K view.
- **Offsets** in a record or packet start at zero. Disk BASIC record numbers, and the positions passed to `MID$`, start at one.

#### Why some work went into machine language

BASIC is quite capable of operating the desktop. It knows which option the user selected and where the pointer should go. Repeated sector transfers, directory sorting and copying between memory banks are much more expensive in BASIC. Color FOG gives the machine-language routines that repeated work, then gets back names, counts and flags that the BASIC code can display.

This division matters when you make a change. An arrow key can move a bevel over an unchanged list, or it can cross a window boundary and require new directory records. Both look like one keypress. Only the second needs to fetch and draw a fresh window.

### III.2 Modules and shared state

A **module** here is an ordinary tokenized BASIC program loaded for a particular job. Modules rely on configuration data and shared global values preserved in memory to maintain continuity between programs. Each module can use the preferred color theme, monitor type and selected controller input without having to prompt the user again or make assumptions about these settings. The desktop can reuse the same BASIC workspace because only one of these programs runs at a time. Watch for `LOAD…,R` to see where one module hands control to another.

```text
BASIC prompt
  FOG.BAS    Loader
             Identify HOME, install or check the memory helpers,
             read configuration, prepare the desktop and popup artwork
    FOG.BAZ  File browser
             Handle input, select a drive or file, choose the next action
             ├─ HELP / INFO   Display context-sensitive information, then return to FOG
             ├─ DISKOPS       Open Disk INFO, optionally Backup (the Format entry shows a notice; see Appendix I)
             ├─ FOGOPS        Perform file operations on individual files or Lists, then return to FOG
             └─ GROUP         Open, build, run or leave a collection
    SETUP    Configuration, entered from FOG or the Loader
             Keep pending settings, launch THEME, save configuration
             └─ THEME        Browse and edit theme slots, or adopt one
                             Return to SETUP with a result and the pending settings

  FOG, SETUP and THEME can also open FHEDIT from the companion disk.
  FHEDIT returns to FOG or SETUP according to its recorded caller.
```

For example, when Help is requested, FOG takes note of our current browsing location before loading the HELP module. HELP draws over the desktop as needed, then updates the return marker when it finishes. A new copy of FOG is loaded and run, which reads and restores our saved browsing state.

What survives a module change, and for how long, depends on where it is kept:

| Lifetime | What lives there |
| --- | --- |
| One BASIC module | Program, variables, arrays, strings, `FIELD` bindings, `GOSUB` frames and the current error-handler destination |
| Persistent low RAM | The `FOG` signature, module state, HOME, tiny machine-language helpers and a shared 16-byte work area |
| Graphics and banked RAM | Visible desktop pixels, two lists of graphics buffers, popup artwork, saved return bytes, directory caches, tracked mount paths, mark ordinals and Backup data (the full-disk staging area used while Backup runs; see section V.2) |
| Disk BASIC and hardware | Default drive, last I/O drive, SDC or physical mode, drive-table bytes, palette, font and input side |
| HOME files | Configuration, Help, drawing strings, font, routing and temporary records |

The three letters `FOG` in low memory tell a module that the Loader has established the operating environment. Modules also check the state information passed to them. FOG and SETUP return to `FOG.BAS` when their required state information is missing or invalid, allowing the Loader to reestablish the operating environment.

A `.BAZ` file run directly can be missing the expected packet or graphics setup. Use the GUI or an appropriate Loader entry.

#### Shared state in CASBUF

Color FOG uses part of the Color BASIC cassette data buffer (CASBUF) to preserve essential information between modules. CASBUF is 256 bytes at CPU `$01DA–$02D9` inclusive, and `$02DA` begins the line-input header. Color FOG's signature, state and installed helper allocation occupy `$01DA–$02D0` of it. Since Color FOG does not perform cassette operations, this memory can be put to other uses without reducing the BASIC workspace available to each module. Unlike ordinary BASIC variables, these memory locations retain their contents when another BASIC program is loaded and run. This provides a convenient place for shared global values, module state information and small machine-language routines. One of these global locations, addressed by the BASIC variable `GL` (`$01DD`), identifies the requested module or operation. Its lower six bits carry the state number, while the upper two bits carry the monitor type and controller input selection.

CASBUF remains owned by Color FOG's globals and its resident machine-language helpers. The signature, `GL` and the helper area are tabulated in section V.1. The number in `GL` alone cannot establish the contents of the packet attached to it.

#### Module state at a glance

The module states are:

| State | What it requests |
| --- | --- |
| 0 | Full Loader initialization. Holding Ctrl at startup can force this state. |
| 1, 2 | FOG and SETUP respectively. Each can recognize the appropriate saved return. |
| 3 | Loader fallback. No normal job uses it. |
| 4, 5, 6 | FOGOPS Copy, Move and Kill. FOGOPS subtracts 3 to obtain its operation number. |
| 7, 8 | GROUP open and create. |
| 9, 14 | FOG collection view. State 14 is the collection-return state selected by GROUP's glyph probe. FOG normalizes both to state 1, and that branch does not itself load a font. |
| 10 | THEME. FHEDIT also recognizes this caller. |
| 11 | Retained Loader popup-refresh entry. The current THEME handoff returns directly to SETUP. |
| 12, 13 | GROUP restore origin and execute. These have direct entry routes. |

#### The Loader and startup cost

The Loader BASIC program itself is replaced by the next BASIC module when one is loaded. What stays behind is its native code (`CFSDX`, `SDCGUI`), the low helper bytes and the banked state, so a later start after a clean exit can reload the Loader and skip the cold installation. A warm start therefore takes roughly one third of the cold-start time (the measurements are in Appendix G). The cold path runs through the initialization at the top of the Loader; the line reference is in section III.3.

Loader lines 300–360 dispatch the ordinary module loads. States 12–14 are contextual routes with their own producers. To follow a specific packet, use "What survives LOAD" (section V.1).

### III.3 The Loader

`FOG.BAS` sets up the tools that the other modules assume are already on the bench. On a cold load it installs two machine-language packages, picks HOME, opens configuration, prepares the palette and font and makes the popup panels. On a warm return it can jump directly to the module requested in low RAM.

```text
3–4       Establish the BASIC memory ceiling and four graphics pages
           ├─ resident signature, helper revision and ready byte all pass → 367
           └─ otherwise → 364–369 → install kernel, then GUI services
370–375   Make sure CASBUF helpers and HPRINT are in place
5–8       Decode saved state or establish HOME from the startup drive
           ├─ full startup → 20–81 → read config, draw assets, detect input side
           └─ warm state → 300–360 → use HOME and load the requested program
```

On a cold start the Loader also decides whether the machine is ready for Color FOG. There is no dedicated compatibility screen. The native bootstrap checks for sufficient distinct RAM (a failed check returns a status such as `$F0`), and the Loader itself requires a zero installation status and the expected readiness values before it continues (lines 364–366). Hardware that does not meet the requirements may therefore show errors or need a reset.

#### FOG.BAS — Line-by-line reference

**1–3** — Identify the Loader and its build. Select WIDTH40 if entering from the text screen.

**4** — Reserve the BASIC arena and four graphics pages. Install the error trap. Use the resident signature, helper revision and ready flags to decide between GOTO 367 for retained native code and GOTO 364 to install it.

**5** — GOSUB 370 to prepare the low-memory helpers. Read the module state from GL and check the palette-refresh request. Holding Ctrl on the eligible startup states clears the module state and requests the fresh path.

**6–10** — An existing module state takes GOTO 300. Otherwise set the fast clock and GUI BREAK mode, free both sets of HBUFF allocations and start a fresh GUI. Clear the collection status, take the launching drive from the disk I/O parameter, record it as HOME and GOTO 300.

**15** — Display the prepared dialog with caller-supplied `T1$`, `T2$`, `T3$`. GOSUB 19 to select the alternate artwork block. Use nonempty strings for every field. The routine then enters 16 to restore the ordinary HBUFF selection.

**16** — Select the normal HBUFF block. RETURN.

**19** — Select the alternate HBUFF block. RETURN.

**20** — Patch the HSCREEN entry to keep its current pixels. This permits screen re-entry without clearing retained artwork. Initialization makes its own explicit clear when it needs a blank screen.

**25** — GOSUB 400 to read configuration. Failure takes GOTO 899. A palette refresh recovers the previous menu colour pair and takes GOTO 40, skipping the normal drive initialization at 26 and the splash at 30. Otherwise store the monitor setting in GL, GOSUB 26 and GOTO 30.

**26–29** — Select the configured SD or physical routes for non-HOME drives. Keep HOME reachable. Write the route and protection masks in FDRV.SWP for the Browser and File Operator. Leave HOME selected and RETURN. A caller does not need to carry those masks across a module swap in BASIC variables.

**30** — Enter HSCREEN2, clear the screen, and display the initialization message. Load the default FOG.FNT on fresh helper installation unless Ctrl requested a restart with the font already in memory.

**37–38** — Define the splash's two drawing strings.

**40–46** — Prepare reusable popup artwork. A palette refresh saves the covered screen area first. GOSUB 19 and allocate the alternate HBUFF list at 41. Capture the tall menu into #3 at 42 and the ordinary dialog into #2 at 45, returning to the normal block with GOSUB 16. The refresh path restores the covered areas at 43 and 46 and loads SETUP with GOTO 320.

The alternate HBUFF block stores clean artwork. Later dialogs copy it to the screen and print their own text. They can save the covered pixels separately in the normal block, so dismissing a dialog needs one HPUT of the saved area.

**48–60** — Set up the Browser entry state. Make a set of palette strings with the animated colours rotated, draw the splash and credits and reveal the completed screen by restoring the palette at 60.

**66–68** — Put up the joystick prompt with GOSUB 15, establish the starting samples and position the scrolling DATA reader with GOSUB 250.

**70–78** — Scroll the welcome text while comparing the controller samples. USR0 applies the rotating palette. When one side has moved far enough, choose it. Space chooses the right side without waiting for movement. At the text marker, advance to the next DATA string or restart the scroll.

**80–81** — Restore the ordinary palette and record the controller side in GL. Acknowledge the selection and draw its status.

**100–110** — GOSUB 16 and start the chooser counter at zero. F2 or a right button takes GOTO 120. Space or a left button bypasses the remaining wait. At `D>85`, dispatch to the Browser (130) or SETUP (135). Without input the counter reaches 86.

**120–125** — Draw and poll the module chooser. Its hot keys select Restart, SETUP, FOG or quit. The chooser accepts a key and makes a click sound before dispatch.

**130–140** — Set the Browser or SETUP state and GOTO 200. Restart clears the state and runs the Loader again.

**200** — Display the destination module, release the normal HBUFF allocations, restore GUI BREAK mode and load the named module.

**240** — END.

**250** — RESTORE the DATA pointer and pause before returning to the scroll. RETURN.

**300–302** — Select HOME and repair the SD HOME route as needed. Dispatch according to GL. State zero uses GOTO 20 for fresh graphics. A popup-palette refresh also uses GOTO 20 with its saved drive and colour context.

**305–360** — Fall back to fresh initialization for an unsupported state. For a recognized state, load the Browser at 310, SETUP at 320, FOGOPS at 340, GROUP at 350 or THEME at 360. The Browser entry refreshes configuration-derived data first.

**364–369** — At cold native startup, select the launch disk, load and initialize CFSDX and SDCGUI and check their ready flags. Refuse startup if either check fails. Once installed, reset tracking for the mounted image paths, recover the optional palette-refresh state and apply the disk ROM patches before GOTO 5. If the native code is already ready, entry at 367 skips the loads.

**370–375** — Protect the low-memory ABI with the CASBUF signature and helper sentinels. If missing or stale, copy the embedded support code into place. Establish USR0 and the graphics and text patches on exit. RETURN.

**400–405** — Open FOG.CFG and GOSUB 411 to publish Home Path. On the configuration-reading path, validate the monitor, active theme, drive mask, colour indexes and palette bytes. GOTO 419 for common cleanup on invalid input. Otherwise close and RETURN.

**410** — Check that record `N` exists and that its header has the expected signature, version and record number. Return the Boolean result in `F`.

**411–417** — Clear the length at physical address 8000. For physical HOME, RETURN with length zero. For SD HOME, start with `/FOG/` and accept record 13 only if its header, length and enclosing slashes are valid. Copy the directory first, then set the length, so a reader never sees the new record before the string is ready. RETURN.

**419** — Close the configuration channel. RETURN.

**500–595** — Scrolling text, then its end marker. The low-memory installation skips these DATA items before it reads the helper bytes.

**596–610** — Embedded graphics and directory support. The mounted-directory cache and the shared record bridge are described in the programming reference.

**800–850** — Restore BASIC BREAK and print the raw error marker before recovery. Configuration errors take GOTO 899. A missing default font uses the existing splash path. Other errors show the failure and GOTO 995.

**899–920** — A warm request with invalid configuration loads SETUP directly. A cold start reports the missing configuration, selects the built-in startup colours and drive mask, and uses the splash with SETUP as its default destination.

**995** — Restore BASIC BREAK and clock speed, report the current drive, invalidate the CASBUF signature and return to the text environment. The diagnostic message records that some ROM patches remain.

**Workbench example.** After `RUN"FOG:1"`, Disk BASIC can report last I/O drive 1 at `$00EB` while its current default at `$095A` is still 0. Loader 364 selects the former before its unqualified `LOADM` calls. Later module loads select the already established HOME. Repeatedly deriving HOME from the last I/O would let an ordinary file access move the application to the wrong disk.

### III.4 Browser line reference

FOG.BAZ is the main Color FOG module, responsible for the desktop, file browsing, navigation and launching the other modules. The following line-by-line commentary explains the individual routines, their calling conventions and the programming techniques used throughout the program.

Read this section with the BASIC listing beside you.

**Program layout.** Frequently used subroutines are placed at the beginning of the program, and variables are declared in order of importance to optimize execution speed. BASIC searches forward from the start of the listing for a destination below the current line, so the common routines are found quickly. Placing frequently used variables early in the variable table shortens their lookup. Initialization runs once per entry, so it can sit near the end.

#### Startup and module dispatch

**2** — Build marker, printed at exit (999).

**3** — Verify the Loader environment is established, else GOTO 9. DATA for the file-menu captions read at 504.

**4** — High-speed POKE, disable BREAK, set up memory and the error trap (1000), and set the GLobal variable address. For state 0, GOTO 9. State 1 enters the Browser. States 9 and 14 enter a collection with `FF=1` and change GL's module state to 1. For other states, GOTO 7.

**5** — Read controller and HOME drive from GL, preserve the current drive in `DR`, and handle warm or cold graphics initialization. With tag 82 or 75, GOTO 6 with the working HBUFFs intact. Otherwise release them, and if starting in text mode use HOME and WIDTH40.

**6** — Initialize bevel coordinates, select HOME, GOTO 910.

**7** — Dispatch by GL state. State 2 loads SETUP, 4–6 load FOGOPS and 7–8 load GROUP. Clear an unrecognized module state and GOTO 9.

**8** — Erase the pointer (GOSUB 17) and file-selection bevel. RETURN.

**9** — Reload FOG.BAS (Loader).

Line 5 saves the **default** drive before line 6 selects HOME for configuration and artwork. A successful plain `DRIVE n` sets the default. An explicit file access can change the disk I/O drive without setting it. Line 110 reselects `DR` for ordinary browsing. A collection supplies its own drive at 912 and a warm-return packet supplies it at 1160.

#### Popups, HBUFF switching and pointer

**10** — HGET the popup background in HBUFF3, then fall into the panel entry at 15. Entry variables `T1$`, `T2$`, `T3$` must be nonempty. Use two spaces for an intentionally blank field.

**15** — Entry point for a second prompt without HGET. Same text inputs. GOSUB 19, put the prepared panel from alternate HBUFF2, and centre the text on rows 9–11. Fall into 16 to restore the normal block.

**16** — Restore the normal HBUFF selection (`N=116`), GOTO 18.

**17** — Restore the pointer background from HBUFF1 using the current pointer coordinates. RETURN.

**18** — Set the HBUFF block by POKEing `N` into the three ROM operands. Caller supplies the selector in `N`. RETURN.

**19** — Select the alternate HBUFF block (`N=119`), GOTO 18. The caller uses GOSUB 16 to restore the normal selection.

The three POKEs change which **8K MMU block** the graphics routines use for their buffer list. The normal block (selector 116, bank $34) holds the working buffers, including pointer background #1 and saved popup background #3. The alternate block (119, bank $37) holds prepared artwork. The same buffer numbers can refer to different artwork in the two blocks. Save the area first, switch to put the panel, then switch back so the saved area is ready to restore.

Lines 230, 995 and 1021 call 10 for a fresh popup. Rename uses 15 at 625 because 545 already saved the area. The file menu at 502 brackets its panel paste with 19 and 16 and restores its own saved rectangle at 535. Line 790 restores the ordinary popup rectangle.

**20** — If `FC≤24`, RETURN. For mounted directories and collections, set `SO=OF` and calculate `SH`. The native SD browser supplies both. Fall into the common drawing entry at 21.

**21** — Draw the scrollbar using `D$(11)`. Entry variables `SO` = thumb offset and `SH` = thumb height. See 290 for the click zones. RETURN.

Line 935 substitutes `SO` for `OF` in the HDRAW string. This allows the native SD browser to use the existing scrollbar artwork with an 11-pixel thumb and a scaled offset of 0–48, while BASIC-driven directories retain their original behavior.

**26** — Draw a pressed button border by rotating `D$(6)` 180°. Entry variable `X` (247 for Help, 275 for Setup, 303 for Exit). RETURN.

**27** — Draw the file-selection bevel at `BX,BY`. RETURN.

**28** — Read the controller position into `CX,CY` and constrain the horizontal position.

**29** — Constrain the vertical position. RETURN.

#### File selection and marks

**30** — Select or mark file `N` at grid position `CO,RO`. `EXEC43345` makes a click sound. GOSUB 8 to erase the pointer and bevel. With Ctrl held, reject a question-mark entry, a full 24-mark list, a collection, an OS-9 disk or a collection reference with the refusal tone and RETURN. Otherwise GOTO 32 to mark it. A plain selection sets `F=N` and, if marks exist, clears them (GOSUB 38) and repaints (GOSUB 62).

**31** — GOTO 36 to finish the selection.

**32** — With no marks GOTO 34. Otherwise scan the saved ordinals for `N`. A duplicate gives two refusal tones and RETURN. Finishing the scan falls into 34.

**34** — GOSUB 83 to stage the new mark. If `D>3`, undo the count, sound the refusal tone and RETURN. On success, set `F=N`, save the ordinal, highlight the name and GOSUB 310 for the count. Fall into the common bevel-coordinate exit at 36.

**36** — Set `BX,BY` from grid column `CO` and row `RO`. Also the tail of 173. RETURN.

**37** — Clear the status text on row 6. RETURN.

**38** — GOSUB 37, zero the mark count, then GOTO 94 to clear the staged list.

**39** — Print “Please wait...” on row 6 and restore the usual text colour. RETURN.

**40** — Limit HCLS to the information area, clear and reframe it, then GOTO 45 to undo the patch.

**41** — Reapply mark colour to the current page after 81 has reloaded the original colours. Called from 82 when `FS>0`. RETURN.

For each mark, `R=FNS(L)-OF` is its position relative to this page. The subscript `-R*(R>0ANDR<25)` is `R` on the page and zero off it. BASIC true is −1. `FA(0,0)` is the sink for off-page marks because the painter at 67 reads positions 1–24. The staged records and directory cache keep their original colours.

**42** — Limit HCLS to the directory area and clear it. Fall into 45 to undo the patch.

**45** — Restore the two normal HCLS operands. RETURN.

#### Disk identification and pie chart

**50** — Read track 0, sector 1 on `DR`. For OS-9 recognition, byte 4 (`DD.TKS`) must be 8–63 and equal byte 19 (the low byte of `DD.SPT`). On a match, set `D$="OS9"`, take the name from byte 32 (`DD.NAM`), and GOTO 52. Otherwise look for a label in track 17, sector 17.

This is a recognition heuristic. The two bytes can match in ordinary DECB file data, and the test does not inspect OS-9 directory structures or bootstrap fields.

**51** — Use the label up to its first zero byte if it is nonempty and does not begin with 255. Otherwise use “drive n”. GOTO 53.

**52** — Read at most 26 bytes of the OS-9 volume name. On the last character, clear its high bit and GOTO 53. With no high-bit character, retain all 26 bytes. Save the name in `V$` for row 5, since 53 may replace `N$`.

**53** — If this is an SD slot with a tracked image path, prepare a 25-character `N$` and GOSUB 174 with `M=3` and the slot in the native mailbox. Continue to the pie.

**55** — Draw the pie from the free-granule count `DF`. See the drawing sequence below.

**56** — GOSUB 1172 for the 3-D rim. Print the disk name, Free, used granules (labelled “Grans”) and the Files caption. RETURN.

The pie has radius 11 and starts at the three o'clock edge. First draw and fill the circle in `TC`. Draw the free slice from the edge through the centre to the calculated endpoint in `PC`, then redraw the circle boundary to close the fill region. Test a pixel inside the slice and fill only if it still has the original colour. A full disk (`DF=0`) skips the slice. The bevel is drawn last.

The endpoint angle is `DF/12.414` radians, which gives one revolution for about 78 granules. The original Color FOG 0.93 ReadMe states that the chart is calibrated for 40-track drives (see Appendix J). The printed used count is still `68-DF`, based on a standard 35-track disk. At `DF=68` the drawing calculation gives about 314°, before rounding and raster fill. The calculation does not select a scale from the disk geometry.

#### Directory display, reading and staging

**57** — GOSUB 80 to fetch the display window, GOSUB 58 for the count, then GOTO 63 to paint the page.

**58** — If the first entry is the OS-9 placeholder, print “OS-9 disk” and RETURN. Otherwise print the ordinary count at 59.

**59** — Print the file count. RETURN.

**60** — Native refresh uses Resume (`M=7`, GOSUB 174), then GOSUB 176 and RETURN. Otherwise GOSUB 58 and fall into the window refresh at 62.

**62** — GOSUB 80 to fetch the window. Fall into the common page painter at 63.

**63** — Set `F$(0)` to a displayable blank before painting.

**65** — Start an eight-row paint of the directory already held in `F$()` and `FA()`. Called directly when the page data are already available, including from 179 and 672.

**66** — Clear row `N` before painting its three cells. Also the entry used by the reverse-order loop at 90.

**67** — Paint the three names in the colours from the low four bits of `FA(,0)`. Finish the caller's row loop, then GOSUB 20 for the scrollbar. RETURN.

**68** — For a collection, close channel 2 and reselect `DR`. RETURN.

**69** — Fetch record `R` (one-based). Read the collection record through channel 2 or use EXEC567 with cache index `R-1` in byte 566. RETURN.

**70** — Read the mounted directory on `DR`. Leave collection mode, clear the disk type and check for missing physical hardware (error 20, GOTO 1008). Prepare the information pane (40), show the wait message (39), read `DF=FREE(DR)` and GOSUB 50. For OS-9, GOSUB 78 and GOTO 79.

**71** — Initialize selection, count and window offset. GOSUB 93 to bind the record fields and start the native batch index `W` at zero.

**72** — Read one native directory batch with drive `DR` and index `W` in the mailbox. On error, GOTO 1008. With a zero count, GOTO 79.

**73** — Fetch each parsed entry with EXEC487 and its zero-based batch index in byte 566. Skip the four internal swap filenames and deleted entries (colour attribute 1 in `T3$`) by going to 75.

**74** — Keep the entry. Increment `FC` and write the shared record to cache slot `FC-1` with EXEC576.

**75** — Advance the entry loop. Advance `W` and GOTO 72 while the native end flag is clear. Otherwise GOTO 79. A batch of deleted entries is still traversed. It contributes no entries to the cache.

**77** — Blank labels in slots 2–24 and set the two type fields of slot 1 to the placeholder values. Shared by the OS-9 and no-disk paths. RETURN.

**78** — Install `*DOS*` as a one-entry OS-9 listing and GOTO 77.

**79** — Clear the reading message and set `F=1` if there is a file, or zero if there are none. RETURN.

**80** — If OS-9, RETURN. Otherwise GOSUB 93 to bind or open the record source, then fetch the window.

**81** — GOSUB 69 for each of the 24 display slots starting at `OF+1`. Strip name padding using the stored length. Blank slots past `FC` and clear their attributes.

**82** — Close the fetch loop, GOSUB 41 if marked files exist, and GOTO 68 for source cleanup.

**83** — Stage absolute file number `N` in FSET.SWP. `R=N-OF` selects the visible record. Start with `D=DR` or use the collection entry's drive. The caller has already set `FS` to the new count. A returned `D>3` signals rejection.

**84** — If `D>3`, RETURN. Otherwise GOSUB 948 to select HOME. After the first file, GOTO 86.

**85** — First file only. GOSUB 91 for drive-mode masks and derive the source mode for the header.

**86** — Open and bind FSET.SWP. For the first file, GOTO 88. For subsequent files, check the header's source drive. On mismatch, close, restore `DR`, set `D=4` and RETURN. Otherwise update the count and GOTO 89.

**88** — Prepare the first staged header.

**89** — Write the header and the new file record, close the file and reselect `DR`. RETURN.

**90** — Scroll up 12 entries, GOSUB 80 for the new page, then start an eight-to-one loop and GOTO 66. This enters the same row painter that 65 starts from the top. Line 67 uses the loop already on the stack, and its RETURN finishes the call to 90.

**91** — Read the drive-mode masks from FDRV.SWP into `I,L`. RETURN.

**93** — Bind the file record fields. Collections use FIELD on channel 2. Mounted directories use `USR2(" ")` to point `T1$`–`T5$` at the shared record. Run this again before reading if popup text has replaced the bindings. RETURN.

**94** — Clear the staged header count on HOME, then reselect `DR`. RETURN.

The mounted-directory helpers share a 16-byte record. EXEC487 imports from the current parsed batch, EXEC567 reads from HBUFF5 and EXEC576 writes to it. Supply the zero-based index by POKEing byte 566 before each call. `T3$` views the parsed colour byte, so line 73 detects an entry the native parser has identified as deleted before the entry can use a display slot. See V.4 for the record layout.

#### Desktop and input loop

**95** — Print the ten button labels in two rows and start the five-frame loop.

**99** — Draw one drive-button frame and advance the loop. RETURN after the last frame.

**100** — Draw the desktop from a clear screen. Frame the information area and draw Exit, Setup and Help.

**105** — Draw the logo, the SD artwork and one icon per configured floppy unit.

**106** — Set the right-hand artwork position and width, GOSUB 95 for the buttons, and suppress the spare bridge when all three floppy positions are used.

**108** — Draw the remaining SD icon and the bridge over the spare positions, if any.

**109** — GOSUB 678 to reveal the desktop by restoring the palette.

**110** — Select `DR` before drawing its directory.

**111** — In a collection, recover the saved button position and GOTO 113. For an enabled SD route in slot 0 or 1, the button already equals `DR`, so GOTO 113.

**112** — Otherwise find the configured physical button carrying `DR`.

**113** — GOSUB 193 for label coordinates and GOSUB 270 to highlight the current button.

**115** — GOSUB 28 for the initial pointer position.

**120** — Start a drive display. Save the pointer background, reset the window offset and put the file bevel at the first slot. Native view uses GOSUB 60 then GOTO 125. For a collection, GOTO 122. Mounted disks fall into 121.

**121** — GOSUB 70 to read the disk and GOSUB 1170 to display it, then GOTO 125.

**122** — GOSUB 93 to open the collection, get its record count, then GOSUB 81, 58 and 63 to fetch, label and paint the page. Select the first entry and GOTO 125.

**125** — Compute the selected slot `R=F-OF`. In a native directory, show its name and header text. If no file is selected, GOTO 128 without drawing the bevel.

**126** — GOSUB 27 for the bevel. For a native file INFO request (`CR=2`), GOTO 1151. For other native selections, GOTO 128. For a mounted disk, show its selected name and type information, or the OS-9 name from `V$`. For collections, show the entry's drive.

**128** — Save the pointer background and draw the pointer. This is also the re-entry for pointer-only moves.

**129** — If a prior error is still flagged, GOSUB 1023 to restore normal handling.

**130** — After a native mount (`HM>127`), GOSUB 8 and GOTO 249 to select the returned slot. If native work is pending, set `M=1` and GOSUB 174 for a tick.

**131** — If the header or grid has changed, GOSUB 8 to erase and GOSUB 176 to update, then GOTO 125.

**132** — Poll the keyboard and both buttons. GOTO 200 on a left release, 500 on a right release or 1398 on a keypress.

**133** — Remember button states for the next release test. If repeat is armed, GOTO 1410.

**135** — Sample the controller, convert to screen coordinates and clamp the vertical position.

**136** — Clamp the horizontal position.

**138** — If the pointer stayed put, GOTO 132 when possible or GOTO 130 when native work needs service.

**139** — GOSUB 17 to restore just the old pointer background. Move the coordinates and GOTO 128. The file-selection bevel stays on screen.

#### Cursor navigation and the native browser

**140** — Find the destination with `N=F+2*K-7+8*(K=6)`. For the Left, Right, Down and Up positions in `K`, the changes are −1, +1, +3 and −3. The last term adjusts Up by −8 because BASIC true is −1. If the destination is out of range, GOTO 130.

**145** — GOSUB 8 to erase the old selection, then select `N`. Below the window, advance the offset by 12 and GOSUB 62. Above it, GOSUB 90 for reverse painting and GOSUB 20 for the scrollbar.

**150** — GOSUB 173 to position the bevel, then GOTO 125.

**160** — Shift+Up. In native mode send Event with `N=7` and `K=0` (GOSUB 174), then GOTO 130. In a BASIC listing, move to the top row in the current column or step back 12 entries from the top of a later page. GOSUB 90 if the page changes, GOSUB 20 for the scrollbar, then GOTO 125.

**165** — Shift+Down. Native mode sends Event with `N=9` and `K=0` (GOSUB 174), then GOTO 130. At the bottom of a BASIC page, advance the window by 12, GOSUB 57, and GOTO 168. Otherwise fall into 168 if there is another entry below in the same column.

**168** — Move down one row at a time until the bottom row or until another move would pass the last file. GOTO 125.

**170** — Shift+Left. Select the first entry, GOSUB 57 for the first page, then GOTO 125. If the list is empty, GOTO 130.

**171** — Shift+Right. Find the final window with 12-entry overlap, clamped to zero. If the list is empty, GOTO 130.

**172** — Select the last entry, position its bevel (GOSUB 173) and paint the page (GOSUB 57), then GOTO 125.

**173** — Convert the selected slot into grid row and column. GOTO 36 for the bevel coordinates.

**174** — Native operation entry. Supply `M`. Leave (`M=6`) blanks the old native labels before calling the gateway.

**175** — Call gateway operation 16 with subcommand `M`. On a native error, GOTO 1090 with the operation's diagnostic context. Otherwise copy the presenter flags to `HM` and RETURN. The native command may also publish selection or drive state. See V.4.

**176** — If the presenter asks for a panel redraw, GOSUB 42 and 40 to clear the grid and information panes.

**177** — If requested, blank the labels and header strings at their working widths so native Paint can fill them in place.

**178** — Save the grid-dirty bit and issue Paint (`M=2`, GOSUB 175). GOTO 179 if the grid needs repainting. For a header-only update, RETURN.

**179** — GOSUB 65 to paint the prepared directory rows and print the disk or path heading. RETURN.

**180** — Enter uses the bevel coordinates to identify the selected cell. GOTO 298 to use the same activation path as a click.

#### Drive buttons and assignment

**190** — Dispatch digit keys. With fewer than three floppy units, 6 goes to Utilities (GOTO 1311) before the modifier check. Ctrl with 2–7 addresses a configured button for assignment (GOTO 230), including an empty button. For HOME’s label, GOTO 192 to select it. Plain 4–7 require a configured, nonblank position.

**191** — Resolve plain 2 and 3 by finding the logical drive’s button. For Up-Level (9), a collection sets state 12 and GOTO 876 to load GROUP. Otherwise send native Parent (`M=13`, GOSUB 174) and GOTO 130. For other keys, GOTO 192.

**192** — GOSUB 8, GOTO 194.

**193** — Derive label column and row `DX,DY` from button position `DN`. RETURN.

**194** — Save the old button coordinates and position. Root (8) chooses the non-HOME SD slot and GOTO 249. For logical drive 0 or 1, GOTO 250. Other button selections fall into the common commit at 195.

**195** — Commit button `D` to `DN`, GOSUB 193 and get its logical drive from `B$(D)`. GOTO 225.

**200** — Dispatch a left release. In the directory area, GOTO 290. The toolbar selects Exit (990), Setup (395), Help (300) or the drive panel (220). In the disk information area, the pie goes to 820 and the marked-list icon to 810 when available. Native directory mode bypasses these information-area actions.

**210** — GOTO 130 for an unhandled click.

**220** — Decode the button position from the pointer. For Root and Up-Level, GOTO 191. For an available Utilities button, GOTO 1311. Ignore clicks outside the active floppy range.

**221** — Interpret a Ctrl-click using the exact keyboard sample 191. Ignore it on the two SD buttons. On a non-HOME floppy button, set `K=1` for assignment. Ordinary selection ignores a blank label.

**222** — GOSUB 8 to erase. Assignment saves the target in `V` and takes GOTO 230. Ordinary selection takes GOTO 194.

**225** — Acknowledge the new drive, clear marks (GOSUB 38) and redraw the old and new labels.

**228** — Redraw the bevels. Enable SD mode when the slot button is selected. Disable SD mode on a physical route other than HOME.

**229** — Select drive `DR`, update the drive table (GOSUB 945), clear the directory pane (GOSUB 42) and exit collection mode. GOSUB 174 with `M=6` (Leave) or `M=12` (Root). In `M=6-6*(K=8)`, BASIC true is −1, so Root adds 6. GOTO 130 for a native view or GOTO 120 for a disk listing.

**230** — Open the Assign floppy popup (GOSUB 10) and collect choices, omitting HOME. Entry variable `V` is the button being assigned.

**231** — Append None and call the horizontal menu at 750.

**235** — On cancel, GOTO 790. Otherwise save the old label and get the chosen drive, or GOTO 243 for None.

**240** — If another button holds the chosen logical drive, give that button the target button's old label.

**242** — Update the target label, GOSUB 95 to redraw and GOTO 194 to select the new assignment.

**243** — Blank the target label. If it was active, set `K=HD` and GOTO 191 to select HOME. Otherwise GOSUB 270 to restore the current highlight and GOTO 790 without changing the browsing drive.

**249** — Use the slot in `Q` as the button index and GOTO 195. Shared by native mount, Root and direct selection of an unaliased SD slot.

**250** — Find any physical button carrying the requested logical drive 0 or 1. `Q` is the slot position and `U` the physical alternative.

**251** — With no physical alternative, GOTO 249 to select the SD slot.

**252** — GOSUB 275 to highlight the initial route and identify the digit’s keyboard matrix sample.

**253** — Poll while waiting for release. On BREAK, set cancel and GOTO 260.

**254** — Wait for the digit to be released, then restart the dwell timer.

**255** — During the dwell, BREAK still sets cancel and takes GOTO 260.

**256** — At 60 ticks, accept the preview and GOTO 260.

**257** — GOTO 255 until the digit is pressed again.

**258** — GOSUB 270 to restore the old preview label and switch to the other route.

**259** — GOSUB 275 to highlight the new preview, then GOTO 253 to wait for release.

**260** — Restore the ordinary label. On cancel, GOTO 130. On accept, put the previewed button in `D` and GOTO 195.

**270** — Choose the normal or selected label colours for button `V`, according to whether it is current.

**271** — Reprint the label and repair the affected edges after HPRINT. RETURN.

**275** — Force the preview colours and GOTO 271.

#### Clicks, Help and Setup

**290** — In the scrollbar column, GOTO 160 for the upper zone, 165 for the lower zone or 130 for neither. Other clicks fall into the grid path at 294.

**294** — Set the native mouse action to ordinary selection or activation (`M=9`).

**295** — Find `CO,RO` from the pointer. Also entered from 501 with the INFO mouse action already set.

**298** — Compute the absolute file number. Ignore clicks past `FC`. For native actions, GOSUB 174 and GOTO 130. A second plain click on the selected BASIC entry opens the menu (GOTO 500). Otherwise GOSUB 30 for selection or marking, then GOTO 125.

**300** — Erase and press the Help button (GOSUB 8 and 26), then play the acknowledgement. The exact Ctrl sample (191) takes GOTO 309. Otherwise GOSUB 308 to show the loading status.

**303** — Set Help tag 74 and enter the common packet writer.

**304** — Start a module packet with the high bytes of the selection, offset and count and the return flags. GOSUB 306 to save the drive labels below it.

**305** — Copy saved mark ordinals if there are any, then GOTO 1154 to publish the packet.

**306** — Join the ten button labels in `T$` and GOTO 1171. Caller supplies the destination base in `Z`.

**307** — Recover from the module-load error at 1156. Clear the pending tag, reselect `DR` and restore the toolbar. GOSUB 42 and 60 to restore the directory, then GOTO 125.

**308** — Show “Loading …” for module name `T$`. Limit the width to the view and start farther right if marks are displayed. RETURN.

**309** — Ctrl+Help requests FHEDIT. Show its status (GOSUB 308), clear its request byte and GOSUB 948 to select HOME. Load from `1-HD`, where this path expects the utility disk.

**310** — Build the mark count. If zero, GOTO 37. For one file, the MID$ start moves past the plural `s`.

**311** — Print the padded count at column 4 on row 6. RETURN.

**395** — Press Setup and show its loading status (GOSUB 8, 26 and 308). Select HOME (GOSUB 948), then GOTO 1200 to enter SETUP.

#### File menu and actions

**500** — Reset repeat and the right-button state. A BASIC directory goes straight to 502.

**501** — If native work is pending, cancel it with `M=5` (GOSUB 174), then GOTO 130. With the pointer in the grid, set the INFO mouse action (`M=14`) and GOTO 295. For other positions, GOTO 130.

**502** — Ignore an empty directory. With no marks, refuse a question-mark entry. GOSUB 8 to erase the pointer and bevel, then save the menu area into normal HBUFF3. Bracket the prepared panel paste with GOSUB 19 and GOSUB 16. Initialize the disabled-option mask for the view.

**504** — RESTORE the DATA pointer and read the nine captions from line 3.

**505** — GOSUB 550 for context-sensitive captions and restrictions. Print the menu, initialize movement from the current controller position and GOTO 520 for the first enabled choice.

**510** — Repaint the old and new menu choices.

**515** — Poll for Up or upward controller movement. Give it priority and GOTO 518 with a step of −1.

**516** — Down or downward controller movement gives a step of +1. With neither, GOTO 525.

**518** — Remember the new controller position, advance the highlight and make a click sound.

**520** — Wrap from the top to the bottom or vice versa.

**521** — For a blank or disabled entry, step again in the current direction and GOTO 520. Otherwise GOTO 510.

**525** — BREAK, F2 or the right button cancels. Set `S=0`, play the refusal tone and GOTO 535.

**530** — Enter, Space or the left button accepts and plays the acknowledgement. Otherwise keep polling at 515.

**535** — Restore the saved menu area. On cancel, GOTO 791. Item 1 takes GOTO 660.

**545** — Save the ordinary popup area and dispatch the selected action. Font Default takes GOTO 662, Copy and Move 560, Rename 625, Kill 640 and Info or Clear 1150.

**550** — With marks, change the first and last items to Group and Clear, update the restrictions and RETURN. Otherwise extract the selected extension and continue with the file-specific rules.

**552** — In a collection, disable the first seven choices for an entry that is an ordinary file record.

**555** — Offer Open for a FOG collection. Restrict OS-9 to its applicable choices. BAS or BIN uses Execute and RETURN. Pictures offer View. For an unrecognized extension, disable Execute and RETURN.

**556** — For a font outside OS-9 mode, enable Install and Default.

**557** — Return the captions and mask. `FNM()` at 918 uses bit *n−1* to draw disabled item *n* in colour 8. RETURN.

**560** — Set the operation for Copy or Move from the menu choice, GOTO 600.

**600** — If marks are staged, GOTO 602. Otherwise GOSUB 83 to stage the selected file with a count of one.

**601** — On staging rejection, clear the count and choice and GOTO 791. After single-file staging succeeds, clear the temporary mark count.

**602** — Set FOGOPS launch tag 79, GOTO 304.

**625** — Start Rename with the current filename, trimming up to three trailing padding spaces. GOSUB 15 to use the popup area saved at 545.

**626** — GOSUB 880 for input. On cancel, GOTO 790.

**638** — Rename the selected file using the entered name and GOTO 790 after success. The error trap at 1000 sends filename and duplicate-name errors back to the editor.

**640** — Set Kill operation 3, GOTO 600.

**660** — With marks, GOTO 870 for Group. Install or View takes GOTO 1300 for a collection or GOTO 670 for a local file. Other activation falls into 661.

**661** — Ctrl+Enter on a BIN requests the protected launch (GOTO 871). For a collection reference, GOTO 870. For ordinary BAS or BIN execution, GOTO 665. Otherwise GOTO 668.

**662** — Prepare the Font Default request and go to the packet writer at 1153.

**665** — UTIL.BAS loads as a module (GOTO 900). For other programs, switch to the text screen and GOSUB 996 to restore normal BASIC settings. BAS takes GOTO 900. BIN falls into 666.

**666** — Print the EXEC reminder, load the BIN, turn off the motor and execute it. If it returns, GOTO 999.

**668** — For the OS-9 `*DOS*` entry, GOSUB 998 for the text screen, set WIDTH32 and issue `DOS`. Recognition of LSN 0 is separate from the system’s ability to boot.

**669** — For a FOG collection, GOTO 870 to open it. Otherwise set `S=0` and GOTO 791.

**670** — Take the current drive as the local picture or font source.

**671** — For pictures, save the current palette, prepare the required PMODE screen and set its display colours. Fonts share the load line without entering PMODE.

**672** — Select the source, load the file, stop the motor and restore the browsing drive. For a font, GOSUB 65 to repaint and GOTO 125. A picture waits for input.

**673** — Detect BREAK, Ctrl+C or the right button and GOTO 676.

**674** — Wait for a key or the left button. The left button without a key, Space or a control character at or below Space exits with GOTO 676.

**675** — Other keys toggle the picture's colour set, then GOTO 673.

**676** — GOSUB 677 to restore the GUI screen and GOTO 125.

**677** — Re-enter WIDTH40 and HSCREEN2, then restore the palette.

**678** — Restore the palette saved in `PA$`, set the border from palette entry 14 and empty `PA$`. Used both by the picture viewer and by the desktop at 109. RETURN.

#### Configuration and horizontal menus

**680** — Open FOG.CFG as 64-byte records and check the minimum length. For a short file, GOTO 738. GOSUB 730 to verify record 1. On failure, GOTO 739.

**682** — Read the active colour roles and GOSUB 730 to check palette record 2.

**683** — Save the palette bytes in `PA$` for the desktop.

**684** — Check drive record 3 and get `ND`. If more than three floppy units are specified, GOTO 738.

**685** — Read the three stored floppy icon selections.

**686** — Read each fixed-width label. Check its position in the list of legal labels. The separators ensure that a match crossing two labels cannot count as a valid three-character field.

**689** — Finish the labels, check record 4 and read the command-key string `C$`.

**690** — Check record 5 and read the two tone lengths.

**691** — Read the refusal and acknowledgement sounds, then close the configuration file. RETURN.

**700** — Start reconciling the labels with HOME. Reserve its drive number and label the corresponding SD button if applicable.

**701** — With no floppy units, RETURN. Otherwise find the physical HOME button by comparing the configured unit-and-side code to the live drive-table entry.

**702** — Record each occupied logical drive in the used-drive mask.

**703** — Inspect the remaining HOME-labelled buttons for duplicates.

**704** — Blank a duplicate and try the first unused logical drive. Leave it blank if none is available.

**705** — Complete the search for a spare number, then advance the button scan.

**708** — Continue the button scan or RETURN when done.

**730** — Read configuration record `N`. Return the header check in `S`, true if the `CF` signature, version and record number match. RETURN.

**738** — Set `S=0` for a bad length or value and use the common close.

**739** — Close FOG.CFG. Line 930 sends a failed read to SETUP. RETURN.

**750** — Start a horizontal choice menu. Supply item count `M`, equal-width captions `M$(1..M)`, hot keys in `M$` and initial choice `S`. Draw on row 12 and initialize the controller column. The menu returns the selected item in `S`, zero on cancel.

**755** — Restore the old highlight and draw the new one.

**760** — Poll for Left Arrow or leftward controller movement. Move the highlight left, wrap if needed, make a click sound and GOTO 755.

**762** — A configured hot key selects its choice immediately, acknowledges and RETURN. Otherwise GOTO 765.

**765** — On Right Arrow or rightward controller movement, move the highlight right, wrap if needed, make a click sound and GOTO 755.

**770** — Enter, Space or the left button accepts, acknowledges and RETURN.

**775** — BREAK, F2 or the right button sets `S=0`, plays the refusal tone and RETURN. Otherwise GOTO 760. Caller owns popup restoration.

**790** — Restore the saved popup rectangle from normal HBUFF3.

**791** — Reset popup fields. In native view, GOSUB 60 and GOTO 125. Otherwise stop the motor and reselect `DR`. On cancel, GOTO 125. After a completed action, GOSUB 57 for a collection or GOSUB 70 and 1170 to reread and display a mounted disk. Preserve the mounted selection and page across the read in `V` and `TY`.

#### Marked list, Disk INFO, collections and text entry

**810** — GOSUB 8 to erase the pointer and bevel. Save and invert the mark icon, then GOSUB 42 to clear the grid. GOSUB 93 to bind, GOSUB 69 for each marked entry, and GOSUB 68 for cleanup.

**815** — GOSUB 1022 to wait and GOSUB 60 to repaint. Restore the mark icon and GOTO 125.

**820** — Shared entry for the pie click and Ctrl+I. Ignore native folder browsing, collections and the no-disk display. Press the pie rim, show the loading status, set DISKOPS tag 68 and set the operation byte to zero for Disk INFO. GOTO 304.

**870** — Prepare to open a collection. With marks, use GROUP state 8 and GOTO 876.

**871** — GOSUB 83 to stage one entry. On failure, GOTO 601. Success uses `OP` for the module state, including the protected BIN request from 661. Continue into the common GROUP launch.

**875** — For opening a collection from a mounted list, save the current drive button and labels, and show the wait message.

**876** — Set the GROUP state in GL, GOSUB 948 to select HOME and load GROUP.BAZ.

**880** — Start the filename editor with draft `T$`. Return the edited name in `T$` and cancel status in `S`.

**882** — Draw the 12-character field with its cursor in the other blink phase.

**885** — Poll input. With no key, keep polling and GOTO 882 when it is time to blink. BREAK or F2 sets `S=0` and executes RETURN without sound or right-button handling. Clear-field keys empty the draft and resume polling. On Enter, GOTO 898.

**888** — Backspace removes the last character if present. Clear the saved key code and GOTO 885 so an empty poll cannot delete another character.

**895** — Ignore control codes, codes above 127, quote and colon. For other input, append and keep the last 12 characters. GOTO 885.

**898** — Complete the edit. An empty name returns `S=0`. Rename's caller at 626 sends cancellation to 790 without issuing RENAME. RETURN.

F2 and BREAK cancel at the current level. At 525 the file menu takes GOTO 535 to restore its own saved area. At 775 the horizontal menu returns to its caller for cleanup. At 885 the editor leaves the draft visible to its caller in `T$` and reports cancellation through `S=0`.

#### Initialization and drive routing

**900** — Release the current HBUFF allocations and load the program named in `T$`.

**910** — Set the button pair from the controller choice, initialize the counts and drive-label coordinates, and dimension the working arrays.

**912** — For a collection, get its saved drive from extended memory.

**918** — Define the menu's text colour function. A set bit in `ME` chooses colour 8. Other choices use `MC`.

**920** — Name the directory and staging swap files on HOME.

**930** — GOSUB 680 to load the configuration. Bad or missing data takes GOTO 1200 for SETUP. Otherwise open FOG.DAT and read the 17 drawing strings.

**931** — Finish reading artwork and install the file type and representation text in `D$(13)`. Tag 75 skips the initial routing pass (GOTO 933). Otherwise GOSUB 1164 to restore saved labels for a collection or GOSUB 700 to reconcile HOME labels.

**932** — GOSUB 945 to apply the drive table.

**933** — Label button 6 “Utl” when fewer than three floppy units are configured.

**935** — Substitute `SO` for `OF` in the scrollbar string, label Root and Up-Level, prepare the shared blank string and bind USR2 to the record helper. Allocate working HBUFFs on entry without a warm return tag.

**936** — Zero the scrollbar variables. On tag 75, take the presenter flags from the mailbox and go directly to 938.

**937** — GOSUB 174 to query the native browser. If the expected identity or version byte is absent, GOTO 1090. If entering a collection while the native browser is active, use `M=6` and GOSUB 174 to leave native mode.

**938** — Initialize the shared text fields, install the HPRINT background patch and GOTO 980.

**945** — Restore the ordinary unit-select bytes for enabled SD slots 0 and 1.

**946** — With no floppies, RETURN. Otherwise apply the configured physical button mappings where the current drive modes allow them. Physical HOME's mapping is excluded from the rewrite.

**947** — Continue the floppy loop or RETURN when it finishes.

**948** — Select HOME. For SD HOME, enable SD mode and restore the slot's drive-table entry.

**949** — Return from selecting HOME. RETURN.

**980** — Define `FNS(n)` to recover the two-byte ordinal of mark `n`. With a warm tag, GOTO 1160.

**981** — Set all palette entries to the desktop background and enter HSCREEN2 before the cold draw. A collection already on that graphics screen skips the blanking and screen switch.

**982** — Set the hardware border and GOTO 100. The palette trick conceals the individual drawing strokes until 109 restores the colours.

#### Exit and error recovery

**990** — Press the Exit button and prepare Yes and No.

**995** — GOSUB 10 to draw the prompt and GOSUB 750 for the choice. Cancel or No restores the button and takes GOTO 790. Yes leaves the native browser (`M=6`, GOSUB 174) and takes GOTO 999.

**996** — Restore BASIC BREAK, normal clock, the original HPRINT operands and the selected monitor palette before executing an external program.

**997** — Return from restoring the BASIC environment. RETURN.

**998** — Enter the text screen and print the four drive-table bytes and Browser drive `DR`. Used by exit and the DOS launch path. RETURN.

**999** — Restore BREAK and the normal clock, disable the trap, GOSUB 998 for diagnostics and print the build marker with `LIST-2`.

**1000** — Restore BREAK before handling the error. If already recovering, GOTO 1090. Otherwise save the error number and line. Error 31 or 33 at Rename line 638 sounds the refusal, restores GUI BREAK handling and takes GOTO 626 with the draft name. Other errors continue to the common recovery.

**1008** — Enter guarded recovery, leave BREAK enabled and write the raw error marker. Take the disk I/O drive for the text log, using `DR` for the explicit read-failure entries from 70 and 72.

**1010** — Log the drive, close files and stop the motor. For a configuration error, GOTO 1200 to open SETUP.

**1011** — For a failed load at 1156, GOTO 307. For viewer or collection/media errors, GOTO 1020.

**1015** — Only disk errors 19 and 20 in disk-reading lines 50–79 use the no-disk view. For other errors, GOTO 1090.

**1016** — Install the no-disk placeholder, clear the count and marks, then GOSUB 77 to blank the remaining slots. Show the I/O message if in graphics mode.

**1017** — GOTO 125 to display that state.

**1020** — Reselect `DR`. With a saved viewer palette, GOSUB 677 to restore the GUI screen. Fall into the error popup at 1021.

**1021** — Show the original error number and line (GOSUB 10) and wait for acknowledgement (GOSUB 1022). A Utilities error at 1311 re-arms the trap (GOSUB 1023). GOTO 790.

**1022** — Wait for a key or either button, then RETURN.

**1023** — Clear the recovery flag, reinstall the normal error trap and disable BASIC's automatic BREAK polling for the GUI. RETURN.

**1090** — Fatal stop. Restore BREAK, log the error and drive, clear the module state and GOTO 999.

#### Module launch and return

The shared handoff starts at 304 for Help, file operations and Disk INFO. File INFO and Font Default share the entry at 1153. See "Q is more than one packet" in V.1 for the packet layout. GROUP and SETUP also have direct entries using the state in GL.

**1150** — With marks, GOSUB 38 to Clear and GOSUB 62 to repaint, then GOTO 791. Otherwise test the selected filename for a usable INFO target. A rejection sounds the refusal and takes GOTO 790.

**1151** — Set file INFO tag 73 and set the operation byte according to whether the selection is native.

**1153** — Prepare the selected filename and write the operation byte. This is also the entry for Font Default from 662.

**1154** — GOSUB 1171 to write the common drive, selection and presentation fields, then publish the tag. File INFO takes GOTO 1157.

**1155** — GOSUB 948 to select HOME. Help loads directly. Font Default selects the FOGOPS operation and makes the loading announcement.

**1156** — Load DISKOPS for tag 68. Otherwise set GL for the requested operation and load FOGOPS.

**1157** — Show the INFO loading status, select HOME, preserve the appropriate Browser or collection state in GL and load INFO.BAZ.

**1160** — Read the saved drive, count, selection and offset. Tag 75 takes GOTO 1163 for the high bytes. For tag 82, clear the tag and GOTO 981 to rebuild the desktop if the native view or saved window requires it.

**1161** — Reselect the drive, restore the drive button and free count, and set the window and selection. GOSUB 173 for the bevel if a file is selected.

**1162** — Tag 75 uses the fuller return (GOTO 1165). Otherwise GOSUB 37 and 42 to clear, GOSUB 62 and 27 to repaint, then GOSUB 28 and GOTO 128 for the pointer.

**1163** — Reassemble the high bytes for the count, offset and selection before GOTO 1161.

**1164** — GOSUB 1310 to read ten saved button labels. Caller supplies `Z` at the base of the saved string. RETURN.

**1165** — Consume tag 75, recover collection mode and restore saved marks if the count is valid.

**1166** — GOSUB 1164 to restore the labels, then restore the toolbar, pointer position, directory area and marked count. For native Resume, GOSUB 174 and 177, then GOTO 125.

**1167** — For a mounted view, GOSUB 1172 to restore the normal pie rim.

**1168** — For a saved OS-9 view or a packet refresh request at `Q+8`, GOSUB 37 and GOTO 120 to reread. Otherwise GOSUB 62 to rebuild the visible page.

**1169** — Restore the selection text and bevel as applicable, then GOTO 128 for the pointer.

**1170** — GOTO 57 for an ordinary directory or GOTO 60 for OS-9. The shared display code executes RETURN to the caller of 1170.

**1171** — Copy `T$` to extended memory starting at `Z+1`. Caller supplies `Z` and may use the final `N` as the index just past the copied characters. RETURN.

**1172** — Draw the normal pie rim. Line 820 reverses the shading for the pressed state. RETURN.

**1200** — Set the SETUP state in GL and retain the monitor and controller bits.

**1201** — Name SETUP.BAZ and GOTO 900.

#### Collection media and Utilities

**1300** — Interpret the collection entry. A local file uses its own drive and takes GOTO 671. A media reference supplies index `W` for resolution, with an out-of-range reference rejected at 1309.

**1302** — Check the saved source route and non-HOME slot condition. GOSUB 1310 to read the collection path, then open its records and locate the referenced path record. Invalid routing or index takes GOTO 1309.

**1303** — Check the SD path header, record bounds and path length before collecting the path.

**1304** — Assemble the path into `T2$` from the needed records and close the collection.

**1305** — Resolve the image with native GroupMedia (`M=15`, GOSUB 174). For slot 0 or 1, enable it and GOTO 671 to load the file. For the special failure results, GOTO 1309.

**1309** — The protected-slot result selects error 32. Other media failures select error 26. GOTO 1010 to report it.

**1310** — Read `L` characters from extended memory beginning at `Z+1`, returning the string in `T2$`. RETURN.

**1311** — Utilities entry from key or button 6. With SD HOME, read the configured directory, append CFUTILS.DSK and set `Q=1-HD`. Clear the old tracked path before mounting, publish the new path only after success, then commit with `D=Q` and GOTO 194. If no path is available, show “Utilities unavailable.” and GOTO 128. With physical HOME, read `V=PEEK(55453+HD)` and calculate the opposite-side button with `D=3+(V AND6)-SGN(V AND64)`. GOTO 221 for ordinary button dispatch.

For a physical HOME, read its drive-table byte into `V`. FOG uses unit-select values 1, 2 and 4, so `2+(V AND6)` is the first button of the corresponding pair. Bit 6 is the side bit. `SGN(V AND64)` gives 0 or 1. Adding one and subtracting that result picks the second button when HOME is on side 0 and the first when it is on side 1. The lookup leaves HOME's drive-table byte intact. Line 195 takes the logical drive from the partner label. Ordinary selection ignores a blank partner. No disk-content check is made.

#### Keyboard dispatch and repeat

**1398** — Disarm the previous repeat. Ctrl+I takes GOTO 820, the same Disk INFO entry as a pie click.

**1399** — For Ctrl+Q, GOTO 999 to quit immediately. For plain Q, GOTO 130. Lines 1398 and 1399 accept either letter case.

**1400** — Find the key position `K` in `C$` from configuration record 4. For the arrows and Shift+Up/Down, GOSUB 1404 to arm repeat.

**1401** — For a native directory, supply the key position in `N` and the raw character code in `K`.

**1402** — Send native Event (GOSUB 175). Reuse the remaining position in `N` for BASIC dispatch. Native can clear it to consume the key.

**1403** — For digit positions 13–22, GOTO 190. Other commands use the dispatch list. BASIC's true value of −1 lets the expression subtract 10 from positions above 22 to skip the digit range. For an unused position or unmatched key, GOTO 130.

| Positions in the default `C$` | Keys | Decimal codes | BASIC destination |
|---|---|---|---|
| 1 | F1 | 103 | Help (300) |
| 2, 12 | F2, Space | 4, 32 | File menu (500) |
| 3–6 | Left, Right, Down, Up | 8, 9, 10, 94 | Directional movement (140) |
| 7–10 | Shift+Up, Shift+Left, Shift+Down, Shift+Right | 95, 21, 91, 93 | 160, 170, 165, 171 |
| 11 | Enter | 13 | Activate (180) |
| 13–22 | 0–9 | 48–57 | Drive/button selection (190) |
| 23–25 | B, C, E | 66, 67, 69 | No main command (130) |
| 26, 30, 31 | H, ?, / | 72, 63, 47 | Help (300) |
| 27 | S | 83 | Setup (395) |
| 28 | Q | 81 | Intercepted at 1399 |
| 29, 32 | X, BREAK | 88, 3 | Exit confirmation (990) |

The table describes BASIC dispatch after the native event has had first refusal. For example, native browsing handles BREAK and F2 as Cancel and Space or Enter as activation. Ctrl+I is handled before the table.

**1404** — Arm repeat with key position `RK`, keyboard sample address `KB` and a deadline 27 ticks ahead. RETURN.

**1410** — Check the stored matrix sample for the held arrow. A released arrow or either mouse button held disarms repeat and returns to controller polling at 135.

**1411** — Defer repeat to 135 while the native browser is busy.

**1412** — Correct the deadline difference for the 16-bit timer wrap.

**1413** — Before the deadline, GOTO 135.

**1414** — Schedule the next repeat 10 ticks ahead and GOTO 1401 with the saved position. Shift+Left and Shift+Right jump once per press.

The ROM's saved keyboard samples are active-low. Ctrl is bit 6 at byte 342. The exact value 191 used at 221, 300, 661 and 673 additionally requires the other bits in that sample to be set. BREAK is bit 6 at byte 340 where a routine tests the held key directly. Repeat uses bit 3 in the stored arrow samples at bytes 341–344. This lets the loop repeat an arrow after INKEY$ has stopped reporting new presses, without repeating ordinary commands.

### III.5 One number, two possibilities

Color FOG's four logical drive numbers can point to SD images or to configured physical floppy sides. Traditionally, Tandy's Disk BASIC used the Side Select signal as a fourth drive select, supporting four single-sided floppy drives. One of the original motivations for creating Color FOG was to reclaim that signal for its intended purpose, giving you access to both sides of up to three physical floppy drives. Bit 6 of the physical drive-table byte controls side selection.

A logical drive is the number Disk BASIC accepts in a filename or a `DRIVE` command. The target is still a Disk BASIC drive number when FOG asks Disk BASIC to read its directory. The controller and SDC routing determine where the bytes come from. The drive table and slot flag are described in section V.2.

Home is the drive FOG is run from. It holds all of the modules, data, swap and configuration files needed to support FOG's operations. `HD` is its logical drive number. FOG can temporarily select HOME to read a module or work file without changing the drive shown in the browser. Code that swaps drives should distinguish between temporary drive changes and actual browser drive selections.

#### Reading an actual drive selection

Color FOG works largely within the limitations of Disk Extended Color BASIC, stretching them a little to accommodate modern storage devices. Up to three physical floppy drives are represented by pairs of buttons, one for each side. Slots 0 and 1 are the two SDC positions. Physical positions are 2 through `2*ND+1`. Slots 8 and 9 carry Root and Up-Level for SD browsing.

FOG 193 computes `DX=INT(DN/2)` and `DY=(DN AND1)+2`. The label is printed at character column `10+3*DX`, row `DY`. The physical drive table at 945–947 encodes a floppy drive with `2^INT((N-2)/2)` and adds `64*(N AND1)` for the second side.

The physical icon is simply a display choice. The drive-table byte and the drive's ON/OFF state determine whether disk access is directed to the SDC or a physical floppy drive.

Disk BASIC keeps its drive state in a few low-memory locations. These are the ones Color FOG reads or writes:

| Address | What to look for |
|---|---|
| $095A | Disk BASIC's default drive. A plain `DRIVE` sets it. |
| $00EB | Last I/O drive in the DSKCON workspace (DSKCON is Disk BASIC's low-level disk routine). A drive-qualified read or write can change this while leaving the default alone. |
| $014A–$014D | Per-drive mode bytes in the reference SDC-DOS. Bit 7 set is OFF/physical in the paths that examine it. |
| $014E–$0151 | SDC-DOS virtual media indices. These bytes belong to SDC-DOS. |
| $D89D–$D8A0 | Physical drive table for logical drives 0–3. |
| $01C6, $FF7F | Disk BASIC controller descriptor and MPI selection used by the native wrapper. |

When the Loader starts from SD HOME 0 or 1, line 300 keeps that slot on the SDC route. Physical HOME can occupy logical 2 or 3. FOG 948 selects HOME for support-file work and protects the live route. SETUP clears labels when it removes floppy positions, so the visible range and the configured assignments agree in normal use. HOME's active route stays protected while other drives change.

#### Choosing and assigning a drive

Button position (`DN`) is distinct from the selected logical drive (`DR`). The table consolidates the keys and the mouse.

| Key or mouse action | What it does | BASIC entry |
|---|---|---|
| Plain 0 or 1 | Select logical drive 0 or 1. When both an SDC drive and a physical floppy share that number, repeated presses of the same key toggle between them. The selection is committed after the key has been released for approximately one second. If there is no shared assignment, selection is immediate. | FOG 194, 250–260 |
| Plain 2 or 3 | Look up the logical-drive number among the configured physical buttons, regardless of whether physical positions 2 and 3 exist. No mapping means no action. | FOG 190–192 |
| Plain 4 through 7 | The numbered button position. Empty or unconfigured positions are inactive. Button 6 is Utl when fewer than three physical floppy drives are configured. | FOG 190–192 |
| Ctrl plus 2 through 7 | The numbered button position, including a configured empty button. Utl still intercepts 6 when present. A HOME button selects HOME instead of opening assignment, and no other button can be assigned HOME in the dialog. | FOG 190, 230–243 |
| Left click on a drive button | The hit-tested position, with Ctrl choosing assignment. Ctrl-click on an SDC button is ignored. | FOG 220–242 |
| 8 | Native SD Root on the non-HOME SDC slot. The transition issues native Root (`M=12`) at 229. | FOG 194, 229, 249 |
| 9 | Up one level. A collection restores its origin through GOTO 876 with GROUP state 12. Otherwise native Parent is sent through GOSUB 174. When the native browser is inactive, Parent can take its eligible mounted-image eject path. Key 9 is handled at 191 and does not pass through 194. | FOG 191 |
| Utl (button 6 with fewer than three physical floppy drives) | Utilities, including plain 6, Ctrl+6 and left click. | FOG 190, 220, 1311 |

With three physical floppy drives configured, the third floppy pair takes precedence over the Utl shortcut. Unused floppy button positions are available for additional SDC shortcuts in future versions.

A blank configured button gives you a place to assign a drive. Plain selection of that button does nothing. An unconfigured position remains inactive.

The keyboard path tests bit 6 of the sample at 342 ($0156), with zero meaning held. The assignment mouse path at 221 uses the exact sample value 191. File marking at 30 and 298 uses a bit test on both ordinary keyboard activation and the click path. Shift and other keys can change the same sample byte, so the tests describe different conditions.

FOG 235–243 performs the assignment before the browser changes drives. It retains the old button label in `T$`, uses `W` for the requested assignment and keeps the original drive and selection state until the dialog commits. Cancel restores the menu background and leaves the current listing, page and marks. **None** on an inactive button clears that mapping and keeps the browser in place. **None** on the active button switches to HOME through 191. Selecting a floppy already mapped elsewhere moves that mapping. HOME's own button cannot be reassigned here. A successful assignment uses the same committed transition at 194 as an ordinary drive change.

On the ordinary start path FOG 931 calls the routine at 700–708, which enforces the HOME rule described in section II.3. A return from another module (tag 75) skips it and restores the labels saved in the packet later; collection mode restores its saved labels with GOSUB 1164 instead. Lines 700–708 reserve HOME, recognize its physical button from the live table and repair duplicate HOME labels: HOME's own button keeps HOME's logical number, and any other floppy button that still carries that number receives the first unused logical number (0 to 3), or is blanked if all four are taken.

SETUP applies the same rule when an assignment is made. Mouse 220 and the keys at 190 converge at 225, which refuses reassignment of the live physical HOME button. Lines 230–240 omit HOME from the choices and repair the other button when a drive number moves. Lines 420–426 protect physical HOME when the configured count is reduced and clear the removed pairs. Lines 435–438 skip HOME's logical number and numbers already assigned when proposing a new label.

Line 190 checks the configured button range before indexing an explicit floppy position. The ordinary 2/3 route goes to 191 and searches the configured labels. Color BASIC pairs each ELSE with the nearest unmatched IF on that line, which is why 190 reads the way it does.

Line 192 simply erases the old selection and pointer and enters 194. Root and Up-Level use navigation dispatch without treating the key or the saved `D` as a floppy position. The keyboard modifier dispatch at 190 occurs before drive-state mutation. On the mouse side the button hit test identifies the explicit position first. Lines 194–195 own the common committed transition.

Keep the current browse drive `DR`, its displayed name `DN`, and its screen coordinates `DX,DY` distinct from the proposed drive or position.

#### What the Utilities button mounts

SETUP's **Home Path** records the SD directory containing the two Color FOG images. The Loader publishes that directory in a 32-byte banked record. Older configurations use `/FOG/`. The stored directory ends in a slash, and root is just `/`. The volume's current SD browsing directory can change all day without changing this value.

FOG 933 supplies the visible `Utl` label when `ND<3`. It puts `Utl` into FOG's live label table. The stored floppy assignments remain configuration data, and the label is installed only when position 6 is outside the configured floppy extent.

For an SD HOME, at 1310–1311 the browser reads the stored path, appends `CFUTILS.DSK` and calculates `Q=-(HD=0)`. SD HOME 0 therefore uses slot 1, and SD HOME 1 uses slot 0. The destination's tracked path is invalidated before the mount and filled only after success. The existing `D=Q` transition then opens the mounted directory. A missing image goes to the existing error reporting path. There is no relative-path retry.

For a physical HOME (logical 2 or 3), it reads the HOME LUT byte at `55453+HD`. The expression `D=3+(V AND6)-SGN(V AND64)` selects the existing button for the other side of that unit. Line 221 handles the ordinary button transition. It ignores a blank partner button. There is no disk-content check. Section II.4 describes the behavior; this paragraph gives the arithmetic.

#### Module return routes

"Return to FOG" is a family of routes, not a common promise to retain every field. HELP 90 and 400–401 return with tag 75. INFO uses tag 73 on entry and tag 82 on return. DISKOPS 497–499 stops the motor, restores HOME routing and the saved `GL`, then publishes tag 75. `Q+8=0` restores the saved browsing context. `Q+8=2` requests a fresh directory read and clears `Q+11` (the mark count). A Backup sets the refresh at a write phase or same-drive swap prompt (425, 440), even if the operation later fails or is cancelled. FOG 1160–1170 consumes the context and restores the listing, marks and redraw as appropriate. Setup returns through the Loader (SETUP 399, Loader 300–320). THEME returns to Setup through its own warm packet. Setup return and an external program taking over the machine should not be described as preserving the same file, page and marks as Disk INFO Close.

### III.6 Directory browsing

#### Mounted Disk BASIC directories

At FOG 60–82, `FREE` supplies the free-granule count and the native sector reader supplies DECB directory entries in batches. BASIC caches those entries, then populates the arrays used to display the current page.

FOG 50–53 gets the disk label with DSKI$. For DECB it checks the label area in track 17 sector 17 and uses `drive n` when it cannot find suitable bytes. For OS-9 it reads LSN0 (track 0, sector 1). DD.TKS at offset 3 must equal the low byte of DD.SPT at offset 18 and fall within 8–63. This is a recognition heuristic, separate from checking whether a disk can boot. The name starts at offset 31, takes at most 26 characters and ends at the first byte with bit 7 set. FOG keeps it in V$: the tracked image path may replace N$ for row 4, while the OS-9 name remains on row 5. V$ can retain the last name in BASIC until another assignment, but D$ is cleared at 70 before the first disk access and controls the OS-9 presentation.

FOG presents `*DOS*` for every recognized OS-9 disk. Execute goes to 668 (`WIDTH32:DOS`). FOG does not decode OS-9 directory files, so marking and the DECB file-operation menus are gated. For a DECB disk, 55–59 show the file count and the free and used values and draw the pie. The printed used count is `68-DF`, based on a standard 35-track disk of 68 granules of 2,304 bytes. The pie arc is calculated on a different scale, described at line 55 in section III.4: the endpoint angle is `DF/12.414` radians, one revolution for about 78 granules, which Robert recalls calibrating for 40-track disks. The calculation does not select a scale from the disk geometry. A tracked SDC path from native M=3 can replace the displayed label. The display shows a 25-character tail; the underlying path record is separate.

Reading a directory sector and adding an item to the listing are separate operations. FOG 73 takes the native color attribute from `T3$`. Attribute 1 marks a deleted DECB entry, and it is rejected before the file count or cache advances. An entire sector of deleted entries therefore leaves the displayed count alone without ending the directory read. The reader continues until its own completion condition. Display rows stay dense, and a selected ordinal names the same live file for Copy, Rename or Kill. Existing swap-file exclusions and question-mark guards also remain in the path.

DOS-type and no-disk paths illustrate why display strings and file counts are separate. An OS-9 disk is presented with the explicit `*DOS*` entry and its own color. A blank DECB directory has no selectable file. The no-disk handler clears counts and supplies an error/status presentation. OS-9 and the no-disk path share spare-row initialization at 77, while the blank DECB path goes through 79 and its ordinary page fill. The caller keeps responsibility for count, first-row color and status.

#### File color-coding

Each file name is painted in the color held in the low four bits of its `FA(N,0)` entry (line 67). For a mounted DECB directory that value is the color attribute that the native directory reader supplies with each entry: line 73 receives it as `T3$` and line 81 stores it in `FA(N,0)`. Because the color travels with the name, a redraw has the same information as the first draw. The native reader, not BASIC, decides which color each kind of file receives. `ReadDir` classifies a mounted DECB entry by its extension and stores the color index at parsed record offset 13:

| Mounted DECB entry | Palette index |
|---|---:|
| Deleted directory slot | 1 (filtered out by FOG 73) |
| `FNT` | 3 |
| `FOG` | 4 |
| `PM3`, `PM4`, `MAX`, and extensions beginning `OS` | 5 |
| `BAS` | 6 |
| `BIN` | 7 |
| Other extensions | 15 |

BASIC adds a few colors of its own. Unused slots are blanked with color 0 (line 81). The `*DOS*` entry of a recognized OS-9 disk uses 2 (line 78), and a marked file is overlaid with color 4 at draw time (line 41, section III.7). In the default palette color 4 is yellow: SETUP's DATA at 492 gives slot 4 the value 54 for an RGB monitor (full-intensity yellow) and 51 for composite (a tinted yellow). `.FOG` filenames use palette index 4 as well, independently of marking. The mounted cache keeps each file's original color, so the overlay can be removed without losing it.

#### Walking the SD card

When `HM` reports an active native presentation, the screen shows the SD directory. A highlighted disk image at this point is an SD entry. Rename and Kill for mounted DECB files are unavailable in this view. FOG 191/194 dispatch native Parent/Root, 60 resumes the retained view and 130–131 with 174–179 continues pending work and publishes the result. The native code requests directory records from SDC-DOS, retains displayable folder and image entries, sorts the view and publishes each visible page. Folder entry and parent navigation use the shared native click routine. Activating an image mounts it and takes you to its Disk BASIC directory. The activation path at 130 first erases the software pointer while its saved pixels still belong to the old screen. The common native mount return copies the selected drive's display state into the fields expected by the BASIC transition.

Each 256-byte raw page holds sixteen 16-byte entries. The host excludes the dot directories from the visible list, keeps a 32-bit count and makes a bounded sorted view. Folders sort first, then names by folded 8.3 comparison with raw bytes as a tiebreaker. The working heap and the two windows let the SD card stay the owner of the full directory. A large refill can require another scan. While it is in progress, the view you can click remains the last window published with a valid generation. A same-window move can update the selection, footer and path display without rewriting the twenty-four row labels. The retained absolute path stays complete even when the path field shows only its rightmost 38 characters.

**Root** means the root of the SD card. **Up-Level** means the parent of the current SD folder while in that list. From a mounted view the relevant navigation action can eject or resume the native SD list. No step in this navigation changes the stored Home Path. The live native directory, the saved list used for resuming navigation and the path recorded for a mounted image each have their own storage.

#### Browsing a collection

A `.FOG` collection lists references to files, with enough drive or image information to open the real file later. GROUP 30–45 opens it, expands visible records to FOG.SWP on HOME and keeps the backing references in banked RAM. FOG 68–69, 81 and 93 read the resulting list. A file operation or viewer resolves the backing drive or image only when needed. A collection can begin with a single marked entry.

Old floppy-only entries and entries carrying a saved SD path use different record layouts. The SD extension puts the 12-byte name and `SD` marker in the header with a path length and attribute 129. The absolute path follows in padded 16-byte records.

The readers check length (6–253), the component syntax and final `.DSK`; matching a tracked slot uses the entire path, not just its displayed tail. If neither slot matches, collection resolution can mount into the non-HOME slot, subject to the operation guards. Compare the swap layout in section IV.1 and the tested font links in section III.10.

Within the collection listing, `FF=1` and file columns describe the saved entries. Actual accessibility still depends on the disk or image. `FF=0` is the mounted presentation when native browsing is inactive. In native browsing the separate flags in `HM` control presentation. Error or ejection code must use the correct way back into the presentation that owns the screen.

#### How the same inputs reach the three views

FOG 132 samples keyboard and mouse, and 1400 translates a new key with `INSTR(C$,K$)`. For a native event 1401–1402 passes M=8 the index in N and raw character in K. The resulting index tells BASIC whether the command was consumed. A file click at 298 gives M=9 the absolute ordinal N. Per-file INFO from an eligible unmounted SD image uses M=14 and waits for Paint to publish the selected record. CR=2 hands that INFO request back for processing, distinct from an ordinary right click. In mounted or collection browsing the right-click/F2 path opens the BASIC file menu. Disk INFO from the pie is a different command.

#### What a held arrow does

FOG 132 samples `INKEY$` and both mouse buttons. A release takes the mouse route, a new character goes to 1400, and a held-direction check is needed only when `RK` is armed. If the pointer has stayed still, line 138 returns directly to polling unless the native browser has pending work. This keeps idle polling separate from directory drawing.

The CoCo ROM supplies the initial character; it does not provide auto-repeat here. At 1400–1404, ordinary arrows and Shift+Up/Down save their command index in `RK`. `KB` identifies the corresponding keyboard sample (addresses 341–344, active-low bit 3) and `RT` is the next `TIMER` deadline. The initial interval is 27 ticks and subsequent intervals are 10 ticks, roughly 450 ms and 167 ms at 60 Hz before drawing or disk work. At 1410–1414, release or a mouse press disarms the repeat; a new character is decoded afresh. The comparison handles the 16-bit timer wrap. While native directory work is pending the routine waits; each repeat schedules its next interval from the time it actually fires. There is no backlog to play back after release.

The bottom half of dispatch is shared. For mounted disks or collections, BASIC takes the same arrow branch as for a tap. For the SD view, 1401–1402 feeds native M=8 the saved command index. On repeat the raw character can be zero, so directional dispatch must use the index rather than require a second character from the ROM. Shift+Left/Right are one-shot first/last commands. Marking, menu commands and module launches do not arm repeat.

#### How a file row gets back on the screen

```text
mounted disk       native SD list        saved collection
    |                    |                       |
read DECB sectors   SDC directory scan      read collection records
    |               sort retained entries        |
publish live cache  prepare native page     resolve referenced items as needed
    +--------------------+-----------------------+
                         |
               display up to 24 file rows
               keep selected ordinal and page offset
                         |
              restore bevel, then draw pointer
```

FOG 60–82 prepares the mounted and collection rows. 174–179 publishes and draws the native SD page, using the same grid at 65–67 for full draws. In BASIC's list convention, `F` is an absolute selection and `OF` is a page offset. The visible slot is `F-OF`. A full view has 24 cells in eight rows of three, with names printed at character columns 1, 14 and 27. Paging moves 12 entries, or four rows, so adjacent views can overlap by half a grid.

### III.7 The art of the Cursor

The cursor is simply drawn with `HDRAW` after preserving the background underneath it with `HGET`. We don't use `HPUT` to draw the cursor because we don't have proper masking, and the additional code complexity and buffer requirements weren't worth the minor speed gain. `HPUT` is a lot faster than `HDRAW`, but when you have to do it twice…

To avoid flickering, the cursor is never erased until controller movement is detected. Other operations that could cause screen corruption also call the clearing routine, which uses `HPUT` to restore the desktop and erase the cursor.

That is why ordering matters more than the fact that a routine eventually redraws everything. FOG 7–8 handles ordinary movement and erasure. The corresponding SETUP and THEME routines follow the same save/draw/restore sequence.

A bevel belongs to the selected control or file. `BX,BY` remember where to remove or restore the old file bevel. `CO,RO` are coordinates of the current mouse hit. A rejected mark may leave `CO,RO` at the attempted hit. It does not change the committed selection or the bevel. Enter derives its file target from `F`, and Space follows its own file-preview route. The next mouse hit calculates fresh coordinates. Using mouse hit coordinates as the selection state would make a failed mark seem to move the selection.

FOG 36 puts the selected bevel at `BX=(CO-1)*104+6` and `BY=(RO-1)*16+62`. The pointer patch covers `CX-6` through `CX` and `CY` through `CY+4`. These are screen coordinates. `HPRINT` uses character cells, so a text field can overlap a one-pixel edge even when its cell positions look right.

```text
new selection or drive             pointer movement alone
8 restore pointer and erase bevel  135–138 sample and clamp to 319,187
  change selection / refill        17 restore previous pointer rectangle
125/126 draw header and bevel       128 capture/draw the new pointer
128 capture/draw pointer
129 complete guarded recovery as needed
```

#### Controller input

Mouse and joystick positions start in the CoCo's small controller coordinate range. FOG converts them once where the result has more than one use. `FNX(X)=5*X+6` and `FNY(Y)=3*Y` map the controller values into screen pixels. The menu then divides by its row or column spacing to choose a cell. When reading a boundary case, apply the screen offset and quantization in the order written. The hit zones, the drawing coordinates and the active selection are three different things.

#### Preserving menu backgrounds

`HBUFF` reserves named capture areas for `HGET` and `HPUT`. Each allocation has a five-byte list header, preceding its payload. The mapped area starts at CPU `$C000` and stops before `$DF00`. There is a distinction between a buffer number, the byte address used by graphics operations, and the physical bank that owns those bytes.

Whenever practical, position `HGET`s on even-byte boundaries to make efficient use of buffer space. In Color FOG's 320×192, 16-color graphics mode, each byte holds two pixels, so an even-byte boundary occurs every four pixels. HBUFF size calculations can be tricky. I simply made them smaller until they broke, then went back up a byte. Some buffer numbers are shared between HBUFF pages but hold different content, allowing the same buffer number to serve different purposes.

Color FOG does not modify `HGET` or `HPUT`; they keep the ROM's alignment behavior. A capture may round the horizontal start to a pixel-group boundary, depending on the mode. Small patches need enough room for the rounded span and the header. A convenient buffer number does not by itself guarantee that a rectangle fits. See `MEMORY512` before adding a large capture. The native guard also keeps the HGA1 allocation out of the code and state reserved above its allowed range.

There are two HBUFF pages, selected by three ROM operands (the POKEs at FOG 16 and 19, section V.2): the **normal** page (selector 116, bank `$34`) and the **alternate** page (selector 119, bank `$37`). Each page has its own list of buffers, so buffer 2 on one page is a different capture from buffer 2 on the other. The normal page is rebuilt by each module (`HBUFF0`, then its own allocations). The alternate page is prepared once by the Loader and holds popup artwork that the modules draw from (SETUP refreshes it when an adopted theme changes the colors it captured), which is why a module that needs that artwork depends on the Loader having run.

The allocation and usage map follows. It shows what each buffer holds and who uses it. Two kinds of buffer appear in it. A *graphics capture* is a screen rectangle saved with `HGET` and put back with `HPUT`. A *shared reservation* is a span of the mapped area that Color FOG reserves for data that native code or another module reads and writes directly. Reusable artwork is captured once and drawn many times; temporary desktop patches are captured just before something is drawn over the desktop and put back afterward, so any later capture to the same buffer replaces them.

| Page and module | Buffer | Bytes | What it holds | Where it is used |
|---|---:|---:|---|---|
| Normal, FOG | 1 | 20 | Graphics capture, temporary: the background under the pointer | FOG 120 and 128 capture it; GOSUB 17 restores it. |
| Normal, FOG | 3 | 3,850 | Graphics capture, temporary: the desktop area covered by a dialog or menu, and the mark icon patch | The save and restore pairs are FOG 10 and 545 with 790, 502 with 535, and 810 with 815. |
| Normal, FOG | 4 | 2,894 | Shared reservation. The payload spans CPU `$CF2D–$DA7A` in the mapped view and contains the return packet at physical `$699BF` (`Q=432575`), the saved button labels and the marked ordinals | FOG 304–306 and 1153–1169 use it with long accesses. FOG.BAZ issues no `HGET` or `HPUT` for it. |
| Normal, FOG | 5 | 1,152 | Shared reservation: the mounted DECB directory cache, 72 records of 16 bytes | FOG 69 reads it through `EXEC567`; 74 writes it through `EXEC576`. |
| Normal, SETUP and THEME | 1 | 48 | Graphics capture, temporary: the background under the pointer | SETUP allocates it at 6 and uses it at 75 and 80–85. THEME uses it at 16–17. |
| Normal, SETUP and THEME | 2 | 2,673 | Graphics capture, reusable: THEME's row of four bevels | THEME 834 captures it. Entry 830 starts the repaint, with the actual `HPUT` at 831 and the names and highlights at 833. |
| Normal, SETUP and THEME | 3 | 3,850 | Graphics capture, temporary: a popup patch | SETUP 10 saves its wide rectangle and 790 restores it. THEME 10 and 19 save and restore a different rectangle, the upper prompt strip. |
| Normal, SETUP and THEME | 4 | 188 | Shared reservation beginning at the packet itself. It contains the tag-84 payload, the retained theme data and the live shade bytes that SETUP and THEME use | The Home Path side field at `Q-32` lies below this allocation. |
| Normal, SETUP and THEME | 5 | 1,152 | Shared reservation: the same mapped span, `$DA80–$DEFF`, that FOG uses for its directory cache | No direct SETUP or THEME cache reader or writer was found. |
| Alternate, Loader | 3 | 2,673 | Graphics capture, reusable: the tall menu's artwork | Loader 42 captures it; FOG 502 puts it; SETUP 840–841 refreshes it. |
| Alternate, Loader | 2 | 3,899 | Graphics capture, reusable: the wide dialog's artwork | Loader 45 captures it; FOG 15 puts it after GOSUB 19; SETUP 842–843 refreshes it. |
| Alternate, Loader | 4 and 5 | 192 and 1,152 | Reserved payload spans | The accepted source shows both allocated at Loader 41. No active consumer of either payload has been identified. |

An unidentified consumer does not mean that a buffer is free. A reservation with no identified user in the BASIC lines is still allocated, and native code or another module may rely on it. Check `MEMORY512` before reusing one.

Switching the selector changes which list is visible, and the temporary switch itself leaves the capture intact, which is what makes these popups work. THEME uses SETUP's normal allocations, and a warm return to FOG can reuse its working allocations.

A capture also goes stale. It is invalid after a redraw of that area, after a change to the active HBUFF mapping, after a changed color role or geometry, and after a module transition that repurposes the buffer or a caller that overwrites the same buffer. Larger recoverable surfaces, such as a directory or graphics view, are held in separate graphics storage, not in HBUFF.

The wide dialog saves in normal #3 and puts the Loader's alternate #2. The tall menu also saves in normal #3 and uses alternate #3 for its artwork. FOG restores the tall menu's covered region before taking another capture for the next dialog. Lines 270–271 put back pixels that a drive label overwrites at its edges. Lines 225/228 redraw both old and new label geometry on a committed drive change. A simpler-looking `HPRINT` by itself would erase part of the border.

#### Menus, text and colors

Color FOG wouldn't be Color FOG without the `HPRINT` patch. The standard `HPRINT` draws text with a transparent background, requiring a separate operation to erase existing text before printing its replacement. The patched `HPRINT` draws both the foreground and background in a single operation, eliminating the additional code and drawing time required to clear each text field.

(I *think* I got this trick from Robert Gault, but could be misremembering.)

The original technique was two `POKE`s, made once at initialization: `POKE &HF00D,&H94` and `POKE &HF00E,&HB3`. That makes `HPRINT` fill in its background, but the background color still had to be set before every `HPRINT` whenever it changed, with `EXEC &HE738:POKE &HB3,PEEK(&HB5)`. The later enhancement automates that step in machine language. `POKE &HEF4A,1` and `POKE &HEF4B,&HF0` redirect `HPRINT` to a small routine at `$01F0` in CASBUF. The routine calls `$E738`, copies the background color from `$B5` to `$B3`, and rejoins the ROM's `HPRINT` at `$B26A`. The background color is now supplied automatically, and removing the patch is a matter of restoring the two stock bytes (`&HB2`, `&H6A`).

FOG uses `HPRINT` for file rows and button text, `HDRAW` for the bevels and line art, and palette roles for frequent color changes. The shared drawing subroutine takes its working drawing string from its caller. When it uses the common HDRAW abbreviation, pen movement and the final color still belong to the same picture as before. Fixed-width spaces are used to clear previous labels. An empty display string is unsafe with Color FOG's patched `HPRINT`. Popups use two spaces for fields meant to look empty, and wider strings where the old field needs a wider erase.

FOG 3 holds the captions used at 504. `RESTORE` immediately before the `READ` loop starts the data pointer at the first list. These captions include trailing spaces and blank positions that are meaningful to the menu. The vertical menu steps through existing rows, wraps and skips disabled or blank entries. During idle polling the loop avoids rediscovering the geometry. The horizontal menu has its own movement and hit handling.

#### Marks are a display overlay

Section III.6 introduced the color each file name is drawn in. Marking changes that color on screen only.

The first 24 successful marks are written to `FSET.SWP`. FOG makes marked rows yellow at draw time (palette slot 4, value 54 for RGB and 51 for composite; section III.6). FOG 41 overlays color 4 in the visible FA array after 81 reloads the original values from cache. Clear reloads from the same original records after resetting the mark count. FA slot zero is the harmless off-page target. The mounted cache and the FSET records keep the file's original type color. Returning to a page can therefore recreate the marked color without destroying information used later by a file operation.

When `FS>0`, the action menu shows **Group** and **Clear** in the existing menu positions. At `FS=0`, it shows the normal single-file actions, including **Info**. FOG 1150 runs Clear through 38 to reset the count and write the header, then 62 reloads the rows in normal colors. S=0 takes 791 back to the current file/page without treating Clear as a directory modification. Leaving the menu without selecting Clear does not remove marks. Plain file selection and a committed drive change still perform their usual clearing.

### III.8 File operations, collections and Rename

#### Selecting files to act on

A plain click selects a file and a second ordinary activation can open its menu. Ctrl+Click or Ctrl+Enter attempts a mark. FOG 30–38 checks capacity, file eligibility and duplicate ordinals before committing. It sets `F=N` only after an ordinary selection or a successful FSET write, as appropriate. A duplicate, a 25th mark, an invalid or flagged row, or a failed write cannot commit the tentative selection. The rejection feedback remains audible in the normal guard paths.

The check at 298 treats an ordinary repeat hit as menu activation. Bit masking prevents menu activation when Ctrl is held.

FOG keeps up to 24 mark ordinals in the physical list at 16430 and below, addressed by `FNS(I)`. It also keeps a disk record for each successfully marked file. The in-memory ordinals help repaint the current page. The disk records carry the fields needed after the browser program has been swapped out. The selected-count status uses one phrase with a leading optional `s`: `MID$("s selected",1-(FS=1))`. The visible field is still padded so that a previous longer value is completely erased.

#### Preparing and executing an operation

```text
FOG action menu
    |
    +-- single file: prepare one FSET record
    +-- group: use previously written FSET records
    |
save source drive, mapping and navigation context
    |
FOGOPS --> confirm / choose destination --> Copy, Move or Kill
    |
    +-- success: publish return packet and reload FOG
    +-- error: show operation error and use error recovery return
```

FOG 83–86 prepares the names, attributes and source drive. `D` is the returned logical drive. A mismatch or invalid source returns a sentinel above 3, including `D=4` for the explicit mismatch. The callers at 34, 601 and 871 check that result immediately. Line 86 restores the browser's Disk BASIC drive before returning from a mismatch, while leaving the sentinel in the BASIC variable. Assigning a fresh `D` before the test would lose the rejection. This contract avoids keeping a separate Boolean just for this check.

FOGOPS uses the ROM COPY at 120. A Move rebinds the original source and deletes it at 122 only after COPY succeeds. A duplicate destination (error 33) offers Skip or Cancel, initially Cancel. Skip advances without reaching the source KILL. Disk full (28) stops the remaining batch. For these two failures the DECB COPY path checks the destination and free granules before its first write. A later I/O failure has no such guarantee. Earlier completed transfers stand.

COPY begins with CLOSE ALL, so the recoverable branches reopen the job at 29. The ROM enters ONERR with the BASIC stack reset to FRETOP. An explicit counter at 113–126 lets the batch continue after Skip without relying on a FOR frame that no longer exists. The common completion at 127 gives Copy, Move or Kill and the number completed out of the total. The `Please wait...` message is literal. There is no cancelling a batch in progress, short of yanking the disk out (not recommended!).

Tag 75 and the tracking data restore the source drive and browsing context after success or the handled duplicate/full outcomes. Other operation errors still use the inherited HOME return. See section III.9 and section V.1.

#### Ctrl+Enter on Execute: the alternative launcher

**Ctrl+Enter on the Execute menu item launches an eligible BIN with an alternative machine-language launcher.**

Some machine-language programs load into memory occupied by Color FOG, preventing the normal `LOADM` and `EXEC` sequence from completing. The alternative launcher checks the file for compatibility, then establishes an empty BASIC environment before loading and executing it.

The shortcut is recognized by `K$=CHR$(13)` with `PEEK(342)=191` at FOG 661. Ctrl+Enter in the file pane is the mark action, and Ctrl+mouse on Execute is not the shortcut. Active marks divert to Group first (660, 870). The ordinary route is FOG 665–666, which uses `LOADM` and `EXEC`.

FOG 871–876 requests GROUP state 13, which reaches GROUP 137 and 140–142. GROUP loads `LAUNCH.BIN` from HOME, fills a packet at CPU `$1FC0` and calls the launcher at `$2000`. Packet offsets +0, +1, +2–12, +13 and +14 hold the logical drive, the length of the name stem, the padded 8+3 name, the result and request marker 165 (section V.4). On a rejection the launcher restores the temporary Disk BASIC error hook that it used while reading, and GROUP can display the result.

**Eligibility.** The launcher requires the expected BASIC and Disk BASIC memory map, a drive from 0 to 3, a usable file name stem of 1 to 8 bytes and a binary machine-language file. Its segment stream must contain at least one nonempty data record and a zero-length terminator.

**Memory restrictions.** Every load range must fit inside `$0E00–$7F00` inclusive and must avoid `$2601–$2602`. The Exec address must also lie in `$0E00–$7F00`; it need not lie inside a load block. A file with a load range or Exec address outside those limits, or touching `$2601–$2602`, is refused.

**Sequence.** The launcher does not buffer the whole file. It checks the segment stream first and loads the program only after that check has passed. On commit, a low-memory stub rebuilds BASIC, relocates the stack, invalidates Color FOG's retained state and issues `DRIVE`, `LOADM` and `EXEC`.

Not every BIN is eligible, and a successful launch does not preserve the GUI. A rejection reports the launcher error and can return to FOG. Group file execution has its own routing.

#### FOGOPS line reference

FOGOPS takes over the Browser's prepared job, then returns to browsing. Operations use the staged source records on HOME, so a batch can run without keeping the Browser's directory or its BASIC variables resident.

**4–8** — Check the CASBUF signature and GL state before using the retained GUI. Recover operation, HOME and input side. A font packet takes GOTO 600. For file operations, GOSUB 860 for the colours, select the normal HBUFF block, save the popup area (GOSUB 10), and GOTO 30.

**10–19** — Save the ordinary popup background and display the prepared panel from the alternate HBUFF block. The caller supplies `T1$`, `T2$`, `T3$`. At 15, GOSUB 19 to use the artwork, then fall into 16 to restore the working block and RETURN.

**29** — Open the staged FSET file as 16-byte records and bind the fields. Caller supplies its qualified name in `FW$`. RETURN. COPY closes files, so the loop calls this again when it needs another record.

**30–36** — Read count, source drive, saved source mode and collection flag from the staged header. Check the live drive-mode record against the staged source and reject jobs whose known route has changed. A collection file operation here must be a single Copy of a reference. GOTO 100 for Copy or Move, 200 for Kill.

**100–108** — Ask for a destination with GOSUB 750. Cancel takes GOTO 800. The same logical drive cannot be both ends of this file operation. Keep the dialog open and ask for another drive.

**110–116** — Capture the destination mode and write the job header with the chosen source, destination and operation. Fetch the next file, resolve collection media with GOSUB 880 when required and display progress. `N` is the current file number.

**120–127** — COPY using drive-qualified names, stop the motor and reopen the job with GOSUB 29. For Move, KILL the source only once that COPY has completed. Advance the batch or report how many files finished after skips.

**200–214** — Ask for confirmation with No preselected, then KILL the qualified staged files. Use GOTO 127 for the common completion message.

**600–605** — Decode the Browser or SETUP font request. Trim the name, resolve a collection source when needed and distinguish a temporary Install from a saved Default. Load directly for Install or for FOG.FNT already on HOME.

**606–609** — For a new default, first copy and load the new font as FOGNEW.TMP. Keep the old default under FOGOLD.TMP during the name change. After successful replacement, delete the old temporary file and store the font name in CFG record 12.

**610–620** — Undo temporary drive mode changes. Restore a backed-up default name if the rename sequence failed, then use the common error path. Resume FOG or return to SETUP using the caller's return route.

**630–649** — Resolve a collection's font or picture. Validate the entry and source, reuse a matching enabled image if possible, and protect the slot that still holds the collection's own source. Where the code asks before displacing that image, cancellation leaves the existing source and its filenames in place.

**660–665** — View a picture in its PMODE, respond to click, BREAK or keyboard input, then restore WIDTH40 and HSCREEN2 before GOTO 610.

**750–775** — Horizontal choice loop. Caller supplies `M`, equal-width `M$()`, hot-key string `M$` and initial choice `S`. Arrows and controller motion change the highlight, Enter or left button accepts. F2, BREAK, Ctrl+C or the right button cancels with `S=0`. RETURN.

**800–803** — Finish the staged job and return to FOG. For a recoverable tag-79 job, keep the saved page when appropriate or request a reread after a source-changing operation. Publish tag 75 and adjust the saved mark count according to the return action.

**840–845** — Reject invalid jobs. If COPY reports an existing file, offer Skip or Cancel with Cancel selected. Skip advances the batch without touching the existing destination file. A full disk stops the batch at the named file and accepts acknowledgement before GOTO 800. Completed transfers remain completed.

**846–852** — Keep the original error number and BASIC line. Try the English message record in ERRCODE.DAT on HOME, opening it for input first so a missing table cannot be created by the lookup. A temporary trap logs lookup failure and proceeds with the generic title and original number. Restore the main error trap before the dialog.

**853–858** — Acknowledge, close and stop the motor. Use the appropriate font return or load the Browser. The general error route can clear the packet instead of performing the ordinary warm return.

**860–870** — Read and check the configuration colours. On missing or unsuitable configuration, set the fresh SETUP state and load SETUP from HOME.

**880–890** — Resolve a single collection Copy source. Match or mount its image and record the displacement before the qualified COPY. If unavailable, show the problem and stop the job.

**900–944** — Reopen the collection only if its source and recorded route still agree. Resolve an entry either from its file record or from the retained path table. Return a valid path in `XP$` with `XV=1`, or zero status on failure.

**950–968** — Check path components before mounting. Keep the mount table accurate after a successful mount. The path comparison entry at 967 uses `PX` as the tracked path address and reports an exact, terminated match in `EQ`.

On a clean return, 800 distinguishes a normal Copy and an early cancel from a Move/Kill that has started. The Copy can restore the selected page, clearing the marks on success but retaining them on cancel. A Move/Kill that may have changed the listing clears the saved mark count and sets Q+8 to 2. In that case FOG 1168 reloads the source directory from the first entry. Keeping a pre-delete ordinal as a file identity would be unsafe.

#### GROUP line reference

GROUP handles collection files. A collection can name ordinary files or point at a particular SD disk image. Opening it prepares a compact listing for the Browser, while creation turns the staged marks into collection entries.

**4–25** — Check the retained environment and dispatch the GL state. GOTO 100 for Up-Level. Read the staged job, reject an invalid count and separate collection creation (60), file opening (27) and launch (119 or 125).

**27–47** — Select the source, read the collection, and validate and convert entries with GOSUB 200. Pack groups of eight 16-byte records into a 128-byte write, then write any remaining records singly. A shorter replacement removes the old swap first so it cannot leave stale tail entries. Publish the browser count only after writing the listing.

**60–75** — A new SD collection needs an available tracked source image. Get a filename, ask whether to Append or Replace when appropriate, and check record and disk capacity. Store each selected name with an SD header and the path records it needs. Close the file, stop the motor and return through GOTO 95.

**90–95** — Invalid records, space limits and disk errors reach a text or graphics report. Restore BREAK for diagnostics, acknowledge the message, reselect HOME and load FOG.

**100–109** — When going up from a collection, check that the original drive route still agrees. If the browser had to displace its source image, remount and recheck that image before leaving. If recovery fails, keep the group open.

**119–134** — For an SD link, require a valid reference in the non-HOME SD slot. Resolve the path, mount and publish it. Allow BAS or BIN on this execution route. A local protected BIN can enter at 125 directly. Prepare the text environment and restore the normal BASIC/ROM settings before loading.

**136–147** — BAS loads as BASIC. An ordinary BIN uses LOADM and EXEC. A protected BIN request takes GOTO 140, loads LAUNCH.BIN from HOME and fills the packet at CPU $1FC0 with the drive and padded filename. Set the request marker before EXEC $2000. A rejection returns to 142 so GROUP can report it. See the protected-launch programming reference for its address checks and the handoff that rebuilds BASIC before loading the target.

**170–186** — Report a missing source, wait for a key or return the appropriate collection state to FOG. Restore HOME and stop the motor when leaving.

**190–194** — Save the original browsing drive, mount identity and collection name for later reference resolution and Up-Level.

**200–222** — Validate the compact collection records, count the display entries and index SD path records. Give each Browser entry a fixed-size cache record. Read the header's path length to skip over payload records, and reject empty labels or a record extending past the file.

**240–244** — Set collection display colour from the name or extension. Return the index in `CL`. This is the collection counterpart to the native reader's mounted-directory classification.

**500–522** — Validate a tracked SD path and use the native image query to check its filename. Report the availability in `OK`. This protects group creation from writing a reference to media that the tracker no longer describes.

**548–557** — Offer a clear recovery message when a route or image is unavailable. The return depends on whether GROUP must keep the old collection open.

**600–612** — Read the current dialog colours and paste the prepared panel from the alternate HBUFF block. Caller supplies nonempty `T1$`, `T2$`, `T3$`. Restore the normal block before RETURN.

**650–676** — Accept a group filename or choose a dialog action. `ED` enables editing in `N$`, and `M`, `M$()`, `MK$` and `S` specify the choices. Cancel returns zero in `S`. Drawing routines at 675 and 676 repaint the two affected captions.

**900–920** — Resolve a referenced entry by ordinal and check that the indexed file record still names the requested file. Where the original collection would be displaced, retain a checked path table in banked RAM for subsequent requests. Publish the table only after the records have been read.

**925–944** — Recover the saved source path or the linked image path from disk or RAM. Return checked `XP$`, its length and `XV`. An unavailable path follows the common close and failure return at 940.

**950–962** — Validate absolute 8.3 path components and the .DSK suffix. The caller can use `XV` to decide whether to try a mount and `XU` to find the last component.

The collection's source disk can be displaced by resolving one of its own references. The source mode, origin name and path prevent a later disk in that logical slot from being mistaken for the source. The packed cache is valuable when opening the original collection again would displace the image that contains the selected file. It keeps the needed path references available in RAM before a new mount. The Up-Level path from a collection restores the mounted origin through GROUP, a separate action from SD Parent.

#### Rename keeps you looking at the same file position

Rename in FOG 625–639 strips up to three trailing extension pad spaces from the editable copy. It leaves the separator and the cached original alone. BASIC true is −1, so adding the comparison with a trailing space subtracts exactly one only when a space is present. The editor uses its own initialization of L for blink state at 880. At 888 it clears stale K after Backspace before going back to polling. Line 895 keeps input to twelve printable characters and excludes quote and colon from the edit. Held-key behavior still follows the editor's existing keyboard polling.

FOG lets Disk BASIC validate the new name on the real `RENAME`. This handles names with no extension, a blank extension and the allowed name lengths in the ROM's own way. It also avoids maintaining a second interpretation of malformed names. An FN error or duplicate name follows the local recovery branch reached through the global handler. The text stays available for correction. Other errors take the normal error route. Cancel exits without renaming.

After a successful rename, the listing is refreshed. Line 791 saves `F` in `V` and `OF` in `TY`, calls 70, restores them and redraws the selected page and bevel. The same refresh reaches the mounted disk swap/cache presentation, so the new name also appears after a rename in a disk mounted through the SD browser. `K` would be unsafe as the saved page offset because the refresh can read a fresh keyboard value.

### III.9 Errors, BREAK and leaving FOG

#### BREAK belongs to two different contexts

During normal GUI operation `POKE&HADEB,57` disables the interpreter's automatic BREAK polling so the GUI can treat BREAK as an input and keep the idle loop fast. Error entrances and clean BASIC exits use `POKE&HADEB,189` to restore normal BREAK handling. A handler keeps that setting until it deliberately reenters normal GUI execution.

The `?ERNO"in"ERLIN::` statement prints diagnostic information on the text screen, even while the GUI is displayed. In extreme troubleshooting cases, insert `GOTO999` between those two colons. This was particularly useful during development when errors within the error handler itself resulted in endless loops.

#### Error paths at a glance

| Situation | Handling |
|---|---|
| FOG recoverable filename error during Rename | FOG 1000 diverts FN or duplicate only when the error occurred at the Rename call and the applicable guard permits it. The editor restarts with the working name. |
| FOG disk absence or I/O failure | The disk-error path retains the error number and updates the relevant listing/status, including the no-disk formatting at 1016. |
| FOG fatal or nested fault | Fatal diagnostics keep the error and drive information and restore BREAK. See 1000–1090. |
| FOGOPS operation fault | 850 records `E` and `L` after its raw print. 846–848 use a temporary fallback handler around initial cleanup and title lookup. 852 always displays the numeric error and line. |
| THEME save fault | 1000 logs the original error. The save recovery contains secondary CLOSE errors and carries the working edit back to the editor. |

For the FOGOPS title, `ERRCODE.DAT` is opened with an explicit HOME suffix. It first uses input mode so that a missing file cannot be created by the later direct-record OPEN. Then it reads the one-based record `E+1` with record length 22. A failure leaves the title `File operation error`. The temporary handler logs the secondary fault and leaves without disk cleanup that could re-enter itself.

These operations do not need to change BASIC's default drive. The first error's `E,L` remain available to the numeric dialog. Font operations and group file operations can reach the same reporting routine.

#### GOTO or RESUME

On this Disk BASIC path, error dispatch restores the interpreter's saved stack state before entering `ONERR` code. The Rename branch deliberately goes back to the editor with `GOTO`. It needs neither a `RESUME` into the failing statement nor a new stack frame for every attempt. 

A valid full Disk BASIC 8.3 name has up to eight base characters and three extension characters. The ROM checks malformed periods and illegal lengths when the actual Rename runs. The shared wait at FOG 1022 uses one balanced `GOSUB` and returns after keyboard or mouse acknowledgment. Its caller chooses the redraw or recovery.

#### Leaving the environment

Clean exit restores BASIC's keyboard and speed conventions and returns the display to text as required by the exit path. The immediate and confirmed quit paths share the documented cleanup. Ctrl+Q quits immediately to BASIC (FOG 1399), and X quits after confirmation.

A module handoff keeps the Color FOG environment and paints a short transition message where the caller supplies one. Loading a new BASIC program disposes of ordinary BASIC variables. The retained data and packets are how the next program knows whether to continue the desktop or have the Loader initialize it.

### III.10 SETUP, THEME and the other modules

#### SETUP owns the pending configuration

SETUP shows what would be saved. It also applies live monitor and theme choices so you can see the result. Permanent configuration changes are made by Save. Switching to THEME is a short trip out of SETUP. The two modules work hand-in-hand, preserving enough information to maintain unsaved changes between swaps.

SETUP is the owner of the pending configuration. A preference can affect the live screen before it is saved. The screen values, the on-disk records and the return packet have different lifetimes.

**4–7** — Require state 2 or reload the Loader. Establish the workspace and normal HBUFF allocations, select HOME, and choose the cold entry at 910 or the warm entry at 950.

**10–19** — Save the covered rectangle and fall into the prepared popup renderer. Caller supplies nonempty `T1$`, `T2$`, `T3$`. Use GOSUB 19 for the alternate artwork, then fall into 16 to restore the working block and RETURN.

**70–85** — Highlight or restore the selected setting on row `F`. Line 80 moves the pointer by replacing its saved background, updating `CX,CY` and falling into the new capture at 85. Each move touches the old and new pointer patches.

**95–99** — Display drive labels and bevels. The settings screen can show the physically configurable positions even when fewer drives are active.

**100–125** — Build the desktop and the configuration panel, put the live monitor, theme name, font name and Home Path in their rows and give the settings pane its starting highlight.

**130** — Poll for button release and dispatch keyboard commands. F1 is `CHR$(103)` at the first position of the string set at 532, so its first dispatch entry is GOTO 300. H, ? and / use the same destination. A click on the Help toolbar button reaches 300 from 200.

**131–189** — Refresh controller position and redraw only when it changes. Move the setting highlight with wrapped navigation, ignoring rows with no available setting.

**190–225** — Map a key or click to a configured floppy position. Before displaying assignment options, compare the unit and side represented by the button to the live physical HOME route. Refuse a match by taking GOTO 506.

**230–245** — Open the assignment popup (GOSUB 10). Remove HOME from the logical choices. GOSUB 750 to choose a drive. Cancel goes to 790. If the newly assigned number was on a different button, give that button the old label, or a blank if the old label represented HOME. Redraw the labels and go to 790 after success.

**278–279** — Apply the working theme roles and retain the two monitor shade sets for palette restoration. GOTO 407 to apply the live triplet.

**298–390** — Check that FOG.HLP exists and draw SETUP's inline Help. Read its topic pointer at record 13, count pages to the terminator, and draw ten body rows per page. Close and redraw SETUP at the end or on cancel. Ctrl+Help at 300 loads FHEDIT from `1-DR`, which is why the Utilities disk has to be mounted separately.

**395–399** — Save when needed and ask whether to return to FOG. Before leaving after a save, GOSUB 626 can refresh the alternate artwork for the saved colours. Write the Browser state and load the Loader on HOME.

**400–410** — Select RGB or composite operation, update the saved monitor bit and load the corresponding palette. GOSUB 407 writes live highlight, desktop and lowlight into palette slots 13–15 and derives the border from slot 14.

**420–438** — Choose the physical floppy count. Refuse to remove an active physical HOME. Blank both labels for each removed drive. On addition, GOSUB 435 to offer a free assignment for a new first-side button. Skip HOME's number and numbers already in use.

**440–449** — Choose and draw the physical floppy icon. This changes the illustration associated with the drive; the buttons and their assignments determine routing.

**450–470** — Edit Home Path in two rows using `T$` as the work copy. Accept an absolute path, collapse trailing slashes to one and preserve root. Cancel leaves `HP$` as it was. The accepted string is at most 31 characters including the final slash. Update the displayed value after accepting; no disk mount is needed for this string edit.

**473–485** — Read a theme into `U()`. Factory slots use retained defaults. Editable slots use the checked 32-byte records. Copy a saved name before the file buffer is released, then trim it for display. An invalid or missing slot has a fallback.

**486–497** — Create the CFG and write the twelve starting theme records. Default DATA sets both monitor palettes and the theme values. GOSUB 487 and GOTO 518 share the theme-record writer.

**500–506** — Dispatch the selected setting. The Theme row goes to 608. Monitor, Home Path, drive count and icons have their own editors. The refusal path gives feedback and returns to 130.

**518–540** — Write a theme definition as a 32-byte record. Use the default definitions and compiled names during fresh setup. Initialize Magic, RGB, the two SD buttons and no physical floppy drives. Define the command string and sounds before writing the configuration.

**545–570** — Display the Save status and write CFG. Store the active palette, drive assignments, key string, tones, monitor and theme roles. Preserve an existing default-font record. Write the selected Home Path. GOSUB 580 to apply the intended drive modes and clear the dirty flag after Save.

**580–592** — Apply non-HOME drive modes and write FDRV.SWP. Keep the route to HOME in place and reserve the two base SD labels.

**608–612** — GOSUB 630 to save pending settings before loading THEME. Keep the active theme and dirty flag with HOME in `GL+1`, put the initial source and destination in `GL+2`, and set state 10.

**620–627** — Handle Save, No and Cancel. The separate return-artwork routine reads the appropriate menu colours from disk. The FIELD string is copied to an ordinary string before CLOSE so its contents remain available for comparison and redraw.

**630–646** — Pack pending drive settings, labels, colours and Home Path before publishing tag 84. Validate the tag, version, theme indexes and icon/count fields on return. Restore the monitor and the live palette triplet (GOTO 407). The active-config file and the warm packet can legitimately describe different choices.

**699–738** — Read and validate fixed CFG records. Use FOG.FNT as the fallback display name and `/FOG/` as the default Home Path. Optional records 12 and 13 supply the provenance name and Home Path. Return status in `S` and close the channel on the applicable exit.

**750–775** — Horizontal popup. Caller supplies item count `M`, equally padded captions `S$()`, hot keys `MK$` and initial item `S`. Accept returns the selected item, cancel returns zero. The caller restores its saved area.

**790–825** — Restore the popup background and repaint the settings it may have covered. The Home Path label can abbreviate the full string. The Theme row uses the active slot's name.

**840–843** — Refresh the alternate tall and wide artwork. GOSUB 19, reuse compatible panel pixels or rebuild the relevant panel for a changed background, redraw the borders and capture them with HGET. GOTO 16 to restore the normal block and RETURN.

**900–940** — Cold initialization reads the artwork and CFG, generating defaults if needed, then restores the correct palette and graphics state. Reinstall the HPRINT patch before drawing the desktop.

**950–981** — Warm entry reconstructs the settings from the retained packet. Read the active theme name before painting and explicitly adopt a selected theme only when the return carries the adoption bit. Rebuild menu artwork if its captured colours no longer match. Restore live palette slots 13–15 after the chart and set up pointer scaling.

**990–999** — Resolve an unsaved edit before leaving. Offer FOG, BASIC or Cancel. For BASIC, restore BREAK, the clock and text display and print the build marker.

**1000–1200** — Log the raw fault and disk drive, report its error text when available and use the appropriate restart or exit. A missing FOG.DAT is reported separately.

SETUP's working theme number `P` is zero-based. The display name on the Theme row is read before a non-adoption warm redraw, including when the active user slot has changed its saved name. SETUP 626 refreshes the old-color No-Save popup when necessary. It copies the disk `FIELD` alias into a real string before closing the channel. A name read from a theme record needs the same care. `CLOSE` ends the life of the file buffer.

#### THEME owns selection, preview and editing

THEME uses two independently selectable theme slots, a source and a destination. The source determines which theme is previewed, while the destination determines which slot will be modified when editing and saving a theme. This allows you to use any existing theme as the starting point for a new one without altering the original.

| Action | Result |
|---|---|
| Plain arrow or click | Move source and destination together and redraw the preview from the source. Holding Shift during a click behaves the same as a plain click. |
| Shift+Arrow | Move the destination only. The existing shifted character codes distinguish these keys. |
| Ctrl+Click on a grid slot | Select the clicked destination and enter editing if it is a user slot (THEME 641, 684–685). Factory destinations cannot be written. |
| H, D, L, T, S, M, P or B keys | Also enter editing for a user destination (THEME 664). |
| Change H, D, L (selected monitor's triplet) or the roles T, M, S, P, B | Edit a working field for a user destination. The editable copy is `U(0..10)`. The roles are shown in T/M/S/P/B screen order and stored in T/S/M/P/B order. Shades accept 0–63; roles accept 0–9 or 13–15 (THEME 690–699). |
| Apply during editing | Open the name and save flow. Committing the name writes the user slot only (THEME 625–628, 651–659). Successful save returns to the selection view with that slot previewed. |
| **A**, or clicking Apply, outside editing | Apply the previewed theme and stay in THEME (651 → 920–921). |
| **Enter** outside editing | Adopt the previewed slot and return to SETUP (651 → 900–905). At the grid, Enter takes the 671 → 651 adoption path. |
| **Close** | Return to SETUP. A theme already applied is kept; a preview that was never applied is discarded (910, 900). When editing, Close leaves the edit first. A slot previously saved remains on disk. |

At 655 a sampled BREAK character routes to 910: an active edit drops back to the selection grid, and otherwise the screen is left as Close leaves it. Do not promise an automatic BASIC BREAK escape. A slot write is independent of saving the active settings in Setup (SETUP 551 and 560 save the current palette and configuration). The warm packet carries pending Setup data, including Home Path at `Q-32` from the tag-84 packet at `Q=432575`, and bit 5 of `GL+2` marks adoption (SETUP 608–646, 950–962; THEME 710–712, 900–905).

`SN` points at the source, `TN` at the destination, both one-based. `R(0..11,0..10)` holds the available theme definitions and `F$(1..12)` their displayed names. Slots 1–4 keep their factory names and cannot be edited as destinations. They can be used for preview, adoption, or as the source for a user slot. The default data provides a fallback. THEME also reads the applicable source record when opened on a factory slot. SETUP uses its factory definitions for its own first four slots.

```text
SETUP Theme row
    |
    +-- save warm packet with other pending settings
    |
THEME: source + target --> working preview
    |                           |
    |                    edit user destination
    |                           |
    |                    Apply --> write one slot --> preview saved slot
    |
    +-- Apply (A or button, outside editing) --> apply the preview, stay in THEME
    +-- Enter  --> adopt the previewed slot and return to SETUP   (no full CFG Save)
    +-- Close  --> return to SETUP; keep the last Apply, discard an unapplied preview
```

`ES` means the editing session is live. `EA` means a numeric field is active. Finishing a field clears the field interaction while the working edit remains live. With uncommitted digits, Cancel discards those digits and stays in the field. Without pending digits, Cancel restores that field's original `OV` and leaves the field. Other working values remain. Grid movement and Colors are gated while the edit is live. During active name editing a sampled BREAK returns to the selection grid (655 → 910). A failed write does not retain the newly typed name. Neither changes the rule that only a successful save publishes new slot contents.

At 625–628, THEME writes and closes a single 32-byte slot record. It then updates its in-memory slot and name at 658. A save error logs the original error and writes neither the new in-memory slot nor an adoption request. The handler traps a secondary CLOSE error, returns to the editing screen and leaves the working values, destination and warm packet available. No inference about a partly written physical sector follows from this BASIC control flow.

THEME separates the source being previewed from the destination that a save would modify. `SN` and `TN` count from one. `U()` holds the working values for a preview or edit. Saving a user slot and adopting a slot are separate actions.

**4–6** — Unpack HOME, the previous active slot, pending Save state and the requested source and destination. Validate the warm packet with GOSUB 710 before drawing. Read default data and available saved themes and GOTO 621.

**10–19** — Save the prompt strip and track its lifetime with `PF`. Update pointer background ownership with `PV` so a stale HBUFF1 patch cannot erase newly drawn artwork. GOSUB 14 waits for button release before another input handler can see the same press.

**20–40** — Draw the working palette and sample. The selected monitor's shade triplet is shown in slots 10–12, allowing preview draws without overwriting the desktop's live triplet. Touch only the relevant sample area for a shade or free-pie edit where possible. Show Chart as unavailable in an active edit.

**300–386** — Use the inline Help topic for normal Help. Ctrl+Help at 300 retains the entry configuration in GL and loads FHEDIT from the other drive. FHEDIT uses context 21 for THEME and reloads SETUP on its normal return. Inline Help uses GOSUB 830 and the preview draw to rebuild the affected workspace and waits for button release before RETURN.

**490–616** — Load fallback definitions and names, then read the available 32-byte CFG records and the refusal tone. Validate field ranges and sanitize a slot name before copying it into its display string.

**621** — Read the pointer artwork, capture the theme-button strip (GOSUB 834) and put it on the lower rows (GOSUB 831). Preview the source (GOSUB 630) and GOTO 660 for input.

**625–630** — Write the selected user slot at its 32-byte record number and close it before GOTO 658. The preview entry at 630 copies the source definition, dismisses any active prompt and paints once. RETURN.

**641–649** — Enter editing only for a user destination, and only when an edit is not already active. `ES` tracks the session. It is distinct from the numeric field flag `EA`.

**651–659** — Apply outside an edit keeps the module open and adopts the current preview, or on Enter adopts it and returns to SETUP. Inside an edit, resolve a pending valid numeric value and enter the name-and-save flow. Publish the new slot values at 658 after the disk write has succeeded. Then leave editing, make that slot the source and redraw.

**660–677** — Poll F1, edit shortcuts, field and grid navigation. The letter shortcuts select editable shade and role fields. An ordinary arrow moves both source and destination in the grid. The shifted character codes move only the destination. Numeric fields have independent entry and cancel state. A rejected field value leaves the working edit available. There is no Ctrl+Enter edit dispatch.

**680–686** — Update the pointer and release a click before acting on it. Plain grid click selects and previews the slot. Ctrl+Click selects the destination and enters the user-slot editing path at 641. Chart and grid actions are guarded while editing. The Apply and Close areas have their own dispatch.

**690–701** — Limit shade values to 0–63 and role indexes to 0–9 or 13–15. Walk the available values with the arrow keys and update the swatch. GOSUB 690 reports success in `S`.

**710–712** — Validate state 10 and the tag-84 warm packet, theme indices and role values. Return the active desktop colour roles and success in `S`.

**750–775** — Prompt choice on the upper strip using `M`, `M$()`, `MK$` and `S`. Wait for release after acceptance or cancellation so the click cannot become a second action. Return the chosen index or zero.

**830–838** — GOSUB 830 starts a three-row repaint. Line 831 puts the capture at the y-position for each row. Line 833 adds the names and source/destination highlights. Line 834 builds and captures a single strip of four bevels into normal HBUFF2. This uses one capture to draw the whole grid and lets later selection changes touch just the affected outlines and names.

**840–843** — Change selection while preserving the old source and destination long enough to undo their highlights. A destination-only move leaves the preview alone. For a new source, GOTO 630 to update the preview and RETURN to the original caller.

**850–878** — Build the selected monitor's Colors chart with PAL.BIN and the chart palette. Save the source and destination, flag the chart return, and GOTO 905 to load SETUP. SETUP restores the pending configuration and live palette.

**900–905** — Close the prompt and erase the pointer. Publish the active slot, dirty/adoption flags and SETUP state, then reload SETUP. An unapplied preview does not alter its active settings.

**910** — Cancel one level. If editing, discard the working edit, restore the preview and GOTO 660. Outside editing, GOTO 900. A previously written slot remains on disk.

**920–921** — Apply the preview to the live desktop roles and shade registers, retain the adoption request and repaint the workspace while staying in THEME.

**998–1005** — Restore BASIC on fatal exit. A write error during user-slot Save logs the original fault, contains a secondary CLOSE error and returns to the live edit. The working values survive even if the just-typed name has to be entered again.

#### Drawing a theme screen and coming back

On the accepted SETUP path, line 100 clears the full desktop and draws the header and toolbar. 110 redraws the drive buttons and samples the pointer. 120 takes an initial pointer patch and loads the active theme name. 121 draws the settings rows and then the theme label. 125 enters the ordinary pointer path. The warm return at 950–959 restores data and palettes before this redraw. An adoption changing MC, BC or the selected desktop shade can also refresh the alternate popup art via 962 and 840. That buffer remains available when SETUP later leaves for FOG.

THEME 621 preserves the surrounding SETUP screen on entry. 834 draws the four bevels of the first theme row and captures them in normal HBUFF #2. 830 puts that strip into each of the three rows and draws the names, the destination bevel and the source emphasis. 630 fills the working values for the source and paints the swatch once. A simple selection move at 840–843 restores or applies the two affected outlines/names, and recalculates the swatch only when the source changes. A Help overlay covers the lower workspace. Line 385 reenters the grid and swatch draw without a separate row clear. The overlay affects the lower workspace; the unchanged header does not need rebuilding. The Colors chart replaces the display and returns through SETUP. SETUP restores live palette registers 13–15 with 407 before theme reentry. This preserves even an unsaved adopted theme. Pointer erase wraps these changes using normal HBUFF #1. The saved popup rectangle is #3.

The raw theme record layout and the default theme values are in section IV.1.

#### Palette roles

 The first six theme values are two triplets of highlight, desktop and lowlight: RGB first, composite second. The next five are `TC,SC,MC,PC,BC`. They mean text/used pie, selected outline or text, menu text/border, free pie and menu background. Permanent stored roles can use slots 0–9 or 13–15. Preview temporarily maps 13–15 into 10–12 while drawing the sample. Slots 13–15 on the live display are actual highlight, desktop and lowlight. The mounted-directory pie uses the same role vocabulary as the rest of the GUI.

#### Fonts and pictures

The active glyph data begins at CPU `$F09D`. FOG uses it through the patched `HPRINT`. FOG 671–672 can temporarily load a font into live glyph memory from a mounted directory. Font installation preserves `FF`: 0 for directories and 1 for `.FOG` browsing. The default file on HOME stays available for the next Loader startup. The shipping pair uses IBM glyphs as FOG.FNT. The eight selectable font files live on CFUTILS (COCO3, DIGITAL, HIR, IBM, ITALICS, KAT, NEWAVE and STYLE). HOME carries FONTS.FOG, a convenient set of eight collection links. Its paths are saved as `/FOG/CFUTILS.DSK`. Editing Home Path relocates the Utl shortcut, but the collection still needs links made for the new path. The Loader uses that fixed filename on startup.

A default-font request stages `FOGNEW.TMP`, loads it, protects the previous file as `FOGOLD.TMP` where possible, renames the new file into place and writes optional provenance at FOGOPS 609. That optional original filename is for display. It is not the file the Loader loads. Recovery after a failed rename attempts to put the old default back. There is no atomic transaction across these disk operations.

FOGOPS 600–620 handles the font route and returns through the appropriate FOG or retained SETUP packet. SETUP has a retained font return protocol. Its current settings screen does not send a corresponding font-install request. Pictures that stay inside FOG use the saved screen and palette path at 671–678. The color chart uses `PAL.BIN` in its own load and returns through the documented palette restoration.

#### HELP, INFO and FHEDIT

##### HELP

**4–7** — Require the retained CASBUF signature and Help tag 74. Read the current menu colours and controller from the handoff, select HOME and retain the two logo drawing strings from FOG.DAT.

**8–9** — Draw the Help panel over the lower screen. GOSUB 200 to locate FOG.HLP in the disk directory without creating a missing file.

**10–18** — Validate the FOGHLP1 signature and look up the Browser's first record at pointer record 12. Use the next higher topic pointer to bound the search for the end marker. Count blocks of ten records for the page display.

**20–35** — Read and pad up to ten body rows, removing the terminator character before printing. Erase unused rows of the final page and show the current page and continuation prompt.

**40–60** — BREAK, Ctrl+C or F2 leaves Help. Otherwise wait for a key or button and advance by ten records unless the terminator has already been reached.

**70–90** — Explain missing or invalid Help and wait for acknowledgement. Publish tag 75 for the Browser's warm return.

**200–204** — Scan the directory sectors for the live filename and its expected data/ASCII attributes. RETURN on a match or at the directory terminator.

**400–401, 999–1002** — Close any open Help file, stop the motor and reload FOG on HOME. A read error can still show an explanatory page. A failed return restores normal BASIC BREAK and exits.

##### INFO

File INFO shows information about one selected file. It uses different sources for a mounted directory entry, a native SD image and a collection shortcut. This module reads file information without running the selected file.

**4–12** — Require tag 73 and the retained GUI. Decode HOME, the browsing drive and the selected filename. Prepare the padded directory search key for an ordinary entry, read the required artwork from HOME and GOSUB 110 to draw the panel. A collection takes GOTO 38 and a native SD entry GOTO 27.

**13–18** — Find a mounted file with GOSUB 200. Identify its type and encoding, then GOSUB 300 for its allocation. Display the exact file size and the granule cost separately. For a binary machine-language file, GOSUB 320 to read its addresses. Print the FAT chain in allocation order.

**20–26** — Type captions and size formatting. GOSUB 25 takes the number in `V` and returns the formatted string in `V$`.

**27–36** — Use the native presenter's selection flags and compare the raw name with the Browser's selection before trusting the SD record. Assemble the unsigned image size and recover the current SD path. An unavailable or mismatched record shows a message at 60.

**38–59** — Show a collection's name, entry and saved image path. Validate the index and compare the referenced entry. Depending on the saved state, read the source collection or the retained path in RAM. The module does not mount a linked image just to show its path.

**60–87** — Show the available details or error and wait for a dismiss action. Restore the old pointer background before drawing it at a new position. Enter, BREAK, Ctrl+C or a right click returns to the Browser.

**110–111** — Draw the shared Help-style frame and logo. RETURN.

**200–212** — Search the live DECB directory on `DR` for the padded key `KY$`. Skip deleted entries, stop at the directory end marker and return `OK=1` with the type, encoding, first granule and last-sector byte count on a match.

**300–310** — Walk the FAT from the first granule. Check for repeated or invalid links and validate the terminal sector and byte counts. Return the exact size in `SZ` and the ordered chain in `G$`. Failure leaves `OK=0`.

**320–327** — Walk the BIN record headers by absolute file offset. Keep the smallest load address and the greatest inclusive end. Use the stored record length to skip the payload. Require at least one load block and a zero-length terminating record exactly at EOF. A malformed record takes GOTO 350.

**340–374** — Format Start, End and Exec as four hex digits at row 14, or print “BIN addresses unavailable.” The byte helper at 370 converts the offset to the relevant granule, sector and half-sector string. Read another sector only when necessary. This also handles headers that cross a sector or granule boundary. The Exec address is separate from the range of loaded data.

**900–902** — Restore the pointer background, publish the short return tag 82 and reload FOG from HOME in the appropriate directory or collection state.

**999–1010** — A fatal error restores BASIC. A failed metadata read shows an error line. A collection path error closes its file and falls back to displaying the other information.

##### FHEDIT

FHEDIT edits FOG.HLP on HOME. Keep the loaded page in `A$()` and its original rows in `O$()`. That makes Cancel and a save of only changed rows possible with the same working arrays.

**3–10** — Recover HOME, controller and caller. If the Loader environment is missing, load the Loader. Select the FOG, SETUP or THEME Help context and set the return module. THEME returns to SETUP. Retain the screen while re-entering graphics mode.

**100–140** — Initialize the editor and poll the keyboard, pointer and buttons. Draw the cursor over a saved patch and handle a button only at its intended interaction level. Keyboard actions can save, quit, move through the document or edit the selected line. The pointer helpers at 118 and 119 use HBUFF1.

**150–199** — Move between contexts and pages only after GOSUB 720 resolves pending edits. Use a tagged position hint when arriving with one, then consume it. Rebuild the page when its context or page changes.

**200–266** — Draw the editor controls and look up the context's first Help record. Load ten rows into the working and original arrays and find the terminal row and last page. An absent topic gets an empty display instead of an editable body. The topic terminator is stored on disk and not printed.

**300–355** — Navigate to the editor's Help. Create or remove a topic, or insert or delete a page, after checking state and confirming destructive changes. Use the structural writers at 8500, 8600 and 8620.

**400–480** — Blink the editing cursor, select a row, constrain the character position and redraw the affected line. The swap helper at 450 rejects a swap that would overfill the terminator row. Read the pointer and editor artwork from FOG.DAT.

**500–593** — Interpret navigation and editing commands against the current row. Move, delete, clear, swap or transfer text according to the key and modifier. Limit ordinary rows to 34 characters and the terminator row to 33. Mark the page dirty when text changes.

**600–642** — Save changed rows only. GOSUB 620 opens the file for the current writable topic and GOSUB 640 compares each working row to its original. Restore the terminator when writing the terminal row. Update the saved copy after its PUT succeeds.

**710–729** — Read display preferences and ask Save, Discard or Cancel when a pending edit would be left. Return the result in `OK`. Save must clear the dirty flag before the requested navigation can continue.

**800–807** — Cancel the current edit and restore its original rows. With no active edit or pending changes, the same action takes GOTO 900 to return.

**900–999** — Resolve pending changes and restore the border and normal BASIC state. A normal return reloads FOG or SETUP, according to the recorded caller. The explicit quit leaves the editor for BASIC.

**1000–1020** — Restore BREAK and preserve the raw diagnostic. Distinguish a page-structure error from a save error and a fatal fault. Individual row PUTs and a later failing PUT are possible, so a recoverable report does not establish that the file is byte-for-byte unchanged.

**8500–8585** — For insertion or deletion, check the topic pointer, terminator, page count and available granules. Build a replacement at the end of the file. Close, reopen and verify the new extent before repointing the topic. A deleted final topic is redirected to the reserved pointer. Old extents can remain on disk.

**8600–8695** — Create a topic by appending and checking a complete initial page before changing the pointer. Removal checks the table and topic bounds before redirecting the entry to the reserved record.

**8700–8752** — Write or normalize a ten-record page. Keep the terminator on the final row of the last page and leave space for the quoted text and carriage return.

**Help Editor requirements and limits.** The user-facing explanation is in section II.5. In the source, FOG 300 and 309 compute `1-HD`, while SETUP 300 and THEME 300 use `1-DR` for their HOME route. The code selects that drive and loads FHEDIT directly; it never invokes Utl or mounts CFUTILS itself. THEME still contains the Ctrl+Help entry. FHEDIT 7–10 chooses the caller's topic and returns to FOG for a FOG caller, or to SETUP for a SETUP or THEME caller (900–902). Ordinary F1 Help reads the HOME file and has no Utilities requirement. Help editing from a physical-floppy HOME is a release limitation. The record layout of `FOG.HLP` is in section IV.1.

HELP's main body is 34 character cells wide from x=3, with the page counter at (34,9). The packaged topic can supply a header word and a first body line. FOG delegates to HELP and retains a return packet. SETUP and THEME have inline readers and use the same disk format.

FHEDIT works on that actual random file. Its `A$` rows and `O$` originals, `PG` page, `AL,AP` active row/position, `SV` dirty flag and `FW` write state have local meanings. A terminator row allows 33 printable characters, one less than an ordinary row.

Repointing a topic can leave an older extent unreachable. A series of successful row PUTs followed by a later failed PUT is possible. Work on a suitable writable Help disk and preserve a backup before structural edits.


#### INFO's BIN walker

For a binary file on a mounted DECB disk, INFO reads each five-byte record header by absolute file offset through the FAT chain, skips payloads, counts only genuine load blocks, requires a zero-length terminator at the end of the file, and reports the lowest load address, the highest loaded byte and the Exec address (which may lie outside the loaded blocks). It never loads payloads at their target addresses and never runs the file. Malformed input reports "BIN addresses unavailable". The CFSDX (`$6000/$7FFF/$6C00`) and SDCGUI (`$6000/$7DFF/$6E00`) results are **LOADM staging** bounds, not the installed banked locations: the Loader stages these files and installs their services into separate physical MMU banks. Keep installed space, CPU staging addresses and mounted-cache physical addresses distinct.

---

### III.11 CoCo DOG: Disk Information and Backup

Disk Information uses the screen, font and palette established by FOG. The pie click switches to DISKOPS only after showing the pressed rim. DISKOPS draws the white Help-style frame before reading the disk, so there is an immediate indication of work during slow media access.

Appendix E is the detailed technical reference for the pie click, the protected Backup path and the native track transfer. This section follows the DISKOPS source by line number.

**3–9** — Establish the BASIC workspace, check the retained environment and consume integrated tag 68. Recover the operation selector and GL. For Disk Information (operation zero), GOSUB 88 paints the frame early. Otherwise continue to resource initialization.

**10–38** — Manage ordinary popup artwork and the independent pointer capture. Use GOSUB 19 to put the prepared dialog, then restore the normal HBUFF block at 16. Keep a popup's saved area until it is dismissed.

**88–108** — Draw the integrated heading and check configuration and artwork. With a valid FOG packet, retain the live environment and dispatch the operation at 97. Direct BASIC entry has its own initialization and desktop. The integrated path does not draw that desktop.

**110–290** — Direct-entry desktop and controls. Show the selected drive and its route, position the pointer, poll controls and redraw the affected highlights. Shared input helpers clamp the pointer, recognize cancellation and wait for button release.

**300–363** — Probe the selected disk. On an integrated call use the saved OS-9 recognition flag. For DECB count free granules and read the label, using a fallback when the name is unavailable. For OS-9 report its volume name without inventing a DECB allocation count.

**380–405** — Display information and choose Backup, Format or Close. In the integrated view the status area keeps the Browser's marked count when present. For DECB, report the expected geometry and the used and free counts. For unknown geometry or allocation show that the information is unavailable.

**408, 430** — GOTO 408 at the head of the shared Format entry. The notice directs the user to Backup with BLANK.DSK instead. No confirmation or disk write is reached. Lines 431–449 retain the old Format path behind this branch.

**410–421** — Ask for an already sector-formatted destination. Default to cancel. Validate live drive routes and protect HOME and the launch disk as destinations. A same-drive backup is available on an eligible physical floppy route. Two logical drives on the same physical side are rejected as a two-drive pair. Check supported geometry for a mounted SD image and prove sufficient extended RAM before proceeding.

**422–429** — Use one native call per track. Read the complete source into extended memory first, then write the destination. Switch the hardware border at phase boundaries, and update the track caption periodically. A single-drive backup prompts at 440 before the write. Cancel at the prompt avoids the write and requires the listing to be refreshed on return.

**440–442** — Restore the normal border before the swap prompt. Ask for the destination floppy or equivalent image and default to Cancel.

**450–464** — Reject unavailable or protected write targets. Compare physical unit and side when the same route could appear under two logical numbers. SD HOME protection is by logical route. It does not compare the underlying mounted filenames in two different slots.

**465–476** — Offer optional Verify with Yes selected. Read the destination sequentially and compare with the retained source bytes. Distinguish a failed read from a mismatch and report the track and sector. Restore the normal border on completion, cancel or error.

**480–499** — Acknowledge messages, restore the popup or return to FOG. For an integrated return, stop the motor, reselect and repair HOME, restore GL and publish tag 75. A write attempt or single-drive swap sets the refresh flag and invalidates stale marks. Ordinary close preserves the retained view.

**550–553** — Probe for usable extended memory, save and restore the probed bytes, and install the native sector loop from DATA. Its CPU entry and mailbox are in the programming reference.

**580–587** — The integrated SD geometry check uses the native image size and permits the supported 161,280-byte image. Unknown or unsupported geometry is rejected before writing. The legacy post-format check belongs to the dormant Format path.

**609–705** — Locate HOME resources in direct entry and validate CFG before accessing its palette and drive configuration. Integrated entry uses FOG's retained drive state and draws from the shared artwork. GOSUB 700 gets the pointer.

**711–717** — Draw the white Help-style frame directly, with its margin and shadow. No startup capture of this full frame is required.

**720–746** — Choose the Disk Information action with keyboard or button release. The loop redraws pointer patches and changed button highlights rather than redrawing the full window. Depress the chosen button before returning the action in `S`.

**750–794** — Ordinary popup choices and direct-entry drive configuration. The prompt returns `S=0` on cancel. Route setup uses the saved configuration and avoids applying a new set of assignments on integrated entry.

**950–1029** — Report unavailable resources and disk errors, restore display and drive state as applicable, and return to the appropriate environment. Preserve diagnostic details and return to the normal border after a disk activity phase.

**1200–1213** — Native track-transfer implementation, installed into a temporary CPU workspace at 552. With the source stored separately, the Verify pass can compare new reads byte by byte without overwriting the original.

## Part IV. Disk files and record formats

### IV.1 File structures

#### Disk BASIC random records

`FIELD` associates a BASIC string with a file channel's record buffer. `GET` fills the buffer and `PUT` writes it. If you need the string after closing the file, copy its contents while the channel is open. Color FOG sometimes uses `U$=U$` for that purpose. Rebind after a close, module load, or any routine that repurposes the channel. File offsets below start at zero. Disk BASIC's record numbering starts at one.

| File | Shape and use |
|---|---|
| `FDRV.SWP` | One 16-byte routing record. +0 configured mode mask DM, +1 current SDC mode bits CM, +2 known mask KM, +3 HOME, +4 version 1, +5–15 reserved. Loader 28–29 and SETUP 584–586 write it. |
| `FSET.SWP` | Header plus up to 24 records of 16 bytes. Header +0 count, +1 source drive, +2 source mode, +3 destination drive, +4 destination mode, +5 operation, +6 status, +7 group-view flag, remainder reserved. Entry +0–11 name, +12 length, +13 original color, +14 source logical drive, +15 encoding/reference. Mode 0 physical, 1 SDC, 2 unknown. Active extent is at most 400 bytes. The packaged file is 320 bytes. Clear resets count, so obsolete bytes can remain past the last live record. |
| `FOG.SWP` | Dense 16-byte records, no FSET header. +0–11 name, +12 length, +13 color, +14 logical drive, +15 attribute/reference. GROUP prepares or truncates this collection listing. At most 72 records or 1,152 bytes. The similarly shaped mounted-cache record has file type at +14 and ASCII/binary attribute at +15. |
| User `.FOG` | A legacy entry uses 12 name bytes followed by three bytes of drive text in a four-byte tail. An SD entry has `SD` at +12–13, path length at +14, marker 129 at +15, then as many 16-byte raw path records as needed. The validated length is 6–253. Padding of the last raw record is ignored. The count is file entries, not path continuation records. Up to 72 entries. |
| `FPATH.SWP` | Retained hidden-name filter, without a live producer. The packed path cache is in physical RAM. |

#### FOG.CFG

The generated configuration is 832 bytes (its SHA-256 is recorded in Appendix G). It puts five 64-byte records first, twelve 32-byte theme records next (covering 64-byte slots 6–11), then 64-byte records 12 and 13. Older files can stop before the final records. Use the record length of the area you want. For example, theme slot 2 is GET #,12 when the file is opened with 32-byte records; the same GET with 64-byte records reaches the font provenance. Active records begin with `C,F,1,identity`. The release HOME ships **without** this file: the first launch creates an empty file, SETUP generates the full configuration before the user can act, and the Loader returns warm (section II.2).

The generated defaults select RGB, Magic (active index 0), zero physical floppy drives, and SD buttons 0 and 1 (mode mask for the two SD slots). SETUP 530 and 535 set the physical drive count `ND` to zero and blank every label except the SD buttons 0 and 1, so the generated file carries no second-side or logical-0 floppy label. The browser applies the ordinary mapping rules at entry. The user slots carry stored presets or a user name; a fallback DATA table in the modules sets the fallback when a record cannot be used. Factory slots 1–4 stay protected from editing. Record 12 carries `IBM.FNT` and record 13 carries `/FOG/`. (SETUP 486–565.)

| Record | Byte fields |
|---|---|
| 64-byte 1 | +4 monitor (0 composite, 1 RGB), +5 active theme 0–11, +6–10 TC/SC/MC/PC/BC, +11 drive-mode mask DM. Later bytes are reserved by the current writer. |
| 64-byte 2 | +4–19 configured palette register values, 0–63. |
| 64-byte 3 | +4 physical floppy drive count ND, +5–7 DD(0..2), +8–37 ten three-character B$ labels. |
| 64-byte 4 | +4 key string length, +5 onward key string. SETUP validates length at most 32. Order matches the module's dispatch table. |
| 64-byte 5 | +4–5 sound lengths, +6–34 reject P0$, +35–63 accept P1$. |
| 32-byte N+10 | Theme slot N=1..12, identity 16+N. Starts at 320+32*(N-1). +4–14 six shades and five roles, +15–22 optional eight-byte name, remainder padding. The byte-by-byte layout is under "Theme records and default themes" below. |
| 64-byte 12 (optional on older disks) | Offset 704. +4 provenance-name length, +5–16 filename and padding. Default-font save writes it. Its absence still permits `FOG.FNT` as the startup font. |
| 64-byte 13 (optional on older disks) | Offset 768. +4 length, +5 onward absolute SD Home Path. 1–31 stored characters including terminating slash. SETUP supplies `/FOG/` when absent or invalid and adds a reserved record 12 if that is needed to reach 13. An existing font record is preserved. The edited directory may have up to 30 characters excluding the single trailing slash. Root is stored as `/`. |

#### Theme records and default themes

There are twelve 32-byte theme units, slots 1–12, in 32-byte records 11–22 (file offsets 320–703), two per 64-byte record (records 6–11).

| Byte offsets in a unit | Meaning |
|---|---|
| 0–3 | `C F 1 16+slot` (the last two fields binary) |
| 4–6 | RGB highlight, desktop, lowlight |
| 7–9 | Composite highlight, desktop, lowlight |
| 10–14 | Shared role indices `TC, SC, MC, PC, BC`, in that order |
| 15–22 | Eight-character space-padded user name for slots 5–12; blank in factory slots 1–4 |
| 23–31 | Space padding |

The monitor choice selects which triplet THEME previews (registers 10–12, using `3*(1-MM)`, RGB `MM=1`) and which it edits (664–666). It does not select a different slot or a different set of role indices. 64-byte record 1 holds the active monitor, theme index and roles; record 2 the active palette; records 12 and 13 the font metadata and Home Path.

Built-in data in SETUP and THEME 495–497 provides default theme definitions when configuration data is missing or invalid. The values are included here for reference when rebuilding the configuration or interpreting raw records. An empty numeric DATA field gives zero. Column order is RGB highlight/desktop/lowlight, composite highlight/desktop/lowlight, then TC, SC, MC, PC, BC. On-screen role labels can show S and M in the opposite order from storage. Each unit starts `CF,1,16+slot` followed by eleven byte values; the eight user slots append a name of up to eight characters, space padded, and the protected slots have blank name fields (SETUP and THEME supply their built-in names).

| Slot | Name | Editability | RGB H/D/L | Composite H/D/L | T/S/M/P/B |
|---:|---|---|---|---|---|
| 1 | Magic | Protected, default | 63,41,6 | 63,41,6 | 0,14,15,4,13 |
| 2 | Blue Sky | Protected | 59,25,10 | 60,29,12 | 6,13,6,5,9 |
| 3 | Lime | Protected | 26,16,2 | 49,17,2 | 9,9,15,6,9 |
| 4 | Victory | Protected | 62,53,33 | 48,52,38 | 0,9,2,3,9 |
| 5 | Rose | Editable | 63,60,38 | 48,56,39 | 2,2,15,7,13 |
| 6 | BlBonnet | Editable | 59,57,5 | 60,29,13 | 9,13,6,6,9 |
| 7 | Banana | Editable | 63,62,48 | 48,52,36 | 8,8,4,4,9 |
| 8 | Plum | Editable | 59,61,5 | 59,25,9 | 13,7,15,7,9 |
| 9 | Aqua | Editable | 57,24,3 | 48,46,1 | 15,9,15,9,9 |
| 10 | Blues | Editable | 59,29,10 | 60,29,12 | 15,14,6,4,9 |
| 11 | Limey | Editable | 58,17,2 | 48,49,31 | 15,9,15,5,9 |
| 12 | Grey | Editable | 63,56,7 | 63,32,16 | 0,9,0,1,9 |

SETUP 490 fills the eight-entry, 88-byte table at physical 432628–432715 and stages `User 1` through `User 4` fallbacks; 518–520 read slots 9–12 directly from DATA before publishing their 32-byte units. The six preview shade bytes at 432716–432721 are separate from this table.

#### Drawing, Help and errors on disk

- `FOG.DAT` has 17 quoted drawing entries, indexed 0–16. Pointer 0, SDC 1, USB/Gotek 2, 3.5-inch 3, empty drive 4, 5.25-inch 5, toolbar frame 6, SETUP 7, Help 8, Exit 9, reserved empty entry 10 (formerly cassette), scroll control 11, half circle 12, artwork slot 13, marking artwork 14, and logo 15–16. FOG locally replaces D$(13) at 931 with the three-character metadata labels for type and representation. The resource's 17 indices are preserved: the empty `D$(10)` field is kept so that the other indices do not change. `FOGDAT.BAS` keeps the original icon text as a comment on line 110, and its drawing preview skips the empty field.
- `ERRCODE.DAT` contains 51 quoted records of 22 bytes, 1,122 bytes total. Error 28 reads record 29 and displays **Disk Full**. Keep the numeric error and source line even when a title is available.
- `FOG.HLP` contains 176 records of 37 bytes, 6,512 bytes total (its SHA-256 is recorded in Appendix G). Record 1 is the quoted signature `FOGHLP1`. Records 2–65 are the table of 64 context entries (table record = context + 2). 66 is the no-topic sentinel. Each allocated page uses ten records, and character 31 terminates a topic. A table entry is a decimal number in a text record. Quotes, CR and padding are part of the file layout. Reachability follows the table and terminator, independently of file length. HELP 10–30 derives a topic's page count from the terminating byte within the bounded topic. FOG is records 67–106 (4 pages), SETUP 107–126 (2), THEME 127–156 (3) and FHEDIT 157–176 (2). Record 70 is FOG page 1 line 4, "0-9: Select a drive or button".

| Help context | Table record | Live range | Consumer |
|---|---:|---|---|
| 10 | 12 | 67–106 | FOG/HELP |
| 11 | 13 | 107–126 | SETUP |
| 21 | 23 | 127–156 | THEME |
| 22 | 24 | 157–176 | FHEDIT |

#### When HOME must be writable

| Writer | What can be written |
|---|---|
| Loader 28–29 | FDRV.SWP at cold startup |
| FOG 86–89, 94 and FOGOPS 112, 801 | FSET.SWP on mark, Clear, setup and result |
| GROUP 31–40, 62–72 | FOG.SWP on opening a collection, then a user collection on explicit create, append or replace |
| SETUP 486, 550–586 | FOG.CFG creation or Save, plus FDRV.SWP |
| THEME 625–628 | The selected theme record when explicitly saved |
| FOGOPS 606–609 | Font staging names, FOG.FNT and optional provenance |
| FHEDIT 620 onward | Explicit Help saves and structural edits |

An ordinary unmarked selection movement does not write HOME. A committed drive change can clear the FSET header even when it has no live marks. Opening a collection can need a writable HOME even if you never edit that collection. A free directory slot may matter as much as free granules when a needed file does not exist. `HOME-WRITES` follows the individual paths. A write-protect failure on real media can arrive at a different DOS operation from an emulator failure.

---

## Part V. Memory, strings and machine language

### V.1 What survives LOAD

#### CASBUF is a small shared bulletin board

| CPU address | Meaning |
|---|---|
| $01DA–$01DC | ASCII `FOG` signature |
| $01DD, GL | Low six bits module state, bit 6 monitor, bit 7 input side |
| $01DE, GL+1 | HOME in low two bits. SETUP includes the active theme and dirty state during the THEME handoff. |
| $01DF, GL+2 | Phase-specific selector, return/adoption flags, or cold/warm selection |
| $01E0–$02D0 | Loader's installed support routines and shared bridge. `$02D0` ends this allocation only. The cassette data buffer itself extends to `$02D9`. |

On entry to THEME, SETUP packs `GL+1=HD+4*P+64*dirty` and `GL+2=16*(SN-1)+TN-1`, and sets module state 10. THEME extracts the flags, puts the plain HOME byte back and uses the pending color and screen state.

Returning to SETUP uses module state 2. In the return byte, bits 0–3 carry the active theme, bit 5 indicates explicit adoption of the selected theme, bit 6 is the existing/resulting configuration-dirty flag, and bit 7 requests the chart rebuild. 255 selects fresh SETUP. Bit 5 is needed even when the active slot number is unchanged: saving new data into that slot, then pressing Enter (adopt), should adopt the new contents.

Apply keeps the preview applied while THEME stays open; Close returns to SETUP keeping the last Apply and discarding an unapplied preview; departure through Ctrl+Help keeps the entry settings.

Six retained live shade bytes let SETUP restore the displayed palette after the chart. A regular adoption saves the live choice in RAM, and full SETUP Save persists it.

#### Q is more than one packet

Physical `Q=432575 ($699BF)` appears at CPU `$D9BF` while bank `$34` is in the `$C000` window. A routine that loads `Q` with this address is working with the packet. The same BASIC name is often just a slot number or loop counter elsewhere. Tags belong to specific routes, and a producer publishes the tag after its data is ready.

| FOG packet offset | Meaning |
|---|---|
| +0 | Tag |
| +1–4 | DR, low F, low OF, MC |
| +5–16 | 12-byte selected name for INFO/font, or the Help/job extension below |
| +17–21 | BC, low FC, DF, DN, and route-specific flag or operation (+21) |
| +5/+6/+7 on long path | High bytes of F/OF/FC |
| +8–11 on long path | Refresh action, FF, OS-9 flag, saved FS |
| +12–16 on long path | Padding |
| Q−79 through Q−50 | Saved 30-byte drive labels in long return contexts |
| Q−2*FS through Q−1 | Packed marked ordinals, live count gates the bytes. This area is reused by the distinct SETUP warm packet. |

FOG 304–306 packs the long context, 1153–1154 writes the common packet, and 1160–1169 consumes the compact or long return. Native SD ordinals use their own presentation state. The short BASIC layout cannot represent every native ordinal.

| Tag | Producer and consumer |
|---|---|
| 70 | FOG font request, FOGOPS 600–619 |
| 71 | Retained SETUP font request layout, FOGOPS |
| 73 | FOG INFO request, INFO 5–12 |
| 74 | FOG HELP request, HELP 5–12 |
| 68 | FOG to DISKOPS. Long context; +21 is the operation (0 INFO, 1 Backup; 2 Format is a recognized live refusal request: DISKOPS 97 → 430 → 408 shows the notice and cannot start a write. The actual formatting code is dormant historical code, see Appendix I). The pie producer writes 0. |
| 75 | HELP, FOGOPS or DISKOPS long return, including redraw/refresh choice, mark and label restore |
| 79 | FOG file-operation request, FOGOPS |
| 82 | INFO/covered operation compact return, FOG 1160–1162 |
| 84 | SETUP warm packet, version 4, consumed by SETUP and THEME |
| 0 | No pending packet |

| SETUP warm offset | Meaning |
|---|---|
| Q−32 through Q−1 | Home Path length followed by bytes. This is the SETUP warm copy. It is distinct from the Loader's published path at physical $1F40. |
| +0, +1 | Tag 84, version 4 |
| +2–5 | ND, DD(0..2) |
| +6–29 | Eight labels B$(2..9), three characters each |
| +30–42 | Thirteen reserved space bytes |
| +43, +44 | Source SN and destination TN |
| +45–49 | TC, SC, MC, PC, BC |
| +50–52 | Optional Help record low/high and qualifying hint tag 70 |
| +53–140 | Eight sets of eleven default theme values |
| +141–146 | Live RGB/composite shade triplets |
| +147–187 | Retained reservation |

SETUP 630–634 writes this packet and 640–646 checks it and restores the pending fields. THEME also validates the tag, version, state, indices and color roles. The retained FOGOPS font consumer at 600 uses a different overlay past +53. It cannot treat the warm packet and the font request as interchangeable.

#### Media context outside Q

| Physical address | Contents |
|---|---|
| $1C80, $1D80 | NUL-terminated tracked SD mount paths, 256 bytes per slot |
| $1E80 | Collection count 0–72, or 128+count for packed cache. 255 requests mounted-origin restoration. |
| $1E81–$1E84 | Origin DN, drive, mode and displacement flag |
| 7817–7846 | Saved origin button labels |
| $1F40–$1F5F | Installation Home Path. Length first, then up to 31 characters including trailing slash. Zero length means unavailable. |
| $4000–$402F | 24 two-byte mark ordinals, into the area from `$4030-2*index`, low byte first |
| $8000–$808F | 72-entry collection index, big-endian record/reference words |
| 32912 ($8090) | Saved origin path length and following bytes |
| 33166–33180 | Origin drive, name length, name bytes, saved mode |
| 33181–51199 | Packed collection path cache with a length byte per path |

#### Native gateway mailbox

| CPU address | Use |
|---|---|
| $7FE0–$7FE3 | Status, legacy parsed record count, legacy root flag and path length |
| $7FE4–$7FE7 | Drive or returned mount slot, page, legacy done flag, operation |
| $7FE8–$7FEB | Legacy parameter and result fields. Some host operations reuse them as a 32-bit field. $7FE8 is M for OP16. |
| $7FEC–$7FEF | Chunk/action, raw controller status, gateway recursion guard, return flags |
| $7FF0–$7FF3 | SR version bytes and readiness. BOOT=7, complete INSTALL=15. |
| $7FF4–$7FF7 | Legacy sum and bank-header position $27F0 |
| $7FF8–$7FFF | Host sum, host start $2B00, immutable end $3400, adapter $3B80 |

CPU `$02C0–$02CF` is a temporary 16-byte bridge. Read the results of the operation you called before using the bridge or mailbox again. An OP16 inner call can repurpose parts of the mailbox. The adapter restores the outer operation number. section V.4 describes what each operation expects in those bytes.

### V.2 The memory map at the workbench

#### Which address are you looking at?

The 6809 can see 64K at a time. The CoCo 3 splits that view into eight windows of 8 KiB. The GIME's memory management unit, or MMU, decides which physical bank appears in each window. On the 512K machine a physical address identifies one of 64 banks and an offset within it. For a physical address `p`, the bank is `INT(p/8192)` and the offset is `p AND 8191`. Bank numbers here are hexadecimal. A familiar CPU address may point at a different physical byte as soon as a routine changes a bank.

```text
normal BASIC map    CPU     0000  2000  4000  6000  8000  A000  C000  E000
                    bank      38    39    3A    3B    3C    3D    3E    3F
gateway changes     bank            00
presenter changes   bank                  01
HBUFF operation     bank                                    uses 34, 37 or 2B–2D
```

As an example, bank 0 at CPU `$2000` means CPU `$3C80` reaches physical `$1C80`. When bank 1 is at CPU `$4000`, CPU `$5290` reaches physical `$3290`, the raw record INFO uses. The gateway and presenter save the caller's mapping and restore it before returning. They use signatures to check that the bank switch actually took effect. Do not infer the active task solely from reading `$FF91`. The GIME selectors are at `$FFA0–$FFAF`.

| Physical banks | Principal owner |
|---|---|
| $00 | Legacy sector/query services, host transport and windows, adapter, tracked mount paths and Home Path |
| $01 | Presenter, its working state, sorter and raw sort cache |
| $02, small low area | Mark ordinals below physical $4030 |
| $04–$06, part | Collection origin/index/path storage, $8000–$C7FF |
| $08–$1B, through $375FF | DISKOPS full-disk staging while its engine is active |
| $2B–$2D | **Unallocated in the final image** (physical `$56000–$5BFFF`, 24,576 bytes). The eagerly generated Disk INFO artwork cache that formerly used these banks is gone; Disk INFO draws its HELP-style frame directly. This is unrelated to the CPU address `$2B00` used for the native host in bank 0. |
| $30–$33 | 32 KiB high-resolution screen storage. 320×192×4 bits uses 30,720 visible bytes. |
| $34 | Normal HBUFF, Q packet tail and mounted listing cache |
| $35, $36 | SECB graphics work/stack and hires text/character-pointer areas |
| $37 | Loader's alternate HBUFF popup artwork |
| $38–$3B | Current low system/DOS, BASIC and the gateway |
| $3C–$3F | ROM shadows and live DOS, graphics hooks and font |

Use `MEMORY512` and the active sources before claiming other banks. There is no session-wide free bank allocator. The boot probes temporarily borrow known words and restore them. In stock SECB the `LPEEK` entry is `$E573`, `LPOKE` is `$E545`, and address conversion uses `$E58E` and `$BCC8`. The ROM uses its MMU shadow for `SELBLOK0 $E0A1` and `SETMMU $E097`. An unsynchronized live mapping can be lost at the next long access. The cost of saving and updating the selectors on each long access explains why native block transfers are valuable. A local instruction count gives roughly 700 cycles for mapping work per byte at stock ROM settings, before interpreting the BASIC expression. That is an estimate, not a timed copy.

#### Graphics reservation

| Page and program | Buffer and payload range | Bytes |
|---|---|---:|
| FOG normal | 1 $C005–$C018 | 20 |
| FOG normal | 3 $C01E–$CF27 | 3,850 |
| FOG normal | 4 $CF2D–$DA7A | 2,894 |
| FOG normal | 5 $DA80–$DEFF | 1,152 |
| SETUP/THEME normal | 1 $C005–$C034 | 48 |
| SETUP/THEME normal | 2 $C03A–$CAAA | 2,673 |
| SETUP/THEME normal | 3 $CAB0–$D9B9 | 3,850 |
| SETUP/THEME normal | 4 $D9BF–$DA7A | 188 |
| SETUP/THEME normal | 5 $DA80–$DEFF | 1,152 |
| Loader alternate | 3 $C005–$CA75 | 2,673 |
| Loader alternate | 2 $CA7B–$D9B5 | 3,899 |
| Loader alternate | 4 $D9BB–$DA7A | 192 |
| Loader alternate | 5 $DA80–$DEFF | 1,152 |

FOG 16/19 select 116 (`$74`, bank `$34`) or 119 (`$77`, bank `$37`), then share the three POKEs at 18 into `$E0D4/$E3A3/$E50B`. These are ROM operands selecting the HBUFF page. Each page has its own list, so buffer 2 can refer to a different capture on each page. Keep selector 116 (bank `$34`) and 119 (bank `$37`) in the current reference. How these buffers are used is mapped in section III.7. `HBUFF0` resets only the current list. The usual popup saves its underlying screen to #3 on the normal page, switches to the alternate page to put the prebuilt panel, prints the message and switches back so the original #3 can restore what was covered. Ordinary `PEEK($D9BF)` in BASIC does not access Q.

The five-byte allocation header stores the link to the next buffer, a one-byte buffer number and a two-byte size. The stock SECB ROM uses zero for the last allocation link, `$FFFF` for an empty list, and DD for a duplicate number. Stock SECB allows up to 255 buffer numbers and reports DD if the same number is allocated twice on the mapped page. With allocation headers included, the complete list can use 7,936 bytes through `$DEFF`. `$DF00–$DFFF` is reserved.

Stock `HGET` and `HPUT` round x coordinates to whole screen bytes using masks `$FE` in HSCREEN 2, `$FC` in 1 and 4, and `$F8` in 3. When checking a capture, round both x coordinates before dividing the span by pixels per byte and add one for the last byte. The picture stores palette indices, so the colors take their meaning from the palette at restoration time.

#### Native work areas

The CPU addresses here assume the mapped bank shown. The code owner retains its whole reservation, including any padding.

| Bank | CPU range | Physical range | Owner |
|---|---|---|---|
| $3B | $7F00–$7FDF | $77F00–$77FDF | GATE16, 223 of 224 bytes |
| $3B | $7FE0–$7FFF | $77FE0–$77FFF | Gateway mailbox and identity |
| $00 | $2000–$27EF | $0000–$07EF | 2,032-byte legacy sum span. Eject at $2630–$26FF, 189 of 208. |
| $00 | $27F0–$27FF | $07F0–$07FF | SDC1 header |
| $00 | $2800–$28FF | $0800–$08FF | IOBUF/CMDBUF/PATHBUF shared |
| $00 | $2900–$29FF | $0900–$09FF | Reverse path work |
| $00 | $2A00–$2A8F | $0A00–$0A8F | Eight parsed records, image-query name and work bytes |
| $00 | $2B00–$334F | $0B00–$134F | Host core, 2,047 of 2,128 |
| $00 | $3350–$337F | $1350–$137F | Host router, 47 of 48 |
| $00 | $3380–$33FF | $1380–$13FF | Mount region, 123 of 128 |
| $00 | $3400–$37FF | $1400–$17FF | Retained path, work path, raw page, staged command (four 256-byte areas) |
| $00 | $3800–$3AFF | $1800–$1AFF | Two 24×16 windows, starts $3800 and $3980 |
| $00 | $3B00–$3B7F | $1B00–$1B7F | Host state, descriptors, counts and sort metadata |
| $00 | $3B80–$3C7F | $1B80–$1C7F | HGA1 adapter, 242 of 256 |
| $00 | $3C80–$3E7F | $1C80–$1E7F | Tracked mount paths |
| $00 | $3F40–$3F5F | $1F40–$1F5F | Loader's Home Path |
| $01 | $4000–$51FF | $2000–$31FF | HGP1 presenter, 4,550 of 4,608 |
| $01 | $5200–$52FF | $3200–$32FF | Presenter state and temporary BASIC bindings |
| $01 | $5300–$56FF | $3300–$36FF | Sorter/media parser, 1,022 of 1,024 |
| $01 | $5700–$5FFF | $3700–$3FFF | 144 raw 16-byte sort records |

In the presenter, `$5200–$5203` contain FLAGS, ERR, RAWERR and SAVEDCMD. SEL/WANT/SHOWN start at `$5204/$5208/$520C`. DSTART/DGEN/IGEN start at `$5210/$5214/$5218`, and TOTAL/ISTART at `$521C/$5220`. ICOUNT/IFLAGS are `$5224/$5225`. The pointer list at `$5240` is invalidated on each call. The selected raw record is at `$5290`, NAMEBUF at `$52B8` with length at `$52C4`, and per-cell FADST/ATTR at `$52D0/$52D2`. The optional `$52F0` stack sample is diagnostic instrumentation.

Bank 0 host descriptors at `$3B18/$3B1E` have a 32-bit start, count and validity byte. PUB/BUILD/STATE at `$3B24–$3B26` keep the current and work windows separate. TOTAL/POS/TARGET/GEN start at `$3B28/$3B2C/$3B30/$3B34`. State at `$3B40–$3B74` includes CV/USED, ORIGIN/MODE/FILTER, the anchor, swap records and heap work. Treat pointers into these banks as local to a call that actually maps the bank.

#### CPU addresses worth keeping on a card

| CPU location | Ownership |
|---|---|
| $0019/$001B/$001D/$001F | TXTTAB, VARTAB, ARYTAB, ARYEND |
| $0021/$0023 | String reservation floor and current allocation pointer |
| $0074 | Memory ceiling used by protected launch |
| $00E3/$00E4 | PLAY state read by gateway |
| $00EB/$095A | Prior I/O drive and Disk BASIC default drive |
| $014A–$0151 | DOS routing and virtual drive selectors |
| $0154/$0156 | GUI key matrix samples |
| $0191, $01C6 | BASIC/DOS error vector and SDC-DOS descriptor |
| $01DA–$02D0 | CASBUF, resident support, bridge |
| $0982 | FDC/NMI activity interlock |
| $0E00, $0F00–$0F3F | Optional PAL code and its color table |
| $1FC0–$1FCE | Protected launch packet, CPU address in the PCLEAR scratch area |
| $6000 onward | Cold staging and later ordinary BASIC memory |
| $7F00–$7FFF | Resident gateway and mailbox |
| $ADEB | BREAK patch |
| $D89D–$D8A0 | DOS drive lookup table |
| $E649, $E6C6, $F670–$F671 | Loader/graphics and no-clear transition patches |
| $E6E2/$E6E7 | Temporary HCLS limit operands, restored by FOG 45 |
| $EF4A/$EF4B | HPRINT redirect to $01F0, stock $B26A |
| $F00D/$F00E | HPRINT background operands $94B3, stock $A484 |
| $F09D onward | Active glyph payload |
| $FF40, $FF48–$FF4B, $FF7F | FDC/SDC latch, command/status/parameters and MPI selector |
| $FF9A, $FFB0–$FFBF | Border and palette |
| $FFD8/$FFD9 | Normal/fast clock strobes |

#### Clean-exit `?MEM` readings

Physical tests of an earlier candidate build read `?MEM` after a clean exit as 499 bytes with an SDC HOME and 492 bytes with a physical floppy HOME. These are two different configurations, not a memory-loss comparison, and they were not re-measured on the final build (Appendix G).

### V.3 BASIC strings and real memory costs

#### Program bytes, array bytes and working room

```text
TXTTAB    BASIC tokens                   VARTAB
          seven-byte scalar records      ARYTAB
          arrays and element descriptors  ARYEND
          shared free arena, 6809 stack grows down
FRETOP    reserved string contents and temporary allocations
MEMSIZ    last byte below $7F00
$7F00     gateway and mailbox
```

FOG normally uses `CLEAR3000,&H7F00`, leaving `MEMSIZ=$7EFF`. A scalar takes seven bytes when first created. An array has element storage and a descriptor. `DIM F$(24)` creates 25 string descriptors, including zero. `FA(24,2)` has 75 numeric elements. Dropping an assignment only saves a scalar at runtime if no other executed statement creates it. A shorter expression can save program bytes without saving a string allocation each time through the loop. Conversely, an expression that uses a few more token bytes can reduce the rate of heap allocation.

| Program | BASIC arena declaration or convention |
|---|---|
| Loader | 1,500-byte string reservation, $6000 cold LOADM boundary and normal $7F00 boundary |
| FOG / GROUP | 3,000, ceiling $7F00 |
| SETUP | 2,550, ceiling $7F00 |
| THEME | 2,200, inherited ceiling |
| FOGOPS | Inherited arena |
| INFO | 1,800, ceiling $7F00 |
| HELP | 1,000, ceiling $7F00 |
| FHEDIT | 3,200, inherited ceiling |
| UTIL | 1,800, ceiling $7F00 |
| DISKOPS | 2,200, ceiling $7F00 for standalone and integrated entry. |

Modules replace each other. Their token counts do not add up to the live program size. The exact sizes and test context are in the build note (Appendix G).

The general clearance at a native call is the current 6809 stack pointer `S` minus ARYEND. FRETOP minus ARYEND describes a larger envelope. The moving allocation pointer at `$0023` minus FRETOP is useful for observing the free part of the string reservation before collection. A clean-exit `?MEM` is a convenient end-of-test reading. It does not report the smallest native entry clearance or the most crowded string heap encountered before leaving the GUI.

#### A concrete example from the mounted file header

Line 126 prints the current name, the drive suffix and type/granule information. A short filename needs trailing spaces to clear the last letters of a previous longer name. The display uses a 14-character filename field. The code makes only the spaces that fit and joins those to the existing name.

```basic
F$(R)+LEFT$("            ",14-LEN(F$(R)))
("  "+STR$(DR))
```

The first expression avoids joining twelve spaces to the name and then taking a substring of the result. The fixed suffix is sufficient because logical drives are single digits and `STR$` places a leading space before a nonnegative number. Each source for the displayed filename is bounded: the native and mounted-cache records supply at most twelve name bytes, the collection FIELD has twelve, and FOG's own fixed placeholders fit the field. Error/empty presentation still reserves blank cells. Metadata fields retain the fixed spaces that erase the previous value.

`LEFT$`, `MID$`, `RIGHT$`, `STR$` and concatenation can leave temporary storage to be reclaimed by BASIC's garbage collector. Even painting a row with a string expression can move the allocation pointer. The existing same-workload measurement and frame comparison are described in the build note. The variable name identifies which descriptor BASIC is using. Native code must know whether it points into the movable heap, a program literal, a `FIELD` buffer or a native bridge. Rebind after a call that can change those locations. In particular, the native SD presenter expects the existing `H$` work string to be writable heap storage. Replacing its startup construction with a bare program string literal would violate that assumption.

#### Machine checks for stack and array clearance

GATE16 checks `S >= $4100` after saving its caller context. HGA1 and CacheEnter require `S >= $6100` and at least 256 bytes from ARYEND at their checked entry. Those values describe the mapping/stack contract. A planning allowance or the lowest measured value on one route is not a hardware limit. Extra menu or error nesting can consume some of the same arena. Free memory should be observed at the path where it matters.

### V.4 Machine-language calls

#### Before reading the assembly

The 6809's A and B are one-byte registers. Together they form the two-byte D, with A as the high byte. X, Y and U are often pointers in these routines. S is the actual processor stack, DP selects the fast direct-page address region, and CC holds flags including carry plus interrupt masks. Carry is often a small assembly routine's yes/no or success/failure return. A BASIC `EXEC` through the gateway does not read that carry. It reads the published status byte. A hexadecimal address can be code in one map and data in another, so confirm the bank before following a jump target.

```text
BASIC sets op, drive, parameters   -->  EXEC $7F06
    gateway saves registers and checks stack / DOS / mapping
    map bank 0 for legacy or FAT host
        OP16 enters HGA1 and temporarily maps bank 1
        presenter may ask host for another block or action
        adapter restores bank 1 and outer OP16 state
    restore caller map and register context
BASIC reads status, flags, bridge, and completed display variables
```

A continuation may do only part of a long directory operation. At each return, look at the status, the pending flag and the generation of the published window. That separation is what lets the desktop keep polling without treating an unfinished list as its newest page.

| Callable address | Parameters, results and side effects |
|---|---|
| $6C00 BOOT | Cold stage only. Probe distinct 512K banks at saved words, restore probe state, copy/check legacy and host, initialize state and post readiness 7. |
| $6E00 INSTALL | Cold stage only with BOOT ready. Probe bank 1, check and install presenter/adapter/sorter, initialize their work and post readiness 15. |
| $01E0 USR0 | Loader palette entry. Supply a string of sixteen palette bytes through A$. Writes palette registers. |
| $01E7 | Import one parsed native record through $7F03. Zero-based index in $0236, result at $02C0–$02CF. |
| $01F0 | HPRINT hook. Calls graphics support at $E738, moves the background color from $B5 to $B3 and rejoins at $B26A. |
| $0237 / $0240 | Read/write one 16-byte HBUFF #5 cache record, index $0236, scratch $02C0–$02CF. Caller owns bounds and the page mapping. |
| $027E USR2 | Bind existing T1$…T5$ descriptors to the scratch bridge with lengths 12,1,1,1,1 and offsets $00,$0C,$0D,$0E,$0F. Dummy string argument. Call FOG 93 to bind again after replacing a descriptor with popup text. |
| $7F00 / $7F03 / $7F06 | ReadDir force OP0, Fetch force OP1, general gate uses $7FE7. Saves CC,D,DP,X,Y,U, restores its borrowed map and reports through mailbox. |
| $A951 | ROM audible click. The native folder and successful parent paths clear SNDTON at $008C and clear B for a single short pulse before tail-jumping to this ROM entry. A, B, X, U and CC are scratch at that native call. Ordinary .DSK activation follows the existing mount path. |
| $0E00 | PAL chart routine after LOADM, with 64 input palette values at $0F00. |
| $2000 | Separately loaded protected BIN launcher, called by GROUP, not a normal mapped-service entry. |

BOOT statuses include `$F0` insufficient distinct RAM, `$F1` busy or unsuitable stack, `$F2` bad legacy and `$F3` bad host. INSTALL can fail with `$F1` or `$F4`. Their staging addresses can later hold BASIC data. Gate rejects include `$E0` stack, `$E1` busy, `$E2` reentry, `$E3` image/layout, `$E4` unsupported and `$E5` invalid binding/object/index depending on layer. The gate checks controller activity at `$0982`, PLAY at `$E3/$E4` and its own active guard. Native code masks interrupts during critical map transitions. The entire controller operation does not necessarily run with masked IRQ and FIRQ.

#### Legacy read and query operations

| OP | Input and result |
|---:|---|
| 0 | Logical drive at $7FE4 and page 0–8 at $7FE5. Read DECB directory, parsed records at mapped $2A00. $7FE1 count, $7FE6 done. |
| 1 | Record index at $0236 below count. Publish a bounded name and metadata to $02C0–$02CF. |
| 2 | Drive for GetImage. Legacy I query, result IMAGEREC at $2A80 and controller work buffer/status. |
| 3 | GetCurDir. Legacy C query of the controller's current global directory leaf and root flag. |
| 4 | GetPath. Obtain mounted filename and reconstruct cwd through $2900. Path buffer $2800, mailbox length. Global cwd can differ from the mount origin. An intermediate error can leave cwd changed. |
| 5 | Bounded C0/C1 query broker. B parameter I/C/>/V and X from $7FEA/B. IOBUF gets reply. Raw status and selected result word in mailbox. |
| 6 | Copy a 16-byte IOBUF chunk 0–15 into the bridge. |
| 7 | Copy the bridge into a private IOBUF chunk 0–15. |

BANK's four relocated jump entries are `$2000/$2003/$2006/$2009` for GetImage, GetCurDir, GetPath and ReadDir, with internal dispatcher `$2500`. Call them through the resident gate from BASIC. The directory takes track 17 sector page+3 through Disk BASIC `[$C004]` on physical media. It preserves DOS workspace `$EA–$F0` and the full logical drive number. In SDC mode, the direct logical sector is `$0134+page`, with the slot in the SDC command. Wrapper `$2600` uses the Disk BASIC controller descriptor to select the SDC at the MPI and restores it. Incorrectly masking a physical logical drive number down to the single SDC slot bit can read the wrong disk.

CommSDC takes A=command, B=first parameter, X=parameter word, U=256-byte buffer. Carry indicates failure and B carries raw status. The latch is at `$FF40`, command/status at `$FF48`, parameters at `$FF49–$FF4B` and the word data view at `$FF4A/B`. The FAT host goes through the checked wrapper. GetPath remains a tool with the global-cwd caveat. Installed Loader and Utilities use the configured Home Path, without walking directories at startup.

#### FAT host operations

HostEntry `$2B10` follows the `HST1` identity at `$2B00` in bank 0. SDC raw directory records carry an 8+3 name, byte 11 directory flag `$10` and file length in bytes 12–15. The mounted DECB display cache has a different format.

| OP | Use and result |
|---:|---|
| 8 | Start retained PATH, validate candidate, publish path/generation on successful start. |
| 9 | Request/continue/cancel a window or inspect work. INDEX=0 request start at $7FE8–B (big-endian), bridge generation at +0–3. 1 continues bounded work. 2 cancels. 3 returns target +0–3, position +4–7, state/fill +8/+9, consumed raw slot +10. |
| 10 | Copy a live published slot INDEX 0–23 to the bridge. |
| 11 | Enter child from INDEX and bridge generation. Validate the directory record and short name before starting and committing. |
| 12 | Parent of current PATH, no movement at root. |
| 13 | Root, candidate `/`. |
| 14 | Path chunk INDEX 0–15, 16 zero-padded bytes to bridge and length at $7FE8. |
| 15 | Window info, `HST1` in $7FE8–B and INDEX=3. Bridge +0 flags, +1 published count, +2 result, +3 raw controller status, +4–7 total, +8–11 window start, +12–15 generation. |
| 16 | PresentRouter $3350 calls HGA1 and the presenter. |

OP15 flags at bridge +0 are listing active (bit 0), total known (1), valid public window (2), pending work (3), known final window (4), controller cursor active (5). A miss can take several calls, with up to four raw pages consumed on a cache work call. Results publish a count, start and generation together. A fault abandons incomplete work. Typical status values include `$20` no listing, `$22` bad path, `$23` too long, `$25` not directory, `$26` bad index, `$27` bad name, `$28` bad page, `$29` changed count, `$2B` stale generation and `$2C` count not ready. Controller status can also appear at `$7FED`.

The retained host path can be up to 249 characters. The host starts the list with `L:` and reads raw pages with C0/`>`. An `M:` mount command has to fit in 256 bytes including its terminator. Saved collection paths have their own 6–253 bound and the installation path is shorter still. Keeping those limits separate prevents writes past a different owner's buffer.

The sorter keeps up to 144 raw records in a bounded heap. Its fixed bank-1 entries are Offer `$5300`, Sort `$5303`, Project `$5306`, SaveAnchor `$5309`, Contains `$530C` and Plan `$530F`. Offer takes the raw source via SSRC. Project prepares the candidate window. The saved boundary record and current generation let a later refill reuse the part of the scan that is still valid. MediaPath is a linked internal parser for the collection's `T2$`, with no fixed public BASIC entry address.

#### HGA1 and the presenter

HGA1 is at mapped `$3B80`, ABI 1.1. Run at `$3B90` checks stack and array clearance, mapping and ready state, then calls the HGP1 entry at `$4010`. Compose `$3B93` allows host OP8–15 and the private mount operation 17. General OP17 through the public gate is unsupported. Invalidate `$3B96` clears the host cursor. The match/track routines compare the proposed exact path against enabled-slot tracking.

HGP1's header is at mapped `$4000`, version 1.1, allocation `$1200`, work page `$0100`. GUIBIND checks live BASIC variables and array descriptors before filling names and attributes. It verifies `F$(0..24)`, `FA(0..24,0..2)`, fit and writable string spans, then publishes the counts, offset and selection along with the row strings and header fields. `F$(0)` is the selected label. Calls can change `FC,F,OF,BX,BY,SH,SO`, and specific actions update `CR,FS,N` or drive scratch. Every entry invalidates transient native bindings. In assembly, CheckBasic/FindVar/Unpack/Pack communicate through the mapped workspace, so they have an implicit input/result contract too.

| M at $7FE8 | OP16 action |
|---:|---|
| 0 | Query. Resume if active before returning HGP1 and version using bridge, with redraw flags. |
| 1 | Tick. Continue host work if pending, check generation/error and set dirty flags. |
| 2 | Paint. Check bindings, then publish a full grid or only the header, selected record, position and footer. |
| 3 | MountedText. Read tracked DRIVE and boundedly update BASIC N$ if available. |
| 4 | Refresh. Restart the active browser path. |
| 5 | Cancel a pending host request, return selection to displayed state and request feedback. |
| 6 | Leave. Cancel active work and clear browser state. |
| 7 | Resume retained path/window. Suspend the controller cursor and use current generation to restore or clamp selection. |
| 8 | Keyboard Event. N is the decoded key index, K the raw byte. Handles movement/activation/cancel and may change N. |
| 9 | Mouse selection or activation by N. Requires a live published slot and generation. |
| 10 | Suspend and retain path/window. |
| 11 | Activate a folder as Child or mount a valid image by its full short name. Other entries can be browse-only. |
| 12 | Root. Clear marks via the bound FS and start SD browsing if necessary. |
| 13 | Parent in the SD browser, mapped Eject $2630 in a mounted view. |
| 14 | Mouse INFO. Validate a live .DSK hit and request CR=2 after the selection is published. |
| 15 | GroupMedia. Validated absolute T2$, source drive $7FE4. Returns slot 0/1, $80 if the source would be displaced, or $FF if invalid/failed. Status is independent of that result. |

OP16 flags at `$7FEF` become BASIC `HM`: active, pending, header dirty, grid dirty, selected file, display clear, redraw and successful mount in bits 0 through 7. FOG 175–177 handles those flags and 249 selects the returned slot. The **Mount** routine at mapped `$3380` applies the established non-HOME routing, builds the mount command, clears stale destination tracking and publishes the new track only on success. **Eject** at `$2630` requires an eligible mounted 0/1, SDC mode, not HOME, then asks for an empty mount and restores SD browsing at the retained parent where possible. `M=15` is explicitly the collection service. The BASIC Utilities button supplies a known slot and absolute filename directly to DOS.

#### Protected BIN launch

GROUP 140–142 loads `LAUNCH.BIN`, writes the CPU packet at `$1FC0` and calls `$2000`. Packet +0 is logical drive, +1 stem length, +2–12 padded 8+3 name, +13 result and +14 marker 165. The loader validates the expected BASIC map and a well-formed DECB segment stream before committing. Every load range and the Exec address must lie within `$0E00–$7F00` inclusive, and load ranges may not touch `$2601–$2602`. It does not buffer the whole file, and it uses a temporary Disk BASIC error vector while reading. On failure its return restores the vector and GROUP can display the result. After commit, the low handoff code rebuilds the direct DRIVE/LOADM/EXEC sequence and the old BASIC program is expendable. Ordinary Execute uses its own BASIC route. See the build note (Appendix G) for the protected launch payload identity.

### V.5 Installed native code and its checks

The cold code on disk is a delivery vehicle for several pieces with different owners. The Loader loads the stage in the prescribed map, runs BOOT and INSTALL, and leaves the resident gate in place. Later `.BAZ` loads replace BASIC text without needing to reinstall it. The adapter, presenter and sorter each have a fixed physical reservation. Mutable workspace, media paths and mailbox flags are outside the regions for which an immutable checksum has meaning.

| Piece | Where to read it | What the check protects |
|---|---|---|
| Resident gate | `GATE16.ASM`, then $7F00 | Readiness, logical map, context and the legacy/host image needed for the requested operation |
| Legacy bank | `BANK.ASM`, `EJECT.ASM` | SDC1 identity and immutable span of bank 0 |
| FAT host | `HOST16.ASM` and its window/transport sources | HST1 identity, immutable host operation bytes and published generation/count |
| Adapter/presenter | `HGA1.ASM`, `PRESENT.ASM`, `GUIFLOW.ASM`, `GUIBIND.ASM` | Available bank, stack, valid bindings, installed HGP1, and completion of the right operation |
| Sorter | `SORTER.ASM` and the cache/window sources | Installed sorter code and bounded sorted window state |

The installation checks staged native pieces before publication and verifies installed contents under the correct map. BOOT and the gateway use the legacy immutable span at bank 0 `$2000–$27EF`. The host span is `$2B00–$33FF`, adapter `$3B80–$3C7F`, presenter in bank 1 `$4000–$51FF` and sorter `$5300–$56FF`. The expected values are unsigned 16-bit sums including the required padding. Fetch, OP1, skips the legacy bulk sum on the checked follow-up to ReadDir while retaining gate and index checks. The HGA1 entry for Paint, M=2, omits the full presenter re-sum with other readiness and binding checks in place. Cache entry checks the sorter before work. Optional stack instrumentation is a diagnostic setting. It does not change a guard's meaning.

Some assemble-time addresses can move. For example, a caller of CheckBasic or FindVar needs the emitted address from the same presenter layout. The pack step makes import equates for those symbols and checks their encoded operands. Code can sum correctly and still jump to the wrong instruction if an old import is used. Treat the documented vectors as fixed entry points and linked internal symbols as results of assembly.

Runtime entries use the contract for the route they take. A header-only repaint can reuse an already validated grid. It still needs valid stack, binding and selected row state. A checksum of the code alone cannot establish that the current BASIC descriptor or disk generation is safe.

Conversely, a runtime identity check is different from a published disk SHA-256, which lets you identify the exact archived pair. For the identities, source paths and offline checks of the reference pair, see the build note (Appendix G).

### V.6 Variables and scratch space

Because BASIC variables are global, care must be taken when choosing scratch variables for subroutines. A variable that appears available locally may be in use by a calling routine several levels up. Variables shared with native code must also retain the names expected by the native variable binder.

#### FOG state with a long lifetime

`RK`, `KB` and `RT` belong to directional repeat. `RK=0` disarms the sampler; `KB` is meaningful only while armed and `RT` is the next deadline. The three numeric scalars cost 21 live bytes together. The OS-9 volume name `V$` is separate from the mounted image display name `N$`; the active `D$` recognition controls whether the name is shown.

| Name | Owner and practical meaning |
|---|---|
| GL, HD | CASBUF state address and HOME logical number |
| DR, DN, DX, DY | Current browse drive, button position and its geometry. 193 derives coordinates from DN. |
| ND, DD(), B$() | Physical-unit count, icon choices, drive button labels. Empty mapping is three spaces. In FOG's own live table slot 6 can be Utl. |
| C$, P0$, P1$ | Configured key dispatch, reject sound and accept sound |
| B, J / CL, CR | Mouse/joystick side and button latches. CR=2 can be a native INFO request. |
| CX,CY / JX,JY | Current saved/drawn pointer and new sample |
| BX,BY / CO,RO | Selection bevel origin and most recent grid hit. Inputs to a redraw are route-specific. |
| F, OF, FC | Absolute selection, leading page offset and count. F may be zero. |
| F$(), FA() | 0–24 display names and three numeric attributes per cell. Slot zero has special selection/scratch uses. Color/type/representation in mounted browsing, different metadata in a collection. |
| FS / FNS(I) | Mark count and little-endian ordinal lookup in banked RAM |
| FF, HM | Collection flag (FF=1) and native SD presentation flags. A normal mounted view has both clear. |
| N$, H$, SO, SH | Native headline/footer, scrollbar offset and extent. N$ also has a mounted-volume/path role. The native strings need writable buffers. |
| D$(), D$ | Drawing vectors, separate from the mounted format probe in the scalar. D$(13) is reused as the local metadata text table. |
| TC, SC, MC, PC, BC | Palette roles. PA$ saves palette bytes for the appropriate picture route. |
| CL$ | Fixed run of spaces for screen fields. Line 126 uses a prefix of it as filename padding. |
| FW$, SW$ | HOME-qualified FSET.SWP and FOG.SWP names |
| EC, EL, EX | Saved error/line and exceptional recovery guard |
| ME, M$(), M$ | Vertical menu mask, choices and separate scalar hotkey/editor text |
| FNX, FNY, FNS, FNB, FNM | Joystick x/y conversion, mark ordinal, byte field lookup, menu row color |

#### FOG calls with scratch you can trip over

| Lines | Variables used and preservation to check |
|---|---|
| 8, 17 | Use old pointer/background and bevel coordinates. Call before repaint changes the owner of those pixels. |
| 18 | N is the HBUFF page operand. GOSUB16/19 deliberately changes N. |
| 41–45 | L and R traverse marks, FA supplies temporary display color, HCLS operands are restored before returning to normal full clears. |
| 53, 174–177 | M is the native command. The route returns K status and HM flags, and may republish graphics/selection state. |
| 60–82 | F/OF/FC/FF, DF and displayed arrays are refreshed. W and Q scan page/record, C receives record count. R can mean absolute reader record instead of F-OF. |
| 83–94 | D is returned source drive or invalid sentinel. I and L hold FDRV CM/KM at 91. U$ aliases the record buffer and is replaced or freed with the channel. 93 owns rebinding T1$…T5$. |
| 125–130 | R is the visible row for the mounted header, K$ can be replaced by a new key, HM and CR select the native redraw or INFO route. |
| 190–249 | K is nav digit, D the candidate position/logical drive on its specific branch. T/TX/TY save old button state for 225. V holds the Assign button, W the selected new logical drive and T$ the old label at 235–242. |
| 250–270 | A is success/commit scratch for the configured mapping route, U a companion button, D/V prospective positions. |
| 300–306, 1153–1169 | U$ is serialized packet or chosen name depending on tag. Q is base when explicitly loaded. Z counts/stages physical copies. K becomes tag or command. Do not keep a live raw FIELD in U$ while serializing. |
| 625–639, 880–898 | T$ is editable text, L counts the padding trim and later blinks/polls the input. K/K$ belong to keyboard/editor. T1$…T3$ carry popup text. |
| 750–795 | N, L, K/K$, M, S, T, TX and positions can be repurposed by mouse/keyboard popup paths. S=0 ordinarily means cancel. |
| 791, 1170 | V saves F, TY saves OF only across this mounted refresh at 70. K is clobbered on the path. Outside it TY is available to menu and native mount code. |
| 948 | Temporarily selects or enforces the HOME DOS route without reassigning the browser's DR. The caller owns restoration. |
| 1164, 1310–1311 | Z and L input to the length-prefixed read, N loops and T2$ is the constructed path. Utilities constructs T$ and updates the mount track with 1171. |
| 600–601, 871 | Test the source drive in D immediately after 83. No separate FOG flag owns the mismatch result. |

#### Other modules

| Module | Persistent or scoped variables to follow |
|---|---|
| Loader | `F,GL,RF,PK` hold startup state, refresh and template colors. `ED,DR,DM,CM,KM` hold startup drive and routing, and `CF` tracks cold font state. `D1,D2,L1,U1,L2,U2` measure pointer motion and thresholds, and `J,JB` select input. `A$,C$(),MC(),D$(),P()` build palette/resource data independently of scalar roles. `W1$..W6$,FD$` drive-record aliases/name. `E,L` captured error. `X1..X3` become popup drawing inputs. At 411–417, `K$` is the CFG field, `V$` the candidate and `T$` the directory to publish. |
| SETUP | `DR,DH,MM,MT,P,SV` HOME route, drawing gate, monitor/current tracking, active theme and pending flag. `DD(),ND,OD,B$(),DN,DX,DY,NV,O$` configure physical buttons. `HP$` is Home Path, distinct from Help page/count `HP,HT`. `NF$` is optional font name. `SN,TN,U(),U$,F$(),P()` belong to theme selection handoff, record read and active display. `Q` can be a name index, packet address or counter. `C$,MK$,S$(),S,CL,CR` are input/menu state. `V$,U$,W1$..W6$` aliases or copies depend on the specific file routine. |
| THEME | `OP,OS` entry theme/dirty state, `NP,UA` return theme and explicit adoption. `SN,TN` select source and destination. `R(),F$()` hold slots and labels, `U()` holds working colors, and `U$` holds a raw record or copy. `ES,EA,EI,OV,V,DV,T$,P$` session, field, index, original, candidate, step, digits and field label. `NM$,V$` typed name and parsed name. `SH,QS,QT,SL` selection modifier, old source/target and bevel state. `PV,PF` pointer/popup capture ownership. `TC..BC` entry roles and `TT,TS,TM,TP,TB` mapped preview roles. `EC,EL` original error, `HR,HS$` Help input. `Q` packet position or loop index. |
| FOGOPS | `CT,SD,DD,SM,DM,QM,GR,OP,ST,SK,N` count, source/destination/modes, group, action, result, skipped count and current job. `NM$,SS$,DS$,AC$,FW$,FD$` filename, qualified names, operation label and work files. `U1$..U5$` split record at 12+1+1+1+1, `W1$..W6$` FDRV, `XA$/XB$` collection entry. `AD,TF,FK,GF,FT,FO,PV,RM` font return route, staging and temporary media/screen state. `SE` can be the source-name packet offset here. `E,L` preserve the original error while `T1$` receives any successful English title. |
| GROUP | `F,GR,CT,SD,HD,MD,RC,FC,NR,NB,R,LL` state, counts, drives and path length. `N$,P$,W$,W$()` name, path, record writer and record array. `A,A$,AK,G1$,G2$,U1$..U5$` raw attributes/name/record split. `FW$,SW$` work names. `P,J` copy/write indices. `OK,ED,GU,MB,MK$,CL,E$` validation, editor/GUI, button, hotkeys/color and extension. `X$` launch input inherits the launch-specific length/filename assumptions. |
| INFO | `AG,DR,HD,Q,NM$,CN$,H$,KY$` source context and name lookup. `A$,B$,DD$,SE,SL,I,DT` directory-sector and index scratch. `TY,F,FM$,SG,LB,NG,LS,SZ,FT$,V$,G,G$` type, representation, FAT and computed size. `V,V1` split unsigned decimal arithmetic for SD byte size. `P$,Z` SD path/selected raw record. |
| HELP | `HR,LT,NR,OP,V,W` topic start/current record/extent, open state and page count/index. `A,A$,T,T$,C` pointer, row/prompt, draw role and terminator. `SE,SL,I,DD$,A$,B$,OK` directory preflight. `HD,B,Q,CL$` HOME, input, return packet and padding. |
| FHEDIT | `CF,CF$,MM,ML$,HC,PG,EP,HR,HS` caller, context and page position. `A$(),O$(),AL,AP,XE,HV,SV` working rows/originals, edit position, terminator, validity and dirty state. `BT,RB,FL,TK,MP,UI,OB` input, blink, pointer/frame and border. `NR,NN,NS,NG,NC,PP,SP,LL,OP,FW` structural work and write mode. `R$` raw record, `EE,EL,OK` error or guard result. |
| UTIL | `UD,PD,HD,DV,HE,UG,G` Utilities route, original default, resolved HOME, search route and selected tool. `PA,PA$,P(),TC,SC,MC,BC` palette roles/state. `RN,EM$,MS$` lookup record, English title and displayed status. Generator variables and open temporary channels belong to the selected tool. |

FOGOPS and GROUP each have their own 900-range collection scratch. The roles are similar across the two programs and the variables do not survive independently across `LOAD`.

| Name | Scoped role |
|---|---|
| ZI, XF, XT, XA, XH | Collection ordinal, count/cache flag, table position, resolved record/pointer, source extent |
| XD, XL, XP$, XN$, NZ$ | Source drive, path length, constructed path, original collection name, expected selected filename |
| XC$, XW, XZ, XG, XE, XX, XY, XU | Current path character/ASCII, scan position, component stem and extension lengths, dot and path bounds, last component start |
| XJ, XK, XB, XS$, XB$ | Transfer/continuation loop, GROUP cache loop/next destination, saved path, record tail scratch |
| PX, EQ, XV, XA$ | FOGOPS path comparator, exact-match result, resolver result/cancellation, 12-byte source FIELD |

The index below is useful for checking the scope of these names. For example, find TY's references, then follow the calls made between storing and restoring it at 791. A name's appearance somewhere in a module matters only if the caller's path can reach that use before the saved value is consumed.

---

## Appendix A. BASIC variable index

Color FOG SD 1.0, engineering build cfsd512-261227.4, source `886d004a16aa74b72109b14563406eb7e6871451`.

Indexed by module from the accepted tokenized HOME and CFUTILS media. Names follow BASIC’s first two significant characters. `()` distinguishes arrays; FN labels a defined function. Each row lists numbered lexical references, including declarations and parameters. It does not establish ownership or runtime lifetime. Remarks, DATA and ordinary display strings are excluded. Separate rows list identifiable substitutions in compact artwork literals. Dynamically constructed command strings and native name bindings need the guide’s ownership notes.

#### FOG.BAS (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `A$` | 71 |
| `B` | 995 |
| `BC` | 15, 25, 41, 43, 46, 403, 900 |
| `BF` | 40, 43, 46 |
| `C` | 55, 60, 71 |
| `C$()` | 50, 52, 71, 80 |
| `CF` | 30, 370 |
| `CK` | 5, 30 |
| `CM` | 26, 29 |
| `D` | 26–28, 100, 105, 110, 372, 374 |
| `D$()` | 6, 37–38 |
| `D1` | 76, 78 |
| `D2` | 76, 78 |
| `DM` | 26–27, 29, 401, 900 |
| `DR` | 7, 301, 367, 995 |
| `E` | 800, 808, 850 |
| `ED` | 26–29, 300 |
| `F` | 5–6, 8, 25, 48, 110, 301–302, 305, 400–404, 410, 899, 920 |
| `F$()` | 60, 81 |
| `FD$` | 28 |
| `GL` | 5–8, 25–26, 46, 48, 81, 130, 135, 140, 300–301, 305, 367, 372, 411, 899, 920 |
| `I` | 417 |
| `J` | 7, 78, 80–81 |
| `JB` | 80–81 |
| `K` | 125, 402 |
| `K$` | 60, 66, 68, 70, 72, 120, 125, 400–404, 410, 412–413 |
| `KM` | 26, 29 |
| `L` | 30, 50, 52, 60, 402, 404, 412–413, 800, 808, 850 |
| `L1` | 68, 70, 76 |
| `L2` | 68, 73, 76 |
| `M` | 30, 365–366 |
| `MC` | 15, 25, 41–43, 46, 81, 403, 900 |
| `MC()` | 42 |
| `MK$` | 120, 125 |
| `MT` | 25, 401, 900 |
| `N` | 42, 250, 400, 403, 410 |
| `P` | 401, 900 |
| `P()` | 6, 30, 40, 50, 60, 301, 404, 910 |
| `P1$` | 81 |
| `PC` | 403, 900 |
| `PK` | 25, 367 |
| `RF` | 5, 25, 40, 43, 46, 301, 367, 899 |
| `SC` | 81, 403, 900 |
| `T` | 5, 52, 55 |
| `T$` | 45, 55, 60, 66, 70, 72, 80, 130, 135, 200, 372, 374, 411, 413, 417 |
| `T1$` | 15, 66, 81, 120, 200 |
| `T2$` | 15, 66, 81, 120, 200 |
| `T3$` | 15, 66 |
| `TC` | 48, 403, 900 |
| `U1` | 68, 70, 76 |
| `U2` | 68, 73, 76 |
| `V$` | 413 |
| `W1$` | 28–29 |
| `W2$` | 28–29 |
| `W3$` | 28–29 |
| `W4$` | 28–29 |
| `W5$` | 28–29 |
| `W6$` | 28–29 |
| `X` | 55, 372, 374 |
| `X1` | 15, 55, 68, 70 |
| `X2` | 15, 68, 70, 73 |
| `X3` | 15 |
| `Y` | 45 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BC` | 42, 45 |
| `D$()` | 55 |
| `MC` | 42, 45 |

#### FOG.BAZ (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `A` | 52, 253, 255–256, 260 |
| `B` | 132, 525, 530, 673–674, 770, 775, 910, 998, 1022 |
| `B$()` | 95, 112, 190–191, 195, 221, 225, 235, 240, 242–243, 250, 271, 306, 686, 700–704, 933, 935, 946, 1164 |
| `BC` | 10, 505, 510, 625, 682, 755, 1154 |
| `BX` | 6, 36, 120, 170, 180 |
| `BY` | 6, 36, 120, 160, 165, 168, 170, 180 |
| `C` | 72–73 |
| `C$` | 689, 1400 |
| `CL` | 132–133, 200 |
| `CL$` | 37, 53, 66, 79, 89, 126, 177, 308, 311, 882, 935, 1016, 1153 |
| `CO` | 34, 36, 173, 180, 295, 298 |
| `CR` | 126, 132–133, 500 |
| `CX` | 17, 28, 120, 128, 138–139, 200, 220, 290, 295, 501 |
| `CY` | 17, 28–29, 120, 128, 138–139, 200, 220, 290, 295, 501 |
| `D` | 34, 83–86, 88–89, 175, 190–191, 195, 220–222, 242, 249–251, 260, 601, 670, 672, 700–701, 703, 750, 871, 937, 946, 1008, 1010, 1090, 1300, 1305, 1309, 1311 |
| `D$` | 30, 50, 70, 80, 126, 304, 550, 555–556, 1170 |
| `D$()` | 21, 34, 100, 105, 126, 128, 307, 910, 930–931, 935, 995, 1166 |
| `DD()` | 105, 685, 910 |
| `DF` | 55–56, 70, 1154, 1161 |
| `DN` | 53, 111–113, 193–195, 225, 228, 243, 252, 270–271, 875, 1154, 1161 |
| `DR` | 5, 50–51, 53, 68, 70, 72, 83, 86, 89, 94, 110–112, 126, 175, 195, 228–229, 307, 665, 670, 672, 791, 912, 937, 998, 1008, 1020, 1154, 1160–1161, 1302, 1305 |
| `DX` | 193–194, 225, 228 |
| `DY` | 193–194, 225, 228 |
| `EC` | 70, 72, 175, 937, 1000, 1015, 1021, 1090, 1309 |
| `EL` | 70, 72, 175, 937, 1000, 1008, 1010–1011, 1015, 1021, 1090, 1309 |
| `EX` | 129, 1000, 1008, 1023, 1309 |
| `F` | 4, 7, 30, 34, 71, 79, 122, 125, 140, 145, 160, 165, 168, 170, 172–173, 298, 304, 502, 550, 600, 625, 791, 871, 1016, 1150, 1154, 1161, 1169 |
| `F$()` | 30, 34, 58, 63, 67, 77–78, 81, 89, 125–126, 174, 177, 502, 550, 625, 638, 665, 820, 910, 1016, 1150, 1153, 1169 |
| `FA()` | 30, 34, 41, 67, 77–78, 81, 83, 89, 126, 552, 661, 910, 1300 |
| `FC` | 20, 59, 71, 74, 78–79, 81, 122, 126, 140, 165, 168, 170–172, 298, 304, 502, 910, 1016, 1154, 1160, 1163, 1300 |
| `FF` | 4, 30, 68–70, 83, 88, 93, 111, 120, 126, 191, 229, 304, 502, 552, 660, 662, 791, 820, 875, 912, 931, 937, 981, 1150, 1157, 1165, 1167 |
| `FN B()` | 680, 682, 684–685, 689–690 |
| `FN M()` | 505, 510, 521, 918 |
| `FN S()` | 32, 41, 810, 980 |
| `FS` | 30, 32, 34, 38, 41, 82, 84, 86, 88–89, 200, 304–305, 308, 310, 502, 550, 600–601, 660, 810, 870–871, 910, 1016, 1150, 1165 |
| `FW$` | 86, 94, 920 |
| `GL` | 4–5, 7, 876, 996, 1090, 1156–1157, 1200 |
| `H$` | 125, 177 |
| `HD` | 5–6, 190, 194, 221, 228, 230, 243, 309, 700, 920, 946, 948, 1302, 1311 |
| `HM` | 20, 60, 120, 125–126, 130–131, 138, 160, 165, 174–178, 200, 229, 298, 308, 500–501, 791, 820, 936–937, 1151, 1160, 1166, 1401–1402, 1411 |
| `I` | 85, 91, 112, 240, 242, 704–705, 980 |
| `J` | 5, 28, 135, 505, 515, 750, 760, 910 |
| `JX` | 135–136, 138–139, 760, 765 |
| `JY` | 135, 138–139, 515–516, 518 |
| `K` | 85, 140, 160, 165, 175, 190–191, 194, 220–222, 229, 242–243, 250, 252, 303, 602, 662, 665, 690–691, 700–701, 703, 762, 820, 885, 888, 895, 981–982, 1151, 1154–1156, 1400–1404, 1414 |
| `K$` | 132, 190, 253, 255, 515–516, 525, 530, 661, 673–674, 750, 760, 762, 765, 770, 775, 885, 895, 1021, 1398–1401 |
| `KB` | 1404, 1410 |
| `L` | 32, 41, 85, 91, 132–133, 308, 625, 685, 690–691, 750, 755, 880, 882, 930, 998, 1164, 1302–1304, 1310–1311, 1410 |
| `M` | 53, 60, 85, 88, 109, 130, 160, 165, 174–175, 178, 180, 191, 229–231, 235, 294, 501, 662, 750, 760, 765, 791, 870–871, 875–876, 937, 995, 1151, 1153, 1166, 1305, 1402 |
| `M$` | 230–231, 762, 880, 882, 995 |
| `M$()` | 230–231, 235, 504–505, 510, 521, 550, 555–556, 660, 750, 755, 910, 990 |
| `MC` | 10, 95, 225, 270, 275, 510, 625, 682, 755, 918, 1154 |
| `ME` | 502, 550, 552, 555–556, 918 |
| `MF$()` | 672 |
| `MT$` | 666 |
| `N` | 16, 18–19, 30, 32, 34, 50–52, 65–67, 77, 81, 83, 90, 95, 105, 135, 140, 145, 160, 165, 174, 177, 230–231, 298, 305–306, 504–505, 515–516, 518, 521, 600, 671, 678, 680, 682, 684, 686, 689–690, 701–704, 708, 730, 750, 760, 810, 871, 882, 885, 945–947, 981, 1160–1161, 1163–1165, 1171, 1304, 1310–1311, 1401–1402, 1412–1413 |
| `N$` | 50–53, 56, 177, 179 |
| `ND` | 105–106, 112, 190–191, 220, 240, 250, 684, 701, 703, 933, 946 |
| `OF` | 20, 30, 41, 71, 81, 83, 90, 120, 125, 145, 160, 165, 170–171, 173, 298, 304, 502, 550, 625, 791, 1016, 1150, 1154, 1161, 1169 |
| `OP` | 560, 640, 661, 870–871, 1155–1156 |
| `P0$` | 30, 32, 34, 502, 525, 691, 775, 1000, 1150, 1311 |
| `P1$` | 225, 300, 502, 530, 691, 762, 770, 820, 990 |
| `PA$` | 671, 678, 683, 981, 1020, 1161 |
| `PC` | 55–56, 682 |
| `Q` | 5, 73, 75, 194, 249–250, 252, 258, 304–305, 307, 931, 935–936, 980, 1153–1154, 1160–1163, 1165–1166, 1168, 1311 |
| `R` | 34, 41, 69, 81, 83, 89, 125–126, 132–133, 145, 173, 178, 300, 502, 550, 552, 625, 638, 661, 665, 672, 810, 1150, 1153, 1300, 1410 |
| `RK` | 133, 200, 500, 1398, 1404, 1410, 1414 |
| `RO` | 34, 36, 173, 180, 295, 298 |
| `RT` | 1404, 1412, 1414 |
| `S` | 231, 235, 243, 300, 304, 505, 510, 518, 520–521, 525, 535, 545, 560, 601, 626, 638, 662, 669, 672, 675, 680, 682, 684, 689–690, 730, 738, 750, 755, 760, 762, 765, 775, 791, 820, 880, 885, 898, 930, 995, 1021, 1150, 1165 |
| `SC` | 95, 225, 270, 275, 510, 682, 755 |
| `SH` | 20, 936 |
| `SO` | 20, 936 |
| `SW$` | 91, 93, 920 |
| `T` | 100, 194, 225, 505, 510, 518, 671–672, 750, 755, 760, 765, 1160–1161, 1163 |
| `T$` | 93, 235, 240, 300, 306, 308–311, 395, 550, 555–556, 625, 638, 661, 665, 668–669, 671, 680, 683, 686, 689, 691, 730, 820, 882, 885, 888, 895, 898, 900, 1154–1155, 1157, 1171, 1201, 1311 |
| `T1$` | 15, 50, 73, 81, 93, 230, 625, 791, 810, 938, 995, 1021 |
| `T2$` | 15, 50, 81, 93, 230, 625, 791, 810, 938, 995, 1021, 1164, 1302, 1304–1305, 1310–1311 |
| `T3$` | 15, 73, 81, 93, 230, 625, 791, 938, 995, 1021 |
| `T4$` | 81, 93, 938 |
| `T5$` | 81, 93–94, 938 |
| `TC` | 37, 39, 55–56, 59, 65, 70, 90, 125–126, 179, 310, 682, 815, 1016 |
| `TX` | 194, 225, 228, 750, 760, 765, 910 |
| `TY` | 194, 225, 505, 515–516, 518, 791, 910 |
| `U` | 250–252, 258 |
| `U$` | 86, 88–89, 91, 304, 1153–1154, 1302–1304 |
| `V` | 113, 190, 222, 235, 240, 242–243, 252, 258, 260, 270–271, 700, 702, 704, 791, 1311 |
| `V$` | 52, 126 |
| `W` | 71–72, 75, 106, 108, 235, 240, 242, 750, 755, 1300, 1302–1304 |
| `X` | 55, 100, 105–106, 225, 228, 271, 300, 307–308, 395, 680, 810, 918, 990, 1166 |
| `Y` | 55, 66–67, 105, 228, 271, 810 |
| `Z` | 252, 254, 257, 304, 875, 931, 1154, 1166, 1171, 1302–1304, 1310–1311 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BX` | 8, 27 |
| `BY` | 8, 27 |
| `D$()` | 26, 55, 105, 820, 1172 |
| `PC` | 55 |
| `TC` | 21 |
| `TX` | 228 |
| `W` | 108 |
| `X` | 55, 108, 228 |
| `Y` | 55, 228 |

#### SETUP.BAZ (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `A$` | 98 |
| `B` | 6, 101, 130, 351, 370, 455, 470, 770, 775, 841, 843, 953, 998 |
| `B$` | 98 |
| `B$()` | 6, 95, 98, 190, 220, 231, 235, 240, 426, 435–437, 535, 552, 590, 630, 644, 707–709, 711 |
| `BC` | 15, 278, 302, 305, 310, 340, 560, 626, 632, 644, 750, 755, 840, 961–962 |
| `C$` | 130, 532, 553, 711 |
| `CL` | 130–131, 200 |
| `CL$` | 300, 302, 310, 325, 335, 340, 452, 608, 700, 842 |
| `CM` | 580, 586 |
| `CR` | 130–131, 500 |
| `CX` | 6, 75, 80, 85, 110, 112, 138, 200, 220, 957 |
| `CY` | 6, 75, 80, 85, 110, 138, 200, 220, 957–958 |
| `D` | 190, 220, 580, 582, 584, 750, 975 |
| `D$()` | 6, 85, 101, 110, 380, 396–397, 430, 440, 448, 920, 950, 995 |
| `DD()` | 6, 425, 427–430, 445, 448, 530, 552, 630, 642, 706, 815 |
| `DH` | 95, 912, 950 |
| `DM` | 530, 560, 580, 582, 586, 590, 701 |
| `DN` | 190, 220, 230–231, 235, 240 |
| `DR` | 110, 225, 230, 232, 298, 300, 310, 421, 435–436, 580, 590, 738, 910, 912, 918, 950, 998, 1001 |
| `DX` | 190, 220, 225 |
| `DY` | 190, 220, 225 |
| `E` | 320, 330, 360, 1000–1001, 1007, 1010 |
| `ED` | 580, 582, 584, 586 |
| `ER` | 717 |
| `F` | 4, 70, 75, 122–123, 151, 156, 205, 440, 445, 448, 500 |
| `F$()` | 6, 476, 490, 519–520, 825, 918 |
| `FD$` | 584 |
| `FN B()` | 483, 642, 644, 700–702, 704–706, 711–712, 714–715, 718 |
| `FN X()` | 110, 132, 750, 760, 957, 981 |
| `FN Y()` | 110, 132, 957, 981 |
| `GL` | 4–6, 123, 399–400, 530, 612, 646, 738, 912, 923, 931, 950–952, 960, 1000–1001 |
| `HP` | 311, 340, 370 |
| `HP$` | 450, 468, 565, 634, 645, 700, 719, 821 |
| `HT` | 311–312, 315, 340 |
| `I` | 235, 240, 436–437, 473, 630, 634, 640, 642, 644–645 |
| `J` | 5, 101, 110, 132, 750, 760, 953, 957, 972 |
| `JX` | 6, 80, 132, 134, 138, 760, 765 |
| `JY` | 6, 80, 132, 136, 138 |
| `K` | 190, 310, 350–351, 360, 435–438, 455, 457–461, 473, 483, 490, 518–519, 702, 712–713, 715, 762, 961 |
| `K$` | 6, 130, 190, 350–351, 455, 461, 760, 762, 765, 770, 775 |
| `KM` | 580, 586 |
| `L` | 123, 130–131, 279, 311, 320, 325, 330, 335, 370, 407, 480, 483, 485, 490, 518–519, 535, 551–552, 608, 645, 702, 704, 706, 709, 711–715, 718–719, 750, 755, 840, 842, 920, 927, 950, 952, 961, 1000–1002, 1007, 1095 |
| `L$()` | 6, 427–429, 445, 801, 815 |
| `M` | 230, 397, 400, 420, 440, 620, 750, 760, 765, 995, 1100 |
| `MC` | 15, 70, 95, 278, 302, 310, 340, 560, 626, 632, 644, 750, 755, 840, 961–962 |
| `MK$` | 230, 397, 400, 420, 440, 620, 762, 995, 1100 |
| `MM` | 400, 405, 407, 530, 551, 560, 646, 701, 704, 805, 923, 925, 927, 935, 952 |
| `MT` | 400, 925, 952 |
| `N` | 95, 98, 110, 120, 230–231, 302, 311–312, 335, 405, 430, 480, 482, 484–487, 490, 518–520, 538, 646, 700, 703, 705, 707–709, 711–713, 715, 718, 730, 790, 815, 927, 931, 935, 961 |
| `ND` | 98, 190, 220, 420–421, 425–429, 530, 552, 630, 642, 705, 810 |
| `NF$` | 713, 715, 808–809 |
| `NV` | 231, 235, 240 |
| `O$` | 231–232, 235 |
| `OD` | 425–426 |
| `OF` | 120 |
| `P` | 120, 500, 530, 538, 560, 612, 640, 701, 825, 927, 951, 961 |
| `P()` | 6, 405, 490, 551, 646, 704, 927, 935 |
| `P0$` | 421, 462, 465, 467, 506, 540, 554, 713, 775 |
| `P1$` | 400, 540, 554, 570, 713, 762, 770 |
| `PC` | 278, 560, 632, 644, 961 |
| `Q` | 426, 435, 437, 476, 484, 487, 518, 630, 634, 640, 645 |
| `R` | 130–131, 300, 395–396, 626, 840, 842, 952, 962 |
| `S` | 231, 245, 310–311, 320, 370, 397, 400, 410, 420–421, 425, 440, 445, 448, 482, 484–485, 620, 622, 700, 703, 705, 711–713, 716, 718, 730, 736, 750, 755, 760, 762, 765, 775, 922, 951, 990, 995, 1100 |
| `S$()` | 6, 70, 75, 151, 156, 205, 230–231, 397, 400, 420, 425, 427–429, 440, 445, 620, 750, 755, 790, 801, 805, 810, 815, 818, 821, 825, 910, 995, 1100 |
| `SC` | 70, 95, 278, 560, 632, 644, 755, 961 |
| `SN` | 123, 500, 612, 632 |
| `SV` | 230, 395, 398, 400, 425, 448, 468, 530, 570, 612, 951, 961, 990 |
| `T` | 101, 120, 122, 200, 205, 305, 407, 500, 750, 755, 760, 765, 927, 931, 952, 1001, 1090, 1095 |
| `T$` | 310, 312, 320, 324–325, 330, 340, 450, 452, 459–461, 465–468, 487, 519–520, 551–552, 630, 632, 634, 719, 900, 1001–1002, 1007, 1095 |
| `T1$` | 15, 230, 396–397, 399–400, 420, 440, 450, 545, 620, 790, 918, 951, 995 |
| `T2$` | 15, 230, 396–397, 399–400, 420, 450, 545, 620, 790, 918, 951, 995 |
| `T3$` | 15, 230, 396–397, 399, 450, 545, 620, 790, 918, 951, 995 |
| `TC` | 70, 75, 105, 278, 380, 390, 560, 608, 632, 644, 790, 800, 961, 1095 |
| `TN` | 123, 500, 612, 632 |
| `TX` | 750, 760, 765 |
| `U()` | 6, 278–279, 480, 483, 485, 702, 927, 961–962 |
| `U$` | 473, 482, 484, 486, 520, 626, 640, 644, 700, 707, 711, 713–715, 719, 730 |
| `V` | 421, 436–437 |
| `V$` | 473–474, 476, 550–553, 560, 564–565 |
| `W` | 750, 755 |
| `W1$` | 554, 584, 586 |
| `W2$` | 554, 584, 586 |
| `W3$` | 554, 584, 586 |
| `W4$` | 554, 584, 586 |
| `W5$` | 554, 584, 586 |
| `W6$` | 584, 586 |
| `X` | 101, 110, 225, 300, 380, 395, 430, 440, 448, 700, 981, 990 |
| `X1` | 15, 132, 750, 760 |
| `X2` | 15 |
| `X3` | 15 |
| `Y` | 110, 225, 302, 430, 440, 448, 981 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BC` | 304, 840, 842 |
| `D$()` | 101, 105, 300, 305, 395, 990 |
| `MC` | 302, 304–305, 340, 840, 842 |
| `TC` | 440 |
| `Y` | 302 |

#### THEME.BAZ (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `B` | 5, 14, 341, 386, 683, 770, 775 |
| `BC` | 15, 302, 654, 712, 750, 755, 920 |
| `BF` | 701 |
| `BM` | 860 |
| `C` | 700–701 |
| `CK` | 684–685 |
| `CL$` | 302, 324, 327 |
| `CX` | 16–17, 682, 684–685 |
| `CY` | 16–17, 682, 684–685 |
| `D` | 20, 40, 676–677, 750, 860, 865, 920 |
| `D$` | 16, 621 |
| `DR` | 5, 300, 905, 1001 |
| `DV` | 695–698 |
| `E` | 306, 320, 324, 326, 350 |
| `EA` | 651, 660, 665, 686 |
| `EC` | 1000, 1002, 1005 |
| `EI` | 40, 664–666, 673–674, 690–691, 695, 697, 700 |
| `EL` | 1000–1002, 1005 |
| `ES` | 38, 385, 641, 646, 651, 659, 665, 676, 684–685, 910 |
| `F$()` | 5, 26, 490, 608, 653, 833, 838 |
| `FN X()` | 6, 680, 750, 760 |
| `FN Y()` | 6, 680 |
| `G` | 860 |
| `GL` | 4–5, 300, 710–711, 878, 900, 905 |
| `GM` | 860 |
| `HR` | 305, 320, 360 |
| `HS$` | 305, 320, 322, 324, 326, 330 |
| `I` | 605, 870 |
| `J` | 5, 680, 750, 760 |
| `JX` | 680, 682, 760, 765 |
| `JY` | 680–682 |
| `K` | 305, 340–341, 350, 605, 614, 655–657, 664–665, 676–677, 711, 762 |
| `K$` | 340–341, 641, 651, 655, 657, 662–664, 668–671, 676, 695–696, 698, 760, 762, 765, 770, 775 |
| `L` | 15, 21–22, 306, 320, 324, 327, 360, 385, 490, 603, 609, 614, 626, 630, 658, 676–677, 711, 750, 755, 850, 878, 902, 920–921 |
| `M` | 750, 760, 765, 855, 860, 865, 870, 1005 |
| `M$()` | 5, 750, 755, 1005 |
| `MC` | 15, 302, 654, 660, 673, 712, 750, 755, 920 |
| `MK$` | 762, 1005 |
| `MM` | 20, 40, 664, 700, 711, 850, 855, 920 |
| `N` | 302, 327, 490, 603, 608, 611, 613, 621, 625, 628, 658, 677, 685, 830–831, 833, 835, 838, 840–843, 921 |
| `NM$` | 627, 653–654, 656–658 |
| `NP` | 5, 651, 900, 920 |
| `OP` | 4–5, 300, 710, 878, 900 |
| `OS` | 4, 300, 878, 900 |
| `OV` | 665, 674 |
| `P$` | 665–667 |
| `P0$` | 609, 648–649, 775 |
| `PC` | 712, 920 |
| `PF` | 10, 19 |
| `PK` | 5 |
| `PV` | 16–17, 682 |
| `Q` | 611, 616, 621, 710–712, 834, 855, 860, 865 |
| `QS` | 841–843 |
| `QT` | 841–842 |
| `R` | 300, 860 |
| `R()` | 5, 490, 603, 630, 658 |
| `RM` | 860 |
| `S` | 6, 651, 670, 690–691, 710, 712, 750, 755, 760, 762, 765, 775, 1005 |
| `SC` | 673, 712, 755, 920 |
| `SH` | 677, 685, 840–841 |
| `SL` | 833, 835, 837, 842–843 |
| `SN` | 5, 26, 611, 630, 651, 653, 659, 710, 833, 840–843, 878, 920 |
| `SW` | 21, 385, 921, 1005 |
| `T` | 22, 24, 750, 755, 760, 765, 850 |
| `T$` | 625–628, 651, 665, 669–670, 672–674 |
| `T1$` | 19 |
| `T2$` | 15, 19, 1005 |
| `T3$` | 19 |
| `TB` | 20, 22, 24, 34 |
| `TC` | 385, 654, 660, 665, 667, 673, 712, 831, 834, 837, 901, 910, 920–921 |
| `TM` | 20, 22, 24, 32 |
| `TN` | 5, 625, 627, 641, 658–659, 664, 677, 710, 833, 840–842, 878 |
| `TP` | 20, 33, 40 |
| `TS` | 20, 24, 31 |
| `TT` | 20, 24, 30, 38, 653, 656 |
| `TX` | 750, 760, 765 |
| `U()` | 5, 20, 40, 603, 614, 626, 630, 658, 665, 673–674, 691, 697, 700, 920 |
| `U$` | 605, 609, 611, 613–614, 625, 628 |
| `UA` | 651, 900, 920 |
| `V` | 651, 670, 690–691, 697–698 |
| `V$` | 605–606, 608, 658 |
| `W` | 750, 755 |
| `X` | 6, 833–835, 865, 870 |
| `X1` | 680, 750, 760 |
| `Y` | 6, 302, 831, 833–835, 865, 870 |
| `Z$` | 621 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BC` | 304 |
| `MC` | 302, 304, 330 |
| `TC` | 834–835 |
| `TP` | 27 |
| `TT` | 27 |
| `X` | 834–835 |
| `Y` | 302, 834–835 |
| `Z$` | 24 |

#### GROUP.BAZ (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `A` | 203, 205, 208 |
| `A$` | 518, 520 |
| `AK` | 25, 119–120 |
| `B` | 556–557 |
| `BC` | 600, 610, 675 |
| `C` | 243 |
| `C$` | 600 |
| `CL` | 208, 240, 242–243 |
| `CT` | 15, 66, 68–70 |
| `D` | 203, 205, 208 |
| `E$` | 122, 125, 136, 242–243 |
| `ED` | 61, 64, 652, 660, 662, 664, 668 |
| `F` | 5, 20, 25, 46, 137, 175 |
| `FC` | 31–32, 36, 40, 45, 62, 66–69, 71–72, 200–202, 205, 208 |
| `FN X()` | 602, 650, 663 |
| `FW$` | 10, 15 |
| `G1$` | 30, 62, 68, 70, 72, 221–222 |
| `G2$` | 30, 62, 68, 70, 72, 203, 210 |
| `GL` | 4–5, 10, 95, 100, 134, 147, 175, 556, 602 |
| `GR` | 20, 25, 60, 92, 109, 147, 557 |
| `GU` | 553, 602 |
| `HD` | 10, 68–69, 95, 100, 140, 147, 175, 600 |
| `I` | 35, 40, 45–46, 65–67, 69 |
| `J` | 72, 106, 141, 192, 194, 501, 504, 506, 518, 650, 675–676 |
| `JX` | 663–664, 666 |
| `K` | 35, 656–658, 660, 662, 664, 668, 670, 672 |
| `K$` | 185, 556, 656, 672 |
| `L` | 141, 220–222 |
| `LL` | 67, 69–70, 72, 202–203, 209–210 |
| `M` | 61, 64, 138, 140, 650, 663, 666, 676 |
| `M$()` | 61, 64, 602, 676 |
| `MB` | 602, 650–651, 657–658, 663 |
| `MC` | 600, 610, 675 |
| `MD` | 10, 100–101, 120, 132, 190, 205, 903, 905, 912 |
| `MK$` | 61, 64, 660 |
| `N$` | 25, 27, 30, 61–62, 64, 68, 75, 122, 125, 130, 134, 136, 138, 141, 194, 652, 668, 670, 672 |
| `NB` | 32, 35–36, 40 |
| `NR` | 31 |
| `NZ$` | 130, 909 |
| `OK` | 105, 190, 192, 500–501, 522 |
| `P` | 105–106, 205, 501, 504 |
| `P$` | 60, 68–69, 72, 130, 132, 170, 192, 501, 506, 514, 520 |
| `Q` | 660 |
| `R` | 65–67, 70, 74, 200–202, 205, 209 |
| `RC` | 30, 201–202 |
| `S` | 61, 64, 650, 657, 660, 664, 666–667, 675 |
| `SC` | 600, 675 |
| `SD` | 25, 28, 60, 100–101, 104, 106, 120, 125, 132, 141, 190, 194, 501, 516 |
| `SW$` | 10, 31–32, 40 |
| `T` | 5, 650, 667, 675 |
| `T$` | 208, 222, 240, 242 |
| `T1$` | 64, 75, 90–91, 93, 109, 552, 605, 612 |
| `T2$` | 64, 75, 90–91, 93, 109, 548, 550, 605, 612 |
| `T3$` | 64, 75, 554, 605, 612 |
| `TX` | 650, 664, 666 |
| `U1$` | 15, 20, 25, 60, 70 |
| `U2$` | 15, 25, 70 |
| `U3$` | 15 |
| `U4$` | 15, 25 |
| `U5$` | 15, 25 |
| `W` | 504, 506, 518 |
| `W$` | 32, 35, 40 |
| `W$()` | 30, 35, 40, 208 |
| `X` | 602, 676 |
| `X$` | 141 |
| `X1` | 650, 663 |
| `XA` | 901, 908–909, 913–914, 932, 934, 941–942, 944 |
| `XA$` | 908–909, 934 |
| `XB` | 913, 916–917 |
| `XB$` | 908, 930, 932, 934 |
| `XC$` | 952, 954, 956, 958 |
| `XD` | 902–903, 907, 912 |
| `XE` | 952, 954, 959 |
| `XF` | 102, 900–901, 913, 920 |
| `XG` | 952, 954, 956, 960 |
| `XH` | 908, 914, 932 |
| `XJ` | 907, 917, 925, 934, 944 |
| `XK` | 913 |
| `XL` | 102, 106, 132, 903, 910, 914, 916–917, 925, 930, 932, 934, 942, 944 |
| `XN$` | 907–908 |
| `XP$` | 104, 106, 130, 132, 514, 905, 913, 917, 920, 925, 934, 944, 950, 952 |
| `XS$` | 913, 920 |
| `XT` | 901, 913, 917 |
| `XU` | 520, 952, 954 |
| `XV` | 103, 130, 514, 900, 904–905, 910, 920, 940, 950, 962 |
| `XW` | 952, 958 |
| `XX` | 952, 954, 956, 959 |
| `XY` | 950, 952 |
| `XZ` | 952, 954 |
| `ZI` | 120, 900–901 |

#### FOGOPS.BAZ (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `AC$` | 100, 104, 116, 127, 200 |
| `AD` | 601, 611 |
| `AK` | 632–634 |
| `B` | 5, 639, 662–663, 770, 775, 845, 853 |
| `B2` | 32–33, 110–111 |
| `BC` | 10, 600, 755, 862 |
| `CM` | 32–33, 110–111 |
| `CT` | 31, 35, 104, 116, 126–127, 200, 206, 208, 880 |
| `D` | 750 |
| `DD` | 108, 110, 112, 120 |
| `DM` | 110–112 |
| `DS$` | 120 |
| `E` | 615, 847, 850, 852 |
| `EQ` | 635, 886, 905, 967–968 |
| `ER` | 615 |
| `F` | 5 |
| `FD$` | 32, 110 |
| `FK` | 600, 604–605 |
| `FN X()` | 8, 638, 750, 760 |
| `FN Y()` | 8 |
| `FO` | 607–608, 615 |
| `FT` | 606, 608, 849 |
| `FW$` | 29–30 |
| `GF` | 600, 603, 611 |
| `GL` | 4–5, 611, 620, 803, 870 |
| `GR` | 31, 35, 801, 854, 880 |
| `H$` | 112, 801 |
| `HD` | 5–6, 30, 32, 110, 600, 605–606, 611, 620, 630, 635, 803, 847, 870, 880 |
| `I` | 601 |
| `J` | 5, 750, 760 |
| `JX` | 760, 765 |
| `K` | 762 |
| `K$` | 662–663, 750, 760, 762, 765, 770, 775, 845, 853 |
| `KM` | 32–33, 110–111 |
| `L` | 615, 750, 755, 850, 852 |
| `M` | 106, 127, 202, 605–606, 638, 661, 750, 760, 765, 841 |
| `M$` | 106, 127, 202, 638, 762, 841 |
| `M$()` | 7, 106, 127, 202, 638, 750, 755, 841 |
| `MC` | 10, 600, 611, 755, 862 |
| `MD` | 630, 636, 640, 880, 886, 903, 905, 964–965 |
| `N` | 113–114, 116, 126, 206, 208, 214, 800 |
| `NM$` | 114, 116, 120, 206, 208, 210, 601–602, 604–606, 609, 632, 634, 648, 660–661, 841, 843, 882 |
| `NZ$` | 634, 882, 909 |
| `OP` | 5, 31, 35–36, 100, 112, 116, 122, 800, 880 |
| `PV` | 660, 665, 851 |
| `PX` | 635, 640–641, 886, 905, 965, 967–968 |
| `Q` | 6, 600–601, 611, 620, 630, 800, 802, 856 |
| `QM` | 32–34 |
| `RC` | 800–801 |
| `RF` | 801, 803, 854 |
| `RM` | 610, 635–636, 639 |
| `S` | 7, 102, 108, 127, 202, 204, 600, 638–639, 661, 664, 750, 755, 760, 762, 765, 775, 841, 860, 862 |
| `SC` | 600, 755, 862 |
| `SD` | 31–32, 34, 102, 108, 120, 210, 600–601, 605–606, 610, 632, 635–636, 661, 880 |
| `SE` | 600–601 |
| `SK` | 127, 841 |
| `SM` | 31, 34 |
| `SS$` | 120, 122, 210 |
| `ST` | 34, 108, 127, 204, 800–802, 840–841, 845, 850 |
| `T` | 5, 660–661, 750, 755, 760, 765 |
| `T1$` | 15, 34, 104, 108, 116, 127, 200, 208, 604, 638, 648, 840–841, 843, 847, 890 |
| `T2$` | 15, 34, 106, 108, 116, 127, 202, 208, 605, 638, 648, 840–841, 843, 847, 852, 890 |
| `T3$` | 15, 34, 106, 108, 116, 127, 202, 208, 605, 638, 649, 840–841, 843, 852, 890 |
| `TC` | 600, 620 |
| `TF` | 600, 611, 856 |
| `TX` | 750, 760, 765 |
| `U$` | 609 |
| `U1$` | 29, 31, 112, 114, 206, 631–632, 801 |
| `U2$` | 29, 114, 206, 631–632 |
| `U3$` | 29, 631 |
| `U4$` | 29, 631–632 |
| `U5$` | 29, 35, 114, 631–632, 880 |
| `W` | 750, 755 |
| `W1$` | 32, 110 |
| `W2$` | 32, 110 |
| `W3$` | 32, 110 |
| `W4$` | 32, 110 |
| `W5$` | 32, 110 |
| `W6$` | 32, 110 |
| `X` | 8, 638 |
| `X1` | 15, 750, 760 |
| `X2` | 15 |
| `X3` | 15 |
| `XA` | 901, 908–909, 932, 934, 941–942, 944 |
| `XA$` | 908–909, 934 |
| `XB$` | 908, 930, 932, 934 |
| `XC$` | 952, 954, 956, 958 |
| `XD` | 902–903, 907 |
| `XE` | 952, 954, 959 |
| `XF` | 900–901 |
| `XG` | 952, 954, 956, 960 |
| `XH` | 908, 932 |
| `XJ` | 640, 904, 907, 934, 944, 965, 967 |
| `XL` | 637, 640–641, 903–904, 910, 930, 932, 934, 942, 944 |
| `XN$` | 907–908 |
| `XP$` | 904, 934, 944, 950, 952, 964–965, 967–968 |
| `XT` | 901 |
| `XU` | 952, 954 |
| `XV` | 603, 611, 630, 633–634, 639, 645, 882, 888, 900, 904–905, 910, 940, 950, 962, 964–965 |
| `XW` | 952, 958 |
| `XX` | 952, 954, 956, 959 |
| `XY` | 950, 952 |
| `XZ` | 952, 954 |
| `Y` | 8 |
| `Z$` | 860, 862 |
| `ZI` | 630–632, 634, 880, 900–901 |

#### HELP.BAZ (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `A` | 14 |
| `A$` | 7, 11, 13, 15, 200 |
| `B` | 6, 41, 71 |
| `B$` | 200 |
| `BC` | 6, 8–9, 30, 70 |
| `C` | 21, 27, 50 |
| `CL$` | 6, 8, 13, 25, 30, 35, 70, 90 |
| `D$()` | 7 |
| `DD$` | 200–202 |
| `GL` | 4, 6 |
| `HD` | 6, 200, 401 |
| `HR` | 12–15, 18, 21, 60 |
| `I` | 13, 201–202 |
| `K` | 6, 40–41, 50 |
| `K$` | 40–41, 71 |
| `L` | 20–21, 25, 27, 30 |
| `LT` | 14–15 |
| `MC` | 6, 8, 30, 70 |
| `N` | 7–8, 14–16, 18, 30 |
| `NR` | 10, 12, 14 |
| `OK` | 9, 202 |
| `OP` | 10, 400 |
| `Q` | 4–6, 90, 999 |
| `SE` | 200, 204 |
| `SL` | 200–201, 204 |
| `T` | 9 |
| `T$` | 9–10, 21, 24–25, 27, 35, 70, 1002 |
| `V` | 18, 30, 60 |
| `W` | 18, 30 |
| `Y` | 8 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BC` | 9 |
| `D$()` | 9 |
| `MC` | 8–9, 35 |
| `Y` | 8 |

#### DISKOPS.BAZ (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `A$` | 98, 322, 325, 330, 350, 587, 641, 681–682, 686–687, 695–696 |
| `AA` | 551, 553 |
| `AB` | 551, 553 |
| `AC` | 422–423, 466 |
| `AL` | 272, 417, 451, 460, 462, 464 |
| `B$` | 322, 325, 330, 350, 587, 641 |
| `BC` | 10, 15, 88, 96, 106, 391, 399, 425, 685, 712, 744, 750, 778 |
| `BL` | 140, 170, 173, 741, 745 |
| `BR` | 140, 170, 173, 741, 745 |
| `BV` | 582–584 |
| `CF` | 92, 680, 685, 687 |
| `CL` | 722–723 |
| `CL$` | 290, 380, 404–405, 703, 711–712 |
| `CX` | 28, 36, 38, 125, 137–138, 733–734, 772, 774 |
| `CY` | 28, 36, 38, 125, 137–139, 733–734, 772, 774 |
| `D` | 132, 137, 180, 260, 270–272, 691–692, 792–794, 991 |
| `D$()` | 38, 96, 98, 140, 172, 700–701, 704 |
| `DC` | 681, 688, 700, 703, 990 |
| `DD$` | 641–642, 644 |
| `DF` | 408, 410, 430, 434, 440, 485 |
| `DG` | 300, 390–391, 421, 423, 434, 476, 481, 485, 1001, 1015–1016, 1019 |
| `DM` | 683, 792–793 |
| `DT$` | 275, 290, 320, 325, 332, 353, 394–395, 1015–1016 |
| `DV` | 96–97, 120, 180, 270, 300, 320, 322, 325, 330, 350, 391, 398, 410, 415–417, 419–420, 422, 428, 430, 609–612, 614, 618, 640–641, 648, 680, 1003 |
| `E` | 426, 469–470, 474, 1000, 1002, 1023–1025 |
| `EL` | 1000, 1002–1004 |
| `FA` | 448–449 |
| `FC` | 325, 332, 400 |
| `FD` | 434–435, 437, 443, 446–448 |
| `FG` | 5, 7, 92, 100, 105, 687 |
| `FM()` | 4, 455, 696, 794 |
| `FN B()` | 681, 683–685, 695 |
| `FN X()` | 200, 705 |
| `FN Y()` | 200, 705 |
| `FR$` | 275, 290, 320, 325, 332, 353, 1016 |
| `G$` | 398–399 |
| `GD` | 271, 320, 415, 420, 422, 426, 431, 451–453, 455–456, 466, 470, 474, 580–581, 640 |
| `GL` | 4, 6–7, 496, 498 |
| `GS` | 6, 96–97, 498 |
| `HD` | 4, 7, 92, 432, 445–446, 455, 464, 485, 496–497, 609, 614, 680–681, 691, 700, 950, 991, 1002 |
| `HD$` | 300, 380, 385, 496 |
| `I` | 139–140, 146, 148–149, 325–326, 330, 350–351, 360, 412, 443, 642, 644 |
| `IG` | 5, 490 |
| `IM` | 5–6, 8, 93, 321, 450, 485, 580, 685, 700, 703, 950, 1000, 1003 |
| `J` | 7, 130, 136, 200, 240, 424, 721–722, 755, 770 |
| `K` | 130, 132–135, 230, 232, 325, 350–351, 360, 552, 684, 721, 723–727, 755, 758, 762, 765, 768, 780 |
| `K$` | 125, 133, 230, 424, 721, 750, 755, 758 |
| `KP` | 133 |
| `KY$` | 609, 644, 680 |
| `L` | 98, 106, 552, 684, 687, 696–697, 701–702, 722–723 |
| `LM` | 446–447 |
| `LT` | 446, 448–449 |
| `M` | 92, 412, 442, 444, 465, 482, 490, 495, 750, 756, 762, 765 |
| `M$` | 412, 442, 444, 465, 482, 490, 495, 758 |
| `M$()` | 98, 115, 149 |
| `MC` | 10, 15, 88, 96, 106, 270, 391, 399, 425, 685, 712, 744, 750, 752, 778 |
| `MT` | 96, 100, 422, 466, 683 |
| `N` | 105, 200, 552, 690, 712 |
| `N$` | 330, 350–351, 360, 363 |
| `ND` | 695–696 |
| `OK` | 320, 398, 415, 418, 420–421, 430–431, 434, 436, 445, 447, 450–453, 456, 550–551, 580–581, 584, 586–587, 609, 614, 640, 644, 680 |
| `OP` | 6, 8, 97 |
| `OX` | 28, 125, 200, 202, 730–734, 756, 772, 774 |
| `OY` | 28, 125, 200, 204, 730, 733–734, 756, 772, 774 |
| `P()` | 96, 98, 105, 108, 476, 690, 1018 |
| `PA` | 728, 740, 758, 760, 762, 765, 768, 770, 774, 776, 778 |
| `PA$` | 687, 690 |
| `PD` | 4, 120, 609, 612, 648, 995 |
| `PE` | 758, 760, 768, 770, 780–781 |
| `PH` | 421–422, 425–427, 429, 466–467, 471, 756, 770, 774 |
| `PS` | 750, 756, 785 |
| `PT` | 720, 724–728, 731–732, 740–741, 744–746, 750, 752, 778, 785 |
| `PW` | 750, 756, 785 |
| `PX` | 756 |
| `Q` | 5–6, 88, 96, 321, 404, 498–499, 1000 |
| `QS` | 140, 146, 172, 485, 492 |
| `RD` | 417, 460, 462, 464 |
| `RF` | 425, 435, 440, 498 |
| `RT$` | 272, 416, 452–453, 456, 696 |
| `S` | 120, 130, 133–135, 139–140, 146, 148, 170, 402, 412, 414, 419, 428, 433, 442, 444, 465, 482, 485, 490, 492, 495, 720–721, 725–728, 740–741, 744, 752, 755, 762, 765, 768, 778 |
| `S$()` | 96, 98, 412, 442, 444, 465, 482, 490, 495, 720, 732, 745–746, 750, 785 |
| `SA` | 455, 689, 991 |
| `SC` | 270, 685, 744, 752, 778 |
| `SE` | 641, 646 |
| `SL` | 641–642, 646 |
| `T` | 110 |
| `T$` | 106, 391, 394 |
| `T1$` | 15, 408, 410, 422, 427, 430, 440, 465–466, 469–471, 474, 490, 495, 1015–1016, 1023–1025 |
| `T2$` | 15, 408, 410, 415–417, 419, 421, 423, 427, 432, 434, 436, 440, 450–451, 465, 470–472, 474, 490, 495, 581, 584, 1017, 1019 |
| `T3$` | 15, 408, 410, 419, 423, 427, 432, 434, 436, 440, 465, 467, 470–471, 480, 490, 495, 1017, 1019 |
| `TC` | 115, 148, 265, 290, 380, 404, 685 |
| `TD` | 271, 414, 416–417, 419–420, 422, 428, 430–432, 434, 437–438, 440, 445–448, 451, 460, 462, 466, 586–587, 1018–1019 |
| `TR` | 424–427, 470, 474 |
| `U` | 6, 447, 456, 696 |
| `UD` | 4, 6, 385, 450, 455, 464, 691, 991 |
| `V` | 404, 447, 453–454 |
| `V$` | 701, 703 |
| `VN$` | 275, 290, 320, 325, 330, 350, 363, 391, 1015–1016 |
| `X` | 260, 681, 705, 746 |
| `Y` | 140, 172, 705, 712, 746 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BC` | 106, 713 |
| `BL` | 704, 746 |
| `BR` | 704, 746 |
| `D$()` | 110 |
| `MC` | 106, 712–713 |
| `X` | 260, 746 |
| `Y` | 704, 712, 746 |

#### INFO.BAZ (CFSD512)

| Identifier | BASIC lines |
| --- | --- |
| `A$` | 9–11, 42, 48–49, 52, 200, 372–373 |
| `AD` | 322, 325–326, 340 |
| `AG` | 6, 9, 12, 902 |
| `AK` | 43 |
| `B$` | 9–10, 42, 48–50, 52, 200, 300, 372, 374 |
| `BC` | 7, 60, 65, 110–111 |
| `C` | 32–33, 201–202, 322, 366, 373–374 |
| `C$` | 42–43 |
| `CL$` | 12, 15, 38, 40, 49, 65, 110, 902 |
| `CN$` | 38–40, 47 |
| `CS` | 320, 370–371 |
| `CU$` | 11, 87 |
| `CX` | 65, 75, 80, 85, 87, 900 |
| `CY` | 65, 75, 80, 86–87, 900 |
| `D` | 360 |
| `D$()` | 11 |
| `DD$` | 200–202, 210, 212 |
| `DR` | 6, 13, 200, 300, 372 |
| `ER$` | 13, 27, 60, 300, 302, 1000 |
| `F` | 17, 210 |
| `FM$` | 15, 210 |
| `FT$` | 300, 304 |
| `G` | 300, 302, 304, 308, 371–372 |
| `G$` | 18, 300, 304, 371 |
| `GL` | 4, 6–7, 902 |
| `H` | 360 |
| `H$` | 42 |
| `HD` | 7, 11, 42, 46, 902 |
| `HI` | 320, 323, 326, 340 |
| `I` | 7, 9, 11, 14, 18, 28–33, 39, 64, 201–202, 210, 212, 373–374 |
| `J` | 7, 65, 70, 75 |
| `J1` | 52, 57, 360 |
| `K` | 322–324 |
| `K$` | 70 |
| `KY$` | 10, 29, 202 |
| `LB` | 212, 308, 310 |
| `LN` | 322–324, 326–327 |
| `LO` | 320, 325, 340 |
| `LS` | 308, 310 |
| `MC` | 7, 60, 110 |
| `N` | 110 |
| `NG` | 16, 300, 304, 310 |
| `NM$` | 7–9, 15, 35–36, 38, 49 |
| `OK` | 13, 15, 200, 210, 300, 310 |
| `P` | 320–321, 323–324, 327, 370, 373 |
| `P$` | 31, 33–36, 41, 43, 58, 64 |
| `Q` | 4–7, 12, 40–41, 111, 902, 999 |
| `S` | 370–373 |
| `SE` | 200, 204 |
| `SG` | 212, 300 |
| `SL` | 200–201, 204 |
| `SZ` | 16, 310, 321, 323–324 |
| `T` | 111 |
| `T$` | 14–15, 340, 350–351 |
| `TY` | 14, 17, 210 |
| `V` | 16, 25, 30, 322, 340, 360, 366 |
| `V$` | 16, 25, 30, 36, 300, 302, 304, 340, 360 |
| `V1` | 30 |
| `X` | 65, 75, 80, 111, 371–372 |
| `XA` | 44, 48–50, 52, 55–57 |
| `XD` | 45–47 |
| `XF` | 41, 44 |
| `XH` | 48, 50 |
| `XL` | 38–39, 45, 50, 52, 56–58 |
| `XN$` | 47–48 |
| `XP$` | 52, 57–58 |
| `XT` | 44, 50, 52 |
| `Y` | 35, 59, 64, 75, 80, 110, 371–372 |
| `Z` | 27, 29–30 |
| `ZI` | 41–44 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BC` | 111 |
| `D$()` | 111 |
| `MC` | 12, 110–111 |
| `X` | 111 |
| `Y` | 110 |

#### UTIL.BAS (CFUTILS)

| Identifier | BASIC lines |
| --- | --- |
| `A$` | 9, 640, 681–682, 686–687, 1112 |
| `B$` | 640, 1112 |
| `BA$` | 1100–1101, 1172, 1174 |
| `BC` | 10, 15, 106, 448, 685, 750, 778 |
| `BK$` | 1100–1101, 1124 |
| `CF` | 7, 680, 687 |
| `CL$` | 702 |
| `CO` | 100 |
| `CX` | 28, 36, 38, 125, 138, 422, 426, 772, 774 |
| `CY` | 28, 36, 38, 125, 138–139, 422, 426, 772, 774 |
| `D$()` | 9, 38, 140, 170, 700, 703 |
| `DC` | 462, 467, 681, 688, 700, 702, 990, 1006, 1132, 1170, 1190, 1200 |
| `DD$` | 640, 642, 644, 1110, 1112 |
| `DV` | 460, 609–612, 614, 618, 640, 648, 680, 1003, 1106, 1112, 1114, 1120, 1126, 1176 |
| `EM$` | 1136 |
| `ER` | 420, 441, 450 |
| `EX` | 1106, 1172, 1174 |
| `F$` | 1100–1102, 1114, 1130, 1172, 1174, 1176 |
| `FG` | 4, 100, 105 |
| `FK$` | 1100–1101, 1106 |
| `FN B()` | 681, 683–685 |
| `FN X()` | 200, 705 |
| `FN Y()` | 200, 705 |
| `G` | 120, 510, 1100, 1108, 1126, 1188 |
| `GE` | 1190, 1192 |
| `GL` | 4, 6, 8, 490 |
| `GP` | 1001, 1100, 1188 |
| `GR` | 1112 |
| `HD` | 4, 6–8, 460, 462, 496, 609, 614, 680–681, 700, 950, 1002, 1188 |
| `HE` | 648, 952 |
| `I` | 139–140, 146, 148–149, 642, 644, 1110, 1112 |
| `IP` | 1100, 1112, 1114, 1120, 1130, 1132, 1170, 1194 |
| `J` | 6, 130, 138, 200, 240, 424, 426, 755, 770 |
| `K` | 130, 132, 134–136, 230, 232, 424, 428, 430, 432, 684, 755, 758, 762, 765, 768, 780 |
| `K$` | 125, 230, 422, 432, 750, 755, 758 |
| `KY$` | 460, 609, 644, 680, 1106, 1122, 1124 |
| `L` | 9, 106, 684, 687, 700, 702 |
| `LV` | 1000, 1002–1004, 1006, 1008 |
| `M` | 8, 490, 495, 750, 756, 762, 765, 1104, 1116, 1185 |
| `M$` | 490, 495, 758, 1104, 1116, 1185 |
| `M$()` | 9, 115, 149 |
| `MC` | 10, 15, 106, 448, 685, 750, 752, 778 |
| `MS$` | 420, 442, 452, 460, 462, 464, 1006 |
| `MT` | 100, 683 |
| `N` | 105, 200, 690, 1136, 1138, 1140 |
| `OK` | 460, 609, 614, 640, 644, 680, 1106, 1122, 1124 |
| `OU$` | 1130, 1132 |
| `OX` | 28, 125, 200, 202, 422, 756, 772, 774 |
| `OY` | 28, 125, 200, 204, 422, 756, 772, 774 |
| `P()` | 9, 105, 108, 690 |
| `PA` | 758, 760, 762, 765, 768, 770, 774, 776, 778 |
| `PA$` | 687, 690 |
| `PD` | 4, 609, 612, 648, 995 |
| `PE` | 758, 760, 768, 770, 780–781 |
| `PH` | 756, 770, 774 |
| `PR$` | 1134, 1138 |
| `PS` | 750, 756, 785 |
| `PT` | 750, 752, 778, 785 |
| `PW` | 750, 756, 785 |
| `PX` | 756 |
| `Q` | 5 |
| `QS` | 140, 146 |
| `R$` | 1134, 1138 |
| `RN` | 441–442, 462, 464 |
| `S` | 120, 132, 134, 139–140, 146, 148, 170, 490, 492, 495, 510, 752, 755, 762, 765, 768, 778, 1104, 1106, 1116, 1185, 1188 |
| `S$()` | 9, 490, 495, 750, 785, 1104, 1116, 1185 |
| `SC` | 685, 752, 778 |
| `SE` | 640, 646 |
| `SL` | 640, 642, 646 |
| `T` | 110 |
| `T$` | 106, 420, 430, 432, 440–442, 448, 452 |
| `T1$` | 15, 420, 450, 490, 495, 1102 |
| `T2$` | 15, 420, 452, 490, 495, 1102, 1114, 1126, 1132, 1176, 1186, 1192 |
| `T3$` | 15, 420, 490, 495, 1102, 1114, 1126, 1176, 1184, 1186, 1192, 1194 |
| `TC` | 115, 685 |
| `UD` | 4–5 |
| `UG` | 5, 120, 1188 |
| `V$` | 700, 702, 1136, 1138, 1202, 1204, 1206, 1208, 1210, 1212, 1214, 1216, 1218, 1220, 1222, 1224, 1226, 1228, 1230, 1232, 1234 |
| `W$` | 1100–1101, 1130, 1174, 1200 |
| `WK$` | 1100–1101, 1122 |
| `WS` | 1100, 1126, 1176, 1192, 1194 |
| `X` | 140, 170, 681, 705 |
| `Y` | 140, 170, 705 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BC` | 106 |
| `CX` | 1202 |
| `CY` | 1202 |
| `D$()` | 110, 170 |
| `MC` | 106 |
| `OF` | 1224 |
| `PC` | 1224 |
| `SH` | 1224 |
| `T` | 1232, 1234 |
| `TC` | 1224, 1230 |
| `X` | 703, 1204, 1206, 1208, 1210, 1212, 1214, 1228 |
| `Y` | 703, 1204, 1206, 1208, 1210, 1212, 1228 |

#### FOGDAT.BAS (CFUTILS)

| Identifier | BASIC lines |
| --- | --- |
| `Q` | 4–5, 1000 |
| `T$` | 6 |
| `UD` | 4–6 |

#### ERRCODE.BAS (CFUTILS)

| Identifier | BASIC lines |
| --- | --- |
| `Q` | 4–5, 1000 |
| `T$` | 6 |
| `UD` | 4–6 |

#### FOGHELP.BAS (CFUTILS)

| Identifier | BASIC lines |
| --- | --- |
| `A$` | 100, 110, 150 |
| `D` | 70, 80, 90, 120, 270 |
| `ER` | 9000 |
| `F` | 120, 140, 160, 270 |
| `I` | 210–213, 220, 225, 240, 250, 260 |
| `P` | 210–213, 220 |
| `R$` | 190, 200, 225, 230, 260 |
| `T$` | 220, 225, 240, 250, 260 |

#### FHEDIT.BAZ (CFUTILS)

| Identifier | BASIC lines |
| --- | --- |
| `A$()` | 5, 208, 230, 400, 425, 431, 436, 450–451, 453, 470, 505, 512, 515, 541, 551–552, 562–564, 573–575, 587, 592–593, 640–642, 804, 806 |
| `AL` | 100, 120, 124–125, 250, 400, 404, 410, 426–427, 430–431, 435–436, 450–451, 453, 470, 500, 505, 510, 512, 515, 520–521, 530–532, 540–541, 550–552, 560–561, 563–564, 570–572, 574–575, 580, 585, 587, 591–593, 800, 805 |
| `AP` | 100, 400, 405, 424–425, 470, 502, 505, 512, 515, 541–542, 551–552, 585, 587, 593, 805 |
| `B` | 5, 110–113, 140 |
| `BC` | 206, 208, 230, 232, 250, 252, 405, 431, 436, 710, 712, 721, 805, 1010 |
| `BT` | 100, 110, 113, 140 |
| `C$` | 100, 127 |
| `C1` | 8623, 8625 |
| `CA` | 591–592 |
| `CF` | 7–9, 901 |
| `CF$` | 9, 901–902 |
| `CH$` | 400, 402, 405 |
| `CL$` | 100, 206, 208–209, 230–231, 252, 321, 431, 436, 806 |
| `CX` | 100, 117–119, 130, 132, 134–135, 424, 910 |
| `CY` | 100, 117–119, 130, 132, 134–135, 420, 910 |
| `D$()` | 5, 119, 202–203, 480 |
| `DR` | 5, 621, 902, 1001, 1010, 8500, 8510, 8600, 8604, 8620 |
| `E` | 206–207 |
| `EE` | 1010, 1020 |
| `EL` | 1010, 1020 |
| `EP` | 100, 151, 161, 180, 198, 201, 204, 207, 209, 260, 262, 264, 330, 341, 344, 8504–8506, 8508, 8561, 8626–8627 |
| `FL` | 100, 402, 410, 427, 440, 445, 471, 805 |
| `FN X()` | 5, 115 |
| `FN Y()` | 5, 115 |
| `FW` | 100, 621, 623, 1000–1001, 1010, 1020, 8500, 8524, 8540, 8580, 8600, 8609, 8620, 8628, 8690 |
| `GL` | 4–5, 7, 901 |
| `HC` | 7–8, 151, 161, 195, 198, 201, 204, 209, 260, 301, 8503, 8524, 8540, 8603, 8609, 8622, 8624, 8628 |
| `HD$` | 205–206 |
| `HH$` | 8511, 8560, 8605, 8700 |
| `HR` | 198, 206–207, 230, 260, 262, 264, 642, 8504 |
| `HS` | 204–206, 209, 8503–8505, 8511, 8515, 8561, 8603, 8622, 8624, 8627 |
| `HS$` | 205, 207–208, 264, 8502, 8505, 8521, 8523, 8561, 8602, 8606, 8608, 8621, 8627, 8700–8701, 8750–8752 |
| `HV` | 100, 209, 230, 310, 320, 330, 340, 423, 600, 620 |
| `J` | 5, 115 |
| `JX` | 115–117 |
| `JY` | 115–117 |
| `K` | 205, 590, 711 |
| `K$` | 110, 113, 121–124, 126–127, 322–323, 346–347, 581–583, 585–587, 590, 593, 722–725 |
| `K1` | 8623–8625 |
| `L` | 206–208, 230, 262, 264, 480, 622–623, 640–642, 711, 804–806 |
| `LL` | 8515–8517, 8700–8702 |
| `MC` | 201, 204, 206, 208–209, 230–232, 252, 405, 431, 436, 710, 712, 721, 805, 1010 |
| `ML$` | 195, 205, 209, 230–231, 321, 8605 |
| `MM` | 100, 198, 313, 326, 333, 335 |
| `MP` | 100, 117–120, 410, 427, 807 |
| `N` | 200, 252 |
| `NC` | 8508–8510, 8512, 8605, 8701, 8751 |
| `NG` | 8510, 8604 |
| `NL` | 420, 423, 425, 427, 450–451, 453, 470, 521, 532, 561–564, 572–575, 585 |
| `NN` | 8510, 8521–8523, 8604, 8606–8608 |
| `NR` | 8500–8501, 8503, 8510, 8600–8601, 8604, 8620, 8622–8623 |
| `NS` | 8510, 8517, 8524, 8604, 8609, 8702 |
| `O$()` | 5, 208, 230, 640, 642, 804 |
| `OB` | 5, 901, 910 |
| `OK` | 150, 160, 171, 181, 300, 311–312, 324–325, 331–332, 342–343, 348–349, 450–452, 521–522, 532–533, 561, 572, 720, 723–724, 726, 900, 910, 1020, 8500, 8511, 8524, 8540, 8560–8561, 8580, 8600, 8609, 8620, 8628, 8690 |
| `OP` | 332, 343, 349, 8506–8508, 8512–8514, 8561 |
| `P0$` | 310, 320, 330, 340, 350, 452, 562–563, 573–574, 592, 600, 8580, 8690 |
| `PC` | 710, 712 |
| `PG` | 7, 151, 161, 170–171, 180–181, 198, 201, 204, 206–207, 209, 301, 313, 326, 333, 344, 349, 8504, 8512–8514, 8561 |
| `PP` | 8512–8514, 8517, 8520, 8605, 8701–8702, 8751 |
| `Q` | 7, 198–199 |
| `R$` | 621, 642, 8500, 8522, 8524, 8540, 8600, 8607, 8609, 8620, 8628, 8701, 8751–8752 |
| `RB` | 100, 111–112 |
| `SC` | 321, 345, 355, 400, 436, 710, 712, 8585, 8695 |
| `SP` | 8513–8515 |
| `SV` | 100, 209, 230, 440, 453, 564, 575, 620, 623, 720, 726, 800, 804–805 |
| `T` | 200 |
| `T$` | 201, 204, 209, 250–251, 355, 453, 641–642, 710–712 |
| `TC` | 200, 321, 345, 400, 436, 710, 712, 902, 8585, 8695 |
| `TK` | 100, 400, 410, 427, 440, 445, 471, 805 |
| `TY` | 404–405, 420, 430–431, 435–436, 805–806 |
| `UI` | 100, 200, 313, 326, 333, 335 |
| `V` | 8623–8624 |
| `X` | 5, 202–203, 300, 910 |
| `XE` | 100, 206–207, 230, 423, 450–451, 531, 563, 571, 574, 585, 591, 622, 641 |
| `Y` | 5, 202–203, 252, 300, 910 |
| `Z` | 6 |

Literal artwork substitutions

| Identifier | BASIC lines |
| --- | --- |
| `BC` | 253 |
| `D$()` | 200, 300 |
| `MC` | 252–253 |
| `X` | 480 |
| `Y` | 252, 480 |

## Appendix B. Support files and Utilities

#### What is on each disk?

**HOME** carries the Loader, browser and swapped modules, the two native installation files, the protected BIN launcher, the palette chart, drawing and Help data, error table, configuration, three swap files, the default font and other viewable fonts and pictures. The module can check its own runtime state without opening the Utilities disk.

**CFUTILS.DSK** carries `UTIL.BAS`, `FOGDAT.BAS`, `ERRCODE.BAS`, `FOGHELP.BAS` and `FHEDIT.BAZ`. Use Utl from an eligible SD HOME or the opposite-side mapping with physical HOME. You can also mount the companion separately as a Disk BASIC disk. The legacy Ctrl+Help route expects the Help editor on the paired drive. Starting `UTIL.BAS` deliberately enters the utility launcher and its own BASIC program. The launcher distinguishes the prior DOS default, the Utilities disk and the detected HOME disk instead of assuming they are one number.

| Resource | Purpose |
|---|---|
| UTIL.BAS | Find HOME and present tool choices. Error decoding reads the shipped table. Generate actions explicitly prepare working/backup files, check output and install a replacement where appropriate. |
| FOGDAT.BAS, ERRCODE.BAS | Small packaged launchers for the corresponding Utility tasks. Use these installed wrappers when tracing what happens from the companion disk. |
| FOGHELP.BAS | Build the entire 37-byte-record Help file. Editing an existing topic is the distinct FHEDIT workflow. |
| FOG.USR | Historical resource with the `FOGUSR1` signature. Current HOME media omit it. The live USR routines are embedded Loader bytes. |
| PAL.BIN | 68 payload bytes at $0E00, 78 as a Disk BASIC load file. Receives the chart values at $0F00. Its execution depends on the display/speed setup at the call site. *Provenance:* an adaptation of the machine-language routine by Dale Lear and Rick Adams, "Color Chart for the CoCo 3" (Appendix H). Included with Rick's permission. Not covered by the MIT License. |
| FOG.FNT, COCO3.FNT, IBM.FNT, HIR.FNT, KAT.FNT | Default and selectable font payloads. Live glyphs at $F09D. The reference image carries 768-byte or 1,024-byte payloads plus Disk BASIC framing. |
| LOTUS.PM4 | Viewable 4,608-byte picture load at $0E00. Startup does not require it. |
| LAUNCH.BIN | Protected BIN-launch code, 593-byte payload with separate framing. Consumed only by the explicit route in section V.4. |

When a generator prepares `FOGDAT.TMP` or `ERRCODE.TMP`, its temporary file is disk data, just like the `.BAK` it may keep. The regular desktop reads the shipped resource directly. You need the generator only when you intend to author or replace the resource. The `release reference` documents the installed resources and the boundaries for work on them.

#### Identifying code in a checkout

Use the live BASIC listings and assembly listed in the build note (Appendix G). Lines 2 in the maintained applications contain the module marker. Standalone build notes and the archived pair help you tie listings to media. Some other source files are examples or retained variants. The old SDCMAN code, for instance, placed jump entries at `$791B` and owned space that overlaps the present gateway. Its calling addresses must not be used on the live mapped desktop. Similarly MOD is a routine template, SUNRISE is a separate graphics demonstration, and the reserved empty drawing index keeps the remaining resource numbers stable without requiring cassette support.

## Appendix C. Limits you can run into

| What you observe | What the current program can establish |
|---|---|
| HOME won't start or fails on an apparently read-only operation | Startup can write FDRV.SWP. A drive change can write the mark header. The file-system requirement applies even before Copy or Save. |
| Utl opens the wrong location or cannot open the image | Check Home Path and where the pair is installed. An SD cwd reached later by browsing has no bearing on the shortcut. Physical HOME follows the configured opposite-side button and does not mount an SD image. |
| GetPath returns an unexpected directory | It reconstructs the controller cwd and joins a mounted filename. It cannot prove where an arbitrary pre-existing mount came from. |
| FOGOPS reports an existing destination | Skip continues without touching that destination; Cancel ends the batch. Both preserve completed transfers. Other operation errors can still return HOME. |
| A disk operation fails midway | Preserve the source and inspect the disk state before assuming a complete rollback. Partial-write behavior depends on the operation and DOS/media failure. |
| A collection lists an item that won't open | A collection references directories, images and filenames. Changing the image or moving the file can invalidate the reference while leaving the collection readable. |
| Help keys differ by module | SETUP 130 includes F1; consult the named module for aliases and the Ctrl+Help route. |
| A failed theme save keeps the edit but loses the latest name | The failure handler returns to the editing session. A new name is collected on the next Apply. Actual media failure and its possible partial write were not established by the injected test. |
| THEME won't change slot or open Colors during an edit | These actions are gated while ES is true. Finish or cancel the edit at its current level. |
| Clean-exit `?MEM` looks healthy but a native request refuses | Check the stack/array guard on the affected route. A final BASIC reading cannot show earlier nesting or temporary string pressure. |

The tested hardware, emulator-only checks and remaining uncertainties are recorded in the build note (Appendix G). `ROADMAP` is the separate place to look for proposed behavior.

## Appendix D. Finding your way through a routine

#### Trace one action instead of scanning the whole listing

Suppose a mouse click opens a mounted image. First find the input loop at FOG 132. Follow the hit test at 200 and 298. The native call at 175 sets the operation and action, then reads status and `HM`. For a folder the native branch starts a child directory listing. For an image it stages and tracks a mount. Follow the successful mount flag to 130, where the old pointer and selection outline are erased. Finally follow 249 and 195 back into drive selection. That trace identifies where a display change, a hardware change and a durable path change actually happen.

A Rename has a different useful trace. At 625 identify the old cached name and the editable copy. At 638 identify the only statement that changes the directory. Then follow both 1000 for ROM rejection and 791 for success. A slot variable altered during a repaint does not necessarily belong to the editor. If you put a new call between `TY=OF` and `OF=TY`, check the whole branch, including calls into the native presenter. This is faster than debugging a selection that jumps one page only when a mounted image is open.

For SETUP–THEME work, list the three copies of a color you care about: the saved active setting in FOG.CFG, the live shade table for SETUP and the working preview/editor value. Follow the packet bit that says when to adopt. For a Help or chart return, ask which screen area the overlay actually damaged. A saved pixel patch has value only as long as the pixels underneath and the palette roles still belong to that view.

#### Reading material by subject

| Question | Where to start |
|---|---|
| Which module and line execute? | Sections III.2 to III.4, III.10 and the alphabetical variable index in Appendix A. The BASIC listings are under `SRC512`. |
| Who owns an address during this call? | Sections V.1, V.2 and V.4, `MEMORY512`, and the mapped routine in `the native source directory`. |
| What does stock BASIC do with a graphics command? | Tandy's *Super Extended Color Basic for the Color Computer 3* for the command and *Super Extended BASIC Unravelled* for implementation, then compare the Color FOG POKEs and buffer selection. |
| What does DOS do with the file? | Tandy's *Color Computer Disk System Programming Manual*, *Disk BASIC Unravelled*, then the BASIC line that gives the command its filename, channel and drive. |
| How are expressions and keys interpreted? | Tandy's *Getting Started With Color Basic*, *Getting Started With Extended Color Basic* and the corresponding *Unravelled* ROM references. Follow the specific Color FOG polling line for modifier and release handling. |
| Which disk or directory does the SDC address? | *CoCo SDC User Guide* and Color FOG's BANK, HOST16, MOUNT and drive-selection source. Keep the current SD directory, a mounted slot, and the saved installation path distinct. |
| How do I borrow the GUI for a separate program? | The Art of GUI. Use this reference to check live dependencies and memory ownership. |
| Where is the exact reference media? | Reference Build (Appendix G). |

When working at the bench, keep three things handy: the actual numbered listing, the address map for the current mode, and a note of which values must still be alive on return. Most of Color FOG's useful shortcuts depend on keeping those three straight.

## Appendix E. Disk INFO and CoCo DOG

#### From the pie to a window

The pie is still a graph in the browser. FOG 53–56 updates the slices and frame from the DECB counts. The press/unpress bevel paths at 56, 820, 1167 and 1172 reuse the circular border while leaving the usage fill visible. Line 820 accepts an inserted disk, rejects a collection or no-disk report, clears the software pointer, presses the border and prepares a Disk INFO request. The mouse path already keeps a native SD folder or unmounted image out of this branch. FOG 820 explicitly writes zero to Q+21 before 304–306 and 1154–1156 publish the long packet and tag 68 and loads `DISKOPS.BAZ` from HOME. INFO is operation 0. Opening the pane swaps to DISKOPS; it does not start Backup.

Startup is easier to understand if you follow the artwork before the numbers:

```text
FOG desktop and chart
  press pie bevel → save FOG context → load DISKOPS
    draw the HELP-style frame directly (final build)
    draw drive identity, available format and usage, and Backup / Format (notice only) / Close
    poll for a key or a released click
      Close → return the preserved context → FOG refreshes the affected desktop
      Backup → press the button → reuse DOG dialogs and engine   (Format shows its notice and returns; Appendix I)
                        restore idle border → return context to FOG
```

*Final build.* FOG 820 checks that the pane represents an inserted disk, rejecting native SD browsing, a collection display and the no-disk entry; the pie and Ctrl+I share this path (FOG 200, 820, 1398). FOG 304–305 and 1154–1156 send tag 68 with operation zero at Q+21. DISKOPS 8 and 88 call 711–717 to draw the HELP-style frame directly, before the CFG and media reads. Fields populate at 390–405 and the pointer and button loop is at 720–746. The Loader's former lines 47 and 150–154 and the cache checks and selectors are gone, and physical banks `$2B–$2D` are unallocated. Ordinary nested popups still use DISKOPS 10, 15–19 and 483 and the original HBUFF banks.

Earlier builds prebuilt this frame in banked artwork; that cache is retired. The earlier description is kept in the engineering evidence section of Appendix G.

DISKOPS 390–405 populate the fields, and 720–746 handle the buttons and pointer. The text uses `MC`. Known DECB geometry and counts are reported as such. With OS-9, DECB granules do not measure the volume; unavailable fields remain unavailable. The pointer uses the normal saved background, and the INFO buttons respond on release without continually drawing hover redraws. The operation dialogs reuse the alternate wide popup and restore what it covered. The large INFO pane itself is not saved as one normal-page HBUFF. After tag 75, FOG 1165–1169 redraws the affected listing and selection from the retained context or rereads the disk if flagged. FOG's per-file INFO is a separate module.

#### What is protected and what can be copied

In the integrated path, DOG preserves FOG's live drive modes and floppy-table assignments. HOME is protected as a Backup destination, including an alias for its physical side; HOME may be a Backup source. In the standalone path, the named `DISKOPS.BAS` launcher establishes its launch drive and the application reads and applies FOG.CFG. The launch-disk guard is separate from hardware media write protection. A standalone edition of CoCo DOG is not part of this release; CoCo DOG is integrated into Color FOG SD. Standalone exit leaves the saved drive configuration applied; integrated return puts back FOG's live state.

The accepted Backup engine handles the standard 35-track, 18-sector, 256-byte geometry. It can copy a supported OS-9 disk as raw sectors under the same geometry rules. Unsupported image sizes are rejected rather than silently copied as 35 tracks. A physical drive lacks the SDC image-size metadata; accepted operation depends on suitable media geometry and reads completing. Two differently numbered logical drives that alias the same physical side are refused. A single unprotected floppy drive can be both source and destination, because the engine reads the whole source before asking for the destination disk. The swap prompt defaults to Cancel.

Format is unavailable in this release. The Format button, menu entry and navigation remain, but they reach the notice "Format not available. / Use BACKUP with / BLANK.DSK instead." and return by the normal path. To get an empty disk, Backup `BLANK.DSK` (read-only) onto an already sector-formatted destination; that replaces its contents and performs no low-level format. The retained, unreachable Format code and the reasons physical formatting was deferred (the borrowed-slot route, the FACTORY wrong-target finding recorded in the SDFMT defect record, ROADMAP 56 and 57) are in Appendix I.

#### Where the whole disk goes

```text
source sectors → native transfer → physical $10000–$375FF
                                    (161,280 bytes, banks $08–$1B)
destination    ← native transfer ←  same buffer
destination    → sector scratch  →  compare with the buffered source
```

The full source stays in extended RAM for the optional verification pass. A sector read uses the CPU scratch at $0700–$07FF for the destination bytes; the native helper compares 128 two-byte words per sector. Successful Backup asks whether to verify, with Yes initially selected. Verification performs a separate sequential destination read and distinguishes a disk read error from differing data, reporting track and sector. It makes no further write or disk-swap request and does not rely on Disk BASIC's VERIFY flag. Save the original media if something fails.

The desktop border color is saved and restored around activity. Reading and verifying use a monitor-appropriate green, writing a red. The phase changes set the border once. Waiting for a swap, a result, cancellation or error restores the normal border.

#### Getting the right browser back

DISKOPS 498–499 explicitly writes Q+8 on every integrated return. A read-only path can keep the file, page and marks with Q+8=0. Any write attempt or a same-drive swap prompt means the old listing can no longer be trusted, even if the user cancels or the write fails. DOG sets Q+8=2 and clears Q+11 in this case. It shuts off the motor, reestablishes the HOME route and restores the saved `GL` state before publishing tag 75 and loading FOG. The saved button labels and other context belong to FOG, so a disk action is not a cold start and does not reapply FOG.CFG to live drive assignments.

## Appendix F. Looking up a POKE

A `POKE` writes through the current CPU memory map. An `LPOKE` names physical RAM. For example, FOG's graphics selector POKEs change which HBUFF list a subsequent graphics statement uses. The Loader's `LPOKE 8000,0` makes a banked path temporarily unavailable to other modules while it fills the record. Mixing the two types of address can appear to work on one map and write somewhere else on another.

This reference covers the installed BASIC programs of Color FOG SD 1.0 at the tagged source `886d004a16aa74b72109b14563406eb7e6871451`. POKE addresses are CPU-visible; LPOKE addresses are physical. The former Disk INFO artwork selectors 107–109 and the cache-key addresses 359256 and 359257 are retired and appear only in the historical discussion in Appendix E; the physical banks `$2B–$2D` are unallocated. The normal pointer and nested popup buffers still use selectors 116 (bank `$34`) and 119 (bank `$37`). Format's write path is dormant behind DISKOPS 430: it is present in the listing and unreachable through the release guard. The tables explain who owns the data; use both when you change a producer. Machine-language stores are covered by their own routines in Part V.2 to V.5.

#### CPU writes

| Address or expression | What it writes and who restores it |
| --- | --- |
| $00EE/$00EF (238/239), `I` in DISKOPS 443 | DCBPT high/low gets 6/0 for an SD DSKINI. The loop fills $0600–$06FF with 255, matching the erased sector data used by this path. DOS owns its pointer at the next operation. This is not the Backup source bank. |
| $01DA–$01DC | BASIC signature bytes 70,79,71 spell FOG. Clean exit or deliberate invalidation clears the first byte; the Loader republishes the signature on initialization. |
| $01DD, `GL` | Low six bits carry module state. Bit 6 is monitor selection; bit 7 is the input side. Transitions generally keep `AND192` and replace the low bits. The Loader owns independent startup/monitor writes. Integrated DOG saves and restores the entire original byte; see the index for exceptions and exact values. |
| $01DE, `GL+1` | HOME occupies the low two bits. SETUP/THEME reuse upper bits for theme choice and pending state. THEME and error exits mask with 3 at the indicated sites to retain only HOME. |
| $01DF, `GL+2` | Startup/invalid/not-adopting paths use 255 or mask specific bits, while theme routes encode slot numbers and flags. The warm return consumers interpret adoption bit 5, color-change bit 6 and the separately signaled Help route in their own context. Read with the packet tag; this is not a free byte. |
| `X` in Loader 372/374 | Copies embedded helper DATA into low RAM starting at the stated loop bases. The patch/ready checks establish which helper set is present. These persist until a fresh install or BASIC reclaims the environment. |
| $01F0+`L`, `T` through `T+12` | Install 13-byte HPRINT helper code. Standalone DOG and UTIL use $01F0. The HPRINT vectors below determine the active helper. |
| $0236 (566) | Mounted-directory cache index. Line 69 supplies a read index; 73 supplies the directory entry index for the native-record helper, and 74 supplies the compacted write index. Each call sets its own value. |
| $0E00+`N`, $0FD0–$0FD2, $0FD8–$0FD9 | DOG installs the transfer helper at $0E00. Phase, drive and track go in $0FD0–$0FD2; the probe stores distinguishing bytes at $0FD8–$0FD9. These addresses are owned by the active DOG engine. PAL or another low-RAM load can reuse the area after DOG returns. |
| $0F00–$0F3F (`M+Q` in THEME 860/865) | 64 RGB/composite color codes for PAL.BIN. The chart consumes these bytes; exiting it restores the live palette from THEME's current settings, not the previous work bytes. |
| $1FC0–$1FCE | GROUP 141 writes the protected launch filename bytes starting at $1FC0 and publishes value 165 at $1FCE. LAUNCH validates and consumes this request. Preserve the signature ordering. |
| $7FE4/$7FE5 (32740/32741) | Gateway mailboxes for logical drive and directory index/page. Producers set them for each operation. They are not the current DOS drive or a mount-path cache. |
| $7FE7/$7FE8 (32743/32744) | Operation and subcommand. 16 selects native presentation and `M` gives its action; 2 performs GetImage. Later calls overwrite these bytes. Read the native-call contract before changing inputs. |
| $ADEB (44523) | 57 ($39, RTS) disables the interpreter's normal BREAK polling; the GUI handles its own input. 189 ($BD, JSR) reinstates normal BREAK and pause polling at errors and BASIC exits. Recovery reenters normal GUI explicitly with 57. |
| $D89D–$D8A0 (55453+`drive`) | Four drive-LUT entries. SDC slot 0/1 routes use `2^drive`; physical routes include a unit bit and optional side bit 6. Loader, browser and Setup apply assignments. DOG standalone applies CFG; the dormant borrowed-slot Format body saves the live byte and restores it with the prior mode. |
| $D762, $D7C0, $D816 | Loader 368 writes 3, 0, 20. In the local Disk BASIC 1.1 ROM these replace retry count 5 and WD177x RESTORE/SEEK command operands $03/$17 with $00/$14, clearing the two step-rate bits. In the local SDC-DOS ROM the retry operand is also 5, but the command operands are $80/$94. They call the $D0E0 wrapper, where bit 7 controls entry into command translation. Clearing it takes the raw $FF48 write branch. These are exact fixture-ROM byte observations; equivalence across SDC-DOS releases and hardware timing were not tested. No inverse write occurs on Loader exit. |
| $E0D4/$E3A3/$E50B (57556/58275/58635) | Select all three HBUFF ROM operands together. 116 selects normal bank $34 and 119 selects alternate popup bank $37. Restore 116 after the alternate work unless the caller deliberately owns another page. A normal return and HBUFF0 are different operations. |
| $E649 | Loader replaces the stock $0F loop count with 16. The SECB loop at $E648 copies palette entries from X to the GIME registers starting at $FFB0 through Y, so the patch includes color register 15. The Loader leaves the patched loop in place. |
| $E6C6, $F670/$F671 | Loader no-clear transitions. At $E6C6, 33 ($21, BRN) replaces the $8D BSR opcode and leaves its displacement, bypassing a clear. At $F670–71 two $12 NOPs replace the $8D,$1A call. These let retained screen art survive selected mode changes. FHEDIT temporarily forces $E6C6 to 33 around HSCREEN2 and restores its saved `Z`. Loader has no paired reset for the NOPs. |
| $E6E2/$E6E7 (59106/59111) | HCLS range operands. FOG 40 uses 52/68, 42 changes the first bound to 70 and 45 restores 32/160; SETUP 390 change the first bound to 70 around a clipped clear and restore 32. These are byte values in ROM operands, not HSCREEN coordinates. |
| $EF4A/$EF4B (61258/61259) | HPRINT dispatch address. Patched $01F0 in the maintained setup, stock $B26A on the corresponding exits. |
| $F00D/$F00E (61453/61454) | HPRINT background path: $94B3 patched, $A484 restored. Keep the pair consistent with the dispatch vector and nonempty HPRINT inputs. |
| $FF40 (65344) | Write zero to idle the floppy-controller latch and turn off the motor. The next ROM/SDC operation selects its own route. This is distinct from `DRIVEn,OFF`, which changes DOS mode. |
| $FF9A (65434) | GIME border color. A caller can derive the color from the palette registers or save the prior border. DOG phase colors use `AC`, and its idle/error/return paths put back `P(14)`; FHEDIT preserves `OB`; SETUP sets the live palette-14 color. |
| $FFD8/$FFD9 (65496/65497) | Normal/fast clock strobes. The write value is immaterial (all sites use 0). Normal BASIC exits use $FFD8. The dormant physical DSKINI path also uses it and puts the fast clock back at the corresponding operation exit. |

#### Physical writes

| Address or expression | What it writes and who restores it |
| --- | --- |
| 7296 and 7552 ($1C80 and $1D80), `7296+256*MD`, `Z+1`, `Z+N` | The tracked SD image names. Clear the first byte before replacing a mount and write the new path and terminating zero only after success. Loader clears both tags when installing the native environment. FOG 1171 also uses `Z+N` for packets; the caller defines `Z`. |
| 7808–7812 ($1E80–$1E84) | Collection count/layout or origin-restore sentinel, origin button and drive, prior drive-mode bit and displaced image flag. The count/flag gates all later use. The collection and module-return sections describe the producers. |
| 8000–8031 ($1F40–$1F5F) | Utilities Home Path. Loader clears 8000 first, writes characters through `8000+I`, then publishes length last. Physical HOME leaves it unavailable and uses the drive table for Utl. |
| 16432−2*FS, 16433−2*FS, 16432−N | Marked absolute ordinal words below $4030. Two writes build a word; live FS bounds consumption. Return can restore the snapshot from Q or zero the count and discard it logically. |
| 32912, 32912+J, 33166, 33167, 33167+J, 33180 | GROUP cache for its collection path and origin drive, display name and prior mode. Length gates each copied name/path. Replaced by a new collection/origin context. |
| `P`, `P+1`, `P+J-1`, `P+XL`, `XB`, `XB+XJ`, `XT`, `XT+1`, `PX+XJ-1`, `PX+LEN(XP$)` | Collection/FOGOPS computed writes: packed paths and offset/index words, or mounted path plus terminating zero. The pointer's initialization determines the owner. GROUP 105–106, 205 and 917 use distinct record layouts. FOGOPS 965 fills the chosen slot's tracked image path. |
| 65536, 65537, 196608 | DOG distinct-RAM probe saves both affected bytes, writes 85/170 and restores the saved values at 551. Line 553 writes test bytes at the start of disk staging, which the source read replaces. Preserve the disk buffer until verification is decided. |
| 432575 (`Q`), 432596 (`Q+21`), `Q+1`, `Q+8`, `Q+11`, `Q+52`, `Q+I`, `Q−32` and `Q−32+I`, `Q−N` | FOG packet tag, request fields, refresh/mark counts and warm/mark bytes. Handler-specific meanings depend on tag. 68 passes Disk INFO, Backup or Format; 75 restores FOG. SETUP's tag 84 owns the warm path bytes. Clearing the tag or replacing it is the handoff, not a memory wipe. The on-disk generator launchers and standalone DOG use a **different** Q at 433904. |
| 432618/432619, 432627, 432628+N*11+L, 432716+L, 432716+T+L | Within the warm/context reservation: theme source and destination, Help guard, default color data and live shade overrides. Consumers use their own state and tag to distinguish these from neighboring FOG fields. |
| 433904–433906 ($69EF0–$69EF2) | Standalone launch mailbox. DOG tag 68 accompanies the named launch slot; the Utilities wrappers use tag 85, action and Utilities drive. Consumers remove the tag when starting the matching action. |


#### Installed write-site index

463 POKE/LPOKE occurrences in the fourteen installed BASIC files. Repeated identical writes on the same numbered line appear once in the table. Computed addresses and values carry their source expressions. Dormant statements are inventoried, including the guarded Format body. The executable MOD template and other unshipped examples are outside this release index.

##### POKE

| Address | Value | Module and BASIC lines |
| --- | --- | --- |
| `(GL+1)` | `(PEEK(GL+1)AND3)+P*4+64*SGN(ABS(SV))` | `SETUP.BAZ` 612 |
| `(GL+1)` | `DR` | `FOG.BAS` 7, 301 |
| `(GL+1)` | `PEEK(GL+1)AND3` | `SETUP.BAZ` 1000; `THEME.BAZ` 4 |
| `(GL+2)` | `(SN-1)*16+(TN-1)` | `SETUP.BAZ` 612 |
| `(GL+2)` | `255` | `FOG.BAS` 372, 899; `SETUP.BAZ` 123, 738; `FOGOPS.BAZ` 870 |
| `(GL+2)` | `NP+(OS OR-64*(NP<>OP))+32*UA` | `THEME.BAZ` 900 |
| `(GL+2)` | `OP+OS` | `THEME.BAZ` 300 |
| `(GL+2)` | `OP+OS+128` | `THEME.BAZ` 878 |
| `(GL+2)` | `PEEK(GL+2)AND207` | `FOG.BAS` 367 |
| `&H1DA` | `0` | `FOG.BAS` 995; `THEME.BAZ` 998 |
| `&H1DA` | `70` | `FOG.BAS` 372 |
| `&H1DB` | `79` | `FOG.BAS` 372 |
| `&H1DC` | `71` | `FOG.BAS` 372 |
| `&H1F0+L` | `VAL("&H"+MID$(A$,2*L+1,2))` | `DISKOPS.BAZ` 98; `UTIL.BAS` 9 |
| `&H1FBF+J` | `ASC(MID$(X$,J,1))` | `GROUP.BAZ` 141 |
| `&H1FCE` | `165` | `GROUP.BAZ` 141 |
| `&H7FE4` | `SD` | `GROUP.BAZ` 516 |
| `&H7FE7` | `2` | `GROUP.BAZ` 516 |
| `&HADEB` | `57` | `FOG.BAS` 6, 200, 301; `SETUP.BAZ` 4, 101, 923; `THEME.BAZ` 4, 1001, 1003–1004; `FOGOPS.BAZ` 841; `HELP.BAZ` 4; `DISKOPS.BAZ` 96, 98, 1015–1017, 1020; `INFO.BAZ` 4, 1010; `UTIL.BAS` 9, 1015, 1196; `FHEDIT.BAZ` 4 |
| `&HADEB` | `189` | `FOG.BAS` 365–366, 800, 995; `SETUP.BAZ` 717, 738, 999–1000; `THEME.BAZ` 999–1000; `GROUP.BAZ` 91, 93, 108, 134, 146, 180; `FOGOPS.BAZ` 615, 846, 850; `HELP.BAZ` 999–1000; `DISKOPS.BAZ` 990, 1000, 1028; `INFO.BAZ` 999–1000, 1010; `UTIL.BAS` 990, 1000; `FOGDAT.BAS` 1000; `ERRCODE.BAS` 1000; `FOGHELP.BAS` 250, 9000; `FHEDIT.BAZ` 901, 999–1000, 1010, 1020 |
| `&HD7C0` | `0` | `FOG.BAS` 368 |
| `&HD762` | `3` | `FOG.BAS` 368 |
| `&HD816` | `20` | `FOG.BAS` 368 |
| `&HE00+N` | `K` | `DISKOPS.BAZ` 552 |
| `&HE0D4` | `116` | `FOG.BAS` 16; `SETUP.BAZ` 16; `GROUP.BAZ` 610; `FOGOPS.BAZ` 16; `DISKOPS.BAZ` 16; `UTIL.BAS` 16 |
| `&HE0D4` | `119` | `FOG.BAS` 19; `SETUP.BAZ` 19; `GROUP.BAZ` 610; `FOGOPS.BAZ` 19; `DISKOPS.BAZ` 19; `UTIL.BAS` 19 |
| `&HE3A3` | `116` | `FOG.BAS` 16; `SETUP.BAZ` 16; `GROUP.BAZ` 610; `FOGOPS.BAZ` 16; `DISKOPS.BAZ` 16; `UTIL.BAS` 16 |
| `&HE3A3` | `119` | `FOG.BAS` 19; `SETUP.BAZ` 19; `GROUP.BAZ` 610; `FOGOPS.BAZ` 19; `DISKOPS.BAZ` 19; `UTIL.BAS` 19 |
| `&HE6C6` | `33` | `FOG.BAS` 20; `FHEDIT.BAZ` 6 |
| `&HE6C6` | `Z` | `FHEDIT.BAZ` 6 |
| `&HE6E2` | `32` | `SETUP.BAZ` 390 |
| `&HE6E2` | `70` | `SETUP.BAZ` 390 |
| `&HE50B` | `116` | `FOG.BAS` 16; `SETUP.BAZ` 16; `GROUP.BAZ` 610; `FOGOPS.BAZ` 16; `DISKOPS.BAZ` 16; `UTIL.BAS` 16 |
| `&HE50B` | `119` | `FOG.BAS` 19; `SETUP.BAZ` 19; `GROUP.BAZ` 610; `FOGOPS.BAZ` 19; `DISKOPS.BAZ` 19; `UTIL.BAS` 19 |
| `&HE649` | `16` | `FOG.BAS` 375 |
| `&HEF4A` | `&HB2` | `GROUP.BAZ` 134; `DISKOPS.BAZ` 995; `UTIL.BAS` 995 |
| `&HEF4A` | `1` | `FOG.BAS` 375; `SETUP.BAZ` 940, 953; `DISKOPS.BAZ` 98; `UTIL.BAS` 9 |
| `&HEF4B` | `&H6A` | `GROUP.BAZ` 134; `DISKOPS.BAZ` 995; `UTIL.BAS` 995 |
| `&HEF4B` | `&HF0` | `FOG.BAS` 375; `SETUP.BAZ` 940, 953; `DISKOPS.BAZ` 98; `UTIL.BAS` 9 |
| `&HF00D` | `&H94` | `FOG.BAS` 375; `SETUP.BAZ` 940, 953; `DISKOPS.BAZ` 98; `UTIL.BAS` 9 |
| `&HF00D` | `&HA4` | `FOG.BAS` 995; `SETUP.BAZ` 998; `THEME.BAZ` 998; `GROUP.BAZ` 134; `DISKOPS.BAZ` 995; `UTIL.BAS` 995; `FHEDIT.BAZ` 998 |
| `&HF00E` | `&H84` | `FOG.BAS` 995; `SETUP.BAZ` 998; `THEME.BAZ` 998; `GROUP.BAZ` 134; `DISKOPS.BAZ` 995; `UTIL.BAS` 995; `FHEDIT.BAZ` 998 |
| `&HF00E` | `&HB3` | `FOG.BAS` 375; `SETUP.BAZ` 940, 953; `DISKOPS.BAZ` 98; `UTIL.BAS` 9 |
| `&HF670` | `&H12` | `FOG.BAS` 20 |
| `&HF671` | `&H12` | `FOG.BAS` 20 |
| `&HFD0` | `PH` | `DISKOPS.BAZ` 426 |
| `&HFD1` | `GD` | `DISKOPS.BAZ` 426 |
| `&HFD2` | `TR` | `DISKOPS.BAZ` 426 |
| `&HFD8` | `AA` | `DISKOPS.BAZ` 553 |
| `&HFD9` | `AB` | `DISKOPS.BAZ` 553 |
| `&HFF9A` | `AC` | `DISKOPS.BAZ` 423 |
| `&HFF9A` | `OB` | `FHEDIT.BAZ` 901, 910 |
| `&HFF9A` | `P(14)` | `DISKOPS.BAZ` 108, 476, 1018; `UTIL.BAS` 108 |
| `&HFF9A` | `PEEK(&HFFBD)` | `FHEDIT.BAZ` 6 |
| `&HFF9A` | `PEEK(&HFFBE)AND63` | `SETUP.BAZ` 407, 935 |
| `&HFF40` | `0` | `SETUP.BAZ` 380, 570, 1001; `THEME.BAZ` 385, 621; `GROUP.BAZ` 31, 68, 75, 138, 140, 175; `FOGOPS.BAZ` 7, 120, 122, 210, 606, 610, 801, 841, 843, 848, 851, 854; `HELP.BAZ` 401; `DISKOPS.BAZ` 300, 391, 465, 481, 485, 497–498, 995, 1015, 1018; `UTIL.BAS` 467, 995, 1188 |
| `&HFFD9` | `0` | `THEME.BAZ` 855 |
| `238` | `6` | `DISKOPS.BAZ` 443 |
| `239` | `0` | `DISKOPS.BAZ` 443 |
| `566` | `FC-1` | `FOG.BAZ` 74 |
| `566` | `Q` | `FOG.BAZ` 73 |
| `566` | `R-1` | `FOG.BAZ` 69 |
| `32740` | `DR` | `FOG.BAZ` 53, 72, 1305 |
| `32740` | `GD` | `DISKOPS.BAZ` 581 |
| `32741` | `W` | `FOG.BAZ` 72 |
| `32743` | `2` | `DISKOPS.BAZ` 581 |
| `32743` | `16` | `FOG.BAZ` 175 |
| `32744` | `M` | `FOG.BAZ` 175 |
| `44523` | `57` | `FOG.BAZ` 4, 1000, 1023 |
| `44523` | `189` | `FOG.BAZ` 996, 999–1000, 1008, 1090, 1309 |
| `55453+D` | `2^D` | `FOG.BAS` 27; `SETUP.BAZ` 582; `DISKOPS.BAZ` 792 |
| `55453+D` | `2^INT((N-2)/2)+(N AND1)*64` | `FOG.BAZ` 946 |
| `55453+D` | `FM(D)` | `DISKOPS.BAZ` 794 |
| `55453+ED` | `2^ED` | `FOG.BAS` 300 |
| `55453+FA` | `LT` | `DISKOPS.BAZ` 448 |
| `55453+FD` | `LM` | `DISKOPS.BAZ` 446 |
| `55453+HD` | `2^HD` | `FOG.BAZ` 948; `DISKOPS.BAZ` 497 |
| `55453+N` | `2^N` | `FOG.BAZ` 945 |
| `57556` | `N` | `FOG.BAZ` 18 |
| `58275` | `N` | `FOG.BAZ` 18 |
| `58635` | `N` | `FOG.BAZ` 18 |
| `59106` | `32` | `FOG.BAZ` 45 |
| `59106` | `52` | `FOG.BAZ` 40 |
| `59106` | `70` | `FOG.BAZ` 42 |
| `59111` | `68` | `FOG.BAZ` 40 |
| `59111` | `160` | `FOG.BAZ` 45 |
| `61258` | `1` | `FOG.BAZ` 938 |
| `61258` | `178` | `FOG.BAZ` 996 |
| `61259` | `106` | `FOG.BAZ` 996 |
| `61259` | `240` | `FOG.BAZ` 938 |
| `61453` | `148` | `FOG.BAZ` 938 |
| `61453` | `164` | `FOG.BAZ` 996 |
| `61454` | `132` | `FOG.BAZ` 996 |
| `61454` | `179` | `FOG.BAZ` 938 |
| `65344` | `0` | `FOG.BAZ` 638, 666, 672, 791, 930–931, 1010 |
| `65434` | `K` | `FOG.BAZ` 982 |
| `65434` | `PEEK(65470)AND63` | `FOG.BAZ` 678 |
| `65496` | `0` | `FOG.BAS` 365–366, 995; `FOG.BAZ` 996, 999; `SETUP.BAZ` 999; `THEME.BAZ` 999; `GROUP.BAZ` 134; `HELP.BAZ` 999; `DISKOPS.BAZ` 434, 995; `INFO.BAZ` 999; `UTIL.BAS` 995; `FHEDIT.BAZ` 901, 999 |
| `65497` | `0` | `FOG.BAS` 6, 301, 364; `FOG.BAZ` 4; `SETUP.BAZ` 4; `THEME.BAZ` 4; `HELP.BAZ` 4; `DISKOPS.BAZ` 98, 438; `INFO.BAZ` 4; `UTIL.BAS` 9; `FHEDIT.BAZ` 4 |
| `GL` | `(PEEK(GL)AND127)+JB` | `FOG.BAS` 81 |
| `GL` | `(PEEK(GL)AND191)+64` | `SETUP.BAZ` 530 |
| `GL` | `(PEEK(GL)AND191)+MM*64` | `SETUP.BAZ` 400, 923 |
| `GL` | `(PEEK(GL)AND191)+MT*64` | `FOG.BAS` 25 |
| `GL` | `(PEEK(GL)AND192)+1` | `FOG.BAS` 130; `FOG.BAZ` 4; `SETUP.BAZ` 399; `GROUP.BAZ` 95, 147; `DISKOPS.BAZ` 496 |
| `GL` | `(PEEK(GL)AND192)+1-8*AG` | `INFO.BAZ` 902 |
| `GL` | `(PEEK(GL)AND192)+1+8*FF` | `FOG.BAZ` 1157 |
| `GL` | `(PEEK(GL)AND192)+1+8*GF` | `FOGOPS.BAZ` 611 |
| `GL` | `(PEEK(GL)AND192)+2` | `FOG.BAS` 46, 135, 899; `FOG.BAZ` 1200; `THEME.BAZ` 905; `FOGOPS.BAZ` 620, 870; `FHEDIT.BAZ` 901 |
| `GL` | `(PEEK(GL)AND192)+3+OP` | `FOG.BAZ` 1156 |
| `GL` | `(PEEK(GL)AND192)+9` | `GROUP.BAZ` 134 |
| `GL` | `(PEEK(GL)AND192)+9-5*(F=14)` | `GROUP.BAZ` 175 |
| `GL` | `(PEEK(GL)AND192)+10` | `SETUP.BAZ` 612 |
| `GL` | `(PEEK(GL)AND192)+F` | `FOG.BAS` 8, 48, 920 |
| `GL` | `(PEEK(GL)AND192)+M` | `FOG.BAZ` 876 |
| `GL` | `(PEEK(GL)AND192)+RF` | `FOGOPS.BAZ` 803 |
| `GL` | `(T AND192)+1` | `GROUP.BAZ` 5; `FOGOPS.BAZ` 5 |
| `GL` | `0` | `FOG.BAS` 6, 140, 372 |
| `GL` | `GS` | `DISKOPS.BAZ` 498 |
| `GL` | `PEEK(GL)AND192` | `FOG.BAS` 305; `FOG.BAZ` 7, 1090 |
| `GL` | `PEEK(GL)OR64` | `FOG.BAS` 920 |
| `GL` | `T AND192` | `FOG.BAS` 5 |
| `I` | `255` | `DISKOPS.BAZ` 443 |
| `M+Q` | `D` | `THEME.BAZ` 865 |
| `M+Q` | `RM+GM+BM` | `THEME.BAZ` 860 |
| `X` | `D` | `FOG.BAS` 372, 374 |

##### LPOKE

| Address | Value | Module and BASIC lines |
| --- | --- | --- |
| `7296+256*MD` | `0` | `GROUP.BAZ` 905 |
| `7296` | `0` | `FOG.BAS` 369 |
| `7552` | `0` | `FOG.BAS` 369 |
| `7808` | `0` | `FOG.BAS` 7; `GROUP.BAZ` 30, 913 |
| `7808` | `128+XF` | `GROUP.BAZ` 920 |
| `7808` | `255` | `GROUP.BAZ` 107 |
| `7808` | `FC` | `GROUP.BAZ` 45 |
| `7809` | `DN` | `FOG.BAZ` 875 |
| `7810` | `SD` | `GROUP.BAZ` 194 |
| `7811` | `PEEK(330+SD)AND128` | `GROUP.BAZ` 194 |
| `7812` | `0` | `GROUP.BAZ` 194 |
| `7812` | `1` | `GROUP.BAZ` 132; `FOGOPS.BAZ` 645, 888 |
| `8000+I` | `ASC(MID$(T$,I,1))` | `FOG.BAS` 417 |
| `8000` | `0` | `FOG.BAS` 411 |
| `8000` | `LEN(T$)` | `FOG.BAS` 417 |
| `16432-2*FS` | `N AND255` | `FOG.BAZ` 34 |
| `16432-N` | `LPEEK(Q-N)` | `FOG.BAZ` 1165 |
| `16433-2*FS` | `INT(N/256)` | `FOG.BAZ` 34 |
| `32912+J` | `ASC(MID$(P$,J,1))` | `GROUP.BAZ` 192 |
| `32912` | `0` | `GROUP.BAZ` 192 |
| `32912` | `LEN(P$)` | `GROUP.BAZ` 192 |
| `33166` | `SD` | `GROUP.BAZ` 194 |
| `33167+J` | `ASC(MID$(N$,J,1))` | `GROUP.BAZ` 194 |
| `33167` | `LEN(N$)` | `GROUP.BAZ` 194 |
| `33180` | `LPEEK(7811)` | `GROUP.BAZ` 194 |
| `65536` | `85` | `DISKOPS.BAZ` 551 |
| `65536` | `AA` | `DISKOPS.BAZ` 551, 553 |
| `65537` | `AB` | `DISKOPS.BAZ` 553 |
| `196608` | `170` | `DISKOPS.BAZ` 551 |
| `196608` | `AB` | `DISKOPS.BAZ` 551 |
| `432575` | `0` | `SETUP.BAZ` 6, 123, 999; `THEME.BAZ` 999 |
| `432596` | `0` | `FOG.BAZ` 820 |
| `432618` | `SN` | `THEME.BAZ` 878 |
| `432619` | `TN` | `THEME.BAZ` 878 |
| `432627` | `0` | `FOG.BAZ` 309; `SETUP.BAZ` 300; `THEME.BAZ` 300 |
| `432628+N*11+L` | `K` | `SETUP.BAZ` 490 |
| `432716+L` | `U(L)` | `SETUP.BAZ` 279, 927 |
| `432716+T+L` | `P(MM,13+L)` | `SETUP.BAZ` 927 |
| `433904` | `0` | `DISKOPS.BAZ` 6 |
| `P+1` | `R AND255` | `GROUP.BAZ` 205 |
| `P+J-1` | `ASC(MID$(XP$,J,1))` | `GROUP.BAZ` 106 |
| `P+XL` | `0` | `GROUP.BAZ` 106 |
| `P` | `0` | `GROUP.BAZ` 105 |
| `P` | `INT(R/256)` | `GROUP.BAZ` 205 |
| `PX+LEN(XP$)` | `0` | `FOGOPS.BAZ` 965 |
| `PX+XJ-1` | `ASC(MID$(XP$,XJ,1))` | `FOGOPS.BAZ` 965 |
| `Q-32+I` | `ASC(MID$(HP$,I,1))` | `SETUP.BAZ` 634 |
| `Q-32` | `LEN(HP$)` | `SETUP.BAZ` 634 |
| `Q` | `-75*(ST<2)` | `FOGOPS.BAZ` 802 |
| `Q` | `-82*(XV<0)` | `FOGOPS.BAZ` 611 |
| `Q-N` | `LPEEK(16432-N)` | `FOG.BAZ` 305 |
| `Q+1` | `1` | `FOGDAT.BAS` 5 |
| `Q+1` | `2` | `ERRCODE.BAS` 5 |
| `Q+2` | `UD` | `FOGDAT.BAS` 5; `ERRCODE.BAS` 5 |
| `Q+8` | `0` | `FOGOPS.BAZ` 800 |
| `Q+8` | `2` | `FOGOPS.BAZ` 800 |
| `Q+8` | `RF` | `DISKOPS.BAZ` 498 |
| `Q+11` | `0` | `FOGOPS.BAZ` 800; `DISKOPS.BAZ` 498 |
| `Q+11` | `RC` | `FOGOPS.BAZ` 800 |
| `Q+21` | `M` | `FOG.BAZ` 1153 |
| `Q+52` | `0` | `FHEDIT.BAZ` 199 |
| `Q+I` | `ASC(MID$(T$,I,1))` | `SETUP.BAZ` 634 |
| `Q` | `0` | `FOG.BAZ` 307, 1160, 1165; `SETUP.BAZ` 630; `FOGOPS.BAZ` 856; `HELP.BAZ` 999; `DISKOPS.BAZ` 6, 1000; `INFO.BAZ` 999; `UTIL.BAS` 5; `FOGDAT.BAS` 1000; `ERRCODE.BAS` 1000 |
| `Q` | `75` | `HELP.BAZ` 90; `DISKOPS.BAZ` 499 |
| `Q` | `82` | `INFO.BAZ` 902 |
| `Q` | `84` | `SETUP.BAZ` 634; `FOGOPS.BAZ` 620 |
| `Q` | `85` | `FOGDAT.BAS` 5; `ERRCODE.BAS` 5 |
| `Q` | `K` | `FOG.BAZ` 1154 |
| `XB+XJ` | `ASC(MID$(XP$,XJ,1))` | `GROUP.BAZ` 917 |
| `XB` | `XL` | `GROUP.BAZ` 917 |
| `XT+1` | `XB-32768AND255` | `GROUP.BAZ` 917 |
| `XT` | `INT(XB/256)` | `GROUP.BAZ` 917 |
| `Z+1` | `0` | `FOG.BAZ` 1311 |
| `Z+N` | `0` | `FOG.BAZ` 1311 |
| `Z+N` | `ASC(MID$(T$,N,1))` | `FOG.BAZ` 1171 |

---

## Appendix G. Reference Build and engineering evidence

**Source class unless marked.** The final CFSD512 build's identity, hashes, module markers, tokenized sizes and installed binary sizes below are *Source*: Codex read them from the tagged source and the accepted disk payloads and checked all fourteen markers, sizes and granule counts, the three image hashes, the `FOG.HLP` hash and the four native payloads (byte-identical to the NOFMT payloads). Claude (chat) did not inspect the disks. The NOFMT tables further down are the **previous functional baseline**, kept as history. The engineering `BUILD.json` for CFSD512 exists in the repository. The distribution archive `ColorFOG-SD-1.0.zip` carries its own `BUILD.json` and a short verification summary. At packaging, the three images were extracted from the archive and their SHA-256 values matched the accepted reference-image values recorded here.

**Release identity (approved by Robert, 2026-12-27).** Public product name and version: **Color FOG SD 1.0**. GitHub release tag: `v1.0`. Engineering build identifier: `cfsd512-261227.4`. Distribution archive: `ColorFOG-SD-1.0.zip`. Intended publication date: December 31, 2026 (publication itself is not authorized by this record). At Codex's final review the local repository had the engineering acceptance tag and no `v1.0` tag; an archive name and an intended date do not establish publication. The SD edition has its own version sequence, distinct from the original Color FOG 1.0 released in 2004. The individual module markers, the existing hardware-acceptance tag `cfsd512-261227.4-hw-accepted` and the accepted disk images are unchanged by this decision; the `v1.0` release tag is a separate, later tag created only by Robert's authorization, and Claude (chat) creates no tags.

**Final accepted build (2026-12-27).** Physical, operator-reported, as reconciled by Claude Code against the original checklist: eight interactive physical acceptance tests, eight passes, no failures. Build name `cfsd512-261227.4`. Accepted reference source commit `886d004a16aa74b72109b14563406eb7e6871451`. Annotated tag `cfsd512-261227.4-hw-accepted`. Accepted HOME SHA-256 `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7`. Final `FOG.HLP` SHA-256 `565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`. `?MEM`: 22824 initially and 499 after the final clean exit, which are different initialization states and not a memory-loss comparison. *Source (Codex):* the final Loader acknowledgment edits and the `FOG.HLP` record 70 change are integrated, and no further functional changes are planned. the annotated tag peels to the commit above, and the media and acceptance records were committed afterward. Against INFODRW2 only Loader lines 2 and 505 and HELP record 70 change in file payloads; the documented 606 after-EOF byte differences do not alter file contents or allocations. Technical acceptance is not licensing clearance. `PAL.BIN` is third-party material outside the MIT License (Appendix H).

**Final build (CFSD512; Source, Codex).** BASIC bytes are tokenized sizes read from the disk payloads; markers come from line 2.

| Disk | SHA-256 | Files / free granules |
| --- | --- | --- |
| CFSD512.DSK | `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7` | 22 / 4 |
| CFUTILS.DSK | `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` | 13 / 44 |
| BLANK.DSK | `f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa` | 0 / 68 |

| Installed module | Line 2 | Tokenized bytes | Granules |
| --- | --- | ---: | ---: |
| FOG.BAS | FOGLoader-261227.4 | 8,114 | 4 |
| FOG.BAZ | FOG-261224.8 | 18,046 | 8 |
| SETUP.BAZ | SETUP-261225.2 | 16,117 | 7 |
| THEME.BAZ | THEME-261225.2 | 9,979 | 5 |
| GROUP.BAZ | GROUP-261201.1 | 7,999 | 4 |
| FOGOPS.BAZ | FOGOPS-261223.3 | 8,482 | 4 |
| HELP.BAZ | HELP-261209.1 | 2,118 | 1 |
| INFO.BAZ | INFO-261224.1 | 5,158 | 3 |
| DISKOPS.BAZ | DISKOPS-261227.1 | 15,719 | 7 |
| UTIL.BAS | UTIL-261222.2 | 11,208 | 5 |
| FHEDIT.BAZ | FHEDIT-261225.2 | 12,184 | 6 |
| FOGDAT.BAS | FOGDAT-261124.3 | 195 | 1 |
| ERRCODE.BAS | ERRCODE-261124.3 | 197 | 1 |
| FOGHELP.BAS | FOGHELP-261130.1 | 4,962 | 3 |

Disk BASIC program files add 3 bytes. These native payloads were
read from final HOME and match the corresponding NOFMT bytes.

| Native payload | File bytes | SHA-256 |
| --- | ---: | --- |
| CFSDX.BIN | 6,340 | `e6f503c5433068ae280fa9bce7e3b9cfa8ff64a3ae7f6ebf0d7b7a624ac62e69` |
| SDCGUI.BIN | 5,594 | `0fd3e31f0002057d85db2364673c19c3344036be7472cbd672c4ae69719d9e4d` |
| LAUNCH.BIN | 603 | `26e78aaf736a82a75c62622ba5a026744e63c2fde0b75589023b53f3a555ce3d` |
| PAL.BIN | 78 | `f53a6d4618afa294af13093510fa587be31bf86b05e38179fa19e0076abd9390` |

FOG.HLP is 6,512 bytes, 176 records of 37 bytes, SHA-256
`565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`.
The release HOME image omits FOG.CFG. SETUP regenerates the 832-byte
file at first launch. Compact theme units are 32-byte records 11–22,
equivalent to 64-byte records 6–11. Each stores RGB H/D/L, Composite
H/D/L, then shared TC/SC/MC/PC/BC. Font metadata and Home Path are
64-byte records 12 and 13. See
Codex's CFSD512 verification (section 2, RGB and Composite themes).

| Memory region | Final use |
| --- | --- |
| Physical banks $00/$01 | Native kernel, host and presenter code and workspaces. CPU $2B00 is the host address while mapped and does not denote physical bank $2B. |
| Physical $1C80/$1D80 and $1F40–$1F5F | Tracked SD mount names and the Loader's separate Home Path length/character record. |
| Physical $10000–$375FF | Whole-disk Backup staging, 161,280 bytes, kept through optional verification. |
| Physical banks $2B–$2D ($56000–$5BFFF) | Unallocated. Sampled unchanged on final VCC idle/INFO/Backup-popup/Format-notice/return/HELP paths. |
| Physical $60000 start | HSCREEN2 screen RAM, bank $30 onwards. |
| Physical banks $34 and $37 | Ordinary pointer/normal buffers and alternate popup buffers, respectively. Selectors 116/119 remain live. |
| Physical 432575 and environs | Tagged warm return/operation area. Also holds module-specific marks and Theme/Setup transfer fields. |
| Physical bank $3B, live CPU $7F00–$7FFF window | Native gateway, identity and mailboxes. CPU-side BASIC arena ends below it. |

The engineering `BUILD.json` (`VCCTEST/CFSD512/BUILD.json`), the installed inventory (`VCCTEST/CFSD512/inventory.txt`) and the native-executable reservations in `docs/MEMORY512.md` are the engineering records. The engineering manifest exists. The distribution archive carries its own `BUILD.json`; its three image hashes matched those recorded here, as checked at packaging.

**Previous baseline identity (NOFMT).** Earlier accepted functional baseline: NOFMT (candidate `6ce634ae51a60ae92abcbff883996f643453bce9`; integrated `bc296e3fcee8a63f48bec25136be487f905d8f09` on `candidate/cfgtrim`). Physical acceptance record: 10 Pass, 0 Fail, 1 Other. The Loader scrolling-text revision is not part of it.

**Program modules, previous baseline** (NOFMT values, historical; the HOME `FOG.BAS`, `DISKOPS.BAZ` and `FOG.HLP` have since changed; BASIC bytes exclude the three-byte file header; markers come from embedded line 2):

| Disk | File | Marker | BASIC bytes | Granules |
|---|---|---|---:|---:|
| HOME | FOG.BAS | FOGLoader-261224.2 | 8,465 | 4 |
| HOME | FOG.BAZ | FOG-261224.8 | 18,046 | 8 |
| HOME | SETUP.BAZ | SETUP-261225.2 | 16,117 | 7 |
| HOME | THEME.BAZ | THEME-261225.2 | 9,979 | 5 |
| HOME | GROUP.BAZ | GROUP-261201.1 | 7,999 | 4 |
| HOME | FOGOPS.BAZ | FOGOPS-261223.3 | 8,482 | 4 |
| HOME | HELP.BAZ | HELP-261209.1 | 2,118 | 1 |
| HOME | INFO.BAZ | INFO-261224.1 | 5,158 | 3 |
| HOME | DISKOPS.BAZ | DISKOPS-261226.2 | 15,970 | 7 |
| CFUTILS | UTIL.BAS | UTIL-261222.2 | 11,208 | 5 |
| CFUTILS | FHEDIT.BAZ | FHEDIT-261225.2 | 12,184 | 6 |
| CFUTILS | FOGDAT.BAS | FOGDAT-261124.3 | 195 | 1 |
| CFUTILS | ERRCODE.BAS | ERRCODE-261124.3 | 197 | 1 |
| CFUTILS | FOGHELP.BAS | FOGHELP-261130.1 | 4,962 | 3 |

**Images and native files, previous baseline** (NOFMT values, historical; HOME is superseded by the final accepted HOME hash above, and the CFUTILS, BLANK and native-payload rows are unchanged in the final build, as verified by Codex):

| Artifact | Bytes or inventory | SHA-256 |
|---|---|---|
| NOFMT.DSK (the intended name at the NOFMT stage was CFSD512.DSK; the approved release file of that name is the final image, with a different hash, above) | 161,280 bytes, 22 files, 4 free granules, no `FOG.CFG` | `af5cbf48e895c368ac70ac5c7c4e22ae8447990deda7d5b63e3cf1b8c2bf9c03` |
| CFUTILS.DSK | 161,280 bytes, 13 files, 44 free granules | `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` |
| BLANK.DSK | 161,280 bytes, 35x18x256, no files, 68 free granules; read-only at packaging | `f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa` |
| CFSDX.BIN | 6,340 | `e6f503c5433068ae280fa9bce7e3b9cfa8ff64a3ae7f6ebf0d7b7a624ac62e69` |
| SDCGUI.BIN | 5,594 | `0fd3e31f0002057d85db2364673c19c3344036be7472cbd672c4ae69719d9e4d` |
| PAL.BIN | 78 | `f53a6d4618afa294af13093510fa587be31bf86b05e38179fa19e0076abd9390` *(third-party; see Appendix H; not MIT-licensed)* |
| LAUNCH.BIN | 603 | `26e78aaf736a82a75c62622ba5a026744e63c2fde0b75589023b53f3a555ce3d` |
| FONTS.FOG | 256 | `4bd3621e02bdf1e9eac854200bff5b14d974c18950857a537c427615c5e5f2b1` |

The eight selectable fonts on CFUTILS are COCO3, DIGITAL, HIR, IBM, ITALICS, KAT, NEWAVE and STYLE; HOME carries the default `FOG.FNT` and the collection link file `FONTS.FOG` (the singular name in older notes is outdated). The links point at `/FOG/CFUTILS.DSK`; editing Home Path changes the Utl shortcut, not those links. Keep device and mode bits and BASIC file-type flags separate from byte counts and granule allocation.

**Fixtures and memory (Emulator and Physical, as marked).**
- Runtime verification used VCC 2.1.9.3, 6809, 512K, SDC-DOS 1.75 and FD-502/MPI. The evidence does not establish a minimum SDC-DOS version, alternate firmware, SDC-2 or DriveWire support. User-provided ROMs stay outside the distribution.
- The FACTORY "free memory" probe reads words `$0021` and `$001F` and subtracts them: BASIC workspace clearance below reserved string space, calculated from RAM pointers. It does not call a BASIC function. Reserved string arena size is `$0027` minus `$0021`; live stack clearance is S minus ARYEND at the relevant entry.
- *Emulator (final CFSD512 VERIFY, Source label: Codex):* `FRETOP − end of arrays` was 3,094 at first-launch Setup idle, 3,192 in configured Setup, 518 in FOG browsing and 4,207 in Disk INFO. At the BASIC prompt the arithmetic sample was 511 and a typed `PRINT MEM` gave 499. These are arena samples that exclude reserved string space and make no claim about peak stack clearance. The earlier DOGLEAN 400-byte minimum belongs to its own run.
- *Earlier emulator samples:* idle SETUP work area 3,192 bytes (ordinary) and 3,094 (regeneration), with 2,550 bytes reserved for strings (FACTORY VCC); DOG standalone 3,910 and integrated 3,949 (2,200-byte string reservation) (NOFMT VCC). These are idle measurements, not worst-case stack samples.
- *Physical, operator-reported (INFODRW2, `fe36f5a` as supplied, 27 December 2026):* `?MEM` after a clean exit was 499 bytes with an SDC HOME and 492 bytes with a floppy HOME. These are different configurations and are not a memory-loss comparison. The timing table is in section II.8.
- *Physical, final CFSD512 (operator-reported):* `?MEM` 22,824 after reset and 499 after a clean exit; these are different initialization states. Eight reported passes. The final image has no reported physical timing, physical-floppy HOME run, Backup cancel, FHEDIT, other Help contexts or chooser/bypass retest. INFODRW2's own 18-pass acceptance and timing record stay attributed to INFODRW2 and are not moved into a CFSD512 table.
- *Physical:* `?MEM` 22,824 after reset and 485 after a normal exit (NOFMT). The DOGLEAN VCC diagnostic, a separate earlier run, recorded 400 bytes minimum sampled native-entry stack clearance against a 256-byte guard; it is not a final-build guarantee and does not belong to the NOFMT exit figure. The 17,800 resident planning figure is neither a measurement nor a requirement.
- SETUP's "8 bytes" is disk-granule headroom, 7 x 2,304 - (16,117 + 3), unrelated to string memory.

**Building.** A future authorized build uses `node SRC512/build.cjs --candidate CFSD512 VCCTEST/POLISH <empty output directory> --omit-config`. The release option removes `FOG.CFG` and scrubs its freed chain; Help, fonts and other seeds still come from pinned tracked inputs, and the private donor disks in `references/` are not read. Retained output pairs reproduced the accepted hashes. *Source:* the engineering reproducibility claim refers to pinned inputs and the recorded matching clean-extraction and working-tree builds. *Unverified:* a public-only reconstruction from distributable inputs and the final distribution package; no new build was performed in this review, and no public-reproducibility claim is made.

**Line numbers.** Parts II to V and Appendices A to F cite BASIC line numbers of the tagged source. Where a line cited in a CFSD512 verification note differs from an older citation, the CFSD512 note governs. The Loader line reference (section III.3) and the variable index (Appendix A) were regenerated for CFSD512.

#### Engineering evidence behind the narrative

This section keeps the engineering evidence behind the guide's narrative. Statements carry one of these evidence classes:

- **Source:** read from the program source or its data files.
- **Emulator:** observed in VCC.
- **Physical:** observed on a real CoCo 3 with a CoCo SDC, under a recorded hardware acceptance test.
- **Author-confirmed:** stated by the author from his own experience or intent. It is not an acceptance result and was not separately tested.
- **Design:** documented design intent and rationale. Design intent does not establish tested behavior.
- **Unverified:** not established by any of the above; stated so the gap is visible.

Historical measurements, earlier reference builds and original attributions are preserved. INFODRW2 timings are not presented as CFSD512 results. Robert's post-acceptance observations are separate from the CFSD512 eight-test tally.

##### Reference build statements

**Reference build.**

The guide describes **Color FOG SD 1.0**, whose final accepted engineering build is `cfsd512-261227.4` (reference source commit `886d004a16aa74b72109b14563406eb7e6871451`, annotated acceptance tag `cfsd512-261227.4-hw-accepted`, accepted HOME SHA-256 `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7`, final `FOG.HLP` SHA-256 `565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`). The approved public release identity is Color FOG SD 1.0, GitHub release tag `v1.0`, distribution archive `ColorFOG-SD-1.0.zip`, intended publication date December 31, 2026. At Codex's final review the local repository held the engineering acceptance tag and no `v1.0` tag; a release name and an approved identity do not by themselves establish a public tag or archive, so this guide describes the release prospectively. The SD edition has its own version sequence, distinct from the original Color FOG 1.0 of 2004.

*Physical, operator-reported:* the final build passed eight interactive physical acceptance tests with no failures. That count is Robert's final physical record; keep it distinct from the numbering of the original checklist and from the earlier INFODRW2 acceptance. *Source (Codex's final technical verification):* the tag peels to that commit, and the source identifier, the three release-image hashes, the `FOG.HLP` hash, the installed module markers and the tokenized sizes agree with the acceptance record. The engineering `BUILD.json` for CFSD512 exists in the repository. What remains pending is verification of the **distribution package**: the hashes of the final ZIP and any package-specific manifest. Appendix G records the final build and, as history, the earlier NOFMT baseline.

The startup and Disk INFO timings in Part II belong to the earlier INFODRW2 candidate (Robert's manual physical observations) and were not re-measured on the final build. The memory figures, the earlier comparisons and each observation keep their original attribution (Appendix G).

##### October 14, 2026 maintenance note (section II.0)

**Maintenance notes (October 2026).** *Source / Author-confirmed.*

```text
Color FOG SD maintenance note, October 14, 2026:
Cassette operations and their launch routes have been removed. CASBUF
remains owned by Color FOG's globals and resident machine-language helpers.
Font installation preserves FF: 0 for directories, 1 for .FOG browsing.
The drawing table retains an empty D$(10) field to preserve other indices.
FOGDAT.BAS retains the original icon text as a comment on line 110;
its drawing preview skips that empty field.
```

##### Module sizes (section II.1)

Resident program and module sizes for the Reference Build (tokenized BASIC bytes, excluding the three-byte file header): the resident FOG is 18,046 bytes; SETUP 16,117 (7 granules); THEME 9,979; INFO 5,158; DISKOPS 15,719; FHEDIT 12,184; the Loader `FOG.BAS` is 8,114. *Source (Codex verification of CFSD512; sizes read from the disk payloads, markers from line 2; the NOFMT baseline had DISKOPS 15,970 and a Loader of 8,465).* SETUP's "8 bytes" is disk headroom: seven granules of 2,304 bytes hold 16,128, and the file needs 16,117 plus the three-byte header. It has nothing to do with string memory.

##### First launch and themes (section II.2)

The generated defaults are an RGB monitor, the Magic theme, zero physical floppy drives, SD buttons 0 and 1, `IBM.FNT` as the default-font name and Home Path `/FOG/`. *Physical:* the first-launch splash, automatic Setup, the listed defaults and a normal return without saving were observed on hardware (FACTORY tests 1 to 4; NOFMT first launch); the exact interim text and splash colors were not transcribed. *Emulator:* the regenerated file matches the reference configuration byte for byte (832 bytes, SHA-256 `bf4552b868149f31c6d0d91d16e748fe0bd7d27666aa42f3a7c0aa640292ccd5`). *Unverified:* the on-screen failure on a write-protected HOME (the sequence cannot complete there).

**The twelve themes** (storage order; highlight/desktop/lowlight for RGB and composite, then text, selected-text, menu, pie and background roles). Magic, Blue Sky, Lime and Victory are protected; Rose, BlBonnet, Banana, Plum, Aqua, Blues, Limey and Grey are editable. Magic is the default (RGB 63/41/6; roles 0,14,15,4,13). The full numeric table is in Part III, section III.10 and Appendix G. *Physical:* FACTORY tests 3 to 8 covered the names, order, editability, persistence and regeneration.

**Two color sets per theme.** Each 32-byte theme unit holds an RGB triplet (highlight, desktop, lowlight) and a separate composite triplet, plus one shared name and one set of five role indices (text, selected-text, menu, pie and background, stored in that order), so the twelve slots carry 24 monitor-specific shade sets. *Source (Codex, CFSD512; THEME 20, 40, 664–666):* the monitor choice selects which triplet THEME previews and edits. It does not select a separate theme slot or a separate set of role indices. *Source:* the theme record layout (Part III, section III.10). *Author-confirmed (relayed by Robert, not independently tested):* to define the composite side of an editable theme, switch Setup to Composite and edit the theme; the composite settings of Magic were tuned by eye with an RGB monitor and a composite television side by side, so that changing monitor type is nearly imperceptible, apart from red and grey swapping. *Emulator (RELPOL, an earlier build):* Apply, Close and a user-slot save. *Unverified:* there is no final-build, field-by-field hardware test of editing both triplets, and both monitor-triplet editing paths are source-verified by Codex, but a final-image physical test of every field was not reported, and Claude has not exercised the composite-side procedure.

##### Drive-number behavior (section II.3)

**Drive-number behavior (Source, Codex; Physical, author observation).** *Source (FOG 190–195, 220–260):* keys 0 to 3 select logical drives; keys 4 to 7 address the corresponding button positions, including Utl when it is shown; an unassigned logical drive does not fall back to the button in the same position. Where an SD drive and a floppy share logical number 0 or 1, the 250–260 routine starts a choice, repeated taps toggle the pending choice, and it commits after the key has been released for the 60-tick dwell (about a second). Assignments made inside Color FOG are temporary, Setup sets the defaults, and HOME's number is protected. *Physical, author observation (post-acceptance, separate from the eight-test CFSD512 tally):* Robert physically confirmed Codex's findings and accepts the existing behavior. An earlier statement that the number keys fall back to the button position is superseded and retained only as history. The former open item O20 is closed.

##### Utl and the Utilities disk (section II.4)

*Source; Emulator and Physical coverage as noted.* **SD HOME:** Utl reads the Home Path published by the Loader (physical 8000 to 8031), appends `CFUTILS.DSK` and mounts it in the other SDC slot (slot 1 minus the HOME slot). It can replace whatever image was in that slot, and it does not restore it. A zero path gives "Utilities unavailable". HOME stays mounted. **Physical HOME:** Utl reads the live drive table and browses the opposite side of the HOME drive; it does not use Home Path and does not check that Utilities files are present. A blank or unreadable partner side does nothing or shows no disk. *Emulator:* UTLFLOP fixtures (side 0 from a synthetic side 1 listed correctly; the reverse fixture got no disk). *Physical:* UTLFLOP accepted SD HOME and physical HOME side 0; side 1 was waived. *Author-confirmed:* many successful physical-HOME runs, kept apart from the acceptance record.

##### Help and the Help Editor (section II.5)

*Source.* F1 opens context Help in FOG, Setup and Theme; H, ? and / also work on the FOG and Setup desktops (Theme: F1 and ?). Help lives in `FOG.HLP` on HOME: 176 records of 37 bytes (6,512 bytes, SHA-256 `565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`), a signature record, 64 context entries mapped by table record = context + 2, a default "unavailable" topic, and four assigned topics (FOG 4 pages, Setup 2, Theme 3, FHEDIT 2). Ctrl+F1 (holding Ctrl at the Help entry) loads `FHEDIT.BAZ` from the *other SDC slot*. It requires **an SD HOME and `CFUTILS` already mounted in the other SDC slot**; the program never invokes Utl or mounts CFUTILS itself. **Help editing is not supported from a physical-floppy HOME.** A failed load can report different DOS errors depending on whether the route is unavailable or the file is missing (file-not-found is error 26); error 20 is logged as "Error 20 in FOG 309" with the module-specific presentation described in the verification report. *Unverified:* the exact message of every unmounted case. Once the editor is open, the right mouse button returns (*Emulator* FACTORY VCC 10; *Physical* FACTORY 9). Ctrl+C is not an exit. *Author-confirmed, relayed (INFODRW2 limitation investigation, not a CFSD512 test):* with a physical-floppy HOME the module load failed with FC errors at SETUP 300 and FOG 309 even with CFUTILS mounted in SDC slot 0, and FOG ended with an SD HOME when CFUTILS had not been mounted. An earlier single-sided-floppy Error 4 at 309 and an earlier Error 20 are historical observations, not universal errors or recovery promises. *Unverified:* the precise cause of each physical failure and every missing-media combination. Neither the CFSD512 physical acceptance nor its VCC run exercised FHEDIT; earlier successful SD-HOME FHEDIT tests are in the FACTORY records.

**FOG.HLP layout and Help editing.** *Source (Codex, CFSD512).* The final `FOG.HLP` is 6,512 bytes, 176 records of 37, SHA-256 `565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`. The table occupies records 2–65, indexed by context plus 2; the default is record 66; FOG is 67–106 (4 pages), SETUP 107–126 (2), THEME 127–156 (3) and FHEDIT 157–176 (2). HELP 10–30 derives the page count from the terminating byte 31 within the bounded topic. Record 70 is FOG page 1 line 4, "0-9: Select a drive or button". The 12/31/2026 title is author-supplied record content. *Physical:* CFSD512 report 3 accepted the revised line, the date and the normal FOG return; other contexts were not opened in the final VCC check. `FOGHELP.BAS` is a historical generator, not the source of the final author-edited asset.

**Requirements for Ctrl+F1 Help editing.** *Source (Codex).* SD HOME, and `CFUTILS` already mounted in the other SDC slot. FOG 300 and 309 compute `1-HD`; SETUP 300 and THEME 300 use `1-DR` for their HOME route. The source selects that drive and loads FHEDIT directly. It never invokes Utl or mounts CFUTILS itself. THEME still contains the Ctrl+Help entry. FHEDIT 7–10 chooses the caller's topic and returns to FOG for a FOG caller, or to SETUP for a SETUP or THEME caller (900–902). Ordinary F1 Help reads the HOME file and has no Utilities requirement. *Author-confirmed, relayed (INFODRW2 limitation investigation):* FC errors at SETUP 300 and FOG 309 with a physical-floppy HOME, even with CFUTILS mounted in SDC slot 0, and FOG terminating with an SD HOME when CFUTILS has not been mounted. An earlier Error 20 is historical evidence, not a universal error or recovery promise. *Unverified:* the precise cause of each physical failure and every missing-media combination. Neither CFSD512's physical result nor its VCC run exercised FHEDIT. Help editing from a physical-floppy HOME is a release limitation. The earlier successful SD-HOME FHEDIT tests are in FACTORY VERIFY.

##### Disk tools (section II.6)

- **Disk Information and CoCo DOG.** Ctrl+I or a click on the pie opens Disk Information for an inserted physical or mounted SD disk (including recognized OS-9); plain I is inactive. CoCo DOG is integrated into Color FOG SD; a standalone CoCo DOG edition is not part of this release. Backup is a whole-disk transfer with a separate comparison pass. HOME is protected as a Backup **destination** (the HOME logical number, and for a physical HOME any alias on the same physical side; two SD slots are not cross-checked for the same underlying file). *Source; Emulator:* NOFMT VCC saw the refusal before any write. *Physical:* HOME stayed the FOG disk after Backup.
- **INFO and the BIN walker.** For binary files on a mounted DECB disk, INFO reads each five-byte record header by absolute file offset through the FAT chain, skips payloads, counts only genuine load blocks, requires a zero-length terminator at the end of the file, and shows the lowest load address, the highest loaded byte and the Exec address (which may lie outside the loaded blocks). It never loads payloads at their target addresses and never runs the file. Malformed input shows "BIN addresses unavailable". *Source; Physical:* INFADR 2 to 8. The CFSDX (`$6000/$7FFF/$6C00`) and SDCGUI (`$6000/$7DFF/$6E00`) results are **LOADM staging** bounds, not the installed banked locations: the Loader stages these files and installs their services into separate physical MMU banks (*Author-confirmed* explanation).
- **OS-9.** The resident browser (not the Loader) recognizes a likely OS-9 disk: track 0 sector 1, byte 4 (DD.TKS) in 8 to 63 and equal to byte 19 (the low byte of DD.SPT). It reads the 26-character volume name, shows one `*DOS*` pseudo-entry and, on Execute, runs `WIDTH32:DOS`; it does not list OS-9 files or check that the disk can boot, and the integrated Disk Information withholds allocation and geometry for it. *Emulator and Physical:* OS9REC (three SD volume names, return to DECB); the empty-drive transition was waived and a real OS-9 floppy was not tested.

*Source; Physical (INFADR 2 to 8).*

##### Release building (section II.7)

*Source.* The release HOME is built with `node SRC512/build.cjs --candidate CFSD512 VCCTEST/POLISH <empty output directory> --omit-config`. The option removes `FOG.CFG` and scrubs its freed granules; Help, fonts and other seeds still come from pinned tracked inputs, and the builder does not read the private donor disks in `references/`. `BLANK.DSK` is a separately verified artifact the builder does not generate, and Git does not carry its Windows read-only attribute. Retained output pairs reproduced the accepted hashes. *Unverified:* a clean build of the eventual **public subset**; make no public-reproducibility claim until the rights and file list are settled.

---

##### Measured performance (section II.8)

The CFSDBETA comparison quoted in section II.8 (copying the same 23 files to a Gotek: 8 minutes 20 seconds in the earlier SD beta against 1 minute 18 seconds in Color FOG SD) is an operator-reported physical hardware test, kept here as historical performance information. The reported times, 500 s and 78 s, give a ratio of 6.41. *Source (Codex, technical review):* no original timing record or executable identifiers for either side of the comparison were found. The source medium, payload sizes, timer endpoints, exact builds and paired startup figures remain unverified. A comparative startup claim that once accompanied this comparison could not be substantiated and is omitted from section II.8. This comparison is separate from the documented INFODRW2 and INFODRAW measurements below.

The INFODRW2 measurements follow. *Source (Codex, technical review):* the cold and warm startup, Disk INFO and Setup figures and the two `?MEM` readings match the original retained INFODRW2 physical record (`VCCTEST/INFODRW2/VERIFY.md`). Robert timed them by hand, with an estimated accuracy of ±0.25 s, using an existing configuration.

**Measured performance (INFODRW2).**

| Operation | CoCo SDC HOME | Physical floppy HOME |
|---|---:|---:|
| Configured cold startup | ~25 s | ~45 s |
| Warm startup | ~8.5 s | ~14 s |
| Disk INFO, fully populated | ~6 s | ~13 s |
| Setup entry | ~9 s | ~18 s |
| Clean exit `?MEM` | 499 bytes | 492 bytes |

*Evidence class: Physical, operator-reported.* Robert measured these on real CoCo 3 hardware on 27 December 2026 (candidate INFODRW2, commit `fe36f5a`, as supplied by Robert in its short form). He kept the existing `FOG.CFG` for normal configured startup. Cold startup includes the normal joystick detection. Startup is timed from pressing Enter on `RUN` until browsing is available. Warm startup follows a clean exit without a reset. Preparing the physical-floppy drive mapping is excluded. Robert counted the times by hand, with an estimated accuracy of about ±0.25 s. Video recordings exist for a later, more precise measurement and have not yet been analyzed. The two `?MEM` figures come from different configurations. Do not read them as a memory-loss comparison. They are not an emulator result, and Claude and Codex have not re-measured them.

**What the figures show (Author-confirmed, relayed).** A warm start takes roughly one third of the cold-start time on either medium (about 8.5 s against 25 s on the SDC, and about 14 s against 45 s on a floppy). That is the benefit of the Loader's retained native code and low-memory state (section III.2). Robert reports that removing the eagerly generated Disk INFO artwork cache improved startup, and that the replacement draws the INFO page first and fills in the disk details afterward, which still gives good feedback during slow floppy access. *Unverified by Claude or Codex:* the cause of the improvement. *Source (Codex, CFSD512):* the final Disk INFO draws the HELP-style frame directly and the artwork cache is gone; physical banks `$2B–$2D` are unallocated; the final VCC record reports the same sampled bank hash across idle, Disk INFO, Backup popup, Format notice, Close and HELP. This confirms the removal on the sampled paths. The memory map in section V.2 and Appendix E are reconciled in 0.3 and 0.6 respectively. The cause of the startup improvement remains *Unverified* by Claude and Codex, and no CFSD512 physical timing exists.

**Attribution.** These figures were measured on candidate INFODRW2 and stay attributed to it. They were not re-measured on the final accepted build (`cfsd512-261227.4`, Appendix G), which integrates the final Loader acknowledgment edits and the HELP record 70 change (relayed by Robert). *Source (Codex, CFSD512):* against INFODRW2 only Loader lines 2 and 505 and HELP record 70 change in file payloads.

**Matched VCC timing (INFODRAW).** *Emulator (Codex, technical review):* the NOFMT and INFODRAW matched VCC tests (`VCCTEST/INFODRAW/VERIFY.md`) measured a 2.64–2.71 s cold-start reduction across the two configurations tested. Those builds are separate from the CFSDBETA comparison and from any final-build physical timing. The 1.918 s measurement of the no-input chooser wait (86 polls, Loader 100–110) belongs to INFODRW2 under VCC; the final source retains the threshold and input tests.

**Physical acceptance (INFODRW2, relayed).** Robert reports no failures and no release-blocking issues. The acceptance run covered repeated INFO invocation, browsing-state preservation with individual files and with groups, rendering in an alternate theme, BACKUP cancellation, an actual floppy BACKUP with successful verification, the FORMAT-unavailable guard, desktop HELP and clean exits. The shortened Loader splash keeps F2 or right-click access to the module chooser and Space or left-click to bypass the delay, and restarting from the module chooser was also exercised. The acceptance record is `VCCTEST/INFODRW2/VERIFY.md` in the repository, which also holds the manual timing record (the 18-pass acceptance is cited in Codex's CFSD512 verification); Claude (chat) has not read it. The final release build identity is established in Appendix G.

##### Loader residency and startup timing (section III.2)

#### The Loader and startup cost

*Source (Codex, CFSD512).* The Loader BASIC program itself is replaced by the next BASIC module when one is loaded. What stays behind is its native code (`CFSDX`, `SDCGUI`), the low helper bytes and the banked state, so a later start after a clean exit can reload the Loader and skip the cold installation. *Physical, operator-reported (INFODRW2, 27 December 2026):* a configured cold start measured about 25 s from an SDC HOME and about 45 s from a floppy HOME. A warm start measured about 8.5 s and about 14 s. Those are roughly one third of the cold times. Section II.8 has the full table, the method and the limits (hand-counted, about ±0.25 s). The shortened splash keeps F2 or right-click for the module chooser and Space or left-click to bypass the delay, and a restart from the chooser was exercised. *Source:* the cold path runs through the initialization at the top of the Loader; the regenerated Loader line reference is in section III.3.

Loader lines 300–360 dispatch the ordinary module loads. States 12–14 are contextual routes with their own producers. To follow a specific packet, use What survives LOAD (section V.1).

##### Retired Disk INFO artwork cache (section III.3)

*Historical (DOGPOL through NOFMT; preserved).* Loader lines 47 and 150–154 cached the white HELP frame for DISKOPS in three dedicated HBUFF banks and restored the normal selector, and the cache checks and selectors went with them. INFODRAW, the immediate predecessor of INFODRW2, already drew Disk INFO directly, so the cache retirement predates INFODRW2 in the engineering history. The final Loader has no such block.

##### The strict launcher (section III.8)

#### Ctrl+Execute and the strict launcher

*Source (Codex, CFSD512; FOG 661, 665–666, 870–876; GROUP 137, 140–142).* **Ctrl+Execute is Ctrl+Enter on the Execute menu item for an eligible BIN**, recognized by `K$=CHR$(13)` with `PEEK(342)=191` at FOG 661. Ctrl+Enter in the file pane is the mark action, and Ctrl+mouse on Execute is not the shortcut. Active marks divert to Group first (660, 870). FOG 871–876 requests GROUP state 13, which reaches GROUP 137 and 140–142 to load `LAUNCH.BIN` from HOME and present the packet at `$1FC0` to entry `$2000`. Ordinary mounted-BIN Execute uses FOG 665–666 and `LOADM`/`EXEC`. Group file execution has its own routing. Not every BIN will launch, and a successful BIN does not preserve the GUI. A rejection reports the launcher error and can return to FOG. *Physical, author observation (post-acceptance; outside the eight-test CFSD512 tally):* Robert confirmed that Ctrl+Click on Execute does not invoke the alternative launcher, whereas Ctrl+Enter on Execute does. The public ReadMe and Release Notes use the Ctrl+Enter wording. *Unverified:* the CFSD512 acceptance itself did not include this test.

*Physical, author-reported (relayed 2026-12-29):* Robert physically tested Ctrl+Enter on Execute on CFSD512 on December 28, 2026. This is a post-acceptance test, separate from the eight-test CFSD512 tally. It supersedes the *Unverified* note above, which recorded that the CFSD512 acceptance itself did not include this test. The details of the test were not supplied.

##### THEME and SETUP notes (section III.10)

*Emulator (RELPOL, an earlier build):* Apply, Close and a user-slot save. *Unverified:* no final-build field-by-field test of editing both monitor triplets.

**Help input detail.** SETUP's command string includes `CHR$(103)` for F1. The first dispatch target at 130 is 300, the same Help entry reached by the `?`, `/`, H and mouse routes. FOG and THEME have their own F1 handling. THEME's Ctrl+Help still provides a route into FHEDIT, with a return through SETUP.

##### File hashes (section IV.1)

*Source (Codex, CFSD512).*

- `FOG.CFG`, as SETUP generates it on first launch (section II.2, section IV.1): 832 bytes, SHA-256 `bf4552b868149f31c6d0d91d16e748fe0bd7d27666aa42f3a7c0aa640292ccd5`.
- `FOG.HLP`: 176 records of 37 bytes, 6,512 bytes total, SHA-256 `565cf8cd9b25a6c2c69ed29ab66eb6da06d04b95005ae99a4a28c9f6eaacea0b`. The same hash appears under "Help and the Help Editor" above.

##### Memory map notes (section V.2)

*Emulator:* the final VCC record reports the same sampled bank hash across idle, Disk INFO, Backup popup, Format notice, Close and HELP, which verifies the sampled paths only.

*Historical (NOFMT and earlier):* the three Disk INFO artwork banks used the same stock allocation mechanism with selectors 107–109 (banks `$2B–$2D`) and the cache key at physical 359256/359257. The final image has none of these.

##### Disk INFO artwork cache and Disk INFO (Appendix E)

*Physical:* Robert accepted Disk INFO rendering, Magic highlighting and return on this image. There is no final-image physical timing or Backup-cancel result.

##### Retired Disk INFO artwork cache (Appendix E)

*Earlier builds (kept for reference; INFODRAW, the immediate predecessor of INFODRW2, already drew directly).* Loader 47 and 150–154 prebuild the actual HELP-style white frame and shadow. DISKOPS 8 calls 88 before the config/resource reads and disk probe. Line 710 puts the cached bands and prints the heading. Lines 92, 96 and 390–402 then read the needed CFG and drawing data, probe the disk and fill the pane. The HBUFF selectors 107–109 use banks $2B–$2D for the three bands, with x=8–313 and y=64–106, 107–149 and 150–191. Each bank allocates 6,579 bytes for its band; the last image needs 6,426. Physical 359256 holds the key `16*MC+BC` and 359257 holds the ready value 73. A changed key or missing tag requires a recapture, and the selector returns to 116 afterward. The data are pixel indices; the cache key matters because the artwork itself contains the menu/background indices. This removes the slow white fill from the usual entry path. It cannot remove the time spent loading the BASIC module.

---

## Appendix H. Bibliography

Entries use fields verified from the files. *(Pending)* marks details not yet verified.

- Zydhek, Walter K. *Color Basic Unravelled II.* Electronic edition, revised 26 December 1999, of the Spectral Associates original. 106 pages. Public copy: Color Computer Archive, Unravelled Series. *(original authors and year pending)*
- Zydhek, Walter K. *Extended Basic Unravelled II.* Electronic edition, revised 26 December 1999, of the Spectral Associates original. 87 pages. *(original authors and year pending; the local file's running header and metadata title are wrong)*
- Zydhek, Walter K. *Disk Basic Unravelled II.* Electronic edition of the Spectral Associates original. 116 pages. *(revision date pending)*
- Zydhek, Walter K. *Super Extended Basic Unravelled II.* Electronic edition, revised 26 December 1999, of the Spectral Associates original. 110 pages. *(local metadata title is wrong)*
- Tandy Corporation. *Getting Started With Color Basic.* Fort Worth, Texas. 1984 edition (per the local file name and archive).
- Tandy Corporation. *Getting Started With Extended Color Basic.* Fort Worth, Texas. Copyright 1984 (title page of the inspected edition).
- Tandy Corporation/Radio Shack. *Color Computer Disk System Programming Manual.* Fort Worth, Texas. *(edition date of the local scan pending)*
- Tandy Corporation. *Super Extended Color Basic for the Color Computer 3.* *(edition pending; title page not yet read)*
- *CoCo SDC* user guide, fourth version, February 2023: produced by Tim Lindner; hardware and software by Darren Atkinson (cover credits in the local PDF). The Color Computer Archive lists a v4 guide under Darren Atkinson's name. 50 pages.
- *SDC-2* user guide, first version, November 2026: designed by Tim Lindner; hardware and software by Darren Atkinson. 54 pages.
- *Color Computer CoCo SDC and SDC-2 Quick Reference Guide.* 8 pages, PDF dated October 2025; <https://tlindner.macmess.org/document-reproduction/coco-sdc-and-sdc-2-quick-reference-guide/>. *(no author byline on the pages read; attribution per Robert)*
- Lear, Dale (in memoriam), and Rick Adams. “Color Chart for the CoCo 3,” *The Rainbow*, Vol. VI, No. 6, January 1987, pp. 20, 24–25. Dale wrote the original program, and Rick refined it and wrote the accompanying article. Color FOG's 64-color display uses an adaptation of their original machine-language routine (`PAL.BIN`), included with Rick's permission, granted 27 December 2026. `PAL.BIN` is not covered by Color FOG's MIT License. Rick's updated implementation, cited as a historical reference only (not a source dependency or a licensing authority): <https://github.com/yggdrasilradio/chart>. *(Citation relayed by Robert from Claude Code's provenance investigation; not independently checked by Claude (chat).)*
- Wyss-Gallifent, Stuart. *CoCo 3 POKEs, PEEKs, and EXECs.* Recovered historical reference: Robert recovered a copy of the original document, formerly published at <http://www.users.voicenet.com:80/~swyss/coco/files/pokes.txt>; that website is no longer available. One of Robert's original programming references. Its memory-bank numbering is misleading for expanded-memory systems, so this guide retains the independently verified values.
- Bouchard, Roger. "The bugs and their fixes" (Super Extended BASIC bugs). 1986, via CompuServe; reproduction permitted if non-profit with source and author named.

Series credit: the Unravelled books are credited to Spectral Associates, with Walter K. Zydhek as the re-editor; use "Unravelled" (two l's) as printed. Do not use archive upload dates as publication dates. The PDFs themselves stay private and are not redistributed.

*Observation for Robert (not a change to the approved Acknowledgments):* the local PDFs show Tim Lindner as producer of the CoCo SDC User Guide and designer of the SDC-2 User Guide as well as the Quick Reference's source. The approved credit names only the Quick Reference.

## Appendix I. Format deferred

Format is unavailable on all targets in the first release. The Format button, the menu entry and the navigation remain; the entry points reach the notice "Format not available. / Use BACKUP with / BLANK.DSK instead.", which returns by the normal path ahead of the retained old confirmation, routing changes and `DSKINI`. The old code is retained in the source as unreachable history. Physical formatting has been deferred to a future release.

**Why.** Format on a physical floppy was the hardest part of Disk Information. Direct `DSKINI` on drive 2 or 3 gave I/O errors. A workaround that temporarily turned off the SD HOME slot, copied the target's drive-table byte into it, formatted, and restored the slot let Robert format a Gotek on drive 3 (*Physical*, earlier acceptance; that check exercised that destination only).

A later controlled reproduction, run on the FACTORY build and documented in the SDFMT defect record (SDFMT was a later candidate), showed a request to format logical drive 2 erasing the Gotek on logical drive 3 while leaving the intended floppy untouched, even with the Gotek unmapped (*Physical*). The logs showed the intended drive-table values, and correct directory reads and isolated restore and read-address operations kept the intended latch and Multi-Pak select.

**Why the write-track operation reached the other device is not established (*Unverified*).** A write-inhibited hardware trace is deferred (ROADMAP 56). SDFMT is preserved as an unintegrated candidate. The unmapped-Gotek result is an additional physical observation, kept separate from the FACTORY reproduction.

**What replaces it.** Backup from `BLANK.DSK` (a standard empty 35-track Disk BASIC image with 68 free granules) onto an already sector-formatted destination replaces its contents with an empty disk. It does no low-level formatting and does not repair unreadable sectors. *Physical:* a Backup of the write-protected `BLANK.DSK` to a Gotek verified all 35 tracks and reopened empty; CFUTILS backed up to the second side of a real floppy while the first side kept its contents. These were directory and drive-light checks on non-target media. SDC Explorer offers disk creation (Shift+C) and physical formatting (Shift+F).

**Open (deferred).** In VCC, FACTORY and NOFMT both report "Data mismatch / Track 13 sector 1" after a Backup, with byte-identical wrong destination files; the source and buffered bytes match `BLANK.DSK`. It did not reproduce on hardware and its cause is not established (ROADMAP 57).

---

## Appendix J. Historical editions and acceptance records

This appendix lists, without reproducing them, the sources that sit behind the guide, so a reader can tell historical material from current findings. Entries are pointers; the records themselves stay in the repository and are not rewritten here.

#### The original Color FOG, 2002 to 2004

The dates below keep two things apart: the timestamp on a surviving disk image, which is a build date, and the date a version became public.

| Item | Date | What it establishes |
|---|---|---|
| `FOGv093b.DSK` | December 8, 2002 | The timestamp of the surviving disk image of version 0.93b. It shows that this version existed, in development, by that date. It is not a public release date, and no public release in 2002 is established. |
| Version 0.93 (ZIP archive) | 2003 | One of the two releases known from 2003. The exact date of publication is not established here. |
| `FOGv0.99b.DSK` | November 9, 2003 | The timestamp of the surviving disk image of version 0.99b, the second release known from 2003. It is a build timestamp. The date the version became publicly available is not established here. |
| Color FOG 1.0 | 2004 | The release described in the original *Color FOG Unravelled*, which is preserved separately (see "Historical text" below). |

*Author-relayed (Robert, 2026-12-29); the disk images were not inspected by Claude (chat).* Alan DeKok's documentation, included in the 0.93 ZIP archive, is supporting evidence for this chronology and is not itself a timeline entry. Possible announcements on the Princeton CoCo listserv have not been confirmed.

The original Color FOG 0.93 ReadMe gives the project's web address, on GeoCities, as `http://www.geocities.com/theother_bob/coco.html`. GeoCities has since closed.

**The original Color FOG 0.93 ReadMe.** This is a historical source that the guide cites rather than reconstructs from memory. The author preserves the original privately; a redacted public copy accompanies the historical package. The ReadMe carries a 2002 copyright line, calls the program a beta and gives no publication date, so the dates in the table above remain build timestamps and not publication dates. It states the following.

- **Memory and system.** The original requirement is a 128K CoCo 3 with Disk Extended Color BASIC 1.1 and at least one floppy disk drive, or an equivalent emulator.
- **The pie chart.** Its FAQ says that the chart is calibrated for 40-track drives, that this setup remains untested, and that a blank formatted disk therefore appears part used.
- **First public software.** Its credits describe the beta as the first CoCo software the author had released, posted as a beta release for feedback.
- **Credits.** It thanks Alan DeKok for Custom Color BASIC, Roger Schrag for his Tape to Disk file transfer utility, and Robert Gault for technical support and for RGBDOS and HDB-DOS.
- **Cassette support.** `TAPEXFER.BIN` is Roger Schrag's Tape to Disk file transfer utility, published in *The Rainbow*, February 1987, page 73. The cassette button worked only when that file was on the current disk. Cassette operations have since been removed (section III.2).
- **First launch.** Version 0.93 created a data file, `FOG.DAT`, the first time it ran, and ran Setup. The ReadMe asks that `FOG.DAT` not be included in any distribution, so that each user would begin in Setup. Color FOG SD keeps that design: it ships without `FOG.CFG`, so the first launch enters Setup (section II.2). The current `FOG.DAT` is a different file, the drawing table (section IV.1).

- **Historical text.** The original 2004 account of Color FOG 1.0 (*Color FOG Unravelled*) is kept apart from this guide. The author preserves the original privately. A public copy, with personal contact information redacted and the redaction stated at its head, is kept with the project's historical documents, together with the 2026-12-13 edition of the earlier living text.
- **Design intent.** `docs/The Art of GUI.md`, `docs/ColorFOG-Programming-Philosophy.md` (Design class).
- **Source findings.** Codex Technical Verification for accepted NOFMT and the final CFSD512 report (Source class; the CFSD512 report supersedes the NOFMT report's release-specific claims); Codex's regenerated references for CFSD512 (Appendix A variable index, Loader line reference and Appendix G tables, itemized POKE reference).
- **Emulator verification.** The VCC evidence under `docs/evidence/` and the retained scratch runs it cites (Emulator class).
- **Physical acceptance.** The hardware acceptance records and VERIFY files for FACTORY, NOFMT, INFODRW2 and the final CFSD512 (`VCCTEST/CFSD512/VERIFY.md` and `HANDOFF.md`), and the engineering acceptance tag `cfsd512-261227.4-hw-accepted` (Physical class). Not rewritten by this guide. Robert's two post-acceptance observations (Ctrl+Enter on Execute; drive-number selection) are recorded separately from the eight-test CFSD512 tally.
- **Engineering history.** `docs/CHECKPOINTS.md`, `docs/ROADMAP.md`, `docs/HISTORY512.md`, `docs/MEMORY512.md`.

*The repository file names above follow the engineering records; confirm them against the final repository layout at integration.*
