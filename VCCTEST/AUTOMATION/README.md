# Private VCC testing

Use RunVcc.ps1 or Invoke-PrivateVcc from PrivateVcc.psm1 to launch private
tests. The VCC 2.1.9.3 reference settings are 6809, 512K, throttling on and
no overclock. For SDC and physical-drive testing, use SDC-DOS 1.75 with
the SDC and FD-502 in the emulator's MPI. ROMs, install paths, RAM
captures and disk fixtures are local inputs and outputs.

## Fixtures and timing

1. Give each test its own directory. Copy the candidate disk and
   utilities into a test card tree or the FD-502 disk paths. Use
   disposable copies and keep the pristine candidate for hash comparison.
2. Create a fixture-local Vcc.ini with its own SDC card directory,
   startup mounts and physical disk paths.
3. Use the resident tokenized byte count from BUILD.json and the logical
   drive that actually holds HOME. For example, run the following from
   Windows PowerShell with the values for the private test.

       & .\VCCTEST\AUTOMATION\RunVcc.ps1 -Executable $vccExe -Fixture $fixture -FogBytes $fogBytes -HomeDrive 1 -Scenario $scenario

Omit -Scenario for a startup-only check. A scenario receives -Fixture and
-FogBytes and runs inside the owned emulator's lifetime. Control.ps1
posts CoCo keys and console commands. ReadRam.ps1 captures RAM. Both
require the live process ownership record. Physical key input uses the
foreground window and console paste uses the clipboard. Posted keys are
suitable for GUI profiling without moving focus.

Lab.cs provides keyboard, mouse and read-only RAM sampling against the
private PID. Compile it together with LoaderWatch.cs using Add-Type -Path
to decode Color BASIC variables in a scenario. TraceFog.ps1 records
startup, module-return and snapshot traces. Use the VCC instruction
trace for CPU-cycle counts or the actual 6809 S register. For key-to-ready
time, start the trace with the key and stop at the restored polling loop.

A snapshot contains mapped physical RAM. The BASIC direct page starts
at 0x70000, and BASIC array end is the big-endian word at 0x7001f.
To build a diagnostic image that samples the lowest S at HGP entry,
set COLORFOG_ENTRY_STACK=1 for the build command. BUILD.json records
native.entryStack as true for this image. Read the big-endian entry
minimum at 0x32f0 from a snapshot of the same diagnostic run. Restore
the default build environment before packaging a hardware candidate.

Use an instruction trace to measure deeper stack use or to measure
a production image. Subtract the contemporaneous BASIC array end
from S. Record the measurement point, package SHA-256, and CPU settings
with the results. The live stack guard runs in both build modes.

## Process ownership

The launcher assigns VCC to a Windows kill-on-close job during process
creation. This closes VCC even when the runner is forcibly stopped.
On success or a test exception, the launcher also closes the window and
confirms process exit. Scenarios should use the owned VCC instance.

The registry under ColorFOG/OwnedVcc in the Windows temporary directory
stores runner and emulator PIDs, process creation times, executable
paths, and fixture path. Each launch checks for abandoned test records.
To audit them separately, import PrivateVcc.psm1 and run
Clear-AbandonedPrivateVcc -Verbose. An active test's emulator is left
alone. A PID file from an older tool does not establish ownership.

For a development handoff, keep the pinned manifests, scenario assertions
and timing output with the project. Historical examples are available
under the local VCCTEST/HR9FINAL tree. The maintained tools above run
without those historical fixtures.

TraceCpu.ps1 arms VCC 2.1.9.3's Execution Trace dialog against the claimed
process, posts one key, waits for FOG to return to input-ready, and
exports the collected instruction trace. Supply the four-digit start and
stop addresses from the build's assembled symbols or the relevant ROM
listing. VCC control IDs are version-specific. Run it from an active
scenario with the emulator already waiting at the desired input.
