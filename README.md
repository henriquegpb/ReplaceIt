# ReplaceIt

ReplaceIt is a small SwiftUI macOS utility that exposes an **Add Text Replacement...** item inside the system-wide Services menu. Highlight any phrase in any macOS app, choose `App Menu -> Services -> Add Text Replacement...`, and ReplaceIt will pop up a lightweight panel where you can enter the shortcut. When you confirm, the app appends the new entry to the global `NSUserDictionaryReplacementItems` list, nudges `cfprefsd`, and dismisses itself.

## Project layout

- `ReplaceIt.xcodeproj` - macOS SwiftUI app target that provides the system service.
- `ReplaceIt/` - Swift sources, assets, and info plist.
  - `AppDelegate.swift` wires the Services provider and panel presenter.
  - `Services/ServiceProvider.swift` receives selected text from `NSPasteboard`.
  - `Panel/` holds the SwiftUI view plus the `NSPanel` presenter.
  - `TextReplacement/TextReplacementStore.swift` reads and writes the native text replacements array.

## Building & running

1. Open `ReplaceIt.xcodeproj` in Xcode 15+ on macOS Sonoma.
2. Build & run the `ReplaceIt` scheme once so the Services registration is available.
3. Move the resulting `.app` to `/Applications` (recommended) and enable the service from **System Settings -> Keyboard -> Keyboard Shortcuts -> Services** if macOS prompts you.

## Using the service

1. Select any text in another macOS app.
2. Choose **Services -> Add Text Replacement...**.
3. ReplaceIt activates and shows the panel:
   - Phrase label displays the captured text.
   - Shortcut field is auto-focused; enter the trigger text.
   - Click **Add** to persist, or **Cancel** to dismiss.

Each addition is written to the same list used by **System Settings -> Keyboard -> Text Replacements**, so the entry is immediately available system-wide.