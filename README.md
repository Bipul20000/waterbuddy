# WaterBuddy

WaterBuddy is a lightweight, always-on-top virtual pet for macOS designed to live in your menu bar and seamlessly remind you to stay hydrated. Built entirely with Swift, SwiftUI, and the Swift Package Manager, WaterBuddy combines a native macOS experience with a charming pixel-art aesthetic.

## Installation and Setup

1. **Download and Extract**: Download `WaterBuddy-Release.zip` from the Releases page and double-click to unzip the archive.
2. **Move to Applications**: Drag the extracted `WaterBuddy.app` into your Mac's `Applications` folder for optimal system integration.
3. **Bypass macOS Security (First Launch Only)**: 
   Because WaterBuddy is an independently distributed application, macOS Gatekeeper will block it the first time you attempt to open it, warning that it is from an "unidentified developer".
   * Right-click (or Control-click) `WaterBuddy.app` in Finder.
   * Click **Open** from the context menu.
   * When the security warning appears, click the **Open** button to proceed.
   * *(Alternatively, if you double-clicked the app and received a block notification, navigate to System Settings > Privacy & Security, scroll down, and click "Open Anyway".)*
4. **Hydrate!**: Look for the water drop icon in your Mac's menu bar at the top right of your screen. Click it to adjust your settings, view your dashboard, or wait for your new companion to remind you to drink.

## Key Features

* **Menu Bar Integration**: Operates quietly in your Mac's menu bar without cluttering your dock or interrupting your workflow.
* **Animated Desktop Pet**: A fully animated pixel-art character walks onto your screen to deliver hydration reminders.
* **SQLite Dashboard**: Automatically logs your daily water intake into a local SQLite database, displaying your progress, current streaks, and a 7-day history chart directly within the application.
* **Audio and Banner Notifications**: Provides follow-up audio and system banner notifications if you happen to miss the floating reminder.
* **Customizable Intervals**: Allows you to easily configure your daily goal, reminder interval, and snooze duration.
* **Launch at Login**: Once installed, you can add WaterBuddy to your Mac's Login Items (System Settings > General > Login Items) so it starts automatically upon system boot.

## For Developers

WaterBuddy is engineered entirely with Swift, SwiftUI, and SPM, and does not rely on legacy Xcode project files (`.xcodeproj`).

### System Requirements
* macOS 13 (Ventura) or later
* Swift 5.8 or later

### Build Instructions
To compile the source code and generate a proper, double-clickable macOS application bundle (`.app`), execute the provided build script from your terminal:

```bash
chmod +x build_app.sh
./build_app.sh
```

This automated script will perform the following actions:
1. Compile the application in Release mode.
2. Package the executable and sprite assets into a standard `WaterBuddy.app` bundle structure.
3. Apply an ad-hoc code signature to the bundle.

You can then launch the compiled application using the macOS open command:
```bash
open WaterBuddy.app
```

### Assets and Customization
Character sprites are sourced from the "Pixel Dogs" and "GandalfHardcore 2D Character" asset packs. If you wish to modify the character, replace the `.png` files located in the `Sources/WaterBuddy/Resources` directory and rebuild the application.
