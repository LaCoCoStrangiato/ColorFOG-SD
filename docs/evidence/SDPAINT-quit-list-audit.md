# SDPAINT Quit and LIST investigation

This is a read-only source comparison with Version 1 and a VCC check
using private, unchanged copies of SDPAINT.DSK. The only program
sizing was a standalone tokenization of one proposed LIST line.
[SDPAINT hardware acceptance](../../VCCTEST/SDPAINT/VERIFY.md)

## Quit and BASIC's default drive

Both original Version 1 variants put the current browsing drive in
the exit message at lines 998/999 and leave BASIC's default drive
alone. The original README describes Q as a quick exit that preserves
the variables. It does not promise a restart on HOME. The maintained
browser similarly prints DR at 998 and goes back to BASIC at 999
without a DRIVE command. The confirmed X exit goes through 995 and
native Leave before 999. Q dispatches directly to 999.

Disk BASIC's default drive at `$095A` is distinct from the last
DSKCON drive at `$00EB`. On plain RUN of the resident FOG.BAZ, line 6
takes the default as DR, selects HOME for module resources, then line
110 returns to DR for the initial directory read. A named
`RUN"FOG"` is a different operation. Its initial file lookup uses the
default drive unless the filename specifies a drive. The loader uses
the last I/O drive to identify HOME on fresh initialization.

In VCC, HOME was mounted on logical 0 and logical 1 had no image.
Entering SD browsing left HD=0, DR=1 and the default drive at 1.
After confirmed Quit, the default was still 1. Plain RUN
re-entered FOG.BAZ on drive 1. The directory read hit EC=20 at line 70,
and the existing no-disk recovery returned to the GUI. After another
Quit, `DRIVE0:RUN` started on HOME and listed its files.
With CFUTILS mounted on logical 1, the same plain RUN succeeded
and listed CFUTILS while the default remained 1. The outcome depends
on the media in the drive selected at Quit.

**Recommendation for approval.** Returning BASIC's default drive to
HOME on a deliberate Quit is appropriate if the intended experience
is that RUN resumes at HOME. It changes the original last-drive
behavior. Use the existing HOME value HD and a plain DRIVE command,
which selects the default without changing the selected drive's
SD or floppy mode. Scope the change to the normal confirmed Quit
and the direct quick-exit route, and keep the printed drive and BASIC
default consistent. Shared 998/999 also serve external BIN return,
DOS handoff or fatal reporting. Those routes can depend on the
original drive and should keep their current behavior. Verify HOME
in both logical SD positions, an empty drive, a valid non-HOME disk,
and the selected source on external program and DOS paths.
[FOG.BAZ exit](../../SRC512/FOG.BAZ) ·
[FOG.BAZ entry](../../SRC512/FOG.BAZ) ·
[Loader](../../SRC512/FOG.BAS) ·
[Drive variable notes](<../Color FOG Unravelled.txt:677>) ·
Original Version 1 archive (retained privately)

## The LIST overwrite

The original CCB and HDB browsers draw `D$(14)` at 34 and print
the selection count at 35 with `HPRINT(4,6),T$` (CCB spells it
`HPRINT@`). FOG.DAT's LIST drawing starts at pixel (8,55) and
uses the rectangle x=8–27, y=48–55. The original count starts
printing at x=32. For a positive count, STR$ supplies the
leading space, so the first digit is in character column 5.

Current line 34 draws the same button and calls 310 for the count.
Line 311 changed the output to `HPRINT(1,6),LEFT$("   "+T$+CL$,25)`.
The three added leading spaces place the digits where they used
to be, but HPRINT fills the text background. It writes columns
1–3, x=8–31, over the button that line 34 just drew. The trailing
padding is to the right of the count. There is no separate clear
between drawing the button and printing the count. In a settled
VCC capture from an unchanged SDPAINT copy, the first mark set FS
to 1 and drew the count. Every pixel in the LIST rectangle
remained background color 14, matching the unmarked screen.
Robert observed the button being covered with multiple marks.

```basic
311 HPRINT(4,6),LEFT$(T$+CL$,22):RETURN
```

This proposed line leaves columns 1–3 alone, preserves the count
position, and still clears the count field through column 25.
That right-side padding can remove a longer preceding footer.
The standalone line tokenizes six bytes shorter than the current
line. The expected result comes from clipping the text field.
It requires no refresh of the button.

There is a separate restoration edge. FOG 308 writes the loading
footer from column 1, HELP 6 writes its own title there, and FOG
1166 calls the broad line 37 clear after restoring FS at 1165.
Those writes still cover the button when marks survive HELP.
If the repair is to preserve LIST across HELP as well as during
marking, keep those writes out of columns 1–3 while marks survive.
The saved HELP packet already includes the mark count at Q+11.
Keep the full line 37 clear when line 38 actually clears selection.
Also verify the explicit Used/Free footer at line 800 if it is
used with marks active. It occupies the same pane and has its own
write. These routes are separate from the immediate line 311 fix.
[Current draw and count](../../SRC512/FOG.BAZ) ·
[Count output](../../SRC512/FOG.BAZ) ·
[HELP footer](../../SRC512/HELP.BAZ) ·
[HELP restoration](../../SRC512/FOG.BAZ) ·
[Original HPRINT notes](<../../V1_Installer+docs/Color FOG Unravelled.txt:489>)
