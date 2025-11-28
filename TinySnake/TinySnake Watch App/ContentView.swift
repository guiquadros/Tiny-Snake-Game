// Swift
import SwiftUI
import WatchKit
import Combine

enum Direction { case up, down, left, right }

struct GridPos: Equatable {
    var col: Int
    var row: Int
}

struct ContentView: View {
    // HUD state
    @State private var level: Int = 1
    @State private var foodEaten: Int = 0
    @State private var foodRequired: Int = 3
    @State private var speed: Int = 5

    @State private var currentDirection: Direction = .right

    // Layout (base sizes)
    private let baseBoardWidth: CGFloat = 115
    private let baseBoardHeight: CGFloat = 120
    private let beltThickness: CGFloat = 16
    private let sideWidth: CGFloat = 24

    // Real board sizes
    private var boardWidth: CGFloat { baseBoardWidth + 30 }
    private var boardHeight: CGFloat { baseBoardHeight - 15 }

    private var sideButtonHeight: CGFloat { baseBoardHeight + beltThickness * 2 }

    // Shared button sizes
    private var upDownButtonWidth: CGFloat { boardWidth + 52 }
    private var upDownButtonHeight: CGFloat { beltThickness + 8 }
    private var leftRightButtonWidth: CGFloat { sideWidth + 2 }
    private var leftRightButtonHeight: CGFloat { sideButtonHeight - 45 }

    // Grid and snake state
    private let cellSize: CGFloat = 8
    private var gridCols: Int { Int(boardWidth / cellSize) }
    private var gridRows: Int { Int(boardHeight / cellSize) }

    @State private var snake: [GridPos] = [GridPos(col: 2, row: 2)] // head at index 0
    @State private var food: GridPos = GridPos(col: 5, row: 5)

    // Timer for movement
    private let tick = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 8)

            // Top HUD
            HStack {
                Text(" L: \(level)  ")
                Text("F: \(foodEaten)/\(foodRequired)  ")
                Text("S: \(speed)")
            }
            .font(.system(.caption2, design: .monospaced))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)

            Spacer().frame(height: 2)

            // Up belt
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
                // Left belt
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

                // Board
                ZStack {
                    Rectangle()
                        .fill(Color.black)
                        .frame(width: boardWidth, height: boardHeight)
                        .overlay(
                            Rectangle()
                                .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                        )

                    // Food
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: cellSize, height: cellSize)
                        .offset(offset(for: food))

                    // Snake segments (head first)
                    ForEach(Array(snake.enumerated()), id: \.offset) { index, seg in
                        Rectangle()
                            .fill(index == 0 ? Color.orange : Color.orange.opacity(0.7))
                            .frame(width: cellSize, height: cellSize)
                            .offset(offset(for: seg))
                    }
                }
                .frame(width: boardWidth, height: boardHeight)
                .onReceive(tick) { _ in
                    stepSnake()
                }

                // Right belt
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

            // Down belt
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

            Spacer().frame(height: 20)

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
        .onAppear {
            spawnFood()
        }
    }

    private func setDirection(_ dir: Direction) {
        currentDirection = dir
        WKInterfaceDevice.current().play(.click)
    }

    // Movement + food logic
    private func stepSnake() {
        guard let head = snake.first else { return }
        var newHead = head
        switch currentDirection {
        case .up:    newHead.row = max(0, head.row - 1)
        case .down:  newHead.row = min(gridRows - 1, head.row + 1)
        case .left:  newHead.col = max(0, head.col - 1)
        case .right: newHead.col = min(gridCols - 1, head.col + 1)
        }

        // Insert new head
        snake.insert(newHead, at: 0)

        if newHead == food {
            foodEaten += 1
            spawnFood()
            // grow: keep tail (do nothing)
        } else {
            // move: drop last segment
            _ = snake.popLast()
        }
    }

    private func spawnFood() {
        // Simple random spawn; ensure it doesn't land on the snake
        var pos: GridPos
        repeat {
            pos = GridPos(col: Int.random(in: 0..<gridCols),
                          row: Int.random(in: 0..<gridRows))
        } while snake.contains(pos)
        food = pos
    }

    private func offset(for pos: GridPos) -> CGSize {
        let x = (CGFloat(pos.col) * cellSize) - (boardWidth / 2) + (cellSize / 2)
        let y = (CGFloat(pos.row) * cellSize) - (boardHeight / 2) + (cellSize / 2)
        return CGSize(width: x, height: y)
    }
}

#Preview {
    ContentView()
}
