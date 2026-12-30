# INFADR integration into the main tree

Imported from Codex's isolated `codex/infadr` checkout. `VERIFY.md` and `BUILD.json` are copied verbatim from c105b1a; the physical acceptance record in `VERIFY.md` is complete and unchanged. Implementation commit `69a5837` (annotated tag `infadr-261224.1-hw-accepted` in that checkout) changed only `SRC512/INFO.BAZ`; `SRC512/INFO.BAZ` here is byte-identical to it (SHA-256 `46a136b1ae4d12ef…`, marker `INFO-261224.1`). Resident FOG stays FOG-261224.8.

| Medium | Path here | SHA-256 |
| --- | --- | --- |
| Accepted HOME | `VCCTEST/INFADR/INFADR.DSK` (copied from the accepted image; same hash as at c105b1a) | `24183e7aadc936f409e2f101c6d3ebceccae1dcee2023e7d20edb97f50b9414c` |
| Companion | `VCCTEST/DOGLEAN/CFUTILS.DSK` (not duplicated) | `725f898c379a41238e4eefe4bfbbe811d0e432457b6f855fa5c78d5a525f2d78` |

Paths inside `VERIFY.md` that begin with `.scratch/coco-dog/` refer to Codex's checkout; here the disk is `VCCTEST/INFADR/INFADR.DSK`.

## Byte-identical media check
- Codex's recipe applied independently to this tree's `VCCTEST/DOGLEAN/DOGLEAN.DSK` (`decb kill` then `decb copy -0 -b -t -r SRC512/INFO.BAZ …,INFO.BAZ`) reproduces `24183e7a…` exactly.
- Only INFO.BAZ differs from DOGLEAN (4,542 -> 5,158 tokenized bytes, 2 -> 3 granules; HOME free granules 4 -> 3).

## Builder note
`node SRC512/build.cjs --candidate INFADR VCCTEST/POLISH <dir>` builds a disk with identical file contents (all 23 files byte-equal, 3 free granules) but a different physical granule placement (`544d3cec…`, two builds identical), because the builder rewrites the changed modules in sequence from the POLISH seed. The accepted medium is the in-place swap above, so that is the committed image. No builder change was made (no additional functional changes).
