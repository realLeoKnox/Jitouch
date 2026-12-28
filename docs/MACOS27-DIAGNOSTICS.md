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

## 2.84.1 targeted recognition trace

For family 110 (observed on the M3 MacBook Air), 2.84.0 received 4416
trackpad frames and 1349 pointer events, reported all required permissions,
a running device and startStatus 0, but zero recognized gestures. That
narrows the problem to the recognition path, not startup. The exact
rejection reason still needs evidence.

1. Open Settings → Diagnostics → Reset recognition counters.
2. Over a harmless app (not Jitouch) hold the middle finger still for at
   least 0.3 seconds, tap the left/index finger lightly, leaving the middle
   finger down. Release both, then repeat three times near the center.
3. Copy diagnostics. There is no need to change the sensitivity or reset
   preferences. The new recognitionDetails section shows raw versus
   state-filtered and palm-filtered contact frame counts; touch state
   buckets 0–7 and unknown; invalid data/ID and gate counts; One-Fix
   acceptance/rejection counts and last outcome.

These are aggregate counts, not a raw gesture trace: no touch coordinates,
contact identifiers, keyboard events, app names or paths are exported.
Reset only the counters, not the classifier, preferences or other engine
state. No thresholds or recognition decisions were changed in 2.84.1.


## 2.84.2 engine preference initialization

The physical 2.84.1 M3 sample received 1699 raw frames after counter reset
(151 two-contact and 572 three-or-more); the state histogram and coordinate/ID
checks were healthy, but **all state- and palm-filtered frame buckets were zero**.
Both engine recognition thresholds were zero even though the UI reported enabled.
The state filter is inside `if (enAll && enTPAll)`. These observations identify
an engine configuration/recognition-gate failure, not a proven private ABI defect.

The legacy engine read a specific backing plist directly, while the modern UI
used CFPreferences. If the file was missing, stale, or the domain contained only
some keys, the UI supplied defaults but the C engine flags could stay zero.
The new startup loads the same exact CFPreferences domain as the UI, fills only
missing historical defaults, and initializes the merged engine snapshot before
starting input. Existing values, explicit disabled flags, empty mappings, custom
commands, and old revision values are preserved. Retry input reloads preferences.
No recognizer algorithm or historical default threshold has changed.

Diagnostics now show the actual engine settings-loaded flag, global/trackpad
enable flags, and assignment-group count separately from the UI flags.
Regression tests use unique isolated preferences domains to exercise fresh and
partial startups, intentional disable/empty values and custom mappings.
Physical acceptance: quit the old app, open 2.84.2 without deleting preferences,
verify both engine flags and positive thresholds, then retry the same One-Fix
gesture over another app. Confirm actual action and report updated JSON if needed.
