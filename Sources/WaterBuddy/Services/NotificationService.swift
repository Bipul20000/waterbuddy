import Foundation
import AppKit

final class NotificationService {
    static let shared = NotificationService()
    
    // 5 minutes delay for the follow-up system notification
    private let followUpDelaySeconds: TimeInterval = 300
    
    private var pendingTask: DispatchWorkItem?
    
    private init() {}
    
    func requestPermission() {
        // No permission needed for our custom fallback!
        NSLog("[NotificationService] Using bulletproof AppleScript notifications.")
    }
    
    func scheduleFollowUpNotification() {
        // Cancel any existing task first
        cancelPendingNotifications()
        
        let task = DispatchWorkItem { [weak self] in
            self?.showBulletproofNotification()
        }
        self.pendingTask = task
        
        DispatchQueue.main.asyncAfter(deadline: .now() + followUpDelaySeconds, execute: task)
        NSLog("[NotificationService] Follow-up notification scheduled in \(followUpDelaySeconds)s")
    }
    
    func cancelPendingNotifications() {
        pendingTask?.cancel()
        pendingTask = nil
        NSLog("[NotificationService] Pending notifications canceled.")
    }
    
    private func showBulletproofNotification() {
        let title = "💧 WaterBuddy"
        let body = "Still thirsty? Don't forget to drink water!"
        
        // This is a foolproof way to trigger a macOS system banner without needing Apple Developer certificates
        let scriptSource = "display notification \"\(body)\" with title \"\(title)\" sound name \"Glass\""
        var error: NSDictionary?
        if let script = NSAppleScript(source: scriptSource) {
            script.executeAndReturnError(&error)
            if let error = error {
                NSLog("[NotificationService] AppleScript notification failed: \(error)")
            } else {
                NSLog("[NotificationService] AppleScript notification shown!")
            }
        }
    }
}
