import SwiftUI

struct ResultsView: View {
    @Environment(AppViewModel.self) private var vm
    let stage: Stage
    let lesson: Lesson
    let score: Int
    let earnedXP: Int
    let onContinue: () -> Void

    @State private var animateStars = false
    @State private var animateXP = false
    @State private var showConfetti = true
    @State private var displayedXP = 0

    var stars: Int {
        if score >= 90 { return 3 }
        if score >= 70 { return 2 }
        return 1
    }

    var body: some View {
        ZStack {
            Color(hex: "0A0A0F").ignoresSafeArea()

            if showConfetti && stars == 3 {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            VStack(spacing: 32) {
                Spacer()

                // Trophy / stage icon
                ZStack {
                    Circle()
                        .fill(stage.color.opacity(0.15))
                        .frame(width: 120, height: 120)
                    Image(systemName: stars == 3 ? "trophy.fill" : stage.icon)
                        .font(.system(size: 56))
                        .foregroundColor(stars == 3 ? Color(hex: "F59E0B") : stage.color)
                        .scaleEffect(animateStars ? 1 : 0.3)
                        .animation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.2), value: animateStars)
                }

                // Result text
                VStack(spacing: 8) {
                    Text(resultHeadline)
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                    Text(lesson.title)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.6))
                }

                // Stars
                HStack(spacing: 16) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < stars ? "star.fill" : "star")
                            .font(.system(size: 40))
                            .foregroundColor(i < stars ? Color(hex: "F59E0B") : Color.white.opacity(0.15))
                            .scaleEffect(animateStars ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.3 + Double(i) * 0.15), value: animateStars)
                    }
                }

                // Score + XP
                VStack(spacing: 12) {
                    HStack(spacing: 32) {
                        scoreItem(label: "Score", value: "\(score)%", color: score >= 80 ? "10B981" : "F59E0B")
                        scoreItem(label: "XP Earned", value: "+\(displayedXP)", color: "8B5CF6")
                    }
                    .padding(20)
                    .background(Color(hex: "1A1A2E"))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Spacer()

                // Continue button
                Button(action: onContinue) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(colors: [stage.color, stage.color.opacity(0.7)],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            animateStars = true
            animateXPCounter()
        }
    }

    private var resultHeadline: String {
        switch stars {
        case 3: return "Perfect!"
        case 2: return "Well Done!"
        default: return "Completed!"
        }
    }

    private func animateXPCounter() {
        let duration = 1.5
        let steps = 60
        let increment = earnedXP / steps
        for i in 0..<steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + (duration / Double(steps)) * Double(i)) {
                displayedXP = min(earnedXP, displayedXP + max(1, increment))
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            displayedXP = earnedXP
        }
    }

    private func scoreItem(label: String, value: String, color: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundColor(Color(hex: color))
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.5))
        }
    }
}
