import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Form {
            Section(header: Text("Reminders").font(.headline)) {
                // Reminder interval
                VStack(alignment: .leading) {
                    Text("Reminder every: \(Int(appState.reminderIntervalMinutes)) minutes")
                    Slider(value: $appState.reminderIntervalMinutes, in: 15...120, step: 5)
                }
                .padding(.bottom, 8)
                
                // Snooze interval
                VStack(alignment: .leading) {
                    Text("Snooze for: \(Int(appState.snoozeIntervalMinutes)) minutes")
                    Slider(value: $appState.snoozeIntervalMinutes, in: 5...30, step: 5)
                }
            }
            
            Divider().padding(.vertical, 8)
            
            Section(header: Text("Goals").font(.headline)) {
                // Daily goal
                Stepper("Daily goal: \(appState.dailyGoalGlasses) glasses", value: $appState.dailyGoalGlasses, in: 4...15)
            }
            
            Spacer()
            
            Button("Reset to Defaults") {
                appState.reminderIntervalMinutes = 45.0
                appState.snoozeIntervalMinutes = 10.0
                appState.dailyGoalGlasses = 8
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(20)
        .frame(width: 320, height: 280)
    }
}
