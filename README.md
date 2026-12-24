# QuickCapture

**Clipboard first. Save second.**

A small, native macOS menu bar app that extends the usual screenshot workflow: capture an area, window or the main display, copy immediately using Apple's own capture utility, then optionally save the captured image in the background.

**Version 0.1.3 — simpler first-launch setup: Apple shortcut conflicts are detected automatically.** macOS 13 Ventura or later; Apple Silicon and Intel source support; Xcode 15 or later recommended. No third-party dependencies, telemetry or network access.

## Download

[Download QuickCapture for macOS](https://github.com/pesposito/QuickCapture/releases)

Open the DMG file and drag QuickCapture into your Applications folder.
No Xcode installation is required.

## System requirements

| Platform | Status |
|---|---|
| macOS 27.0.1 Golden Gate | Core capture workflow tested |
| macOS 13 Ventura and later | Targeted, not fully tested |
| Apple Silicon | Core capture workflow tested |
| Intel | Supported by universal build, not tested |

This application is currently distributed as a pre-release.
Version 0.1.2 is not notarized by Apple and may trigger Gatekeeper warnings. The release script used from 0.1.3 signs the app with a Developer ID certificate and has it notarized by Apple.
The complete checklist in [TESTING.md](TESTING.md), including first installation on a clean Mac, has not been fully validated yet.

## Privacy

QuickCapture itself makes no network connections and collects no data. Captures go to the standard macOS clipboard, so other apps can read them as they can any copied content. If Handoff is enabled, macOS Universal Clipboard may also make them available on your nearby Apple devices. To avoid this, disable Handoff in System Settings, or disable **Copy to Clipboard** in QuickCapture and only save to disk.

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

### Screen Recording is enabled but still requested

Version 0.1.2 and local builds use an ad-hoc signature, which changes with every build. macOS can therefore keep showing QuickCapture as allowed while the permission belongs to a previous version. Quit QuickCapture, reset the permission, then reopen the app and allow it again:

```bash
tccutil reset ScreenCapture org.quickcapture.app
```

## Restore Apple's default shortcuts before switching

If an older Automator folder action copies screenshots to Clipboard, detach it from its folder first. Otherwise, a delayed copy could overwrite newer clipboard content.

On first launch (including one-time upgrade from 0.1.0 or 0.1.1), QuickCapture requires the user to disable the two conflicting Apple file-only shortcuts. Otherwise macOS may intercept them and leave the clipboard unchanged. The setup cannot be skipped, and capture, shortcut registration and normal settings are gated until both are disabled.

1. Click **Open Keyboard Settings…**, then choose Keyboard Shortcuts → Screenshots.
2. Disable the two Apple actions that save whole-screen and selected-area screenshots as files (⌘⇧3 and ⌘⇧4). Keep the Control-key clipboard shortcuts and the Screenshot toolbar enabled.
3. Return to QuickCapture. It reads the current state of both shortcuts (read-only) and shows a green check for each one that is disabled. No test keystroke is needed.
4. Click **Continue** to activate capture and normal settings. It stays unavailable while macOS reports either shortcut as enabled. If macOS does not provide this information, QuickCapture says so and relies on your confirmation. If you decline, click **Cancel installation**, which quits the app without completing setup. The standalone app file is not deleted. Reopening it offers the same required setup again.

No system preference domain is modified programmatically; only the user changes the corresponding Apple settings. If System Settings ignores the navigation link, use the displayed manual path. To restore Apple's behavior after cancelling or uninstalling, quit QuickCapture and re-enable the two Apple shortcuts.

After setup you can still customize modifiers and keys in Settings. Reopening the setup guide keeps your customized shortcuts. Region capture also accepts Space to select a window. An independent window shortcut is optional (off by default). Reopening the running app requests the Settings window.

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

A local/ad-hoc Debug build is not a notarized public release. For normal distribution outside the App Store, build a Release archive with a Developer ID Application certificate, enable hardened runtime (already enabled in this project), check that the signed app does not contain the `com.apple.security.get-task-allow` debugging entitlement (its injection is disabled for Release), notarize using Apple notarytool, staple the ticket, and publish the resulting signed archive or DMG. Sign with your own credentials only. Launch at login may require installing the signed app in Applications and approving the login item.

### Release script

With Xcode installed, a Developer ID Application certificate in the keychain and notarization credentials saved under the `QuickCapture` profile (`xcrun notarytool store-credentials "QuickCapture"`), run:

```bash
./scripts/release.sh
```

It builds the universal app, signs, notarizes and verifies it, then creates the DMG and its SHA-256 checksum in `build/release`. It publishes nothing. Use `./scripts/release.sh --test` for a local, ad-hoc signed DMG that must not be distributed.

## Source layout

- `AppDelegate.swift` — menu bar lifecycle and status, capture actions.
- `CaptureService.swift` — native capture subprocess and clipboard snapshot, asynchronous save.
- `ImageWriter.swift` — format conversion and output file writing.
- `Hotkeys.swift` — Carbon global hotkey manager.
- `Settings.swift`, `SettingsView.swift` — preferences and controls.

MIT license.
