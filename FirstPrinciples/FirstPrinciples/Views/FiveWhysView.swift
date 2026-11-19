import SwiftUI

struct FiveWhysView: View {
    let scenario: FiveWhysScenario
    let stageColor: Color
    let onComplete: () -> Void

    @State private var answers: [String]
    @State private var currentStep = 0
    @State private var showGuidance = false
    @State private var showInsight = false

    init(scenario: FiveWhysScenario, stageColor: Color, onComplete: @escaping () -> Void) {
        self.scenario = scenario
        self.stageColor = stageColor
        self.onComplete = onComplete
        _answers = State(initialValue: Array(repeating: "", count: scenario.whyPrompts.count))
    }

    var isComplete: Bool { currentStep >= scenario.whyPrompts.count }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 20) {
                    // Problem statement
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Problem", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.bold())
                            .foregroundColor(Color(hex: "F59E0B"))
                        Text(scenario.problem)
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(hex: "F59E0B").opacity(0.08))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "F59E0B").opacity(0.3), lineWidth: 1))
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    // Why steps
                    ForEach(0..<scenario.whyPrompts.count, id: \.self) { i in
                        if i <= currentStep {
                            WhyStepView(
                                stepNumber: i + 1,
                                prompt: scenario.whyPrompts[i],
                                answer: $answers[i],
                                guidance: showGuidance ? scenario.guidanceAnswers[i] : nil,
                                stageColor: stageColor,
                                isActive: i == currentStep && !isComplete
                            ) {
                                advanceStep()
                            }
                            .id("step\(i)")
                            .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
                        }
                    }

                    // Final insight
                    if showInsight {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Root Cause Found!", systemImage: "lightbulb.fill")
                                .font(.subheadline.bold())
                                .foregroundColor(Color(hex: "10B981"))
                            Text(scenario.finalInsight)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.85))
                                .lineSpacing(4)
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "10B981").opacity(0.08))
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "10B981").opacity(0.3), lineWidth: 1))
                        )
                        .padding(.horizontal, 20)
                        .transition(.scale.combined(with: .opacity))

                        Button(action: onComplete) {
                            Text("Complete Exercise")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(stageColor)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }

                    // Hint toggle
                    if !isComplete && currentStep < scenario.whyPrompts.count {
                        Button {
                            withAnimation { showGuidance.toggle() }
                        } label: {
                            Label(showGuidance ? "Hide Guidance" : "Show Guidance", systemImage: "lightbulb")
                                .font(.caption.bold())
                                .foregroundColor(stageColor)
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .onChange(of: currentStep) { _, newStep in
                withAnimation {
                    proxy.scrollTo("step\(newStep - 1)", anchor: .top)
                }
            }
        }
    }

    private func advanceStep() {
        guard !answers[currentStep].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        withAnimation(.spring(response: 0.4)) {
            if currentStep < scenario.whyPrompts.count - 1 {
                currentStep += 1
            } else {
                currentStep = scenario.whyPrompts.count
                showInsight = true
            }
        }
    }
}

private struct WhyStepView: View {
    let stepNumber: Int
    let prompt: String
    @Binding var answer: String
    let guidance: String?
    let stageColor: Color
    let isActive: Bool
    let onSubmit: () -> Void

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(stageColor.opacity(0.2))
                        .frame(width: 32, height: 32)
                    Text("W\(stepNumber)")
                        .font(.caption.bold())
                        .foregroundColor(stageColor)
                }
                Text(prompt)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
            }

            if let guidance = guidance {
                Text("Hint: \(guidance)")
                    .font(.caption)
                    .foregroundColor(stageColor.opacity(0.8))
                    .italic()
            }

            if isActive {
                TextEditor(text: $answer)
                    .frame(minHeight: 80)
                    .padding(12)
                    .background(Color(hex: "111120"))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(stageColor.opacity(0.4), lineWidth: 1))
                    .foregroundColor(.white)
                    .font(.body)
                    .focused($focused)
                    .onAppear { focused = true }

                Button(action: onSubmit) {
                    Text("Next Why →")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(answer.isEmpty ? Color.gray.opacity(0.3) : stageColor)
                        .clipShape(Capsule())
                }
                .disabled(answer.isEmpty)
            } else {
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
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(isActive ? stageColor.opacity(0.4) : Color.white.opacity(0.05), lineWidth: 1))
        )
        .padding(.horizontal, 20)
    }
}
