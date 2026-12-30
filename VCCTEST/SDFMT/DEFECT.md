# Physical Format can erase the wrong device

FACTORY remains the hardware-accepted first-launch checkpoint recorded at `9c5e70a`. Its executable source is `aff4bf4`, tagged `factory-261225.2-hw-accepted`. The original disk pair, tag and acceptance record are preserved. This defect was discovered after that acceptance.

## Physical observations

- Robert requested Format on logical drive 2, the real 3.5-inch floppy, with HOME in SDC slot 1. The Gotek on logical 3 was erased and the real floppy's directory remained intact.
- The controlled reproduction on distinguishable media again erased the disposable Gotek image and left the real floppy's Donkey Kong directory readable. DOG displayed `Format drive 2` and `Format complete`. The text log was:

      Format 2  via 1  mode 192  LUT 1
      Return 1  mode 192  LUT 1
      Restored 1  mode 64  LUT 2

  HOME and the other SD directory were readable afterward. Full sector-level comparison was not performed.
- An additional Format attempt targeted a physical-floppy button assigned to logical 3 while the Gotek was unmapped in FOG. It still erased the Gotek. A FOG button assignment is therefore not a prerequisite for the unintended write.
- Earlier borrowed-slot hardware coverage formatted the Gotek on logical 3. It did not exercise the real floppy on logical 2 or establish that every non-target was unchanged.

## Read-only investigation

The hardware used SDC-DOS 1.75 and a two-slot mini-MPI with the physical controller assigned to MPI slot 4 and the SDC in the boot connector. With HOME in SDC slot 1, borrowing that slot read both physical units correctly and selected both sides of the real floppy correctly. The isolated ROM RESTORE reported cached latch `$29`, unit bits `1`, and MPI select `3`. The face of the real floppy indicated activity.

The initial READ ADDRESS trial was invalid. The recorded input was `EXEC &HD7D` instead of `EXEC &HD7D1`. The corrected post-reset trial reported `41, 3, 3, 0, 6` for initial latch, final latch, initial and final MPI select, and status. That trial had stock patch bytes `5, 128, 148` and a different drive state. After rerunning FACTORY and reproducing the incident's drive mapping, the same probe returned `41, 41, 3, 3, 6` with the active patch bytes `3, 0, 20`. HOME was restored after each completed probe.

The local SDC-DOS ROM uses the live drive LUT during restore and reuses the cached latch at WRITE TRACK. The isolated probes omit DSKINI's preceding housekeeping and the write itself. They establish neither a ROM defect nor a hardware cause. The reason the real Format selected the Gotek remains unresolved.

## Release decision and deferred investigation

The initial release limits Format to SD images. Keep physical read and Backup support. SDFMT retains the physical Format code behind the shared release guard.

After the initial release, consider a separately authorized hardware trace from DSKINI's own RESTORE through WRITE TRACK. Inhibit writes to both physical devices and use expendable SD media. Capture MPI selection, the latch and write command at the controller, and both physical drive-select lines. No additional destructive test or physical Format promotion follows from this record.
