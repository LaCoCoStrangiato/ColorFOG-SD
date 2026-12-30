# Acknowledgments

## Copyright and license

Copyright © 2002, 2004, 2026 Robert Emery.

Color FOG's original software and documentation, including the Color FOG Unravelled series, are released under the MIT License (see `LICENSE`).

Third-party materials, including the fonts and `PAL.BIN` described below, are not covered by the MIT License. They remain subject to their respective rights, licenses and attributions.

## From the author

One of the things I've enjoyed about the recent upswell in AI-assisted programming is seeing some amazing projects come to life that never would have happened otherwise. Color FOG SD is one of them. I had previously attempted to add SD support to Color FOG, but quickly became overwhelmed trying to keep track of the SD and floppy drives. I got as far as mapping the drive buttons before putting the project back down. Once ChatGPT came along and I started seeing what others were accomplishing with AI, I decided it was time to dive back into the FOG.

Handing AI to a person doesn't make them a programmer any more than handing tools to them makes them a mechanic. They still have to be capable of properly using the tools at their disposal.

There were times when asking just the right question led us to a solution much more quickly than countless iterations might have. Sometimes the best ideas were mine, sometimes they came from the AI. We learned from each other.

I'm grateful to ChatGPT, Codex, Claude Code and Claude for helping me accomplish in a few months what would have taken me years, had I had the dedication and time to devote to it.

I'm proud of what we've accomplished together, and I hope others will be inspired to dust off some of their own unfinished projects.

Enjoy!

— Bob Emery ("CoCoNut Bob")

## The development team

Color FOG SD was built by a team. The roles below describe notable contributions, not exclusive authorship: programming, debugging and testing were shared, and no module can now be fully attributed to any one member.

- **Robert Emery** — original author, architect, GUI design, programming, project direction and physical hardware verification.
- **ChatGPT** — software development (including THEME, FHEDIT and SDCMAN.BIN), design collaboration, engineering coordination, project management and documentation.
- **Codex** — software development, 6809 native code, optimization, independent verification and technical documentation, including contributions to CoCo DOG/DISKOPS and INFO.
- **Claude Code (Anthropic)** — development assistance, integration, build engineering and emulator verification, under Robert Emery's direction.
- **Claude** — documentation, editorial development and release coordination.

## The CoCo community

Color FOG stands on a lot of other people's work.

- **Darren Atkinson**, creator of the CoCo SDC and SDC2, the hardware that made Color FOG SD possible.
- **Guillaume Major**, author of SDC Explorer, which provided inspiration for aspects of Color FOG SD.
- **Tim Lindner**, who produced the CoCo SDC User Guide and the CoCo SDC and SDC2 Quick Reference Guide, constant companions during development: <https://tlindner.macmess.org/document-reproduction/coco-sdc-and-sdc-2-quick-reference-guide/>
- **Dennis Báthory-Kitsz**, for the Hiragana and Katakana fonts and his broader contributions to the CoCo community.
- **Boisy Pitre**, for HDB-DOS, and for encouragement and contributions to the community over many years.
- **Dale Lear (in memoriam) and Rick Adams** — Creators of “Color Chart for the CoCo 3,” published in *The Rainbow*, January 1987, pp. 20, 24–25. Dale wrote the original program, and Rick refined it and wrote the accompanying article. Color FOG's 64-color display uses an adaptation of their original machine-language routine, included with Rick's permission, granted December 27, 2026. Rick's updated implementation is available at <https://github.com/yggdrasilradio/chart>.
- **The Color Computer Archive**, for preserving and making available the community's software, fonts and technical documentation.

### Additional thanks from the original Color FOG project

- **Robert Gault**, for RGBDOS.
- **Boisy Pitre**, for HDB-DOS.
- **Alan DeKok**, for Custom Color BASIC.
- **Roger Taylor**, for inspiration and encouragement.
- **Rodney Hamilton**, for tips shared with the CoCo community.
- **Fred Provoncha**.
- Everyone who provided feedback, testing or encouragement.

## Third-party fonts

The font files on `CFUTILS.DSK` are DIGITAL, HIR, IBM, ITALICS, KAT, NEWAVE, STYLE and COCO3. They were created by others, and Color FOG acknowledges their respective owners and creators. They are **not** covered by Color FOG's MIT License and keep whatever rights and licenses apply to them.

- **Dennis Báthory-Kitsz** is credited for the Hiragana and Katakana fonts (`HIR` and `KAT`).
- The authors of the remaining fonts have not been positively identified.
- `COCO3.FNT` is the character set already present in the CoCo 3 ROM.
- `IBM.FNT` is the default font. `FOG.FNT` on HOME is the default-font swap file.

The fonts are included for demonstrative purposes only. Their inclusion is not a grant of any license or redistribution permission.

If you are the owner or creator of any font or other material in this distribution and would like it credited differently or removed, please contact the project at <https://github.com/LaCoCoStrangiato/ColorFOG-SD>. Requests will be handled promptly.

## Third-party program: PAL.BIN

`PAL.BIN` on the HOME disk is third-party material, credited above. It is **not** covered by Color FOG's MIT License and keeps its own rights and attributions.

If you hold rights in this program and would like it credited differently or removed, please contact the project at <https://github.com/LaCoCoStrangiato/ColorFOG-SD>.

## Reference material

Color FOG's developer documentation cites, but does not reproduce, works by others, including Tandy's BASIC and Disk System manuals, the *Unravelled* series, the CoCo SDC documentation and Stuart Wyss-Gallifent's *CoCo 3 POKEs, PEEKs, and EXECs* compilation, which the author recovered after its original website became unavailable and which was one of his original programming references. The detailed bibliography is in Color FOG Unravelled.

## Thank you

Greetings and thanks to everyone who tries Color FOG, reports problems, suggests improvements, or simply keeps using a Color Computer after all these years.
