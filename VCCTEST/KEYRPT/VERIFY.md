# KEYRPT

Physically accepted on the CoCo 3 and preferred for keyboard navigation.
Executable commit `2a4124d`, marker `FOG-261224.4`. Based on DOGPOL
revision 2 (`16b4168`). KEYNAV (`a617b61`) is a separate experiment.

## Physical acceptance

Robert Emery reported **13/13 passing** on December 24, 2026. Clean-exit
`?MEM` was **363 bytes**. The initial delay was “Just right.” Overall
navigation was “Much better.”

> Feels natural... I'm much happier with this than KEYNAV.

## Repeat behavior

The CoCo ROM supplies the press through INKEY$. A held arrow remains visible
in the ROM's active-low keyboard-matrix samples even after INKEY$ has stopped
returning a key. The VCC probe observed one INKEY$ event during a held arrow
and saw the direction bit clear while down and set on release.

FOG 1400-1414 use that press to arm repeat and reuse the existing TIMER. The
initial delay is 27 ticks, about 450 ms at 60 Hz. Later moves are spaced
by at least 10 ticks, about 167 ms. Drawing, a directory read, and polling
can lengthen the interval. TIMER is read without resetting it, and the
deadline comparison handles its 16-bit wrap. The direction samples are
Left at 343, Right at 344, Up at 341 and Down at 342, all bit 3.

- Plain Left, Right, Up and Down repeat. Shift+Up and Shift+Down keep
  their existing page action and can repeat it. The initial chord sets
  the action for the held arrow.
- Shift+Left and Shift+Right still go to Home and End once per press.
  The Ctrl+arrow assignments stay as in DOGPOL.
- A new keypress or a mouse action clears the previous repeat. The
  arrow's matrix bit must still indicate held for each repeat.
- Mounted browsing uses the ordinary selection and redraw paths.
  Native SD uses the existing event operation with the configured
  directional index. Repeat waits during a pending native window
  request. When input resumes, it takes at most one step and sets a
  new deadline. There is no accumulated movement to play back.
- Digits, marking, menus and module commands stay on their ordinary
  single-press paths.

The desktop reuses KEYNAV's button-latch, joystick-scaling and
stationary-pointer shortcuts. Idle polls still service pending native
work. Mounted arrow deltas use arithmetic, avoiding the old per-move
substring. KEYNAV's shortcuts and letter search are outside this build.

## Size and package

FOG is 18,126 tokenized bytes, 210 above DOGPOL. RK holds the direction,
KB its matrix address and RT the deadline. Those three BASIC scalars
occupy 21 bytes once used. Repeat allocates no persistent strings,
arrays or native workspace. Only FOG.BAZ changed on the disk.

To reproduce, copy the accepted DOGPOL.DSK, then replace FOG.BAZ using
`decb copy -0 -b -t -r`. Both independent builds matched. The companion
image is the existing DOGPOL CFUTILS.DSK (retained privately).

## Focused VCC evidence

- A short Right moved once on a mounted 41-file disk. Held Right
  moved from entry 2 to 5, with the first two observed changes about
  470 ms apart. Each test settled at the same position after release.
- On the mounted disk, held Shift+Down advanced from 5 to 35
  through the existing page navigation. Shift+Left returned to 1.
  A BASIC page move changes its working ordinal several times before
  the redraw, so those intermediate values are omitted here.
- In a 49-entry native SD root, held Down moved 1, 4, 7, 10, 13 in
  one window. The measured interval between published positions was
  about 0.6 seconds in that fixture. Shift+Left returned to 1 and a
  short Shift+Down moved to 22.
- A second native hold moved 22, 25, 28, 31 as the window offset
  changed from 0 to 12. The first cross-window redraw extended one
  interval to about two seconds. After release the repeater disarmed
  and the selection stayed at 31, with entries still ahead.
- In a separate pass, release as the next native window was being
  drawn left the selection at 25 and the offset at 12. A fresh tap
  advanced once, to 28. A held Ctrl+Enter left one mark and the
  repeater disarmed.
- Sampled BASIC space between array end and the reserved string area
  was 424 bytes mounted and 396 in the native SD fixture. These are
  point-in-time arena readings, separate from physical clean-exit
  memory and live stack clearance.

## Focused hardware checks

1. In native SD, use a folder with over 24 entries. Tap Down, then
   hold it through a window change. Release while a window is loading
   and verify that only an already-started move completes. Check that
   another tap moves exactly once.
2. On a mounted disk, compare ordinary taps and holds, including at the
   first and last entry. Try Shift+Up/Down, then Shift+Left/Right.
3. Hold Ctrl+Enter and a drive digit. Confirm the existing one-action
   behavior. Try the mouse while ending a hold and compare the feel
   against DOGPOL.

## Integration follow-up

The preferred repeat code is the accepted KEYRPT implementation. Retain
the existing desktop chords and use KEYNAV only as an experimental
reference. The Ctrl+Q follow-up in `SRC512/FOG.BAZ` is marked
`FOG-261224.5`. This source revision is separate from accepted
`KEYRPT.DSK`, which still contains `FOG-261224.4`.

- Line 132 routes a real desktop keystroke through 1399. That line
  handles Q/q with the existing active-low Ctrl sample at 342.
  Ctrl+Q takes the existing immediate exit at 999. Plain Q returns
  to the desktop. The former immediate-quit command table entry
  at 1403 now returns to polling. X and the mouse Exit path still
  use the existing confirmation.
- Tokenization measured 18,171 BASIC bytes, 45 above KEYRPT
  18,126. Only lines 2, 132, 1399 and 1403 differ from the accepted
  binary. The repeat delay, interval, held-key and native routing
  statements are byte-identical. The follow-up adds no live variables.
- Use `SRC512/WORK/FOG.HLP` for the installed Help. Desktop records
  68, 69, 71 and 74 were updated in place for arrow repeat, the page
  and endpoint keys, and Ctrl+Q. Length, topic pointers and other
  pages are unchanged. The README documents the new source behavior.
- When integrating on the active tree, bring over the KEYRPT input
  changes from DOGPOL and the Ctrl+Q follow-up, keeping concurrent
  edits outside those input paths. Use the accepted disk hash and
  source commit to identify the repeat baseline. Keep the accepted
  disk as rollback media and build the follow-up separately.
- The follow-up was checked by source inspection and standalone
  tokenization. Check plain Q, Ctrl+Q and the X confirmation in the
  next integration build. The 13 hardware passes belong to the
  untouched KEYRPT disk.
