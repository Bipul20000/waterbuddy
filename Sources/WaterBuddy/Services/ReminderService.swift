import Foundation
import Combine

/// The reminder engine for WaterBuddy.
///
/// Manages a repeating timer that transitions through three states:
///   .idle  →  .reminderDue  →  (user action)  →  .idle / .snoozed
@MainActor
final class ReminderService: ObservableObject {

    // MARK: - State

    enum ReminderState: String {
        case idle
        case reminderDue
        case snoozed

        /// Short label for the menu dropdown.
        var displayLabel: String {
            switch self {
            case .idle:         return "idle"
            case .reminderDue:  return "💧 Time to drink!"
            case .snoozed:      return "😴 Snoozed…"
            }
        }

        /// SF Symbol name for the menu bar icon.
        var iconName: String {
            switch self {
            case .idle:         return "drop"
            case .reminderDue:  return "drop.fill"
            case .snoozed:      return "zzz"
            }
        }
    }

    @Published var state: ReminderState = .idle

    // Interval fetchers (injected by AppState)
    var getReminderInterval: (() -> Double)?
    var getSnoozeInterval: (() -> Double)?

    // MARK: - Private

    private var reminderTimer: Timer?
    private var snoozeTimer: Timer?
    private var hasStarted = false

    // MARK: - Public API

    /// Begin the countdown. Call once at app launch. Guarded against duplicate calls.
    func startTimer() {
        guard !hasStarted else { return }
        hasStarted = true
        scheduleReminderTimer()
    }

    /// The user drank water. Reset state and restart the full countdown.
    func markDrank() {
        invalidateAll()
        state = .idle
        scheduleReminderTimer()
    }

    /// Postpone the reminder by `snoozeIntervalMinutes`.
    func snooze() {
        invalidateAll()
        state = .snoozed
        scheduleSnoozeTimer()
    }

    /// Cleanly invalidate all timers.
    func stopTimer() {
        invalidateAll()
        state = .idle
        hasStarted = false
    }

    // MARK: - Private helpers

    private func scheduleReminderTimer() {
        reminderTimer?.invalidate()
        let intervalMinutes = getReminderInterval?() ?? 45.0
        let intervalSeconds = intervalMinutes * 60
        // Create a Timer and explicitly add it to RunLoop.main in .common mode
        // so it fires reliably even during menu tracking and other modal sessions.
        let timer = Timer(timeInterval: intervalSeconds, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.state = .reminderDue
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        reminderTimer = timer
    }

    private func scheduleSnoozeTimer() {
        snoozeTimer?.invalidate()
        let intervalMinutes = getSnoozeInterval?() ?? 10.0
        let intervalSeconds = intervalMinutes * 60
        let timer = Timer(timeInterval: intervalSeconds, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.state = .reminderDue
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        snoozeTimer = timer
    }

    private func invalidateAll() {
        reminderTimer?.invalidate()
        reminderTimer = nil
        snoozeTimer?.invalidate()
        snoozeTimer = nil
    }
}
