# INFODRAW

Physical acceptance pending. Baseline is NOFMT `bc296e3`, tagged
`nofmt-261226.2-hw-accepted`. INFODRAW changes only `FOG.BAS` and
`DISKOPS.BAZ` on HOME. The resident FOG, native binaries, HELP code and
help records, configuration format, CFUTILS and NOFMT media are unchanged.
The candidate HOME disk has no `FOG.CFG`, so first launch still enters Setup.
See the build record (retained privately) for both image hashes and the separate
author input hash.

## Scope and provenance

Robert Emery supplied `CFSD512LDR.DSK` with `FOGLoader-261227.1`. The
tokenized comparison with the NOFMT Loader found changes only at lines 2,
58, 500 and 505. The supplied disk also has a configuration file. Only
the Loader was taken from it.

`FOGLoader-261227.2` carries Robert's copyright and splash text and his
revised scrolling DATA, with “eveyone” corrected to “everyone” at line 505.
The exact tokenized diff against the supplied file is the marker, removal
of line 47 and lines 150–154, and the single-character correction. The
Loader no longer draws, captures or publishes Disk INFO artwork during startup.

`DISKOPS-261227.1` calls the existing HELP-style frame renderer at line
711 immediately after getting MC and BC from the tag-68 packet. It draws
the frame in place and writes the heading before starting the existing CFG,
resource and disk reads. The pie feedback and polling loop are unchanged.
The frame no longer has a cache key, ready flag or HBUFF bank-selection
code. Banks `$2B–$2D` (`$56000–$5BFFF`, 24 KiB) are left unallocated.
The normal pointer and nested operation popups still use the original
HBUFF banks. The NOFMT notice and unconditional Format guard at lines
408 and 430 are token-identical.

| Module | NOFMT bytes | INFODRAW bytes | Change | Granules |
| --- | ---: | ---: | ---: | ---: |
| FOG.BAS | 8,465 | 8,106 | −359 | 4 |
| DISKOPS.BAZ | 15,970 | 15,719 | −251 | 7 |
| Resident FOG.BAZ | 18,046 | 18,046 | 0 | 8 |

The author revision adds 35 tokenized bytes against NOFMT after the typo
correction. Removing the Loader cache saves 394 bytes. Both updated BASIC
files retain their existing granule allocation, with 1,107 spare bytes in
the Loader allocation and 406 in DISKOPS. The three-byte file header is
included in those spare-byte figures. HOME has four free granules before
first launch.

## Matched VCC timing

VCC 2.1.9.3, SDC-DOS 1.75, RGB, throttled CPU and double-speed clock
enabled. Each pair cold-booted from the same private NOFMT or INFODRAW
media with the same seeded CFG for that theme and HOME on slot 1.

Cold boot is elapsed time from Return on the launch command to FOG's
normal browse and selection path (lines 125–139), minus the sampled
interval between the joystick prompt poll and its acknowledgement.
INFO timing starts at the mouse release on the pie. First paint is the
first observed background pixel at (30,68). Complete frame is the first
RAM sample that matches the finished title and bottom four rows of the
frame, with background probes near the top and bottom. The title is drawn
after the frame. Interactive is the first INFO input poll.

| Theme and sample | Cold boot | INFO module loaded | First paint | Complete frame | Interactive |
| --- | ---: | ---: | ---: | ---: | ---: |
| Magic, NOFMT | 27.662 s | 2.210 s | 2.439 s | 3.280 s | 6.437 s |
| Magic, INFODRAW | 25.027 s | 2.250 s | 2.500 s | 3.920 s | 7.170 s |
| Blue Sky, NOFMT | 27.747 s | 2.249 s | 2.498 s | — | 6.748 s |
| Blue Sky, INFODRAW | 25.036 s | 2.248 s | 2.423 s | — | 7.406 s |

In these samples, cold boot gained 2.64–2.71 seconds. First paint stayed
within 0.08 seconds. With Magic, the full frame took an extra 0.64
seconds. Interactive began 0.66–0.73 seconds later across the two themes.
The first observer could miss the BASIC frame return and pick up the next
line after part of the CFG read. The Magic pair was repeated to get the
pixel-based complete-frame timestamps. The earlier Blue Sky run covers
first paint, input and final pixel comparison, so its complete-frame
time is left blank.

Screen RAM comparisons found the completed frame identical within the
INFO pane and the interactive display identical across all 320×192 pixels
in both themes. See Magic (retained privately),
Blue Sky (retained privately) and Robert's revised splash (retained privately).
These screenshots use the respective RGB fixture palette.

At the first interactive INFO poll, free BASIC arena space (FRETOP minus
end of arrays) was 3,949 → 4,207 bytes in Magic and 3,949 → 4,207 in Blue
Sky. These are idle samples and exclude the reserved string space. The
resident FOG program and its string reservation are unchanged. Repeated
candidate opens sampled 4,207–4,214 bytes, so the idle figures include
the effect of live scratch variables as well as the 251-byte program change.

## Focused VCC checks

| Check | Result |
| --- | --- |
| Magic and Blue Sky | PASS. INFO uses the live MC/BC pair (15/13 and 6/9 respectively). Blue Sky used a seeded CFG. Both themes were opened repeatedly and dismissed back to the same browsing context. |
| Pointer and Close | PASS. The Magic pointer moved over Backup without changing keyboard focus. Clicking Close returned to the original drive, file, page and mark count with normal return mode. |
| Ordinary Backup popup | PASS. The destination popup appeared over the INFO artwork. Right-click cancelled before a transfer and restored browsing context. The configured fixture disk was unchanged after the run. |
| NOFMT guard | PASS. Format opened the existing three-line notice. Enter acknowledged OK and returned without setting the write/refresh flag. The original guard also remains token-identical for standalone and direct requests. |
| Built-in HELP | PASS. F1 drew the ordinary HELP frame and F2 returned to FOG. The HELP module, its resource input and the help database are payload-identical. |
| Warm Setup return | PASS. Opened Setup from the FOG button, used X and selected FOG, then reopened and closed Disk INFO with Magic colors. |
| First launch without CFG | PASS. Setup opened with Magic, zero physical floppies and no unsaved edits. It generated the same 832-byte CFG as the seeded Magic control. Leaving Setup without saving entered FOG and Disk INFO worked. |
| Artwork banks | PASS. The freed range stayed byte-identical across cold launch and the captured INFO, Backup, Format notice and HELP states. |
| Author's Loader | PASS. The splash showed the revised copyright and license. The full scrolling DATA was checked against the supplied tokenized file and only the approved spelling changed. The entire scroll was not played through in VCC. |

The [VCC evidence excerpts](VCC.txt) include the timing pair and successful
functional checks. Some initial short scripted keys did not dismiss the
modal on NOFMT or INFODRAW. The follow-up used the actual Close button or
right-click for dismissal. SETUP’s X prompt offers FOG or BASIC. The
documented test follows that prompt and chooses FOG with F. No disk
transfers or formatting writes were performed.

## Physical acceptance

Use `INFODRAW.DSK` as writable HOME and the companion `CFUTILS.DSK`.
Start with a cold reset. Keep NOFMT and Robert's supplied media preserved.
The Backup check cancels before transfer. No Format writes are expected.

Initial BASIC `?MEM` after reset ______. Final `?MEM` after clean exit
______. Record the two readings as separate runtime states.

| Check | Pass / Fail / Other | Comments |
| --- | --- | --- |
| 1. Cold boot shows Robert's revised splash and scrolling credits. Observe how long it takes to reach Setup, excluding time at the joystick prompt. | | |
| 2. First-launch Setup shows Magic. Exit Setup to FOG without saving; check normal HOME navigation. | | |
| 3. Click the pie in Magic. It acknowledges the click, then draws the white HELP-style window. Check full frame, edges and shadow, active pointer, buttons and disk fields. Close and reopen, checking that the original selection and page return. Note the time to first paint and usable pointer. | | |
| 4. Select Blue Sky or another theme with different MC and BC through Setup, return to FOG, and repeat Disk INFO. Check colors and pointer behavior. | | |
| 5. Open Backup from Disk INFO. Check the ordinary destination popup, cancel before a transfer, and confirm a clean return and intact HOME directory. | | |
| 6. Select Format in Disk INFO, acknowledge the NOFMT notice and verify the original browsing context. | | |
| 7. Open built-in Help, check the HELP pane and return. Exit FOG normally to BASIC. | | |

## Integration

The scoped patch is infodraw.patch (retained privately). After physical
acceptance, integrate the two sources and pin the matching payloads in the
canonical builder. Do not import the author disk's CFG, any VCC fixture or
any HELP editorial change. This candidate does not change the canonical
builder.

## Integration record (December 27, 2026)

Integrated at `33b4d4c` (cherry-pick of `8119e0a589fc8d5c7468bf7e8da7cdb0344f0192`) together with its Loader follow-up INFODRW2 (`dc9db05`). This candidate has no separate physical acceptance record: INFODRW2 differs from it only in Loader lines 2 and 110, and Robert's December 27, 2026 physical acceptance of INFODRW2 (18 PASS, 0 FAIL) covers the Disk INFO and Loader behavior described here. See [the INFODRW2 record](../INFODRW2/VERIFY.md#physical-acceptance-record-received-december-27-2026).
