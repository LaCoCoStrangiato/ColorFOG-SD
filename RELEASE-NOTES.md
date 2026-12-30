# Color FOG SD: Release Notes

**This is the first public release of Color FOG SD.**

**Version:** Color FOG SD 1.0 (release tag `v1.0`). **Build:** `cfsd512-261227.4`. **Download:** `ColorFOG-SD-1.0.zip`. **Release date:** December 31, 2026.

Color FOG SD is the CoCo SDC version of Color FOG, the graphical file manager for the Tandy Color Computer 3 (version 1.0 released in 2004). The SD edition has its own version sequence; Color FOG SD 1.0 is distinct from the original Color FOG 1.0 of 2004.

### What is in the download

| File | What it is | SHA-256 |
| --- | --- | --- |
| `FOG/CFSD512.DSK` | Color FOG (the HOME disk) | `bacdc00990d145ec252141cc21880267c441fdac1b8e9c8439b94eb662b6baa7` |
| `FOG/CFUTILS.DSK` | Utilities disk: Help editor and extra fonts | `a584441da302088322162976ff5707827ac1b369540db891055dbc0fcd36a10f` |
| `FOG/BLANK.DSK` | An empty, read-only disk used as a Backup source to make blank disks | `f763549c1e6ab4ab433b3b0083c938b84b470fa75eacec093a5b438185528caa` |

There is no installer. The download contains a `FOG` folder with the three images. Copy the `FOG` folder to the root of your SD card and follow the ReadMe.

### Highlights

- Browse the SD card, open `.DSK` images and see the files inside, with the original Color FOG look and feel.
- Copy, Move, Rename and Kill files, with batch operations for Copy, Move and Kill. If a batch Copy meets a file that already exists, you can skip it or cancel the batch. A full destination stops the batch.
- Group files into `.FOG` collections that refer to files without copying them.
- Held-down arrow keys repeat, and Shift shortcuts jump around a directory: Shift+Up and Shift+Down move to the top or bottom of the page and then half a page at a time; Shift+Left and Shift+Right go to the first or last entry.
- Disk Information shows size and usage for a whole disk. **CoCo DOG**, the disk tool, is built into Color FOG SD and offers whole-disk Backup from there. Its standalone edition is not included in this release.
- INFO shows details about a file, including the Start, End and Exec addresses of a machine-language file, without running it.
- Twelve pre-defined themes (four permanent, eight editable), a theme editor, and a Setup screen for monitor type, floppy drives and the default configuration.
- Context-sensitive Help (F1) and a Help editor on the Utilities disk.
- OS-9 disks are recognized, with their volume name.
- Updated startup acknowledgments. Launching again after a clean exit is considerably faster than a cold start.

### First launch

HOME ships without a saved configuration. On first launch Setup appears by itself and creates a complete default configuration (Magic theme, RGB monitor, no physical floppy drives, Home Path `/FOG/`). You do not need to save unless you make changes you wish to keep. To return to the defaults later, delete `FOG.CFG` from HOME.

### Requirements

A Color Computer 3 with 512K RAM, a CoCo SDC, **Disk Extended Color BASIC 1.1** (version 1.0 is not compatible), and a **writable** HOME disk (normally an image on the SD card). Color FOG creates its configuration and keeps swap files on HOME, so first launch cannot complete if HOME is write-protected. Physical floppy drives are optional and require the appropriate disk controller and Multi-Pak Interface (MPI). Color FOG SD does not provide a dedicated compatibility screen or a comprehensive hardware and firmware compatibility check. The startup code does probe banked memory, and the Loader checks its status, but unsuitable hardware or software may still show errors or need a reset.

### Blank disks and Format

**Format is not available in this release.** The Format button shows a notice that tells you to use Backup with `BLANK.DSK` instead. Backing up `BLANK.DSK` onto a destination disk that is already sector-formatted replaces the destination's contents with an empty disk. **All existing files on the destination disk will be lost.** It does not perform low-level formatting and does not repair unreadable sectors. HOME is protected as a Backup destination. **Physical formatting has been deferred to a future release.** SDC Explorer offers disk creation (Shift+C) and physical formatting (Shift+F) in the meantime.

### Known limitations

- Format is unavailable (see above).
- Rename is not available in batch operations.
- Utl, with an SD HOME, mounts `CFUTILS.DSK` into the SDC slot that is not HOME and replaces whatever image was mounted there, without restoring it.
- Ctrl+F1 (Help editor) needs `CFUTILS.DSK` already mounted in the other SDC drive, the one that is not HOME. With an SD HOME, Utl mounts it there. Help editing is not supported from a physical floppy HOME.
- The supplied font collection on HOME expects its files in `/FOG/`. If you install somewhere else, rebuild its links using Group. Changing Home Path does not update them.
- OS-9 disks are recognized but not browsed. Execute attempts to launch OS-9 without checking that the disk is bootable, and Disk Information shows "Allocation unavailable" for them.
- Running Color FOG from a physical floppy HOME is possible but was not part of the final acceptance checks. An SD-card HOME is the designed setup.
- Programs launched from Color FOG will not return to it unless specifically designed to do so, such as Color FOG modules. If a program fails to launch, try again. Select Execute and press Ctrl+Enter to invoke the alternative machine-language launcher for an eligible BIN file. This uses a stricter launcher that most often works but may still fail. (Ctrl+Enter in the file pane marks files.)

### Testing

The final HOME image passed eight physical checks on Robert Emery’s CoCo 3. All three packaged images match the release inventory. The BLANK.DSK Backup workaround was tested separately during NOFMT acceptance. Those eight checks are separate from the original reconciled acceptance checklist. The download also holds `README.md`, `RELEASE-NOTES.md` (this document) and `ACKNOWLEDGMENTS.md`, and `BUILD.json`, which lists every file on each image with its size, SHA-256 and module marker, `VERIFICATION.txt`, a short plain-text verification summary, and `LICENSE`, the MIT License text. At packaging, the three images were extracted from `ColorFOG-SD-1.0.zip` and their SHA-256 values were compared with the table above; all three matched. `FOG/BLANK.DSK` is stored in the archive with the read-only attribute. Some extraction programs ignore that attribute, so check it after extracting and set it yourself if needed.

### Not included

- The original 2004 installer and its files are preserved separately as historical material, with their original terms, and are not part of this download. Reconstructed packages of the historical releases (Color FOG 0.93b, 0.99b and 1.0 of 2004) are separate from this download. They were assembled from the surviving files and are not the original distribution archives. The disk images in them are unmodified, personal contact details are redacted from the included documentation, and the contents keep their original terms and are not covered by the MIT License.
- Tandy executable code. `COCO3.FNT` on `CFUTILS.DSK` is a font file holding the character set already present in the CoCo 3's ROM. It is third-party material, included for convenience, and is not covered by the MIT License.

### License and credits

Original software and documentation are under the MIT License (see `LICENSE`). Third-party material, including the fonts on `CFUTILS.DSK`, is not covered by that license. They remain subject to their respective rights, licenses and attributions. The fonts are included for demonstrative purposes only, and the authors of some of them have not been identified; see `ACKNOWLEDGMENTS.md`.

### Documentation

Project home: <https://github.com/LaCoCoStrangiato/ColorFOG-SD>. ReadMe; Help (F1); *Color FOG Unravelled* (the developer guide, Markdown and PDF); *The Art of GUI*; ROADMAP; CHECKPOINTS.
