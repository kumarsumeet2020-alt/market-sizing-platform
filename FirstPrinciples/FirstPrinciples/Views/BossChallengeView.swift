import SwiftUI

struct BossChallengeView: View {
    let challenge: BossChallenge
    let stageColor: Color
    let onComplete: (Int) -> Void

    @State private var answers: [String]
    @State private var currentStep = 0
    @State private var timeRemaining: Int
    @State private var timerActive = false
    @State private var showHint = false
    @State private var finished = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(challenge: BossChallenge, stageColor: Color, onComplete: @escaping (Int) -> Void) {
        self.challenge = challenge
        self.stageColor = stageColor
        self.onComplete = onComplete
        _answers = State(initialValue: Array(repeating: "", count: challenge.steps.count))
        _timeRemaining = State(initialValue: challenge.timeLimitSeconds)
    }

    var timeColor: Color {
        if timeRemaining > 120 { return Color(hex: "10B981") }
        if timeRemaining > 60 { return Color(hex: "F59E0B") }
        return Color(hex: "EF4444")
    }

    var formattedTime: String {
        let m = timeRemaining / 60
        let s = timeRemaining % 60
        return String(format: "%d:%02d", m, s)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Boss header
                bossHeader

                // Scenario
                VStack(alignment: .leading, spacing: 8) {
                    Label("Scenario", systemImage: "briefcase.fill")
                        .font(.caption.bold())
                        .foregroundColor(stageColor)
                    Text(challenge.scenario)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.85))
                        .lineSpacing(4)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(stageColor.opacity(0.08))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(stageColor.opacity(0.3), lineWidth: 1))
                )
                .padding(.horizontal, 20)

                // Steps
                ForEach(Array(challenge.steps.enumerated()), id: \.element.id) { index, step in
                    if index <= currentStep {
                        BossStepView(
                            step: step,
                            stepNumber: index + 1,
                            answer: $answers[index],
                            isActive: index == currentStep,
                            showHint: showHint && index == currentStep,
                            stageColor: stageColor
                        ) {
                            advanceStep()
                        }
                        .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
                    }
                }

                if currentStep == challenge.steps.count {
                    completionSection
                }

                // Hint toggle
                if !finished && currentStep < challenge.steps.count {
                    Button {
                        withAnimation { showHint.toggle() }
                    } label: {
                        Label(showHint ? "Hide Hint" : "Show Hint (-10 pts)", systemImage: "lightbulb")
                            .font(.caption.bold())
                            .foregroundColor(Color(hex: "F59E0B"))
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .onReceive(timer) { _ in
            guard timerActive && timeRemaining > 0 && !finished else { return }
            timeRemaining -= 1
            if timeRemaining == 0 {
                timerActive = false
                currentStep = challenge.steps.count
                finished = true
            }
        }
        .onAppear { timerActive = true }
    }

    private var bossHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: "EF4444").opacity(0.15))
                    .frame(width: 80, height: 80)
                Image(systemName: "flame.fill")
                    .font(.system(size: 40))
                    .foregroundColor(Color(hex: "EF4444"))
            }

            Text(challenge.title)
                .font(.title2.bold())
                .foregroundColor(.white)

            // Timer
            HStack(spacing: 8) {
                Image(systemName: "timer")
                    .foregroundColor(timeColor)
                Text(formattedTime)
                    .font(.title3.bold().monospacedDigit())
                    .foregroundColor(timeColor)
                    .animation(.none, value: timeRemaining)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(timeColor.opacity(0.1))
            .clipShape(Capsule())
        }
        .padding(.top, 16)
    }

    private var completionSection: some View {
        VStack(spacing: 16) {
            let usedTime = challenge.timeLimitSeconds - timeRemaining
            let timeScore = timeRemaining > 120 ? 100 : timeRemaining > 60 ? 85 : 70
            let hintPenalty = showHint ? 10 : 0
            let finalScore = max(60, timeScore - hintPenalty)

            VStack(spacing: 8) {
                Text("Challenge Complete!")
                    .font(.title2.bold())
                    .foregroundColor(Color(hex: "F59E0B"))
                Text("Time: \(usedTime / 60)m \(usedTime % 60)s")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                Text("Score: \(finalScore)%")
                    .font(.title3.bold())
                    .foregroundColor(finalScore >= 80 ? Color(hex: "10B981") : Color(hex: "F59E0B"))
            }

            Button {
                let usedT = challenge.timeLimitSeconds - timeRemaining
                let tScore = usedT < 120 ? 100 : timeRemaining > 60 ? 85 : 70
                let penalty = showHint ? 10 : 0
                onComplete(max(60, tScore - penalty))
            } label: {
                Text("Claim Your Reward!")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [Color(hex: "F59E0B"), Color(hex: "EF4444")],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 40)
        .transition(.scale.combined(with: .opacity))
    }

    private func advanceStep() {
        guard !answers[currentStep].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        withAnimation(.spring(response: 0.4)) {
            if currentStep < challenge.steps.count - 1 {
                currentStep += 1
            } else {
                currentStep = challenge.steps.count
                timerActive = false
                finished = true
            }
        }
    }
}

private struct BossStepView: View {
    let step: ChallengeStep
    let stepNumber: Int
    @Binding var answer: String
    let isActive: Bool
    let showHint: Bool
    let stageColor: Color
    let onSubmit: () -> Void

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Step \(stepNumber)")
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(hex: "EF4444").opacity(0.8))
                    .clipShape(Capsule())
                Spacer()
            }

            Text(step.instruction)
                .font(.subheadline.bold())
                .foregroundColor(.white)

            if showHint {
                Text("Hint: \(step.hint)")
                    .font(.caption)
                    .foregroundColor(Color(hex: "F59E0B").opacity(0.8))
                    .italic()
                    .transition(.opacity)
            }

            if isActive {
                TextEditor(text: $answer)
                    .frame(minHeight: 90)
                    .padding(12)
                    .background(Color(hex: "111120"))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "EF4444").opacity(0.4), lineWidth: 1))
                    .foregroundColor(.white)
                    .focused($focused)
                    .onAppear { focused = true }

                Button(action: onSubmit) {
                    HStack {
                        Image(systemName: "arrow.right.circle.fill")
                        Text(stepNumber < 4 ? "Next Step" : "Submit")
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(answer.isEmpty ? Color.gray.opacity(0.3) : Color(hex: "EF4444"))
                    .clipShape(Capsule())
                }
                .disabled(answer.isEmpty)
            } else if !answer.isEmpty {
                Text(answer)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(hex: "111120"))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "1A1A2E"))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(isActive ? Color(hex: "EF4444").opacity(0.5) : Color.white.opacity(0.05), lineWidth: 1))
        )
        .padding(.horizontal, 20)
    }
}
