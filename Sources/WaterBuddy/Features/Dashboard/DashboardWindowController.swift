import SwiftUI
import AppKit

final class DashboardWindowController: NSObject {
    private var window: NSWindow?

    func show(appState: AppState) {
        if window == nil {
            let contentView = DashboardView()
                .environmentObject(appState)

            let win = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 320, height: 420),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            win.title = "WaterBuddy Dashboard"
            win.center()
            win.isReleasedWhenClosed = false
            win.contentView = NSHostingView(rootView: contentView)
            self.window = win
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
