# RENDRV — RENDUP with the fatal-stop drive line restored

Build FOG-261213.4. Unpromoted. Codex reviewed RENDUP (bc0bb08): the trailing-space trim and duplicate-name
recovery passed; removing `PRINT"Drive";D` from line 1090 was rejected, because that line is not always redundant:
native failures at line 175 and the startup check at line 937 jump directly to 1090, secondary errors can reach 1090
before the drive report at 1010 completes, and line 998 reports DR (browsing drive), which can differ from D (fault drive).

## Change against RENDUP

Line 1090 is restored to its RENTY text (`...PRINT"FOG STOPPED":PRINT"Drive";D:PALETTE0,11:...`), with no
conditional logic. The marker moves to FOG-261213.4. Nothing else changes.

Net against RENTY (9a02c86): line 625 trim (+41), line 1000 duplicate recovery (+8), marker only otherwise.

| Build | Resident FOG |
|---|---|
| RENTY | 17,761 |
| RENDUP | 17,799 |
| RENDRV | **17,810** (+11 against RENDUP, +49 against RENTY) |

Rebuild: `node SRC512/build.cjs --candidate RENDRV VCCTEST/POLISH <outdir>`. Two builds gave one hash;
RENDRV.DSK SHA-256 `375ddfbb2ef6a91814f2e75921fc5ea78b61be0e921cdcd09d121f13b1553e1e`.
CFUTILS.DSK is byte-identical to RENDUP and RENTY (`d8de9d8c…1092`); BUILD.json native payload sizes and the
SETUP/FOGOPS module sizes are identical to RENDUP.

No new VCC runs: the change restores previously existing code. The RENDUP VCC results for the trim and
duplicate recovery still apply to lines 625 and 1000, which are unchanged. See ../RENDUP/VERIFY.md.

## Physical checklist

Same as RENDUP items 1–4 and 6. For item 5, a forced fatal stop shows the raw marker, `Drive` (line 1010),
`Error n in FOG l`, `FOG STOPPED`, `Drive` again (line 1090), and line 998's current-drive report.
