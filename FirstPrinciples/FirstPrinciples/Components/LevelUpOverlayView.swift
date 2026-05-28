import SwiftUI

struct LevelUpOverlayView: View {
    let level: Int
    let onDismiss: () -> Void

    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0

    private var levelInfo: Level { Level.all[min(level - 1, Level.all.count - 1)] }

    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
                .onTapGesture { dismiss() }

            VStack(spacing: 24) {
                ConfettiView()
                    .frame(width: 300, height: 300)
                    .allowsHitTesting(false)

                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(colors: [Color(hex: "F59E0B"), Color(hex: "EF4444")],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 100, height: 100)
                        .shadow(color: Color(hex: "F59E0B").opacity(0.5), radius: 20)
                    Text("\(level)")
                        .font(.system(size: 44, weight: .black))
                        .foregroundColor(.white)
                }

                VStack(spacing: 8) {
                    Text("LEVEL UP!")
                        .font(.system(size: 36, weight: .black))
                        .foregroundColor(Color(hex: "F59E0B"))
                        .tracking(4)

                    Text("You are now a")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.7))

                    Text(levelInfo.title)
                        .font(.title.bold())
                        .foregroundColor(.white)
                }

                Button(action: dismiss) {
                    Text("Keep Going! →")
                        .font(.headline)
                        .foregroundColor(.black)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(Color(hex: "F59E0B"))
                        .clipShape(Capsule())
                }
            }
            .scaleEffect(scale)
            .opacity(opacity)
            .padding(32)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1
                opacity = 1
            }
        }
    }

    private func dismiss() {
        withAnimation(.easeOut(duration: 0.2)) {
            scale = 0.8
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { onDismiss() }
    }
}

struct BadgeUnlockOverlayView: View {
    let badge: Badge
    let onDismiss: () -> Void

    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
                .onTapGesture { dismiss() }

            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(Color(hex: badge.colorHex).opacity(0.2))
                        .frame(width: 110, height: 110)
                    Circle()
                        .fill(Color(hex: badge.colorHex).opacity(0.1))
                        .frame(width: 140, height: 140)
                    Image(systemName: badge.icon)
                        .font(.system(size: 52))
                        .foregroundColor(Color(hex: badge.colorHex))
                }

                VStack(spacing: 8) {
                    Text("Badge Unlocked!")
                        .font(.caption.bold())
                        .foregroundColor(Color(hex: badge.colorHex))
                        .tracking(2)

                    Text(badge.title)
                        .font(.title.bold())
                        .foregroundColor(.white)

                    Text(badge.description)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }

                Button(action: dismiss) {
                    Text("Awesome!")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(Color(hex: badge.colorHex))
                        .clipShape(Capsule())
                }
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(hex: "1A1A2E"))
                    .overlay(RoundedRectangle(cornerRadius: 28).stroke(Color(hex: badge.colorHex).opacity(0.4), lineWidth: 2))
            )
            .padding(32)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1
                opacity = 1
            }
        }
    }

    private func dismiss() {
        withAnimation(.easeOut(duration: 0.2)) {
            scale = 0.8
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { onDismiss() }
    }
}
