import SwiftUI

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []

    private let colors: [Color] = [
        Color(hex: "8B5CF6"), Color(hex: "F59E0B"), Color(hex: "10B981"),
        Color(hex: "EF4444"), Color(hex: "3B82F6"), Color(hex: "EC4899"),
        .white
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { p in
                    ConfettiPiece(particle: p)
                }
            }
            .onAppear {
                spawnParticles(in: geo.size)
            }
        }
    }

    private func spawnParticles(in size: CGSize) {
        for i in 0..<80 {
            let delay = Double(i) * 0.03
            let p = ConfettiParticle(
                id: i,
                x: CGFloat.random(in: 0...size.width),
                color: colors.randomElement() ?? .white,
                delay: delay,
                duration: Double.random(in: 2.5...4.0),
                size: CGFloat.random(in: 6...14),
                isCircle: Bool.random()
            )
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                particles.append(p)
            }
        }
    }
}

private struct ConfettiParticle: Identifiable {
    let id: Int
    let x: CGFloat
    let color: Color
    let delay: Double
    let duration: Double
    let size: CGFloat
    let isCircle: Bool
}

private struct ConfettiPiece: View {
    let particle: ConfettiParticle
    @State private var y: CGFloat = -20
    @State private var opacity: Double = 1
    @State private var rotation: Double = 0
    @State private var xOffset: CGFloat = 0

    var body: some View {
        Group {
            if particle.isCircle {
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
            } else {
                RoundedRectangle(cornerRadius: 2)
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size * 0.5)
            }
        }
        .position(x: particle.x + xOffset, y: y)
        .opacity(opacity)
        .rotationEffect(.degrees(rotation))
        .onAppear {
            withAnimation(.easeIn(duration: particle.duration)) {
                y = UIScreen.main.bounds.height + 40
                xOffset = CGFloat.random(in: -60...60)
                rotation = Double.random(in: -360...360)
            }
            withAnimation(.linear(duration: 0.5).delay(particle.duration * 0.75)) {
                opacity = 0
            }
        }
    }
}
