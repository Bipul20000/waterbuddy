import Foundation

// MARK: - Date helpers (to be expanded)

extension Date {
    /// Returns true when the receiver falls on the same calendar day as `other`.
    func isSameDay(as other: Date, calendar: Calendar = .current) -> Bool {
        calendar.isDate(self, inSameDayAs: other)
    }
}
