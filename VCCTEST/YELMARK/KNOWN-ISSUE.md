# Inherited duplicate-mark selection and bevel mismatch

In a mounted directory, mark file 3, move to file 5 and mark it, then Ctrl+click file 3 again. The duplicate is rejected and the mark count stays unchanged, but the current file index can change while the bevel remains on the previously selected file. The keyboard Ctrl+Enter test on an already-selected marked file only exercises duplicate rejection and does not expose the mismatch.

The YELMARK VCC sample ([duplicate-mark.log](logs/duplicate-mark.log)) shows `F=5`, `BX=110`, `BY=78`, `FS=4` before the duplicate click. After the click, `F=3` while `BX=110`, `BY=78`, `FS=4` remain. A subsequent Enter reselects the file at the old bevel and can clear marks through the ordinary selection path.

This behavior is inherited by source comparison with CLEARSEL. Line 30 erases the old bevel and assigns `F=N` before checking the marking restrictions. Line 32 rejects the duplicate with an early `RETURN`, bypassing the coordinate update at 36. Line 298 then sends the caller to 125, where file metadata follows `F` and the bevel follows `BX/BY`. The VCC observation is from YELMARK. The baseline's inheritance is established by the same control flow in CLEARSEL. This checkpoint leaves the mismatch unchanged.
