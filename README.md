# Color FOG SD

**[⬇ Download Color FOG SD 1.0 (ColorFOG-SD-1.0.zip)](https://github.com/LaCoCoStrangiato/ColorFOG-SD/releases/download/v1.0/ColorFOG-SD-1.0.zip)**

[All releases](https://github.com/LaCoCoStrangiato/ColorFOG-SD/releases)

**Color File Operations GUI for the Tandy Color Computer 3**
by Robert Emery / Strangiato Software

Color FOG is a graphical file and disk-management environment for the Tandy Color Computer 3. The original Color FOG dates back to 2002, and version 1.0 was released in 2004 for Disk BASIC with RGBDOS and HDB-DOS.

After a 20 year hiatus from the CoCo community, I was amazed by developments like the CoCoSDC, and immediately wanted to adapt my software to use it. I struggled with it for a few months and failed to produce anything worth releasing.

Today, with the help of AI, my passion project has been reignited and given new life in Color FOG SD, making everyday Disk BASIC file operations quicker and less error-prone, adding SD browsing, Disk operations, and filling in pretty much my entire wish list that I left unfinished in 1.0, including customizable themes, context-sensitive help and more.

*First public release: December 31, 2026.*

## What you need

- Tandy Color Computer 3 with **512K RAM**.
- **CoCo SDC** with SDC-DOS (minimum version unknown).
- **Disk Extended Color BASIC 1.1.** Version 1.0 is not compatible.
- A **writable HOME disk**. Color FOG keeps swap files and your settings there. HOME is normally a disk image on the SD card.
- A mouse or joystick is recommended. Most things can also be done from the keyboard.
- Physical floppy drives are **optional** and require the appropriate disk controller and Multi-Pak Interface (MPI). You tell Color FOG about yours in Setup.

Color FOG SD does not provide a dedicated compatibility screen or a comprehensive hardware and firmware compatibility check. The startup code does probe banked memory, and the Loader checks its status, but that check cannot be relied on to catch every unsuitable configuration. On hardware that doesn't meet these requirements you may see errors or need to reset the computer.

Color FOG SD is designed primarily for an SD-card HOME disk. If you prefer to run it from a physical floppy, a double-sided drive is recommended, with Color FOG on side 1 and CFUTILS on side 2.

## Installing

1. Unzip the download. It contains a `FOG` folder with three disk images:
   - `FOG/CFSD512.DSK` is Color FOG (the HOME disk).
   - `FOG/CFUTILS.DSK` is the Utilities disk (Help editor and extra fonts).
   - `FOG/BLANK.DSK` is an empty, read-only disk image used as a Backup source in lieu of FORMAT, clearing the contents of an already formatted destination disk (see Blank disks below).
2. Extract or copy the `FOG` folder to the root of your SD card, or copy to desired floppy disks, if you enjoy the waiting. That puts everything in `/FOG/`, the default Home Path. Another folder works if you set Home Path to it in Setup. **The supplied font collection on HOME expects its files in `/FOG/`**, so if you install elsewhere, rebuild its links using Group.

   *Note:* BLANK.DSK is a READ-ONLY asset to let Backup work in place of Format.
3. Mount `CFSD512.DSK` in SDC drive 0 or 1 and start it. With the image in drive 1, type:

   `RUN"FOG:1"`

   If the image is in a different drive, put that drive number in place of the `1`. The drive number goes right in the `RUN` command, so you don't need to issue a `DRIVE` command first.

For convenience, I generally leave Color FOG mounted in SDC drive 1. I can use SDC Explorer for normal browsing and gaming, then exit SDC Explorer and simply type `RUN"FOG:1"` whenever I need to perform file management. There's no need to navigate back to the Color FOG disk image first, provided it remains mounted. Subsequent launches are considerably faster than a cold start.

Keep a backup of all three images. Color FOG writes to HOME.

## First launch

The first time you run Color FOG, there is no saved configuration file. After the splash screen and joystick detection, Setup will run and generate a default file with twelve pre-defined themes, RGB monitor selected, zero floppy drives and the Home path set to /FOG/.

The most important setting on your first run is the monitor type (RGB or Composite). The default theme, Magic, was specially designed to look nearly identical on both types of monitors. I tuned it by eye with an RGB monitor and a composite TV side by side, so swapping monitor type is nearly imperceptible (red and grey swap; nothing's perfect).

You can customize the other settings now or simply exit Setup. **You don't have to save unless you've made changes you wish to keep.** Color FOG automatically creates `FOG.CFG` on HOME with the default settings.

To get the default configuration back, delete `FOG.CFG` from HOME and start Color FOG again. Your own settings and edited themes will be replaced by the defaults.

Press **S** to open Setup from the desktop, and **F1** for context-sensitive Help.

## Using Color FOG

Click a drive button to browse it, or press its number. Choose **Root** [ / ] to start browsing the SD card, and open a `.DSK` image to mount it and see the files inside. Color FOG's buttons and menus are meant to be explored, and Help (F1) explains each screen.

**Drive numbers.** Keys **0** to **3** select logical drives. If no button is assigned that logical drive, the key does nothing; it does not fall back to the button in that position. Keys **4** to **7** select the buttons in those positions, including **Utl** when it is shown, and an empty button does nothing. When an SD drive and a floppy share logical number 0 or 1, press the number repeatedly to alternate between them, then release the key when the desired button is selected.

Default button labels are assigned in Setup. You can Ctrl+click buttons to re-map one on-the-fly (very handy for multiple double-sided drives) but reloading FOG will reload the defaults. **Ctrl+number** does the same from the keyboard. Temporary remapping applies to the physical floppy buttons only, not the SDC buttons, and HOME's own number is protected.

The ten buttons are numbered by position:

```
+---+---+---+---+---+
| 0 | 2 | 4 | 6 | 8 |
+---+---+---+---+---+
| 1 | 3 | 5 | 7 | 9 |
+---+---+---+---+---+
```

These are button positions, not necessarily the logical drive numbers the buttons display. Positions 0 and 1 are the SD buttons, 2 to 7 are the floppy buttons, 8 is Root and 9 is Up-Level.

- **Keys 0 to 3:** select the logical drive with that number, with the shared-drive behavior described above for 0 and 1. An unassigned logical drive is not replaced by the button in the same position.
- **Keys 4 to 7:** select the corresponding button position, including Utl when present.
- **Click:** selects the drive the button represents.
- **Ctrl+number or Ctrl+click:** opens the mapping dialog for the corresponding physical floppy button.

**In Setup and FOG's on-the-fly button assignment, number keys always refer to button positions, regardless of the drive numbers you assign to them.**

**Utl** (button 6, shown when fewer than three floppy units are configured) is the quick way to reach the Utilities disk, `CFUTILS.DSK`. That disk holds the Help editor (FHEDIT) and the extra fonts, which you only need now and then, so they live on their own disk instead of using space on HOME. Press Utl to browse it. For example, Execute one of its fonts to change the display font, or mount it before using Ctrl+F1 to edit Help.

- **SD-card HOME:** Utl mounts `CFUTILS.DSK` from your Home Path into the SDC slot that is **not** HOME, **replacing whatever image is mounted there** without putting it back.
- **Floppy HOME:** Utl opens the opposite side of the HOME floppy, where the Utilities disk is expected to be. A single-sided drive has no opposite side, so Utl can't find it. In that case, access `CFUTILS` on another physical floppy, or browse the SD card to `CFUTILS.DSK` and open it manually.

### Handy keys

| Control | Action |
| --- | --- |
| Shift+Up / Down | Jump to the top or bottom of the displayed page, then move half a page at a time. |
| Shift+Left / Right | Select the first or last entry in the directory. |
| Ctrl+Click / Ctrl+Enter (in the file pane) | Mark a file. Up to 24 files can be marked. *(See **Group** under What it does.)* |
| Right click / F2 | Open the file menu while browsing a mounted disk. |
| F1 | Help. **H**, **?** and **/** also work on the Color FOG and Setup screens. |
| Ctrl+I | Disk Information and Tools. |
| S | Setup. |
| X | Exit, with confirmation. |
| Ctrl+Q | Exit to BASIC immediately. |
| BREAK | Cancel a menu. On the desktop, it asks whether to exit. |

Arrow keys repeat when held. Number keys: **8** opens the SD card root and **9** goes up one level.

## What it does

- **Browse** the SD card, mounted disk images and physical floppy drives.
- **Copy, Move, Rename and Kill** files, with batch operations for Copy, Move and Kill. Let the author know if you are interested in batch Rename.
- **Group** files into `.FOG` collections that refer to files on one or more disks without copying them.
- **Disk Information** shows the size and usage of a whole disk. From it, **CoCo DOG** can back up a supported whole disk. **HOME can be a Backup source, but it is protected from being a Backup destination.**
- **Blank disks.** Format is not available in this release. The Format button displays a notice: "Format not available. Use BACKUP with BLANK.DSK instead." To make a blank disk, back up `BLANK.DSK` onto a destination disk that is already sector-formatted, and the destination's contents are replaced with an empty disk. **All existing files on the destination disk will be lost.** This does **not** perform low-level formatting or repair unreadable sectors. `BLANK.DSK` is a standard empty 35-track Disk BASIC disk with 68 free granules; keep it read-only and use it only as a Backup source. Physical formatting has been deferred to a future release. In the meantime, SDC Explorer offers complementary disk creation (Shift+C) and physical formatting (Shift+F).
- **INFO** (file menu) shows details about a file, including the Start, End and Exec addresses of a machine-language file. It reads the headers only and never runs the file.
- **OS-9 disks** are recognized, with their volume name and a `*DOS*` entry. Choosing Execute on it **attempts to launch OS-9**, but Color FOG doesn't check whether the disk is bootable, so a successful boot is not guaranteed. Color FOG doesn't browse OS-9 files, and Disk Information shows "Allocation unavailable" for such a disk.
- **Themes.** Color FOG SD provides twelve named themes, each with separate RGB and Composite highlight, desktop and lowlight colors, while sharing the other color-role assignments. That's twelve themes with 24 possible looks! Four are permanent: Magic, Blue Sky, Lime and Victory. Eight are yours to edit: Rose, BlBonnet, Banana, Plum, Aqua, Blues, Limey and Grey. To define the Composite side of a theme, switch Setup to Composite, then edit the theme.
- **Execute programs.** One of the more unexpected accomplishments of Color FOG SD. What began as a rather hit-or-miss feature now successfully launches roughly 90% of the programs I've tried. Execute handles BASIC programs, machine-language programs, pictures (PM3, PM4, MAX) and fonts.

If a program fails to launch from Color FOG, you can try again. Select Execute and press Ctrl+Enter to invoke the alternative machine-language launcher for an eligible BIN file. This stricter launcher still might fail, but most often works.

Programs launched from Color FOG will not return to it unless specifically designed to do so, such as Color FOG modules. Make a backup before trying anything that writes to a disk. Color FOG can rename, move and delete real files. That's sort of the point.

## Help and more documentation

- **Project home:** <https://github.com/LaCoCoStrangiato/ColorFOG-SD>
- Press **F1** in Color FOG, Setup or Theme for Help. Help comes from `FOG.HLP` on HOME.
- **Editing Help.** Ctrl+F1 opens the Help editor (FHEDIT) for the current screen. `CFUTILS` must already be mounted in the other SDC drive (the one that is not HOME) before you press Ctrl+F1. With an SD HOME, Utl mounts it there for you. Help editing is not supported when running Color FOG from a physical floppy HOME disk. Press the right mouse button to return when you are not editing.
- **Color FOG Unravelled** is the developer guide: [Markdown](docs/Color%20FOG%20Unravelled.md) and [PDF](docs/Color%20FOG%20Unravelled.pdf). It explains how the program works.
- [**The Art of GUI**](docs/The%20Art%20of%20GUI.md) shows how to borrow Color FOG's GUI routines in your own program.
- The engineering history ([CHECKPOINTS](docs/CHECKPOINTS.md)) and [ROADMAP](docs/ROADMAP.md) record what was built and tested, and what comes next.
- [ACKNOWLEDGMENTS](ACKNOWLEDGMENTS.md) lists the people and projects behind Color FOG, with the third-party font notice.

## A little history

Color FOG stands for **Color File Operations GUI**.

The original Color FOG dates back to 2002. Its guiding principle was ease of use: replacing typed Disk BASIC commands with a graphical, point-and-click interface. Originally developed for floppy-based Disk Extended Color BASIC (DECB) systems using Alan DeKok's Custom Color BASIC overlay, it incorporated my disk enhancements, including a 6 ms step rate, fewer error retries and flexible drive mapping.

Version 1.0 was released in 2004 with RGBDOS and HDB-DOS support and the first working implementation of .FOG files, allowing users to organize collections of files without moving or duplicating them.

Color FOG SD carries that original philosophy forward to the CoCo SDC.

The CoCo SDC has changed the way many of us use storage on a real CoCo, so Color FOG was reworked specifically around that environment rather than trying to make the old RGB/HDB-DOS architecture pretend nothing has changed.

A lot of the original program is still recognizable. Some of it has been rewritten, some long-standing unfinished features have finally been added, and some code has undoubtedly wondered why nobody let it retire.

The original v1 installer, disk image and documentation are preserved separately as historical material.

## Status

The final HOME image passed eight physical checks on my CoCo 3. All three packaged images match the release inventory. The BLANK.DSK Backup workaround was tested separately during NOFMT acceptance. I have also used Color FOG from a physical floppy HOME disk on many occasions, though that setup was not part of the final acceptance checklist.

If something doesn't work, it may be a bug. If something does work, we're calling that progress.

## License and credits

Color FOG's original software and documentation are released under the **MIT License**. See `LICENSE`. Copyright © 2002, 2004, 2026 Robert Emery.

Third-party materials are not covered by that license. They remain subject to their respective rights, licenses and attributions. See [ACKNOWLEDGMENTS](ACKNOWLEDGMENTS.md) for the development team, everyone who helped along the way, and the third-party font notice.

`COCO3.FNT` is included on `CFUTILS.DSK` for convenience. It is the font already present in the CoCo 3 ROM. All other included fonts remain the property of their original creators and are included for demonstrational purposes.

## Standard disclaimer

No warranty is made that this program will not thrash your data into tiny shards of broken bytes. I didn't design it to do that, but "defecation occurs." Always make backups of your software and data, and frequently save work in progress.

I will not be responsible or liable for loss of data, media, sleep, or any other tangible or intangible entity as a result of using this program, or anything else.

Now, be excellent to each other... and party on, dudes!

---

**Robert Emery ("CoCoNut Bob")**
Strangiato Software
