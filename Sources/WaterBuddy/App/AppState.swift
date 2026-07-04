import SwiftUI
import Combine

/// Central state object for WaterBuddy.
/// This is the single source of truth that views observe.
@MainActor
final class AppState: ObservableObject {

    // MARK: - Settings (Persisted via @AppStorage)
    
    @AppStorage("reminderIntervalMinutes") var reminderIntervalMinutes: Double = 45.0
    @AppStorage("snoozeIntervalMinutes") var snoozeIntervalMinutes: Double = 10.0
    @AppStorage("dailyGoalGlasses") var dailyGoalGlasses: Int = 8

    // MARK: - Services

    /// The reminder engine.
    let reminderService = ReminderService()

    /// The floating reminder window that pops up when a reminder is due.
    let floatingReminder = FloatingReminderController()
    
    /// The settings window controller.
    let settingsWindow = SettingsWindowController()

    /// The dashboard window controller.
    let dashboardWindow = DashboardWindowController()

    // MARK: - Data State
    
    @Published var todayCount: Int = 0
    @Published var currentStreak: Int = 0
    @Published var last7DaysHistory: [Date: Int] = [:]

    // MARK: - Private

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init() {
        // Forward ReminderService's objectWillChange through AppState
        // so views observing `appState` redraw on state changes.
        reminderService.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)

        // Wire reminder service intervals to read from AppState
        reminderService.getReminderInterval = { [weak self] in
            self?.reminderIntervalMinutes ?? 45.0
        }
        reminderService.getSnoozeInterval = { [weak self] in
            self?.snoozeIntervalMinutes ?? 10.0
        }

        // Wire floating window callbacks
        floatingReminder.onDrink = { [weak self] in
            self?.logDrink()
        }
        floatingReminder.onSnooze = { [weak self] in
            self?.reminderService.snooze()
        }

        // Request notification permissions
        NotificationService.shared.requestPermission()

        // Observe state changes to show/hide the floating window and schedule notifications.
        reminderService.$state
            .receive(on: RunLoop.main)
            .sink { [weak self] newState in
                switch newState {
                case .reminderDue:
                    self?.floatingReminder.show()
                    NotificationService.shared.scheduleFollowUpNotification()
                case .idle, .snoozed:
                    self?.floatingReminder.hide()
                    NotificationService.shared.cancelPendingNotifications()
                }
            }
            .store(in: &cancellables)

        // Load data on init
        refreshData()

        // Start the reminder engine.
        reminderService.startTimer()
    }
    
    // MARK: - Actions
    
    func logDrink() {
        let entry = WaterLogEntry(id: UUID(), timestamp: Date())
        let success = Database.shared.insertLog(entry)
        if success {
            refreshData()
        }
        // Tell the reminder service that water was drunk (resets timer)
        reminderService.markDrank()
    }
    
    func refreshData() {
        let logs = Database.shared.fetchLogs(for: Date())
        todayCount = logs.count
        currentStreak = Database.shared.currentStreak()
        last7DaysHistory = Database.shared.logsForLastNDays(7)
    }
}
