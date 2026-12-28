# Jitouch Modern

**English** · [简体中文](README.zh-CN.md)

**Jitouch for Apple Silicon and current macOS.** Extra multi-touch gestures for
your MacBook trackpad, Magic Trackpad and Magic Mouse: switch tabs, close
windows, snap windows left/right, jump between windows, and more.

> **Unofficial community fork.** Based on
> [JitouchApp/Jitouch](https://github.com/JitouchApp/Jitouch), modified by
> [kitjub/Jitouch (Jitouch Modern)](https://github.com/kitjub/Jitouch), with
> additional compatibility and usability work by [Leo Knox](https://github.com/realLeoKnox).
> Not endorsed by the original authors.

![Jitouch Modern trackpad settings](docs/images/settings-trackpad.png)

## Inherited from Jitouch Modern

The upstream Jitouch Modern project rebuilt the application around the original
gesture engine and legacy preferences. The following features are inherited,
not new features introduced by this downstream fork:

- **Native Apple Silicon app.** One menu-bar app replaces the old Preference
  Pane, so there's nothing to install in System Settings.
- **New settings window** in the style of System Settings, with gestures grouped
  by app, on/off switches, search, and an editor for adding gestures.
- **Previous Window action.** Switches to your most recently used window, like
  Alt-Tab on Windows. It also works between two windows of the same app, such as
  two Chrome windows, which ⌘-Tab can't do.
- **Works alongside macOS three-finger drag.** Optional protection keeps native
  dragging working; three-finger taps stay available.
- **Reliability fixes.** Recovers when macOS disables the event tap, releases
  simulated mouse buttons instead of leaving them stuck, avoids running each
  gesture twice after a restart, and no longer freezes for a second after wake.
- **Your settings carry over.** It reads the same preferences as the original
  Jitouch, so your gestures are already set up.
- **Emergency stop.** Press ⌃⌥⌘⎋ to pause all gestures at any time.

Upstream reported testing on an M1 Pro MacBook Pro with macOS 26. The app
declares macOS 13 as its minimum deployment target; that does not mean every
macOS version or trackpad has been tested by this fork.

![Editing a gesture assignment](docs/images/settings-editor.png)

## What this fork changes (v2.84.2)

This downstream fork focuses on current macOS compatibility and on making
Jitouch easier to diagnose and use. The original gesture recognition logic,
historical default thresholds, raw gesture/action identifiers, and the
`com.jitouch.Jitouch` preference domain are retained.

- **Fixed gestures doing nothing on Apple M3 / macOS 27.3.1.** Physical
  diagnostics showed that the trackpad delivered valid multitouch frames, but
  the recognizer did not enter its global/trackpad enable gate. The old engine
  read the backing plist directly while the settings UI used CFPreferences.
  The engine now loads the same CFPreferences domain, fills only missing
  historical defaults, and initializes before input starts. Existing custom
  mappings, disabled flags, explicit empty arrays and revision values are
  preserved. The precise OS behavior that exposed the defect is not established.
- **Input recovery and diagnostics.** Correct device startup reporting,
  trackpad family 110 classification, weak private-framework symbol checks,
  event-tap retry and device lifecycle handling, plus a live Diagnostics pane.
  It separates permissions, device/engine state, raw frames, filtering,
  recognition and action dispatch. Copy Diagnostics exports aggregate counters
  and status locally, not touch coordinates, contact IDs, keystrokes, window
  titles or device identifiers.
- **Native localization.** English, Simplified Chinese (zh-Hans) and
  Traditional Chinese (zh-Hant); 320 matching localization keys in each.
  Translated labels do not change stored gesture/action identifiers.
- **Animated gesture previews.** Restores and embeds the original Jitouch
  hand animations in the assignment editor, with handedness and Reduce Motion
  support. Previews do not emit input events.
- **Regression CI.** Native ARM64 build, signature verification and regression
  tests on two macOS runner images; targeted preference initialization,
  recognition diagnostics, localization and preview coverage tests.

### Verification (2026-12-28)

| Environment | Evidence | Result |
| --- | --- | --- |
| MacBook Air, Apple M3, macOS 27.3.1 (26C91) | Maintainer's physical-device testing of v2.84.2 | **Passed**: maintainer confirmed the candidate worked and approved release. |
| GitHub Actions ARM64, macOS 27.0.1 (26A434), Xcode 27.1 | Build, ad-hoc signature verification, automated regression | **Passed** |
| GitHub Actions ARM64, macOS 26.7.3 (25G342), Xcode 26.6 | Build, ad-hoc signature verification, automated regression | **Passed** |

Each CI job passed **345 assertions**, including 36 engine-settings assertions,
93 gesture preview coverage checks, and 320 localization keys × 3 languages.
The [validated run](https://github.com/realLeoKnox/Jitouch/actions/runs/52285815621)
built commit [e4fd8d7](https://github.com/realLeoKnox/Jitouch/commit/e4fd8d7f1fc4a6e88f0d00dbec184cca0232bc99).
The hosted runners have no physical trackpad; their results are not hardware
gesture acceptance tests. The maintainer's physical test confirms the reported
M3 problem is resolved for that device, not an exhaustive matrix of all gestures,
external devices, sleep/wake scenarios, or older macOS releases.

Apple's MultitouchSupport framework is private and can change in a future macOS
update. See [diagnostic and acceptance notes](docs/MACOS27-DIAGNOSTICS.md) and
[release notes](docs/releases/v2.84.2.md). Report fork-specific issues
[here](https://github.com/realLeoKnox/Jitouch/issues).

## Install

1. Download `Jitouch-Modern-…-arm64.zip` from the
   [latest release](https://github.com/realLeoKnox/Jitouch/releases/latest).
2. Unzip it and drag **Jitouch Modern** into your **Applications** folder.
3. Open it. This release is ad-hoc signed, not signed with an Apple Developer ID
   or notarized by Apple. If macOS says it
   can't verify the app:
   1. Click **Done**.
   2. Open **System Settings › Privacy & Security**, scroll down, and click
      **Open Anyway** next to *"Jitouch Modern" was blocked*.
   3. Confirm with **Open Anyway** and your password.

   Or run this once in Terminal instead:
   ```sh
   xattr -dr com.apple.quarantine "/Applications/Jitouch Modern.app"
   ```
4. When asked, allow Jitouch Modern in **Accessibility** and **Input
   Monitoring**. Jitouch needs both to read the trackpad and perform actions.
   Then click **Retry** in Jitouch's General settings if gestures aren't active
   yet.
5. In **General**, turn on **Open at login**.

**Coming from the original Jitouch?** Turn it off first (System Settings ›
Jitouch, or remove the Jitouch Preference Pane). If both run at once, every
gesture happens twice.

## Uninstall

Choose **Quit Jitouch Modern** from the menu-bar icon and move the app to the
Trash. Your gesture settings stay in
`~/Library/Preferences/com.jitouch.Jitouch.plist`; delete that file to remove
them as well.

## Build from source

You only need Apple's Command Line Tools (`xcode-select --install`), not Xcode.

```sh
make            # build build/Jitouch Modern.app
make test       # run the unit tests
make install    # install to ~/Applications and open at login
make release    # build the release zip
```

See [BUILDING-CLT.md](BUILDING-CLT.md) and [MODERNIZATION.md](MODERNIZATION.md)
for details.

## Credits and license

Jitouch was created by Supasorn Suwajanakorn and Sukolsak Sakshuwong
([jitouch.com](https://www.jitouch.com/)) and later maintained by Aaron
Kollasch. This fork builds on their work.

Copyright (c) Supasorn Suwajanakorn and Sukolsak Sakshuwong. All rights reserved.
Modified work copyright (c) Aaron Kollasch. All rights reserved.
Modified work copyright (c) 2026 kitjub.
Modified work copyright (c) 2026 Leo Knox.

Downstream modifications are documented above and in the v2.84.2 release notes.
The corresponding source and build instructions are available with the tagged
release; source distributions retain the original notices and license.

Licensed under the [GNU General Public License v3.0](LICENSE).
