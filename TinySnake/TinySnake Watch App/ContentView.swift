// Swift
import SwiftUI
import WatchKit

enum Direction { case up, down, left, right }

struct ContentView: View {
    // HUD state
    @State private var level: Int = 1
    @State private var foodEaten: Int = 0
    @State private var foodRequired: Int = 3
    @State private var speedLevel: Int = 5

    @State private var currentDirection: Direction = .right

    // Layout
    private let boardWidth: CGFloat = 120
    private let boardHeight: CGFloat = 130
    private let beltThickness: CGFloat = 16
    private let sideWidth: CGFloat = 24
    private var sideButtonHeight: CGFloat { boardHeight + beltThickness * 2 }

    // Shared button sizes
    private var upDownButtonWidth: CGFloat { boardWidth + 82 }
    private var upDownButtonHeight: CGFloat { beltThickness + 8 }
    private var leftRightButtonWidth: CGFloat { sideWidth + 2 }
    private var leftRightButtonHeight: CGFloat { sideButtonHeight - 45 }

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 8)

            // Top HUD
            HStack {
                Text(" L: \(level)  ")
                Text("F: \(foodEaten)/\(foodRequired)  ")
                Text("S: \(speedLevel)")
            }
            .font(.system(.caption2, design: .monospaced))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)

            Spacer().frame(height: 2)
            
            // Up belt (square edges)
            Button(action: { setDirection(.up) }) {
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.25))
                        .frame(width: upDownButtonWidth, height: upDownButtonHeight)
                    Image(systemName: "arrow.up")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())

            // Center row: Left belt + board + Right belt
            HStack(spacing: 0) {
                // Left belt (square edges, stretched)
                Button(action: { setDirection(.left) }) {
                    ZStack {
                        Rectangle()
                            .fill(Color.gray.opacity(0.25))
                            .frame(width: leftRightButtonWidth, height: leftRightButtonHeight)
                        Image(systemName: "arrow.left")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())

                // Board (square edges)
                ZStack {
                    Rectangle()
                        .fill(Color.black)
                        .frame(width: boardWidth + 30, height: boardHeight - 15)
                        .overlay(
                            Rectangle()
                                .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                        )

                    Text("Hello, tiny world!")
                        .font(.system(size: 14, weight: .regular, design: .monospaced))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }

                // Right belt (square edges, stretched)
                Button(action: { setDirection(.right) }) {
                    ZStack {
                        Rectangle()
                            .fill(Color.gray.opacity(0.25))
                            .frame(width: leftRightButtonWidth, height: leftRightButtonHeight)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
            }
            .padding(.horizontal, 6)

            // Down belt (square edges)
            Button(action: { setDirection(.down) }) {
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.25))
                        .frame(width: upDownButtonWidth, height: upDownButtonHeight)
                    Image(systemName: "arrow.down")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())

            Spacer().frame(height: 2)
            
            // Bottom HUD
            HStack {
                Text("Tiny Snake")
            }
            .font(.system(.caption2, design: .monospaced))
            .padding(.horizontal, 8)
            
            Spacer().frame(height: 2)
        }
        .padding(.vertical, 6)
        .background(Color.black.edgesIgnoringSafeArea(.all))
    }

    private func setDirection(_ dir: Direction) {
        currentDirection = dir
        WKInterfaceDevice.current().play(.click)
    }
}

#Preview {
    ContentView()
}
