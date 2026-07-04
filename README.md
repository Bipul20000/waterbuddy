# 💧 WaterBuddy

WaterBuddy is a charming, always-on-top virtual pet for macOS that lives in your menu bar and strolls onto your screen to remind you to drink water! 

## Installation & Setup

1. **Download and Extract**: Download `WaterBuddy-Release.zip` and double-click it to unzip.
2. **Move to Applications**: Drag the extracted `WaterBuddy.app` into your Mac's `Applications` folder (optional but recommended).
3. **Bypass macOS Security (First Launch Only)**: 
   Because WaterBuddy is an independently distributed app, macOS Gatekeeper will block it the first time you try to open it with a warning that it is from an "unidentified developer".
   - **Right-click** (or Control-click) `WaterBuddy.app` in Finder.
   - Click **Open** from the menu.
   - When the security warning pops up, click the **Open** button anyway.
   - *(Alternatively, if you double-clicked it and got blocked, go to System Settings -> Privacy & Security -> scroll down and click "Open Anyway".)*
4. **Hydrate!**: Look for the water drop icon (💧) in your Mac's menu bar at the top right of your screen. Click it to adjust your settings, view your dashboard, or wait for your new buddy to remind you to drink!

---

## Features

- **Menu Bar App**: Lives quietly in your Mac's menu bar without cluttering your dock.
- **Animated Desktop Pet**: A fully animated pixel-art buddy walks onto your screen to remind you to hydrate.
- **SQLite Dashboard**: Logs your daily intake into a local SQLite database, showing your progress, streaks, and a 7-day history chart right in the app.
- **Audio & Banner Notifications**: Follow-up audio and banner notifications if you ignore the floating reminder.
- **Customizable Intervals**: Change your daily goal, reminder interval, and snooze duration.
- **Launch at Login**: Once installed, you can add WaterBuddy to your Mac's Login Items (System Settings > General > Login Items) so it starts automatically when you turn on your Mac.

---

## For Developers

WaterBuddy is built entirely with **Swift, SwiftUI, and SPM**, without relying on Xcode projects (`.xcodeproj`).

### Requirements
- macOS 13 (Ventura) or later
- Swift 5.8+

### How to Build and Run
To compile the source code and generate a proper, double-clickable macOS application bundle (`.app`), run the provided build script from the terminal:

```bash
chmod +x build_app.sh
./build_app.sh
```

This will automatically:
1. Compile the app in **Release** mode.
2. Package the executable and sprite assets into a structured `WaterBuddy.app` bundle.
3. Apply an ad-hoc code signature.

You can then launch the built app using:
```bash
open WaterBuddy.app
```

### Assets
Character sprites are sourced from the "Pixel Dogs" and "GandalfHardcore 2D Character" packs. If you want to modify the character, replace the `.png` files in the `Sources/WaterBuddy/Resources` folder and rebuild the app.
