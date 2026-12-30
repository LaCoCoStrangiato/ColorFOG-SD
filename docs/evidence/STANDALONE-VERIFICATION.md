# Standalone verification

The explicit candidate build and the no-argument build ran from this
workspace outside <codex-projects>. Both emitted the same HOME and Utilities
images. The test media were disposable.

- Corrected FOG is 17,753 resident tokenized bytes. Token lines 2 and 625
  differ from stock CFGTRIM3. Every other disk payload is byte-identical.
- HOME SHA-256 is 71399ae0691056ed165e4f6c4535fc31f08521dc9971f1e069c305493abdcf36.
  Utilities SHA-256 is d8de9d8cd4b2a59e7a3995d36dc0af591d9c59976cf96b9293afff4477381092.
- All 13 historical build verification flags passed against their pinned
  images. Maintained build and VCC files passed the old-path scan.
- VCC 2.1.9.3 booted the built HOME, CFGTRIM2 and the frozen CFGTRIM3 from
  private fixture copies. The restored dialog matched all 7,626 CFGTRIM2
  popup pixels. Backspace, cancel, selection and background restoration,
  and successful rename with intact payload and attributes passed.
- The comparison shows CFGTRIM2, frozen CFGTRIM3 and the standalone build
  from top to bottom. The test runner confirmed owned VCC processes exited.
  Physical testing of the Rename fix remains pending.