import SwiftUI

struct ReflectionView: View {
    let prompt: ReflectionPrompt
    let stageColor: Color
    let onComplete: () -> Void

    @State private var answers: [String]
    @State private var currentStep = 0
    @State private var showSample = false
    @FocusState private var focused: Bool

    init(prompt: ReflectionPrompt, stageColor: Color, onComplete: @escaping () -> Void) {
        self.prompt = prompt
        self.stageColor = stageColor
        self.onComplete = onComplete
        _answers = State(initialValue: Array(repeating: "", count: prompt.subPrompts.count))
    }

    var isFinished: Bool { currentStep >= prompt.subPrompts.count }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Main prompt
                VStack(alignment: .leading, spacing: 8) {
                    Label("Reflection Prompt", systemImage: "pencil.and.outline")
                        .font(.caption.bold())
                        .foregroundColor(stageColor)
                    Text(prompt.prompt)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineSpacing(4)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(stageColor.opacity(0.08))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(stageColor.opacity(0.3), lineWidth: 1))
                )
                .padding(.horizontal, 20)
                .padding(.top, 16)

                // Sub-prompts
                ForEach(0..<prompt.subPrompts.count, id: \.self) { i in
                    if i <= currentStep {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Step \(i + 1)")
                                    .font(.caption.bold())
                                    .foregroundColor(stageColor)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(stageColor.opacity(0.15))
                                    .clipShape(Capsule())
                                Text(prompt.subPrompts[i])
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                            }

                            if i == currentStep && !isFinished {
                                TextEditor(text: $answers[i])
                                    .frame(minHeight: 100)
                                    .padding(12)
                                    .background(Color(hex: "111120"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(stageColor.opacity(0.4), lineWidth: 1))
                                    .foregroundColor(.white)
                                    .font(.body)
                                    .focused($focused)
                                    .onAppear { focused = true }

                                Button {
                                    guard !answers[i].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                                    withAnimation(.spring(response: 0.4)) {
                                        currentStep += 1
                                    }
                                } label: {
                                    Text(i < prompt.subPrompts.count - 1 ? "Next Step →" : "Finish Reflection")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(answers[i].isEmpty ? Color.gray.opacity(0.3) : stageColor)
                                        .clipShape(Capsule())
                                }
                                .disabled(answers[i].isEmpty)
                            } else if !answers[i].isEmpty {
                                Text(answers[i])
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
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(i == currentStep ? stageColor.opacity(0.3) : Color.white.opacity(0.05), lineWidth: 1))
                        )
                        .padding(.horizontal, 20)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }

                // Completed — show sample + complete button
                if isFinished {
                    VStack(alignment: .leading, spacing: 12) {
                        Button {
                            withAnimation { showSample.toggle() }
                        } label: {
                            Label(showSample ? "Hide Sample Answer" : "See Example Answer", systemImage: "lightbulb")
                                .font(.subheadline.bold())
                                .foregroundColor(stageColor)
                        }

                        if showSample {
                            Text(prompt.sampleAnswer)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.75))
                                .lineSpacing(4)
                                .padding(16)
                                .background(Color(hex: "111120"))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .transition(.opacity.combined(with: .scale(scale: 0.98)))
                        }
                    }
                    .padding(.horizontal, 20)

                    Button(action: onComplete) {
                        Text("Complete Reflection")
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
            }
        }
    }
}
