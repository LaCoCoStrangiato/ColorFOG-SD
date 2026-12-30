# The Art of GUI... Just Add You

## A Color FOG Application Developer's Guide

Start with a working CoCo program that already does the part you need. Find out what makes that part work. Keep it, take away the rest, and spend your time on the application.

**Understand what you have. Remove what you don't need. Build what you want.**

This guide uses the hardware-accepted ALLOCC edition of Color FOG SD, `FOG-261213.7` at `31f1097`. Its target is the maintained 512K CoCo 3 environment in `SRC512/`. An independent application can borrow a configuration file, a drawing routine, or an input technique and still run from Disk BASIC in its own right. A module can also take over the live FOG screen and return through a specific existing handoff. Those are different starting conditions. [Color FOG Unravelled — 2026-12-13](<Color FOG Unravelled - 2026-12-13.txt>) · [ALLOCC verification](../VCCTEST/ALLOCC/VERIFY.md)

**How to use the listings.** BASIC numbers cited in prose are lines in the named working module. The numbered blocks are illustrative adaptations in the guide's own line space. They have been reviewed against source, but they have not been tokenized, built, or run. Examples 2 and 3 are replacements and additions to earlier blocks. Example 4 is a receiver fragment. Example 5 shows how to use that receiver in the existing INFO handoff. The archive's verified programs and these teaching adaptations have separate test status.

## Begin by subtracting

1. **Pick the nearest donor.** Start with `UTIL.BAS` if your program owns its screen, `SETUP.BAZ` if it is primarily a settings editor, `FOG.BAZ` if its existing selection behavior is the feature, or `INFO.BAZ` if it is a small viewer over a live FOG session. Choose the donor by behavior and entry conditions.
2. **Trace one trip through the program.** Follow entry, resource read, first draw, input, action, cancellation, and exit. For a `GOSUB`, look through its callees for scratch writes. For a `LOAD ...,R`, find the producer and consumer of any saved bytes. Color BASIC gives subroutines shared variables, and loading another program replaces ordinary variables.
3. **Give each retained routine a reason.** List the inputs, outputs, shared files or memory, and anything it clobbers. Remove a feature together with its caller, scratch state, reserved buffers, and cleanup, after checking whether the remaining code uses those resources. Keep working draw order and geometry when they carry a visible result.
4. **Test the boundary you kept.** A keyboard viewer can leave the joystick and cursor out entirely. A pointer needs a saved background. It can run independently of the filesystem browser. An application that needs the user's font can load one file without adopting a FOG packet. Carry forward the existing return protocol only when the caller supplies the state that protocol expects.

| I want to keep | Smallest working source to study | What the retained part needs |
| --- | --- | --- |
| Monitor, palette, color roles | `UTIL.BAS` 680–690 and 100–105 | `FOG.CFG` records 1 and 2, a readable preferences drive, and a CoCo 3 graphics mode |
| Default font | `UTIL.BAS` 6–8 and `FOG.BAS` 30 | `FOG.FNT` on the preferences drive for a cold application, or the live font when entered under FOG |
| Keyboard controls | `UTIL.BAS` 125–136 and 230–234 | A current key value, a bounded choice, and a cancel/exit path |
| Pointer and clicks | `UTIL.BAS` 28, 36, 38, 200–206 and 240. `FOG.BAZ` 132–138 | Input side, current and sampled coordinates, cursor art, button latch, and one saved rectangle |
| Bevel or popup | `UTIL.BAS` 10, 15, 105–106, 140–149 and 703 | Drawing colors, geometry and initialized text. A popup that restores the previous screen also needs an artwork buffer and a different saved-background buffer |
| Native graphics support | `FOG.BAS` 70–71, 370–375 and `SETUP.BAZ` 850–878 | The exact helper and its installed state or load prerequisites |
| Selected file supplied by FOG | `FOG.BAZ` 1150–1157 and `INFO.BAZ` 4–10 | The INFO launch path, Q tag 73, the selected file and drive, and the correct presentation context |
| Restore the FOG view | `INFO.BAZ` 900–902 and `FOG.BAZ` 1160–1162 | The matching Q packet, retained display and native state, saved source drive, and the appropriate return tag |

Use Unravelled sections 2, 7, 9, 11–13, 15 and 17 to resolve ownership questions as they arise. Use the original module's entry conditions to judge which routines can be transplanted. [Unravelled](<Color FOG Unravelled - 2026-12-13.txt>) · [Utilities source](../SRC512/UTIL.BAS) · [FOG source](../SRC512/FOG.BAZ)

## 1. Standalone application using display preferences

**Donor.** `UTIL.BAS` 680–690 reads and validates the display records, then 100–105 applies monitor and palette. The example keeps the text role only. It supplies the preferences disk explicitly and makes its own screen. Remove HOME discovery, the Utilities action menu, the drawing file, the cursor, and the native service.

The preferences drive is where this application reads `FOG.CFG`. It can be the FOG HOME disk, but the application does not claim or change HOME. Disk BASIC's default drive (`$095A`) and its last-I/O drive (`$00EB`) have different meanings. A qualified filename addresses the preferences disk directly and can change last-I/O even though the default remains alone. The disk or image must already be reachable on that logical drive. [Unravelled sections 5, 11.2](<Color FOG Unravelled - 2026-12-13.txt>)

| Retain | Reason |
| --- | --- |
| Record 1 header, monitor byte and `TC` | Verify format, choose RGB or composite, and pick the user's text role |
| Record 2 header and 16 palette values | Use the saved palette as it appeared when configured, including highlight, desktop and lowlight |
| Qualified `OPEN"I"` followed by qualified `OPEN"D"` | Verify that the file exists before random access. In Disk BASIC, opening an absent file in random mode can create it |
| `FIELD`, `GET` and `CLOSE` | Use the project's existing 64-byte records. Extract the required bytes while the field is open, then release the channel |
| Normal BREAK and a diagnostic exit | Keep BASIC's standard exit behavior for a small independent program |

The file header is `"CF"+CHR$(1)+CHR$(record)`. In record 1 the one-based positions used here are 5 for monitor and 7 for `TC`. Record 2 palette bytes are positions 5–20. The active theme number is unnecessary when using the saved palette itself. For an application that only needs the monitor selection, keep the record 1 check and position 5, and remove the record 2 read, palette array, palette loop and border setting. The reader skips drive configuration, sounds and keys. The existence probe is the same file-mode pattern used by `FOGOPS.BAZ` 847. [Utilities 681–690](../SRC512/UTIL.BAS) · [FOGOPS 847](../SRC512/FOGOPS.BAZ)

**Illustrative listing.** Start from ordinary CoCo 3 Disk BASIC with the preferences disk mounted. This example reports missing/unreadable data through its error path, and a wrong record header through its validation path.

```basic
10 WIDTH40:INPUT"Preferences drive (0-3)";HD
15 IFHD<0 ORHD>3 ORHD<>INT(HD) THEN10
20 POKE&HADEB,189:ONERRGOTO900:DIMP(15)
30 F$="FOG.CFG:"+CHR$(48+HD):GOSUB200
35 IFOK=0 THEN880
45 IFMT=1 THENRGB ELSECOMPOSITE
48 FORN=0TO15:PALETTEN,P(N):NEXT
50 HSCREEN2:HCLS14:POKE&HFF9A,P(14)
60 HCOLORTC,14:HPRINT(1,2),"Display preferences loaded"
70 K$=INKEY$:IFK$="" THEN70
80 GOTO950
200 OK=0:OPEN"I",#1,F$:CLOSE#1
210 OPEN"D",#1,F$,64:FIELD#1,64 AS A$:IFLOF(1)<2 THEN280
220 GET#1,1:IFLEFT$(A$,4)<>"CF"+CHR$(1)+CHR$(1) THEN280
230 MT=ASC(MID$(A$,5,1)):TC=ASC(MID$(A$,7,1))
232 IFMT>1 ORTC>15 OR(TC>9 ANDTC<13) THEN280
240 GET#1,2:IFLEFT$(A$,4)<>"CF"+CHR$(1)+CHR$(2) THEN280
250 FORN=0TO15:P(N)=ASC(MID$(A$,N+5,1)):IFP(N)>63 THEN280
260 NEXT
270 OK=1
280 CLOSE#1:RETURN
880 PRINT"Invalid display preferences":END
900 POKE&HADEB,189:?ERNO"in"ERLIN::E=ERNO:L=ERLIN
910 ONERRGOTO0:CLOSE:HSCREEN0:PRINT"Error";E;" in";L:END
950 HSCREEN0:PALETTE0,11:PALETTE8,63:END
```

The example owns channel 1, the palette, and the screen. `A$` is fielded storage between `FIELD` and `CLOSE`. `P()`, `MT` and `TC` hold the values the caller can retain. `N` is scratch. `OK=1` means both records qualified. Enter the graphics mode only after that result. The exit uses the ordinary text palette convention shown by Utilities. It does not snapshot the prior graphics or glyphs. [Utilities 680–690, 990–995](../SRC512/UTIL.BAS)

**Add just the font.** Insert the following after successful configuration, before drawing:

```basic
40 LOADM"FOG.FNT:"+CHR$(48+HD)
```

`FOG.FNT` is the installed default font. The optional font provenance record in `FOG.CFG` describes where that file came from. Reading the provenance to find an alternative file is unnecessary. A program launched over the live FOG desktop usually already has the preferred glyphs in memory. This load changes the active font for the session. Use it on a cold entry when that change is wanted. Omit line 40 to use the existing font. [FOG.BAS 30](../SRC512/FOG.BAS) · [UTIL.BAS 6–8](../SRC512/UTIL.BAS) · [Unravelled sections 10.3, 11.2](<Color FOG Unravelled - 2026-12-13.txt>)

## 2. Keyboard-operated graphical application

**Donor.** The Utilities menu already uses text, a beveled edge, a selected label and keyboard actions. Keep the border at `UTIL.BAS` 703, the selected-label drawing idea from 140–149, and the key input/reset from 125–136 and 230–234. Leave out mouse hits, `HBUFF`, the font generator, and FOG's configurable `C$` command map. The example's two choices have deliberately fixed keys.

For a visible selection color, take `SC` from position 8 of config record 1. Add line 235 to Example 1 before the reader fetches record 2. Replace lines 60–80 with the two lines below and add 300–361. The first draw paints the two borders, and navigation repaints only the two affected labels. `X/Y` belong to the drawing string. `I` is a label index, `O` is the old selection, and `S` is the current one. [Utilities 140–149, 685, 703](../SRC512/UTIL.BAS)

```basic
60 HCOLORTC,14:HPRINT(1,2),"Arrows choose. Enter acts."
70 GOTO300
235 SC=ASC(MID$(A$,8,1)):IFSC>15 OR(SC>9 ANDSC<13) THEN280
300 DIMM$(2):M$(1)="Show swatch ":M$(2)="Exit        ":S=1
305 D$="BM=X;,=Y;BG5BL87C13U10R184DC15D9L183A0"
310 FORI=1TO2:X=160:Y=59+16*I:HDRAWD$:GOSUB360:NEXTI
320 K$=INKEY$:K=0:IFK$<>"" THENK=ASC(K$)
321 IFK=3 OR(PEEK(340)AND64)=0 THEN950
322 IF(PEEK(342)AND64)=0 AND(K=67 ORK=99) THEN950
325 IFK=8 ORK=9 ORK=10 ORK=94 THENO=S:S=3-S:I=O:GOSUB360:I=S:GOSUB360:GOTO320
330 IFK<>13 ANDK<>32 THEN320
332 IFS=2 THEN950
334 HCOLORTC,14:HLINE(96,116)-(223,139),PSET,BF
336 GOTO320
360 HCOLORTC,14:IFI=S THENHCOLORSC,14
361 HPRINT(13,7+2*I),M$(I):RETURN
```

The swatch is the example's application action. Replace that one action with your work. The menu needs only a selected item and its previous label. Assign `K=0` on every poll before interpreting a new key to avoid treating an old code as a new event. `CHR$(3)` is one observed cancel input, and the matrix checks correspond to BREAK and CTRL held with C/c. With the normal ROM BREAK patch, BASIC may already service BREAK. An app that deliberately runs with `POKE&HADEB,57` must handle cancellation explicitly and restore `189` on normal exit and error entry. Plain C remains available for application commands. [Utilities 125–136, 230–234](../SRC512/UTIL.BAS) · [FOG.BAZ 190](../SRC512/FOG.BAZ) · [Unravelled section 9.1](<Color FOG Unravelled - 2026-12-13.txt>)

## 3. Mouse- or joystick-operated graphical application

**Donor.** Take the Utilities pointer sequence plus the release latch in `FOG.BAZ`. Keep Example 2's initial palette, buttons and action. Add a saved rectangle for the cursor and sample input on the correct side. The left and right sides use joystick channel bases `J=0` or `J=2`. In a validated live FOG session, `(PEEK(GL)AND128)/64` gives that base. This independent example chooses the side explicitly at line 301.

Read just the first sequential entry in `FOG.DAT` for the pointer. The Utilities reader loops over all 17 records because it also needs artwork from the end. This example owns the screen and allocates only `HBUFF1,20` for the pointer. An integrated application must honor the caller's active HBUFF page and allocations. [Utilities 28, 36, 38, 105, 200–206, 700–705](../SRC512/UTIL.BAS) · [FOG.BAZ 132–138](../SRC512/FOG.BAZ)

Add lines 301–303 and 315–316 to Example 2, replace 320–336 with the lines below, and keep 360–361.

```basic
301 J=0:OPEN"I",#1,"FOG.DAT:"+CHR$(48+HD):INPUT#1,CU$:CLOSE#1
302 IF CU$="" THEN950
303 HBUFF0:HBUFF1,20:DEFFNX(X)=INT(X*10/2)+6:DEFFNY(Y)=Y*3
315 GOSUB410:CX=OX:CY=OY:GOSUB430:CL=0
316 IFBUTTON(J)>0 THEN316
320 K$=INKEY$:K=0:IFK$<>"" THENK=ASC(K$)
321 IFK=3 OR(PEEK(340)AND64)=0 ORBUTTON(J+1)>0 THEN340
322 IF(PEEK(342)AND64)=0 AND(K=67 ORK=99) THEN340
323 GOSUB410:IFCX<>OX ORCY<>OY THENGOSUB420:CX=OX:CY=OY:GOSUB430
324 L=BUTTON(J):IFCL=1 ANDL=0 THEN330
325 CL=L:GOTO320
330 CL=0:I=0:IFCX<68 ORCX>252 THEN320
331 IFCY>=70 ANDCY<=80 THENI=1
332 IFCY>=86 ANDCY<=96 THENI=2
333 IFI=0 THEN320
334 GOSUB420:O=S:S=I:I=O:GOSUB360:I=S:GOSUB360
335 IFS=2 THEN950
336 HCOLORTC,14:HLINE(96,116)-(223,139),PSET,BF
337 GOSUB430:GOTO320
340 GOSUB420:GOTO950
410 N=JOYSTK(0):OX=FNX(JOYSTK(J)):OY=FNY(JOYSTK(J+1))
411 IFOX<6 THENOX=6
412 IFOX>319 THENOX=319
413 IFOY>187 THENOY=187
414 RETURN
420 HPUT(CX-6,CY)-(CX,CY+4),1,PSET:RETURN
430 HGET(CX-6,CY)-(CX,CY+4),1:HDRAWCU$:RETURN
```

Change line 60 to display `"Click a button. Right-click exits."`. The separate sample `OX/OY` lets 420 restore the old pixels at `CX/CY` before replacing those coordinates. The lower X limit protects `CX-6`; the upper Y limit leaves room for `CY+4`. The left button's held state records a pending action in `CL` and the release acts once. The bounds match the two drawn borders. If an action repaints any area under the pointer, first erase it and then capture the new pixels after the action. Drawing a second pointer over a still-visible first pointer corrupts the saved rectangle. [Utilities 36–38, 200–206](../SRC512/UTIL.BAS) · [FOG.BAZ 128–138](../SRC512/FOG.BAZ) · [Unravelled section 7](<Color FOG Unravelled - 2026-12-13.txt>)

### Keep the dialog only if the application needs it

For an application that owns its screen, `UTIL.BAS` 105–106 builds the wide popup once into buffer 2 and allocates buffer 3 for the region the popup will cover. The normal pointer save remains buffer 1. Use that single-page arrangement in an independent program. If there are no modal questions, omit buffers 2 and 3 and the capture/restore routines.

The following pieces use the Utilities geometry. Call 600 from line 303 in place of HBUFF0 and HBUFF1,20, keeping the two function definitions that follow. This builds the template **before** drawing your application's chrome. Give the application a reason to call the dialog. Set `T1$`, `T2$` and `T3$` at the call site and supply its own acknowledgment or choices. Read `MC` at record 1 position 9 and `BC` at position 11 while that FIELD is live, validating allowed color roles as for `SC`. `HCLS14` here finishes initial template construction on an application-owned screen.

```basic
600 HBUFF0:HBUFF1,20:HBUFF2,3899:HBUFF3,3850
601 HCOLORBC,BC:HLINE(64,68)-(249,108),PSET,BF
602 HDRAW"BM64,71C=BC;ND35R183ND35UL183U2R183DLC=MC;ND36L181D36R180BUC=BC;L179UR179BD3RL181RBDC0DNR183UR183U37LD36C=MC;":HGET(64,68)-(249,108),2:HCLS14:RETURN
610 HGET(64,68)-(249,108),3:RETURN
620 HPUT(64,68)-(249,108),2,PSET:HCOLORMC,BC
621 HPRINT(20-LEN(T1$)/2,9),T1$:HPRINT(20-LEN(T2$)/2,10),T2$
622 HPRINT(20-LEN(T3$)/2,11),T3$:RETURN
630 HPUT(64,68)-(249,108),3,PSET:RETURN
```

Call 600 once, then 610 before the first draw of a particular modal dialog, 620 to display it, and 630 to restore the covered screen. If the mouse is visible, erase it before capture or restore and draw it again after the operation. Keep all display fields nonempty, and use exactly two spaces for an intentionally blank popup field. Leave deliberate padding in place when it erases older text. [Utilities 10, 15, 105–106, 480](../SRC512/UTIL.BAS) · [Unravelled sections 7, 13.2](<Color FOG Unravelled - 2026-12-13.txt>)

In a FOG module, 16 and 19 of `FOG.BAZ` select different HBUFF banks. The wide artwork is alternate buffer 2, while the popup and cursor saves are on the normal page. Copying just FOG line 15 into a standalone application would require Loader's exact templates and page state. Conversely, an integrated module can use the existing artwork without rebuilding it, but should restore the normal HBUFF page before using its cursor or background buffers. Observe the page selected on return from each drawing routine. [FOG.BAZ 10, 15–19](../SRC512/FOG.BAZ) · [FOG.BAS 40–46](../SRC512/FOG.BAS)

### Optional native assistance

The pointer and dialog examples use ordinary CoCo 3 graphics commands. The following are separate decisions, each with a working donor.

| Existing helper | Appropriate use | Keep with it |
| --- | --- | --- |
| Loader's `USR0` palette helper at `$01E0` | Change the whole palette from a sixteen-byte palette string as in Loader 70–71 | Installed CASBUF helper and `DEFUSR0` setup at 375. If a one-time loop is enough, keep `PALETTE` and drop the helper |
| FOG HPRINT background hook at `$01F0` | Overwrite old text with foreground and background in the existing FOG UI | Live helper, ROM operands, initialized display strings and redraw ownership. An independent app can clear its own field with existing graphics commands instead |
| `PAL.BIN` chart at `$0E00` | Reuse SETUP's 64-color display technique | SETUP's `$0F00` table, exact load location and display setup, exit/restore sequence, and free ownership of those ranges |
| Native SD presenter | An application actually adopting FOG's SD browser and its array/binding API | Installed banks, guarded entry, mailbox, bounds, string descriptors and state owner. It is unnecessary for ordinary buttons, font, input or file reading |

Start with the BASIC donor code. Consider a helper when the call solves a measured problem or preserves an already-working effect. A verified native entry point is still conditional on the memory layout and caller that it documents. [FOG.BAS 70–71, 370–375](../SRC512/FOG.BAS) · [SETUP.BAZ 850–878](../SRC512/SETUP.BAZ) · [Unravelled sections 13, 15–16](<Color FOG Unravelled - 2026-12-13.txt>)

**Palette helper fragment for an already initialized module.** If your module has a 16-entry palette array and is already using FOG's installed CASBUF helper, pass sixteen color bytes. This follows the Loader's palette-string call. In the independent example, its one-time `PALETTE` loop is enough and uses no CASBUF. [FOG.BAS 50–71, 375](../SRC512/FOG.BAS)

```basic
560 PA$="":FORN=0TO15:PA$=PA$+CHR$(P(N)):NEXT
561 DEFUSR0=&H1E0:R$=USR0(PA$)
```

## 4. Utility launched from Color FOG with file parameters

**Donor.** INFO is a working parameterized application. FOG fills a saved packet, sets `Q+0` to 73, and loads `INFO.BAZ` on HOME. INFO reads the selected filename and drive after BASIC has replaced the caller's ordinary variables. FOG's ordinary **Execute** for a `.BAS` file simply selects the file's drive and loads the program. It does not supply the selected-file packet to an arbitrary application. There is no generic argument or third-party registration interface in ALLOCC. [FOG.BAZ 660–666, 1150–1157](../SRC512/FOG.BAZ) · [INFO.BAZ 4–12](../SRC512/INFO.BAZ)

Choose which producer you can actually use. The following fragment demonstrates the **mounted-file subset of the existing INFO receiver**. Use it to understand or derive a viewer around that contract. It is not a second registered INFO target. An independent program normally asks for its input file, and a new FOG action would need an explicitly implemented sender and receiver.

```text
FOG selects the file
  -> 1153 pads its display name in U$
  -> 1154 writes drive, selection/context and name, then commits tag 73
  -> 1157 selects HOME and loads INFO.BAZ
  -> the receiving BASIC program validates the packet before using it
```

| Input in this subset | Why keep it |
| --- | --- |
| `"FOG"` in `$01DA–$01DC` and Q tag 73 | Establish the intended caller and request. A signature alone does not validate the packet |
| GL low six bits `1` and `Q+21=0` | Restrict this example to a normal mounted file. INFO has different paths for an image highlighted in the SD browser and a collection reference |
| `HD=PEEK(GL+1)AND3` | HOME for loading FOG or its resources |
| `DR=LPEEK(Q+1)`, range `0..3` | The selected file's logical drive. HOME may differ from that drive |
| `Q+5..16` | Selected filename, padded to 12 bytes, remove only trailing spaces for use |
| `Q+4` and `Q+17` | Saved menu colors for the optional live-screen viewer in Example 5 |
| Remaining saved packet bytes | Leave them in place for the matching return. Copy the inputs you need into local variables |

**Illustrative receiver fragment.** Its successful output is `OK=1`, `NM$` for display and `NF$` for a disk operation that requires a drive-qualified filename. `HD/DR/GL/Q` and `MC/BC` remain available. `I` is scratch. On an unsupported invocation this code returns `OK=0` and does not touch the packet. The caller must branch on `OK`.

```basic
500 OK=0:GL=&H1DD:Q=432575
505 IFPEEK(&H1DA)<>70 ORPEEK(&H1DB)<>79 ORPEEK(&H1DC)<>71 THENRETURN
510 IF LPEEK(Q)<>73 OR(PEEK(GL)AND63)<>1 ORLPEEK(Q+21)<>0 THENRETURN
515 HD=PEEK(GL+1)AND3:DR=LPEEK(Q+1):IFDR>3 THENRETURN
520 MC=LPEEK(Q+4):BC=LPEEK(Q+17):NM$=""
525 FORI=5TO16:NM$=NM$+CHR$(LPEEK(Q+I)):NEXT
530 IF LEN(NM$)>1 ANDRIGHT$(NM$,1)=" " THENNM$=LEFT$(NM$,LEN(NM$)-1):GOTO530
535 IFNM$="" ORNM$=" " THENRETURN
540 NF$=NM$+":"+CHR$(48+DR):OK=1:RETURN
```

The receiver owns the strings it constructs and borrows the Q packet. It has not checked whether the source file remains in the directory. INFO does that separately at 13 and 200–212. If your application only displays the supplied identity, it need not re-read the disk. If it opens the file, use a suitable Disk BASIC operation and handle absence or changed media. `NF$` names a mounted Disk BASIC file. An SD path or collection alias cannot be substituted for it without the existing media resolution work. [INFO.BAZ 13, 27–59, 200–212](../SRC512/INFO.BAZ) · [Unravelled sections 10.5, 12.2](<Color FOG Unravelled - 2026-12-13.txt>)

For a second example of parameter passing, the installed Utilities wrappers (`FOGDAT.BAS` and `ERRCODE.BAS` on `CFUTILS.DSK`) use their own address `433904`. They write tool number and Utilities disk, commit tag 85, and load `UTIL.BAS`. Utilities 5 checks the tag and source disk, reads the tool number, then clears the tag. This is a useful model for commit-last and consume-once behavior in a *paired* design. The workspace belongs to Utilities on that route. The loose generator sources are different programs from those installed wrappers. [UTIL.BAS 4–7](../SRC512/UTIL.BAS) · [Unravelled section 19.2](<Color FOG Unravelled - 2026-12-13.txt>)

## 5. Integrated module returning to Color FOG

**Donor.** Continue the mounted-file INFO route. INFO 900 restores its saved cursor patch, 902 changes tag 73 to 82 and reloads FOG on HOME. FOG 1160–1162 interprets those saved bytes and the retained graphics. A different module must use the return contract that matches its caller. HELP, for example, receives tag 74 and returns tag 75 with the longer context and saved labels. FHEDIT returns using saved caller module state. Treat each as a pair. [INFO.BAZ 900–902](../SRC512/INFO.BAZ) · [FOG.BAZ 1160–1169](../SRC512/FOG.BAZ) · [HELP.BAZ 4–6, 90, 400–401](../SRC512/HELP.BAZ) · [FHEDIT.BAZ 7–9, 900–902](../SRC512/FHEDIT.BAZ)

**Keep** the caller's screen, active font and palette, Q packet, HOME and source drive identities. **Remove** raw-sector lookup, FAT accounting, SD/collection modes and INFO's own moving cursor if a keyboard-only viewer needs none of them. The caller has already erased its pointer on the INFO route. With no new pointer drawn by this viewer, omit INFO 900's pointer restore. Keep the normal HBUFF reservations intact, including the shared tail. `HBUFF0`, clearing the whole screen or setting up the independent-app HBUFF layout would break the assumptions of this warm return.

**Illustrative companion to Example 4.** Use lines 500–540 from that example with the lines below. They show a keyboard viewer derived from INFO's mounted-file input and return. Its file access is only the final module load. It assumes FOG has used the existing INFO launch path; it is not a standalone RUN example.

```basic
4 CLEAR1800,&H7F00:ONERRGOTO1000
5 GOSUB500:IFOK=0 THEN990
6 CL$=STRING$(34,32):HCOLORMC,BC
7 HPRINT(3,8),LEFT$("Selected file"+CL$,34)
8 HPRINT(3,9),LEFT$(NF$+CL$,34)
9 HPRINT(3,10),LEFT$("Enter or BREAK to return"+CL$,34)
40 K$=INKEY$:IFK$=CHR$(13) ORK$=CHR$(3) THEN900
41 IF(PEEK(340)AND64)=0 THEN900
42 IF(PEEK(342)AND64)=0 AND(K$="C" ORK$="c") THEN900
43 GOTO40
900 HCOLORMC,BC:HPRINT(3,9),LEFT$("Returning to FOG..."+CL$,34)
901 HPRINT(3,10),CL$:LPOKEQ,82
902 DRIVEHD:POKEGL,(PEEK(GL)AND192)+1:LOAD"FOG.BAZ",R
990 POKE&HADEB,189:ONERRGOTO0
991 IFOK THENLPOKEQ,0
992 POKE65496,0:POKE&HF00D,&HA4:POKE&HF00E,&H84
993 POKE&HEF4A,&HB2:POKE&HEF4B,&H6A:HSCREEN0
994 IFOK=0 THENPRINT"Mounted-file INFO request required"
995 END
1000 POKE&HADEB,189:?ERNO"in"ERLIN::GOTO990
```

The screen feedback names the destination before the potentially slow disk load. `POKEGL,(PEEK(GL)AND192)+1` preserves the caller's monitor and input bits while selecting normal FOG state. `DRIVEHD` selects HOME to find FOG.BAZ. The saved selected-file drive remains in the packet. The fast return then reads the preserved `DR/DN/F/OF` context. An application that changes the listing or overwrites the window cannot expect the same fast path to restore it. Follow the existing operation-specific producer when the caller needs a directory refresh. The fatal exit uses FOG's BREAK, speed, and HPRINT cleanup and clears the tag only after the viewer has validated the request. [FOG.BAZ 308, 996, 1160–1169](../SRC512/FOG.BAZ) · [Unravelled sections 9.4, 12.2](<Color FOG Unravelled - 2026-12-13.txt>)

**Choose a smaller exit if it fits.** An independent `.BAS` launched by ordinary Execute can restore its own screen and end at BASIC. A deliberate cold return via Loader and a warm return to the same marked, selected page are different behaviors. To add a warm return, trace the actual producer and determine whether your app changed a file, switched a drive mode, invalidated a HBUFF region, or consumed native state. Consult FOGOPS 800–803 for a worked example that asks FOG to reread the directory after Move or Kill. No Q tag restores arbitrary state lost during a program run. [FOG.BAZ 665–666, 790–791, 1160–1169](../SRC512/FOG.BAZ) · [FOGOPS.BAZ 800–803](../SRC512/FOGOPS.BAZ)

## Error handling you can keep separately

A useful first handler fits a small standalone application. Restore normal BREAK, write the raw error number and BASIC line to the text log at the first safe point, keep the double colon, and capture the numeric values before another ROM operation can replace them. Example 1 then disables its handler before closing and exiting. A module with an in-screen recovery can instead use the existing normal recovery handoff after the dialog has been acknowledged. If a handler jumps into the middle of the program, enter a fresh main-loop or subroutine call. The SECB error path abandons the interrupted GOSUB stack. [FOG.BAZ 1000–1017, 1090, 129](../SRC512/FOG.BAZ) · [Unravelled section 9](<Color FOG Unravelled - 2026-12-13.txt>)

**English error messages are an optional second step.** Use the existing FOGOPS 846–852 sequence as a donor when your application already has an acknowledgment dialog.

1. Save the original `E/L` and set a useful fallback title before optional cleanup or lookup.
2. Install the temporary handler before `CLOSE` and the lookup. Qualify both opens for HOME; probe in input mode before the random open.
3. Use the shipped `ERRCODE.DAT` record size 22 and `E+1` for the BASIC error range covered by the table. Keep the original numeric error and line even when the table has an English description. The Utilities decoder has different record mapping for native status codes; inspect it before extending the lookup.
4. In the temporary handler restore BREAK and write the secondary raw marker. Leave the handler without attempting the disk operation again. Restore the normal handler for the next dialog/action.

This avoids creating a missing table, treating last-I/O as the BASIC default, or having a failed lookup replace the fault the user needs to report. Keep a numeric-only path when the program does not need a dialog. [FOGOPS.BAZ 846–854](../SRC512/FOGOPS.BAZ) · [UTIL.BAS 440–467](../SRC512/UTIL.BAS) · [Unravelled sections 9.3, 11.2](<Color FOG Unravelled - 2026-12-13.txt>)

## A working brief for a human or coding agent

For each feature, fill in one row before removing the rest of the donor. Use BASIC line numbers and name the receiver if state crosses a module load.

| Feature to retain | Donor and caller | Inputs and results | Scratch, file or buffer owner | What can be removed |
| --- | --- | --- | --- | --- |
| Apply the saved display palette | Utilities 680–690 and 100–105, called on standalone entry | Preferences drive in `HD`, `P()` and `MT` out | Read-only qualified `FOG.CFG`, temporary channel 1 and `A$` FIELD | Drive scanning, swap files, FOG's native service, theme editor |
| ____________________ | ____________________ | ____________________ | ____________________ | ____________________ |

Trace the normal route and cancellation together. If a borrowed routine has four branches and an application needs one, keep the inputs and outputs of that branch and find out who owns the shared variables on its error path. Re-check sizes after deleting arrays, strings and buffers. A free buffer has a specific bank and lifetime. Measure BASIC heap and live stack clearance separately from the token count. [Unravelled sections 13–14, 17–18](<Color FOG Unravelled - 2026-12-13.txt>)

Before treating an adaptation as a working CoCo program, exercise its real entry on the intended layout. Include missing configuration, Ctrl+C/BREAK at the current level, and exit with the expected drive and screen. For a pointer, move across a button before and after invoking an action and inspect the restored pixels. For a FOG handoff, choose a file on a drive other than HOME and verify the displayed name, page and selection after return. Evaluate any new native call with the real stack and memory owners. Record actual results for your adaptation separately from the donor program's evidence. [Unravelled sections 20–21](<Color FOG Unravelled - 2026-12-13.txt>) · [Local build and verification reference](STANDALONE.md)

A future **Color FOG Module Development Agent** skill can direct an agent to this guide for the subtraction workflow, the examples, and the working brief. It can direct the agent to Unravelled for the byte-level contracts, then to the exact source and checkpoint for verification. Keep the technical tables in Unravelled and the practical steps here so those references can evolve independently of the skill.

**Simplify, then add lightness.**
