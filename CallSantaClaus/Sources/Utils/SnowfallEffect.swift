import SwiftUI

private struct Snowflake: Identifiable {
    let id: Int
    var x: CGFloat
    var y: CGFloat
    let radius: CGFloat
    let speed: CGFloat
    let alpha: Double
    var angle: CGFloat
}

struct SnowfallEffect: View {
    var flakeCount: Int = 45
    @State private var flakes: [Snowflake] = []

    init(flakeCount: Int = 45) {
        self.flakeCount = flakeCount
        let initial = (0..<flakeCount).map { i in
            Snowflake(
                id: i,
                x: CGFloat.random(in: 0...1),
                y: CGFloat.random(in: 0...1),
                radius: CGFloat.random(in: 2...6),
                speed: CGFloat.random(in: 0.0015...0.0045),
                alpha: Double.random(in: 0.3...0.8),
                angle: CGFloat.random(in: 0...6.28)
            )
        }
        _flakes = State(initialValue: initial)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            Canvas { context, size in
                for flake in flakes {
                    let center = CGPoint(x: flake.x * size.width, y: flake.y * size.height)
                    let rect = CGRect(
                        x: center.x - flake.radius,
                        y: center.y - flake.radius,
                        width: flake.radius * 2,
                        height: flake.radius * 2
                    )
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(Color.white.opacity(flake.alpha))
                    )
                }
            }
            .onChange(of: timeline.date) { _ in
                stepFlakes()
            }
        }
        .allowsHitTesting(false)
    }

    private func stepFlakes() {
        for index in flakes.indices {
            flakes[index].y += flakes[index].speed
            flakes[index].angle += 0.02
            flakes[index].x += sin(flakes[index].angle) * 0.001

            if flakes[index].y > 1.0 {
                flakes[index].y = -0.05
                flakes[index].x = CGFloat.random(in: 0...1)
            }
            if flakes[index].x < 0 { flakes[index].x = 1.0 }
            if flakes[index].x > 1.0 { flakes[index].x = 0.0 }
        }
    }
}
