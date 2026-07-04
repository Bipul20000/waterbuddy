# 💧 WaterBuddy

WaterBuddy is a cute, animated virtual pet that lives in your Mac's menu bar and walks onto your screen to remind you to drink water! 

We all forget to hydrate when we're busy working. WaterBuddy makes it fun by tracking your daily progress and keeping you company throughout the day.

## 🚀 How to Get Started

It's super easy to install! Just follow these steps:

1. **Download the app**: Go to the [Releases](../../releases) page and download the `WaterBuddy-Release.zip` file.
2. **Unzip it**: Double-click the downloaded zip file to extract `WaterBuddy.app`.
3. **Move it**: Drag `WaterBuddy.app` into your Mac's `Applications` folder.
4. **First time opening**: Because WaterBuddy is made by an indie developer, macOS Gatekeeper will block it if you just double-click it. 
   * Instead, **Right-click** (or Control-click) on `WaterBuddy.app` and select **Open**.
   * A warning will pop up. Just click the **Open** button anyway!
5. **Look up!**: You will now see a tiny water drop icon (💧) in your menu bar at the top right of your screen. Click it to set your daily goals and wait for your buddy to appear!

---

## ✨ Fun Features

* **Your Own Desktop Pet**: A fully animated character strolls across your screen when it's time to take a sip.
* **Track Your Streaks**: The built-in dashboard tracks exactly how many glasses of water you drink and shows a beautiful 7-day history chart.
* **Gentle Reminders**: If you happen to miss the floating pet, WaterBuddy will play a soft sound and show a standard macOS notification so you don't forget.
* **Customize Everything**: You decide your daily goal, how often you want to be reminded, and how long to snooze!
* **Quiet & Lightweight**: It stays completely out of your way in the menu bar and doesn't clutter your dock.

---

## 🛠️ For Developers (Want to build it yourself?)

WaterBuddy is built with 100% Swift and SwiftUI. It uses the Swift Package Manager (SPM) and requires no clunky Xcode project files!

**Requirements:** macOS 13+ and Swift 5.8+

If you want to compile the code yourself or change the character's sprites, just clone the repo and run the build script:

```bash
chmod +x build_app.sh
./build_app.sh
```

This will automatically compile a fresh `WaterBuddy.app` bundle in the folder for you!
