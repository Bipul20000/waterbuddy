import SwiftUI
import AppKit

@main
struct WaterBuddyApp: App {
    @StateObject private var appState = AppState()

    init() {
        // Hide the dock icon — equivalent to LSUIElement = true in Info.plist.
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        // The icon changes based on state:
        //   idle → "drop" (outline)
        //   due  → "drop.fill" (solid — attention!)
        //   snoozed → "zzz"
        MenuBarExtra("WaterBuddy",
                     systemImage: appState.reminderService.state.iconName) {
            MenuBarContentView()
                .environmentObject(appState)
        }
        .menuBarExtraStyle(.menu)
    }
}
