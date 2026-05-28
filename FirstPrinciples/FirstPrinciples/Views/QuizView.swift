import SwiftUI

struct QuizView: View {
    let questions: [QuizQuestion]
    let stageColor: Color
    let onComplete: (Int) -> Void

    @State private var currentIndex = 0
    @State private var selectedAnswer: Int? = nil
    @State private var showExplanation = false
    @State private var correctAnswers = 0
    @State private var answerState: AnswerState = .unanswered

    enum AnswerState { case unanswered, correct, wrong }

    var progress: Double { Double(currentIndex) / Double(questions.count) }
    var currentQuestion: QuizQuestion { questions[currentIndex] }

    var body: some View {
        VStack(spacing: 0) {
            // Progress header
            VStack(spacing: 8) {
                HStack {
                    Text("Question \(currentIndex + 1) of \(questions.count)")
                        .font(.caption.bold())
                        .foregroundColor(.white.opacity(0.5))
                    Spacer()
                    Text("\(correctAnswers) correct")
                        .font(.caption.bold())
                        .foregroundColor(Color(hex: "10B981"))
                }
                ProgressView(value: progress)
                    .tint(stageColor)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)

            ScrollView {
                VStack(spacing: 20) {
                    // Question
                    Text(currentQuestion.question)
                        .font(.title3.bold())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                        .id("q\(currentIndex)")

                    // Options
                    VStack(spacing: 10) {
                        ForEach(Array(currentQuestion.options.enumerated()), id: \.offset) { i, option in
                            OptionButton(
                                text: option,
                                index: i,
                                selectedIndex: selectedAnswer,
                                correctIndex: showExplanation ? currentQuestion.correctIndex : nil,
                                stageColor: stageColor
                            ) {
                                guard answerState == .unanswered else { return }
                                selectedAnswer = i
                                if i == currentQuestion.correctIndex {
                                    answerState = .correct
                                    correctAnswers += 1
                                } else {
                                    answerState = .wrong
                                }
                                withAnimation { showExplanation = true }
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Explanation
                    if showExplanation {
                        ExplanationView(
                            text: currentQuestion.explanation,
                            isCorrect: answerState == .correct
                        )
                        .padding(.horizontal, 20)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.bottom, 100)
            }

            // Next button
            if showExplanation {
                Button {
                    advanceQuestion()
                } label: {
                    Text(currentIndex < questions.count - 1 ? "Next Question →" : "See Results")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(stageColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .padding(.top, 8)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private func advanceQuestion() {
        if currentIndex < questions.count - 1 {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentIndex += 1
                selectedAnswer = nil
                answerState = .unanswered
                showExplanation = false
            }
        } else {
            let score = Int(Double(correctAnswers) / Double(questions.count) * 100)
            onComplete(score)
        }
    }
}

private struct OptionButton: View {
    let text: String
    let index: Int
    let selectedIndex: Int?
    let correctIndex: Int?
    let stageColor: Color
    let onTap: () -> Void

    var isSelected: Bool { selectedIndex == index }
    var isCorrect: Bool { correctIndex == index }
    var isWrong: Bool { isSelected && correctIndex != nil && !isCorrect }

    var borderColor: Color {
        if correctIndex != nil {
            if isCorrect { return Color(hex: "10B981") }
            if isWrong { return Color(hex: "EF4444") }
        } else if isSelected { return stageColor }
        return Color.white.opacity(0.1)
    }

    var bgColor: Color {
        if correctIndex != nil {
            if isCorrect { return Color(hex: "10B981").opacity(0.15) }
            if isWrong { return Color(hex: "EF4444").opacity(0.15) }
        } else if isSelected { return stageColor.opacity(0.15) }
        return Color(hex: "1A1A2E")
    }

    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(text)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if correctIndex != nil {
                    if isCorrect {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color(hex: "10B981"))
                    } else if isWrong {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color(hex: "EF4444"))
                    }
                }
            }
            .padding(16)
            .background(bgColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderColor, lineWidth: 1.5))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

private struct ExplanationView: View {
    let text: String
    let isCorrect: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: isCorrect ? "checkmark.circle.fill" : "info.circle.fill")
                .foregroundColor(isCorrect ? Color(hex: "10B981") : Color(hex: "F59E0B"))
                .font(.title3)
            VStack(alignment: .leading, spacing: 4) {
                Text(isCorrect ? "Correct!" : "Not quite — here's why:")
                    .font(.caption.bold())
                    .foregroundColor(isCorrect ? Color(hex: "10B981") : Color(hex: "F59E0B"))
                Text(text)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.75))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isCorrect ? Color(hex: "10B981").opacity(0.08) : Color(hex: "F59E0B").opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isCorrect ? Color(hex: "10B981").opacity(0.3) : Color(hex: "F59E0B").opacity(0.3), lineWidth: 1)
                )
        )
    }
}
