# Manual acceptance testing (macOS)

Status: partially executed. The core capture workflow (menu and global shortcuts, clipboard, file saving) was exercised on macOS 27.0.1 on an Apple Silicon Mac. The full checklist has not been completed. Still to validate: first installation from the DMG on a clean Mac or user profile, multiple displays, Intel Macs and earlier macOS versions. Run these checks before each release.

| Test | Procedure | Expected |
|---|---|---|
| Launch | Open and run the Xcode scheme | Mandatory setup warning; menu exposes only setup and cancel; no normal settings or capture |
| Setup standard | Open Keyboard Settings, disable two Apple save-to-file actions, return to QuickCapture | Correct settings pane or documented manual path; two green checks without any test keystroke; Continue becomes available and activates capture |
| Setup check | Before completing setup, press both keys | QuickCapture does not register, capture or save anything |
| Setup conflict | Keep one, then both, Apple file-only shortcuts enabled | No green check for an enabled shortcut; Continue unavailable |
| Setup cancel | Choose Cancel installation or close setup and confirm | App quits, setup remains incomplete, no normal settings or capture, reopening returns to mandatory guide |
| Upgrade/reopen | Launch the new version over existing 0.1.0 or 0.1.1 settings, complete required setup, reopen running app; repeat over completed 0.1.2 settings | Guide required once from 0.1.0 or 0.1.1 and not shown again from 0.1.2; preferences retained, Settings opens on application reopen |
| Language, automatic | Launch with macOS in French, then English, then another language, with **System language** selected | French, English, then English as fallback; setup guide, menu, Settings and errors all follow |
| Language, manual | Switch language in Settings, including during first setup; quit and reopen | Window and menu change immediately; choice kept after relaunch |
| Access | Request Screen Recording, approve if needed, quit/relaunch | Capture permitted; errors are visible |
| Region | Choose Capture Area in the menu, select visible region | Selected pixels copied; JPG created in the chosen folder |
| Clipboard first | Capture a large region and immediately press ⌘V in Notes or Preview | Paste works independently of disk encoding |
| Full screen | Invoke Capture Screen | Display under the pointer copied and saved |
| Window | Invoke Capture Window, select window; also try Space in region mode | Native window selection and correct image |
| Cancel | Copy known text, begin selection, press Esc | No new image file; clipboard text still present |
| Custom keys | After required setup, choose alternative modifiers and keys in Settings | Global capture when another app is active |
| Default keys | Disable Apple's conflicting save shortcuts; enable ⌘⇧3/4; retry | Capture activates in QuickCapture, not Apple's file-only path |
| Guide keeps custom keys | After setup, customize the full-screen and area shortcuts, reopen the setup guide, then close it | Customized shortcuts unchanged and still active |
| Conflicts | Assign the same shortcut to two modes | Second registration displays a conflict |
| JPEG | Set quality 50%, then 100%; capture same scene | Valid .jpg images; typical quality/size difference |
| PNG | Set format PNG | Valid .png image; clipboard still available |
| Copy only | Disable Save to Disk, capture | Clipboard updated; no new file |
| Save only | Disable Copy to Clipboard; copy text before capture | File saved; clipboard still text (avoid holding Control during native selection) |
| Disabled outputs | Turn both off, request capture | Explicit error, no capture |
| Unwritable folder | Select a folder without write access, or revoke access | Save failure visible; clipboard image remains usable |
| Concurrent disk writes | Capture again during previous save | Unique output files; latest capture remains in clipboard |
| Thumbnail | Capture an area, then click the thumbnail; repeat with drag, secondary click and no action | Appears after the save without taking keyboard focus; opens in Preview; drops the file; menu works; disappears after 5 seconds, or later while hovered |
| Thumbnail, repeated captures | Capture the screen twice in a row, the second time while the thumbnail is visible | Thumbnail absent from the second image; clipboard always holds the latest capture |
| Thumbnail off | Turn it off in Settings, or turn off Save to disk | No thumbnail |
| Notifications | Enable and grant permission, capture | File-saved notification |
| Preferences | Change settings, quit, reopen | Settings persisted |
| Login item | Move signed app to Applications; enable startup; log out/in | App launches; approval may be required |
| Multi-monitor | Put the pointer on each display in turn, including its menu bar, then use the full-screen shortcut and the menu; also try region and window | The display under the pointer is captured, with thumbnail on it; record behavior by hardware |
| Updates | Choose Check for Updates in the menu | Installed version shown in the menu; latest GitHub release opens in the browser |
| Release signature | Run `codesign -d --entitlements - QuickCapture.app` on the Release build | No `com.apple.security.get-task-allow` entitlement |
| Revert | Quit QuickCapture and re-enable system screenshot shortcuts | Apple's capture behavior restored |

If a test fails, capture the Xcode console output and note macOS and Xcode versions. Interactive UI and permissions cannot be validated by a headless CI build.
