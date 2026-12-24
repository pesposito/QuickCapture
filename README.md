# QuickCapture

**Clipboard first. Save second.**

A small, native macOS menu bar app that extends the usual screenshot workflow: capture an area, window or the main display, copy immediately using Apple's own capture utility, then optionally save the captured image in the background.

**Version 0.1.2 — mandatory shortcut conflict resolution at first launch.** macOS 13 Ventura or later; Apple Silicon and Intel source support; Xcode 15 or later recommended. No third-party dependencies, telemetry or network access.

## Download

[Download QuickCapture for macOS](https://github.com/pesposito/QuickCapture/releases)

Open the DMG file and drag QuickCapture into your Applications folder.
No Xcode installation is required.

## System requirements

| Platform | Status |
|---|---|
| macOS 27.0.1 Golden Gate | Tested |
| macOS 13 Ventura and later | Targeted, not fully tested |
| Apple Silicon | Tested |
| Intel | Supported by universal build, not tested |

This application is currently distributed as a pre-release.
It is not yet notarized by Apple and may trigger Gatekeeper warnings.

## Build and run

1. Unzip the project and open `QuickCapture.xcodeproj` in Xcode.
2. Select the shared **QuickCapture** scheme and the **My Mac** destination.
3. Choose Product → Run (⌘R). The app lives in the menu bar, not the Dock.
4. Accept Screen Recording permission if prompted (System Settings → Privacy & Security → Screen & System Audio Recording, wording varies by macOS). If required, quit and relaunch. The app is configured for local ad-hoc signing; if Xcode asks, choose **Sign to Run Locally** in Signing & Capabilities.
5. Complete the required shortcut setup before accessing the normal settings. Choose your output folder; the default is `~/Screenshot` if that folder exists, otherwise `~/Pictures/QuickCapture`.

From Terminal:

```bash
xcodebuild -project QuickCapture.xcodeproj -scheme QuickCapture -configuration Debug -derivedDataPath ./DerivedData build
open ./DerivedData/Build/Products/Debug/QuickCapture.app
```

## Restore Apple's default shortcuts before switching

If an older Automator folder action copies screenshots to Clipboard, detach it from its folder first. Otherwise, a delayed copy could overwrite newer clipboard content.

On first launch (including one-time upgrade from 0.1.0 or 0.1.1), QuickCapture requires the user to disable the two conflicting Apple file-only shortcuts. Otherwise macOS may intercept them and leave the clipboard unchanged. The setup cannot be skipped, and capture, shortcut registration and normal settings are gated until explicit confirmation.

1. Click **Open Keyboard Settings…**, then choose Keyboard Shortcuts → Screenshots.
2. Disable the two Apple actions that save whole-screen and selected-area screenshots as files (⌘⇧3 and ⌘⇧4). Keep the Control-key clipboard shortcuts and the Screenshot toolbar enabled.
3. Return to QuickCapture and click **I have disabled both Apple shortcuts**. This registers ⌘⇧3 and ⌘⇧4 for verification only.
4. Press both shortcuts. During required setup QuickCapture records real Carbon key events without capturing or writing anything. A green check shows delivery of each event. Continue is enabled only after both events arrive and registration has no error.
5. Click **Continue** to activate capture and normal settings. If you decline, click **Cancel installation**, which quits the app without completing setup. The standalone app file is not deleted. Reopening it offers the same required setup again.

No system preference domain is modified programmatically; only the user changes the corresponding Apple settings. If System Settings ignores the navigation link, use the displayed manual path. To restore Apple's behavior after cancelling or uninstalling, quit QuickCapture and re-enable the two Apple shortcuts.

After setup you can still customize modifiers and keys in Settings. Region capture also accepts Space to select a window. An independent window shortcut is optional (off by default). Reopening the running app requests the Settings window.

The system's floating thumbnail is not reproduced by QuickCapture.

## Features

- Native area/window selection; main-display capture. Full-screen means **main monitor only** in 0.1.x.
- Clipboard-first mode, default enabled. JPEG/PNG writes happen on a separate serial queue.
- Copy only, save only, or both; format, JPEG quality and destination settings.
- Global hotkeys via Carbon, with collision feedback; no event tap or clipboard monitoring.
- Editable keyboard bindings (number row and F1–F12), optional file-saved notifications, optional launch at login.
- User settings via UserDefaults. No sandbox entitlement for this local/distributed build because the system capture tool and user-selected directories are accessed directly.

## How it works

The app starts `/usr/sbin/screencapture -c` with the appropriate capture flags. The utility itself writes to the pasteboard. On exit, the app checks that the pasteboard changed and snapshots raster data, then schedules image encoding and saving with ImageIO. It never writes an image back after saving. Thus a user can paste while the file is being encoded.

When copying is disabled, the tool uses a unique temporary PNG file, then saves the requested format and removes the temporary file. Captures are serialized until bytes are obtained; saves can finish in the background. Image file names include date, time and millisecond resolution. JPEG quality applies to the saved file, not to the native clipboard image.

Limitations: the clipboard path relies on the system tool and on reading the pasteboard immediately after the child exits. macOS does not provide ownership information here that proves the image originated from our capture; if another app changes the image clipboard at exactly that time, the save may be incorrect or skipped. The file write itself does not delay clipboard publication. The full-screen mode selects the main display only; multi-display region behavior is native and must be tested. The app does not reproduce the system thumbnail, HDR-specific workflows or native screenshot metadata. Global shortcuts may be unavailable to apps even after disabling conflicting system actions.

## Manual acceptance tests

See [TESTING.md](TESTING.md). The included GitHub Actions workflow builds Debug and Release on a macOS runner. It does not claim that interactive capture or TCC permissions are tested by CI.

## Distribution

The project uses the placeholder bundle identifier `org.quickcapture.app`. Choose a unique reverse-DNS identifier before publishing, and set your development team if you sign using a Developer ID. The MIT copyright line may be changed to your preferred author name.

A local/ad-hoc Debug build is not a notarized public release. For normal distribution outside the App Store, build a Release archive with a Developer ID Application certificate, enable hardened runtime (already enabled in this project), notarize using Apple notarytool, staple the ticket, and publish the resulting signed archive or DMG. Sign with your own credentials only. Launch at login may require installing the signed app in Applications and approving the login item.

## Source layout

- `AppDelegate.swift` — menu bar lifecycle and status, capture actions.
- `CaptureService.swift` — native capture subprocess and clipboard snapshot, asynchronous save.
- `ImageWriter.swift` — format conversion and output file writing.
- `Hotkeys.swift` — Carbon global hotkey manager.
- `Settings.swift`, `SettingsView.swift` — preferences and controls.

MIT license.
