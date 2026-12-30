Accepted INFOSPD binaries are archived in ../BASE/INFOSPD/RES and match
the CLEAN2 binaries in ../BASE/CLEAN2/RES. The matching SDCX
package and protected LAUNCH source are recorded in ../BRANCH.json. This
directory retains the earlier working assembly tree. CLEAN2 promotion
copied the tested binaries directly from the disk.

Naming: from FOG-261220.2 the HOME disk carries this package as CFSDX.BIN (the
Loader runs LOADM"CFSDX"). The archived binaries and records here and in
../BASE and ../RES keep the earlier name SDCX.BIN; the contents are unchanged.

ALOAD3 source and packaging record follows. Its installed binaries are
the byte-exact SDCX.BIN, SDCGUI.BIN and SDCMAN.BIN in ../RES. Includes retain
their original layout: SRC/HOST16.ASM includes ../WINDOW.ASM. Standalone
probes in SRC are not application modules and are not installed on the disk.
Assembly/package provenance: VCCTEST/AR261105/WORK/END1106/build.cjs and
END1106/BUILD/READING/PADDED/install.cjs; latter is the accepted trailing-space
Reading SD directory message/checksum update. Review original definitions
and package layout there before any separately authorized ML rebuild.
The older SRC512/SDCEXP directory is a preserved historical experiment.

PATHTAIL assembles PRESENT.ASM with the FASTPATH selected-file footer
and the new shared path formatter. The installer, adapter, and router
integrity operands are built from their sources after verifying the
FASTPATH versions against the seed. The sorter and other kernel code
come directly from the pinned FASTPATH payloads.

LINKFIX native build

Run node SRC512/build.cjs --linkfix from the project root. The builder
assembles PRESENT in 6809 mode and generates HGPIMPORT.INC from its LWASM
symbol dump. HOST16 assembles once to obtain Issue, Copy32 and Cmp32 for
HOSTIMPORT.INC. SORTER consumes those symbols. HOST16 then assembles with
the actual sorter checksum, and BANK assembles Eject with the two
generated includes. The installer uses the final checksums. Both includes
and all symbol dumps are generated in the build's scratch directory.

For a new call to a relocatable routine in another assembly, export the
defining label through the build, name the call site, and add it to the
operand check in pathtail.cjs. Build-time verification reads the opcode
and target from each assembled call and checks the final provider symbols.
The same build asserts the fixed bank dispatcher, host, adapter, HGP1
and sorter entry addresses already used by the package. The fixed addresses
serve documented banks and vectors. Data addresses describe the current
memory map. The HBUFF and diagnostic probes use private test entry points.

HOST16 includes the exact TrackMount source previously shipped in the
HITINFO seed. The build packages the whole checked host and sorter.
It takes only the Eject reservation from the BANK assembly and retains
the seed bytes for the rest of the legacy bank. Integrity checks cover
the same regions as before. A correct checksum establishes the identity
of a region's bytes. The operand checks establish that the assembled calls
agree with the routines in the other regions.

POLISH and DRIVE4 native build

The current resolver exports MediaPath from SORTER and TrackMount from
HOST16. DRIVE4 also exports Match from ADAPTER. The adapter layout pass
emits this address before PRESENT assembles. The final adapter uses the
resulting HGP checksum. The builder independently checks the JMP operand
against Match in the final adapter.

Collection Install and View pass the source logical drive in $7FE4 and
the selected absolute image path in T2$. The resolver first looks for an
enabled exact path match. With no match, it selects an SD slot that
preserves HOME and returns $80 if that slot is the collection source.
With HOME on a physical logical drive, either SD slot can be used,
subject to the same source protection. Return 0/1 selects the successful
slot and $FF reports an invalid path or failed mount. Legacy drive-number
references use their existing logical drive directly.
