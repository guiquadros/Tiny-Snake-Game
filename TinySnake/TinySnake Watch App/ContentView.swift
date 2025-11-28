// Swift
import SwiftUI
import WatchKit

enum Direction { case up, down, left, right }

struct ContentView: View {
    // HUD state (temporary placeholders)
    @State private var level: Int = 1
    @State private var foodEaten: Int = 0
    @State private var foodRequired: Int = 3
    @State private var speedLevel: Int = 5
    
    // Button actions (placeholder for engine)
    @State private var currentDirection: Direction = .right
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 20)
            
            // Top HUD: Level and Food
            HStack {
                Text("Level: \(level)")
                Spacer()
                Text("Food: \(foodEaten)/\(foodRequired)")
            }
            .font(.system(.caption2, design: .monospaced))
            .padding(.horizontal, 12)
            
            // Up button
            Button(action: { setDirection(.up) }) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 11, weight: .medium))
                    .frame(width: 120, height: 16)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.mini)
            
            // Center: Left button + wall + Right button
            HStack(spacing: 0) {
                
                // Left button
                Button(action: { setDirection(.left) }) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 13, weight: .medium))
                        .frame(width: 24, height: 140)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.mini)
                
                // Terminal-like game board with walls
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.black)
                        .frame(width: 120, height: 130)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                        )
                    
                    Text("\"Hello,\n tiny\n world!\"")
                        .font(.system(size: 14, weight: .regular, design: .monospaced))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 6)
                }
                
                // Right
                Button(action: { setDirection(.right) }) {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .medium))
                        .frame(width: 24, height: 140)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.mini)
            }
            .padding(.horizontal, 6)
            
            // Down button
            Button(action: { setDirection(.down) }) {
                Image(systemName: "arrow.down")
                    .font(.system(size: 11, weight: .medium))
                    .frame(width: 120, height: 16)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.mini)
            
            // Bottom HUD: Speed
            HStack {
                Text("Speed: \(speedLevel)")
            }
            .font(.system(.caption2, design: .monospaced))
            .padding(.horizontal, 8)
        }
        .padding(.vertical, 6)
        .background(Color.black.edgesIgnoringSafeArea(.all)) // terminal style
    }
    
    private func setDirection(_ dir: Direction) {
        currentDirection = dir
        WKInterfaceDevice.current().play(.click)
    }
}

#Preview {
    ContentView()
}
