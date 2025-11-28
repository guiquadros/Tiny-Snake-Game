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

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 20)

            // Top HUD
            HStack {
                Text("Level: \(level)")
                Spacer()
                Text("Food: \(foodEaten)/\(foodRequired)")
            }
            .font(.system(.caption2, design: .monospaced))
            .padding(.horizontal, 12)

            // Up belt (fixed-size background, not borderedProminent)
            Button(action: { setDirection(.up) }) {
                ZStack {
                    RoundedRectangle(cornerRadius: beltThickness / 2)
                        .fill(Color.gray.opacity(0.25))
                        .frame(width: boardWidth + 80, height: beltThickness + 10)
                    Image(systemName: "arrow.up")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())

            // Center row: Left belt + board + Right belt
            HStack(spacing: 0) {
                // Left belt (stretched to touch top and bottom)
                Button(action: { setDirection(.left) }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: sideWidth / 2)
                            .fill(Color.gray.opacity(0.25))
                            .frame(width: sideWidth, height: sideButtonHeight - 30)
                        Image(systemName: "arrow.left")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())

                // Board
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.black)
                        .frame(width: boardWidth + 40, height: boardHeight)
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

                // Right belt (stretched to touch top and bottom)
                Button(action: { setDirection(.right) }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: sideWidth / 2)
                            .fill(Color.gray.opacity(0.25))
                            .frame(width: sideWidth, height: sideButtonHeight - 30)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
            }
            .padding(.horizontal, 6)

            // Down belt
            Button(action: { setDirection(.down) }) {
                ZStack {
                    RoundedRectangle(cornerRadius: beltThickness / 2)
                        .fill(Color.gray.opacity(0.25))
                        .frame(width: boardWidth + 80, height: beltThickness + 10)
                    Image(systemName: "arrow.down")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())

            // Bottom HUD
            HStack {
                Text("Speed: \(speedLevel)")
            }
            .font(.system(.caption2, design: .monospaced))
            .padding(.horizontal, 8)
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
