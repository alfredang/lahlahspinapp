# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

LahLah Spin: an offline prize wheel for iPhone and iPad (SwiftUI, iOS 17+), formerly Spin Wheel Fun. The Xcode project, target and bundle id keep the old name (`SpinningWheel`, `com.tertiaryinfotech.spinningwheel`).

The Android app is a separate repo with the same folder name, `../../Android/lahlahspinapp` (Kotlin, Compose). It mirrors this app screen for screen: make every behaviour or wording change in both, and keep the version numbers equal.

## Commands

`SpinningWheel.xcodeproj` is generated and git-ignored. Edit `project.yml` (version, build number, targets), then run `xcodegen generate`; also run it after adding or removing a file.

```bash
xcodegen generate
xcrun simctl list devices | grep "LahLah Spin"      # this app's own iPhone and iPad simulators

# all tests (unit + UI); pass the simulator by id, not by name
xcodebuild test -project SpinningWheel.xcodeproj -scheme SpinningWheel \
  -destination 'id=<UUID>' -derivedDataPath build-sim

# one test
xcodebuild test -project SpinningWheel.xcodeproj -scheme SpinningWheel -destination 'id=<UUID>' \
  -derivedDataPath build-sim -only-testing:SpinningWheelUITests/RemoveWinnerUITests/testCenterButtonSpins

python3 tools/make_sounds.py Resources/Sounds       # tick, whoosh, stop, win
swift tools/make_icon.swift                         # icons for this repo and the Android repo
```

After regenerating sounds, copy the WAV files to the Android repo's `app/src/main/res/raw/`.

## How a spin works

`WheelView.spin()` picks the winner first, then works out the angle that brings that segment under the pointer. The animation only shows a result that is already decided.

- `SpinMotion` holds the one easing curve and duration. The same curve drives `withAnimation` and the sound: `tickTimes` inverts it to find when each rim peg passes the pointer. Change the numbers there and nowhere else, and make the same change in the Android `SpinMotion.kt`.
- `SpinTrack` mixes `tick.wav` and `whoosh.wav` into one 5 second track per spin, so the clicks slow down with the wheel. It reads WAV files with a plain 44-byte header, as written by `make_sounds.py`.
- `WheelDial` draws `SpinMotion.pegCount` pegs. Drawing and sound must use the same count.
- `SpinButton` sits in an overlay outside `rotationEffect`, so it stays upright while the wheel turns.
- The end of a spin is timed with `Task.sleep`, not `withAnimation`'s completion. The button's press animation starts in the same update and makes that completion fire at once, which announces the winner while the wheel is still turning.

`WheelStore` owns the labels, the removed winners and the three toggles, saved in `UserDefaults` under `wheel.*` keys. UI tests set a known state by passing those keys as launch arguments.

## Colors

LahLah Ember, the palette all LahLah apps share, only through `Theme` (iOS) and `ui/theme/Theme.kt` (Android). Text on ember is dark ink, never white; `accent` is the deeper ember for text and links. The app is always light. `Theme.segment(_:of:)` picks a segment's fill with its text color and keeps the last segment different from the first.

## Launch hooks

Environment variables for screenshots and tests: `SCREENSHOT_TAB=0|1|2` opens a tab, `SCREENSHOT_DEMO=win` shows the winner state. With `simctl launch`, prefix them with `SIMCTL_CHILD_`.

## Release notes

`CHANGELOG.md`'s top entry is the source for What's New (no emoji: Apple rejects them). `screenshots/` and `screenshots/ipad/` are the App Store images as well as the README images, so retake them when a screen changes.
