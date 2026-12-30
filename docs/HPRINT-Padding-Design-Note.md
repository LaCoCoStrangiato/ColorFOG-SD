# Design note: patched HPRINT, background painting and intentional blank padding

Source of the explanation: **Robert**, original author of Color FOG, on 2026-12-15 during review of the resident memory-recovery proposal (MEMTIDY). Recorded by Claude. This note is for incorporation into the next revisions of *Color FOG Unravelled* and *The Art of GUI*. Neither document has been edited.

## What Robert explained

1. **Blank spaces in strings are the text eraser.** Spaces in FOG's display strings clear previous text. They are used instead of slow graphics commands (for example drawing or painting a rectangle over the old text).
2. **FOG patches HPRINT for this purpose.** The stock ROM HPRINT draws only the character pixels and leaves the background intact, so printing new text over old text is messy. FOG's patched HPRINT paints the cell background as well, so a printed blank really erases what was there.
3. **Therefore padding is deliberate.** A fixed-width run of spaces, whether a literal, a `LEFT$` slice of a blank string such as `CL$`, or `STRING$(n,32)`, is a drawing operation. It is not redundant whitespace and must not be shortened, removed or "simplified" without checking what it erases.
4. **Two spaces in popup fields are centering arithmetic.** The shared popup draws each field at column `20-LEN(text)/2`. A two-character blank gives a whole-number half. This is not repeated code, and the choice has minimal impact either way. It is kept as is; one space would give a half cell and is not assumed to be equivalent.

## Consequences for developers

- Treat quoted blank strings as part of the drawing contract. A change to the number of blanks is a visual change and needs a visual check (what cells does it paint, what lies next to them).
- When two forms print the same blanks they are equivalent, for example `LEFT$("            ",n)` and `LEFT$(CL$,n)`. Check the length limits, because a short literal clips the pad where a longer string would not.
- Because HPRINT paints the background, a cell is overwritten even by a blank. Anything drawn under a text cell (bevel pixels, bracket edges, selection marks) is overwritten too and must be repainted afterward. This is why drive buttons repaint the bracket after their label.
- A source-size review (removing spaces, shortening literals) must separate **syntactically unnecessary spaces outside quotes**, which the tokenizer keeps byte-for-byte and which can be proven removable, from **spaces inside quotes**, which are data.

## Where this fits in the existing documents

Both documents already state parts of this. The new material adds the stock-ROM contrast, the "faster than graphics commands" rationale and Robert's attribution.

- *Color FOG Unravelled (2026-12-13)*, the passages after line 735 ("HPRINT paints the background after the patch…" and "Keep display strings nonempty… Fixed-width spaces in HPRINT also clear previous text. They are part of the drawing contract"), and the HPRINT hook entries in the memory-map sections (`$01F0`, stock operands at `$F00D/0E` and `$EF4A/4B`). Add the stock-ROM behavior and the speed rationale, and cite Robert.
- *The Art of GUI*, the dialog guidance that says to keep display fields nonempty, use exactly two spaces for a blank popup field and leave deliberate padding in place (near line 173), and the table row for the FOG HPRINT background hook (near line 184). Add the centering explanation for the two-space convention and a short "padding is an erase operation" rule. The independent-application row already notes that another program can clear its own field with existing graphics commands.

## Evidence status

Items 1 to 4 are Robert's statements of design intent. The existing guide passages above corroborate the contract at source level. The equivalence of `LEFT$(CL$,n)` and a literal of the same length, and the single clipping difference at line 126, are Claude's reading of the source and have not been run. The stock-ROM remark about HPRINT leaving the background is as Robert described; it was not re-derived from the ROM here.
