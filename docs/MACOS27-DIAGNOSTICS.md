# macOS 27 / Apple Silicon diagnostic acceptance

The reported target is macOS 27.3.1 (26C91), Apple M3. Hosted Mac builds run in
virtual machines. No physical trackpad or actual user TCC grant is implied.

## Reproduce and isolate

1. Quit the original Jitouch and other conflicting gesture utilities. Keep
   the existing preference file; do not delete or reset it.
2. Run the candidate from a stable Applications path. Check that the exact
   candidate has Accessibility and Input Monitoring permissions. An ad-hoc
   rebuild can require granting permission again. No TCC reset is required.
3. Open Settings → Diagnostics. Check MultitouchSupport symbols, device
   enumeration, family IDs, start status, running and event tap. OSStatus zero
   indicates the start call returned noErr; actual frames are separate evidence.
4. Move two fingers on the trackpad. Trackpad frames should increase and
   contact count change. If no frames arrive despite a running device, the
   private framework callback/API compatibility remains unresolved. If the
   list is empty or family ID is ignored, report the diagnostic rather than
   arbitrarily treating all unknown devices as trackpads.
5. Assign One-Fix Left-Tap to a harmless action (e.g. Previous Tab with two
   tabs open). With the cursor over that application, place the holding finger,
   lift and lightly tap the finger on its left. Check recognition then dispatch.
   The app deliberately skips dispatch over its own settings window.
6. Check output behavior; the dispatch status is only an attempted dispatch,
   not proof that a target accepted the synthetic event. Retry devices after
   granting permissions, repeat after sleep/wake and with any external trackpad.
7. Test English, Simplified Chinese and Traditional Chinese by relaunching
   with each language. Existing raw gesture/action values and global settings
   should remain unchanged. Preview the same assignment, including left/right
   handed mirroring and Reduce Motion.

## Diagnostic limits

- Actual private MultitouchSupport ABI/frames and physical M3 device family ID
  cannot be inferred from a VM with no physical trackpad. The candidate weakly
  links the private framework and reports unavailable symbols rather than
  claiming it is running. It does not guess new family IDs or change thresholds.
- Diagnostics contain bounded counters/status only, no raw touch locations,
  typed keys, device identifiers, app names or user files. Copy explicitly
  copies that snapshot to the clipboard.
- Continuous manipulations (e.g. volume scrub) can use direct engine paths
  instead of the discrete command dispatcher; their frames are visible but
  the last discrete gesture/action is not a delivery receipt.
