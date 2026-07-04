import SwiftUI
import AppKit

/// Helper to load multiple sprite sheets (layers) and extract individual frames identically.
final class LayeredSpriteSheet: ObservableObject {
    let cgImages: [CGImage]
    let frameWidth: CGFloat
    let frameHeight: CGFloat
    let columns: Int
    
    init(imageNames: [String], frameWidth: CGFloat, frameHeight: CGFloat) {
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        
        var loaded: [CGImage] = []
        var cols = 1
        
        for name in imageNames {
            let url = Bundle.main.url(forResource: name, withExtension: "png") ?? 
                      Bundle.module.url(forResource: name, withExtension: "png")
            
            if let url = url,
               let nsImage = NSImage(contentsOf: url),
               let cg = nsImage.cgImage(forProposedRect: nil, context: nil, hints: nil) {
                loaded.append(cg)
                cols = Int(cg.width) / Int(frameWidth)
            } else {
                print("[LayeredSpriteSheet] Failed to load layer: \(name).png")
            }
        }
        
        self.cgImages = loaded
        self.columns = cols
    }
    
    func getFrames(absoluteIndex: Int) -> [CGImage] {
        guard columns > 0 else { return [] }
        let row = absoluteIndex / columns
        let col = absoluteIndex % columns
        
        let rect = CGRect(
            x: CGFloat(col) * frameWidth,
            y: CGFloat(row) * frameHeight,
            width: frameWidth,
            height: frameHeight
        )
        
        return cgImages.compactMap { $0.cropping(to: rect) }
    }
}

enum CharacterAnimationState {
    case idle
    case walk
}

struct CompositedCharacterView: View {
    @StateObject private var sheet: LayeredSpriteSheet
    let fps: Double
    
    @Binding var state: CharacterAnimationState
    @State private var currentFrameOffset: Int = 0
    
    init(layerNames: [String], state: Binding<CharacterAnimationState>, fps: Double = 8.0) {
        self._sheet = StateObject(wrappedValue: LayeredSpriteSheet(imageNames: layerNames, frameWidth: 80, frameHeight: 64))
        self._state = state
        self.fps = fps
    }
    
    var body: some View {
        let (startFrame, _) = animationParams(for: state)
        
        ZStack {
            let frames = sheet.getFrames(absoluteIndex: startFrame + currentFrameOffset)
            if frames.isEmpty {
                Color.clear
            } else {
                ForEach(Array(frames.enumerated()), id: \.offset) { _, cgImage in
                    Image(cgImage, scale: 1.0, label: Text("Layer"))
                        .resizable()
                        .interpolation(.none)
                        .aspectRatio(contentMode: .fit)
                }
            }
        }
        .onReceive(Timer.publish(every: 1.0 / fps, on: .main, in: .common).autoconnect()) { _ in
            let (_, count) = animationParams(for: state)
            currentFrameOffset = (currentFrameOffset + 1) % count
        }
        .onChange(of: state) { _ in
            currentFrameOffset = 0 // reset animation when state changes
        }
    }
    
    private func animationParams(for state: CharacterAnimationState) -> (startFrame: Int, count: Int) {
        switch state {
        case .idle:
            return (startFrame: 0, count: 5) // Row 0
        case .walk:
            return (startFrame: 10, count: 8) // Row 1 (10 cols per row -> index 10)
        }
    }
}
