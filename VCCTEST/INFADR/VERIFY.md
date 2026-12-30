# INFADR verification and integration

INFO-261224.1 replaces only INFO.BAZ on the physically accepted
DOGLEAN HOME image at b5325ea (doglean-261224.8-hw-accepted).
Claude can integrate SRC512/INFO.BAZ from this branch. Build from
a copy of the pinned DOGLEAN image, then install the module:

```powershell
decb copy -0 -b -t -r SRC512/INFO.BAZ VCCTEST/INFADR/INFADR.DSK,INFO.BAZ
```

Keep VCCTEST/DOGLEAN/CFUTILS.DSK as the companion. BUILD.json records
its hash, both HOME hashes, payload identity and tokenized changes.
Two builds from fresh DOGLEAN copies matched. The installed payloads
besides INFO.BAZ matched DOGLEAN byte for byte.

| Measurement | DOGLEAN | INFADR |
| --- | ---: | ---: |
| INFO tokenized BASIC bytes | 4,542 | 5,158 |
| INFO file bytes including header | 4,545 | 5,161 |
| INFO granules | 2 | 3 |
| Free HOME granules | 4 | 3 |

The five approved compactions recover 83 tokenized bytes. The BIN
header walker and line 17 dispatch add 699, for a net 616-byte increase.
The pointer inlining, two-entry artwork array and shared result flag
remove about 96 bytes of descriptor/scalar storage. The walker adds
about 70 bytes of scalar scratch and uses the existing 1,800-byte
string reservation, sector strings and FAT text. These storage counts
are source estimates. There is no change to the resident FOG arena
or its handoff.

The reader opens through the mounted binary machine-language file path.
It reads headers using the validated FAT chain, skips payloads by offset,
and displays all three values on row 14. It keeps the current layout,
artwork, FAT fields and footer. A standard file ends with the five-byte
zero-length terminator at the exact file EOF. Unsupported or malformed
headers show BIN addresses unavailable. Actual sector I/O errors use the
existing INFO handler.

## Focused VCC checks

The final packaged module ran on a private copy of INFADR in VCC 2.1.9.3.
The normal FOG File menu launched INFO for each file on a disposable SD
image. All 20 selection, dispatch, result and return assertions passed.

| Input | Exact size | Expected and observed row 14 |
| --- | ---: | --- |
| CFSDX.BIN copied from DOGLEAN | 6,340 | Start: $6000 End: $7FFF Exec: $6C00 |
| SDCGUI.BIN copied from DOGLEAN | 5,594 | Start: $6000 End: $7DFF Exec: $6E00 |
| CROSS.BIN | 2,320 | Start: $2000 End: $FFFF Exec: $0100 |
| SHORT.BIN | 17 | BIN addresses unavailable |
| BADTYPE.BIN | 23 | BIN addresses unavailable |

CROSS has out-of-order load addresses and headers at offsets 254
(sector boundary) and 2302 (granule boundary, FAT 41 to 42). Its
execution address precedes every load address. SHORT ends after four
bytes of its terminating header. BADTYPE uses record type $01 after a
valid load block. Size and FAT text remained available in both invalid
cases. Each dismissal returned to the original selected file on drive 0.
A rendered CFSDX frame showed the full new row inside the existing
pane, above the unchanged FAT rows.

The smallest sampled INFO gap from array end to the reserved-string
boundary at the completed display was 15,436 bytes. This is an idle
arena sample. Peak parser stack and physical timing remain unmeasured.

The first development build exposed a syntax error from missing
variable-to-keyword separators. The final installed statements were
token-checked for those boundaries and passed the complete focused run.
The fixture images and RAM captures remain private scratch material.

## Physical spot-check

Open the File menu and select Info for these HOME files on INFADR.DSK.
Use the matching DOGLEAN CFUTILS.DSK. Verify row 14, the FAT and size
fields, then dismiss INFO and confirm the selected file remains current.

| File | Start | End | Exec |
| --- | --- | --- | --- |
| CFSDX.BIN | $6000 | $7FFF | $6C00 |
| SDCGUI.BIN | $6000 | $7DFF | $6E00 |
| PAL.BIN | $0E00 | $0E43 | $0E00 |
| LAUNCH.BIN | $2000 | $2250 | $2000 |

SDCGUI.BIN's execution address is in a gap between loaded blocks.

## Physical acceptance

**Accepted by Robert Emery. All nine checks passed.**

- FOG marker `FOG-261224.8`
- INFO marker `INFO-261224.1`
- Tested implementation commit `69a5837`
- HOME `.scratch/coco-dog/VCCTEST/INFADR/INFADR.DSK`
- HOME SHA-256 `24183e7aadc936f409e2f101c6d3ebceccae1dcee2023e7d20edb97f50b9414c`
- Candidate confirmed by Robert

1. PASS — Cold boot showed FOG-261224.8, a normal HOME listing and three free granules.
2. PASS — CFSDX.BIN INFO showed Start $6000, End $7FFF and Exec $6C00.
3. PASS — SDCGUI.BIN INFO showed Start $6000, End $7DFF and Exec $6E00.
4. PASS — Address field alignment, spacing and overall GUI appearance.
5. PASS — BASIC file INFO showed normal information without BIN address fields.
6. PASS — SD image INFO preserved the existing information and layout.
7. PASS — Collection shortcut INFO preserved the existing information and layout.
8. PASS — Closing INFO returned to the selected file with normal navigation.
9. PASS — Clean exit to BASIC.

Clean-exit `?MEM` as reported by Robert was `492,457`.

Robert's observation was “no issues, everything looks as expected.”

## Final integration handoff

Use `SRC512/INFO.BAZ` from the tested implementation commit `69a5837`,
identified by the annotated tag `infadr-261224.1-hw-accepted` in the
isolated `codex/infadr` checkout. The later documentation commit
records acceptance of that executable.

The accepted HOME disk is `VCCTEST/INFADR/INFADR.DSK` in the isolated
checkout. It differs from DOGLEAN only in INFO.BAZ. Use the existing
`VCCTEST/DOGLEAN/CFUTILS.DSK` in the main checkout. The media and INFO
payload hashes are in [BUILD.json](BUILD.json).

INFO uses 5,158 tokenized bytes, 5,161 bytes on disk and three granules.
HOME has three free granules. Resident FOG remains FOG-261224.8 and the
module handoff is the existing tag-73 launch and tag-82 return.
