import SwiftUI
import AppKit

enum FloatingPhase {
    case hidden
    case entering
    case resting
    case exiting
}

final class FloatingWindowState: ObservableObject {
    @Published var phase: FloatingPhase = .hidden
}

// MARK: - Floating Window Controller

final class FloatingReminderController: NSObject {
    private var window: NSWindow?
    private let windowState = FloatingWindowState()

    var onDrink: (() -> Void)?
    var onSnooze: (() -> Void)?

    func show() {
        if window == nil { createWindow() }
        guard let window else { return }
        
        positionWindow(window)
        window.alphaValue = 1
        window.makeKeyAndOrderFront(nil)
        
        windowState.phase = .entering
    }

    func hide() {
        if windowState.phase == .resting || windowState.phase == .entering {
            windowState.phase = .exiting
        }
    }

    private func createWindow() {
        let contentView = FloatingReminderView(
            windowState: windowState,
            onDrink:  { [weak self] in self?.onDrink?() },
            onSnooze: { [weak self] in self?.onSnooze?() },
            onExitComplete: { [weak self] in
                self?.window?.orderOut(nil)
                self?.windowState.phase = .hidden
            }
        )

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 260),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = false
        win.level = .floating
        win.ignoresMouseEvents = false
        win.isMovableByWindowBackground = true
        win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        win.contentView = NSHostingView(rootView: contentView)

        self.window = win
    }

    private func positionWindow(_ window: NSWindow) {
        guard let screen = NSScreen.main else { return }
        let screenFrame = screen.visibleFrame
        let margin: CGFloat = 20
        let x = screenFrame.maxX - window.frame.width - margin
        let y = screenFrame.minY + margin
        window.setFrameOrigin(NSPoint(x: x, y: y))
    }
}

// MARK: - SwiftUI Content View

struct FloatingReminderView: View {
    @ObservedObject var windowState: FloatingWindowState
    let onDrink: () -> Void
    let onSnooze: () -> Void
    let onExitComplete: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var animState: CharacterAnimationState = .idle
    @State private var characterOffset: CGFloat = 300
    @State private var showUI: Bool = false
    @State private var facingLeft: Bool = true

    var body: some View {
        VStack(spacing: 4) {
            CompositedCharacterView(
                layerNames: [
                    "male_skin1",
                    "male_hair1",
                    "male_pants_blue",
                    "male_shirt_blue",
                    "male_shoes"
                ],
                state: $animState,
                fps: 8.0
            )
            .frame(width: 160, height: 128)
            .rotation3DEffect(.degrees(facingLeft ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            
            // UI Panel
            VStack(spacing: 8) {
                Text("Hey Bipul! Time to drink water 💧")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.primary)

                HStack(spacing: 12) {
                    Button("Drink") { onDrink() }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.regular)

                    Button("Snooze") { onSnooze() }
                        .buttonStyle(.bordered)
                        .controlSize(.regular)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colorScheme == .dark ? Color(nsColor: .windowBackgroundColor) : Color.white)
                    .shadow(color: .black.opacity(0.2), radius: 12, y: 4)
            )
            .opacity(showUI ? 1 : 0)
            .animation(.easeInOut(duration: 0.3), value: showUI)
        }
        .offset(x: characterOffset)
        .frame(width: 400, alignment: .trailing)
        .onAppear {
            handlePhaseChange(windowState.phase)
        }
        .onChange(of: windowState.phase) { newPhase in
            handlePhaseChange(newPhase)
        }
    }
    
    private func handlePhaseChange(_ phase: FloatingPhase) {
        switch phase {
        case .hidden:
            characterOffset = 300
            showUI = false
            animState = .idle
        case .entering:
            characterOffset = 300
            showUI = false
            animState = .walk
            facingLeft = true
            
            withAnimation(.linear(duration: 0.8)) {
                characterOffset = 0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                if windowState.phase == .entering || windowState.phase == .resting {
                    windowState.phase = .resting
                    animState = .idle
                    facingLeft = true
                    showUI = true
                }
            }
        case .resting:
            break
        case .exiting:
            showUI = false
            animState = .walk
            facingLeft = false
            
            withAnimation(.linear(duration: 0.8)) {
                characterOffset = 300
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                if windowState.phase == .exiting {
                    onExitComplete()
                }
            }
        }
    }
}
