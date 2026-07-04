import SwiftUI

/// The dropdown content shown when the user clicks the menu bar icon.
struct MenuBarContentView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        // Current state display
        Text("State: \(appState.reminderService.state.rawValue)")
        
        Text("Today: \(appState.todayCount) / \(appState.dailyGoalGlasses) glasses")
            .font(.caption)
            .foregroundColor(.secondary)

        Divider()

        Button("Dashboard...") {
            appState.dashboardWindow.show(appState: appState)
        }
        .keyboardShortcut("d")

        // Action buttons that exercise the state machine
        Button("💧 I Drank Water") {
            appState.logDrink()
        }

        Button("😴 Snooze") {
            appState.reminderService.snooze()
        }

        Divider()

        Button("Settings...") {
            appState.settingsWindow.show(appState: appState)
        }
        .keyboardShortcut(",")

        Button("Quit WaterBuddy") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
