Color FOG SD -- accepted 512K baseline INFOSPD, 2026-11-27

See ../docs/BASE512.TXT for INFOSPD hardware acceptance and provenance.
BRANCH.json and BASE/INFOSPD retain its accepted inventory and exact bytes.

LINKFIX passed physical hardware acceptance and is preserved. The original
HOME image includes the INFO header change from commit 8e7faf4. The frozen
HITINFO pair and accepted INFOSPD archive remain available.

Run node SRC512/build.cjs for the current development build using the
pinned POLISH pair and a unique .scratch output. The standalone runbook
also gives the explicit candidate command. The --linkfix option uses
the historical source-build inputs and writes an isolated scratch build.
The --hitinfo and earlier options verify the archived pairs. Set
COLORFOG_LWASM if LWASM is outside PATH.

Build the native modules together through build.cjs. HITINFO added a
two-byte HGP1 dispatch entry, leaving Eject and Mount calling the old
locations inside HGP1. Mounted Up-Level then returned Error 229 through
FOG line 174 and corrupted VARTAB. Mount had the same binding defect.
LWASM now emits the addresses for the HGP1 and host imports, and the
builder checks the assembled call operands against the final exports
before packaging. See ML/README.txt for the build order and the rules
for adding cross-module calls.
See ../docs/DIETFIN.TXT for the layout lines and hardware checklist,
../docs/DIETBG.TXT for the rendering source, and ../docs/DIET.TXT for the
resident memory audit.

BASE/CLEAN2.DSK, BASE/ALOAD3.DSK and WORK/BUILD512.DSK are preserved older images. The
earlier resource archive remains in RES. Root BASIC sources and CFSDDEV.DSK
remain the separate 128K development line. SDCEXP is historical material.

Current candidate builds from the pinned POLISH pair:

  node SRC512/build.cjs --candidate DRIVE4 <POLISH directory> <new output directory>

WORK/POLISH.json pins the original pair and defines the shipped factory
drive assignment. The builder changes physical button 4 from /D0 to /D3
in the candidate's copy of FOG.CFG. SETUP uses the same /D3 assignment
when generating a fresh configuration. Existing configurations keep
their assignments. CFUTILS.DSK is copied intact.
Use ../VCCTEST/AUTOMATION for private emulator testing and process cleanup.
