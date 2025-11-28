import SwiftUI
import WatchKit
import Combine

enum Direction { case up, down, left, right }

struct GridPos: Equatable {
    var col: Int
    var row: Int
}

struct ContentView: View {
    @State private var foodEaten: Int = 0
    @State private var speed: Int = 5

    @State private var currentDirection: Direction = .right
    @State private var isGameOver: Bool = false
    @State private var showGameOver: Bool = false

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

    @State private var snake: [GridPos] = [GridPos(col: 2, row: 2)]
    @State private var food: GridPos = GridPos(col: 5, row: 5)

    // Tick timer
    @State private var tick = Timer.publish(every: 1.0 / 5.0, on: .main, in: .common).autoconnect()

    // Game over countdown
    @State private var countdown: Int = 5
    @State private var countdownTimer: Timer?
    
    @State private var crownValue: Double = 5

    private func restartTick() {
        tick.upstream.connect().cancel()
        tick = Timer.publish(every: 1.0 / Double(speed), on: .main, in: .common).autoconnect()
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer().frame(height: 8)
                
                HStack {
                    Text("Food: \(foodEaten)  ")
                    Text(" Speed: \(speed)")
                }
                .font(.system(.caption2, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .center)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 4)

                Spacer().frame(height: 2)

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

                HStack(spacing: 0) {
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

                    ZStack {
                        Rectangle()
                            .fill(Color.black)
                            .frame(width: boardWidth, height: boardHeight)
                            .overlay(
                                Rectangle()
                                    .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                            )

                        Rectangle()
                            .fill(Color.white)
                            .frame(width: cellSize, height: cellSize)
                            .offset(offset(for: food))

                        ForEach(Array(snake.enumerated()), id: \.offset) { index, seg in
                            Rectangle()
                                .fill(index == 0 ? Color.orange : Color.orange.opacity(0.7))
                                .frame(width: cellSize, height: cellSize)
                                .offset(offset(for: seg))
                        }
                    }
                    .frame(width: boardWidth, height: boardHeight)
                    .onReceive(tick) { _ in stepSnake() }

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

                HStack { Text("Tiny Snake") }
                    .font(.system(.caption2, design: .monospaced))
                    .padding(.horizontal, 8)

                Spacer().frame(height: 2)
            }
            .padding(.vertical, 6)
            .background(Color.black.edgesIgnoringSafeArea(.all))
            .onAppear { spawnFood() }

            // Enlarged popup with food eaten shown
            if showGameOver {
                Color.black.opacity(0.6).edgesIgnoringSafeArea(.all)
                VStack(spacing: 16) {
                    Text("Game Over")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Text("Food eaten: \(foodEaten)")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.white)

                    Button("Restart (\(countdown))") {
                        performRestart()
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .buttonStyle(.plain)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 2)
                    )
                }
                .padding(24)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.gray.opacity(0.9)))
                .scaleEffect(1.25)
                .onAppear { startCountdown() }
            }
        }
        .focusable(true)
        .digitalCrownRotation($crownValue, from: 1, through: 10, by: 1, sensitivity: .medium, isHapticFeedbackEnabled: true)
        .onChange(of: crownValue) { oldValue, newValue in
            let newSpeed = max(1, min(10, Int(newValue)))
            if newSpeed != speed {
                speed = newSpeed
                restartTick()
            }
        }
    }

    private func setDirection(_ dir: Direction) {
        guard !isGameOver else { return }
        currentDirection = dir
        WKInterfaceDevice.current().play(.click)
    }

    private func stepSnake() {
        guard !isGameOver, let head = snake.first else { return }
        var next = head
        switch currentDirection {
        case .up:    next.row -= 1
        case .down:  next.row += 1
        case .left:  next.col -= 1
        case .right: next.col += 1
        }

        let hitsWall = next.col < 0 || next.col >= gridCols || next.row < 0 || next.row >= gridRows
        let hitsSelf = snake.contains(next)

        if hitsWall || hitsSelf {
            isGameOver = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { showGameOver = true }
            return
        }

        snake.insert(next, at: 0)
        if next == food {
            foodEaten += 1
            spawnFood()
        } else {
            _ = snake.popLast()
        }
    }

    private func startCountdown() {
        countdownTimer?.invalidate()
        countdown = 5
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdown > 1 {
                countdown -= 1
            } else {
                timer.invalidate()
                performRestart()
            }
        }
        RunLoop.main.add(countdownTimer!, forMode: .common)
    }

    private func performRestart() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        showGameOver = false
        restartGame()
    }

    private func restartGame() {
        foodEaten = 0
        speed = 5
        currentDirection = .right
        snake = [GridPos(col: 2, row: 2)]
        food = GridPos(col: 5, row: 5)
        isGameOver = false
        spawnFood()
        restartTick()
    }

    private func spawnFood() {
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
