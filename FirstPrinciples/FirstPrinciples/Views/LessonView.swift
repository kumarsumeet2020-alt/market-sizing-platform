import SwiftUI

struct LessonView: View {
    @Environment(AppViewModel.self) private var vm
    @Environment(\.dismiss) private var dismiss
    let stage: Stage
    let lesson: Lesson

    @State private var showResults = false
    @State private var earnedXP = 0
    @State private var score = 100

    var body: some View {
        ZStack {
            Color(hex: "0A0A0F").ignoresSafeArea()

            if showResults {
                ResultsView(
                    stage: stage,
                    lesson: lesson,
                    score: score,
                    earnedXP: earnedXP,
                    onContinue: { dismiss() }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            } else {
                lessonContent
                    .transition(.opacity)
            }
        }
        .navigationBarHidden(showResults)
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var lessonContent: some View {
        switch lesson.type {
        case .text(let pages):
            TextLessonView(pages: pages, stageColor: stage.color) {
                finish(score: 100)
            }

        case .quiz(let questions):
            QuizView(questions: questions, stageColor: stage.color) { quizScore in
                finish(score: quizScore)
            }

        case .fiveWhys(let scenario):
            FiveWhysView(scenario: scenario, stageColor: stage.color) {
                finish(score: 100)
            }

        case .dragDrop(let scenario):
            DragDropView(scenario: scenario, stageColor: stage.color) { ddScore in
                finish(score: ddScore)
            }

        case .reflection(let prompt):
            ReflectionView(prompt: prompt, stageColor: stage.color) {
                finish(score: 100)
            }

        case .caseStudy(let content):
            CaseStudyView(caseStudy: content, stageColor: stage.color, stageColorHex: stage.colorHex) { csScore in
                finish(score: csScore)
            }

        case .bossChallenge(let challenge):
            BossChallengeView(challenge: challenge, stageColor: stage.color) { challengeScore in
                finish(score: challengeScore)
            }
        }
    }

    private func finish(score finalScore: Int) {
        score = finalScore
        let base = lesson.xpReward
        let bonus = Int(Double(base) * Double(finalScore) / 100.0 * 0.5)
        earnedXP = base + bonus
        vm.completeLesson(lessonId: lesson.id, score: finalScore, stageId: stage.id)
        withAnimation(.easeInOut(duration: 0.4)) {
            showResults = true
        }
    }
}

// MARK: - Text Lesson

struct TextLessonView: View {
    let pages: [LessonPage]
    let stageColor: Color
    let onComplete: () -> Void

    @State private var currentPage = 0

    var body: some View {
        VStack(spacing: 0) {
            // Progress dots
            HStack(spacing: 6) {
                ForEach(0..<pages.count, id: \.self) { i in
                    Capsule()
                        .fill(i <= currentPage ? stageColor : Color.white.opacity(0.2))
                        .frame(width: i == currentPage ? 24 : 8, height: 6)
                        .animation(.spring(response: 0.3), value: currentPage)
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 8)

            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    LessonPageCard(page: page, stageColor: stageColor)
                        .tag(index)
                        .padding(.horizontal, 20)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentPage)

            // Navigation
            HStack {
                if currentPage > 0 {
                    Button("← Back") {
                        withAnimation { currentPage -= 1 }
                    }
                    .foregroundColor(.white.opacity(0.5))
                }

                Spacer()

                Button {
                    if currentPage < pages.count - 1 {
                        withAnimation { currentPage += 1 }
                    } else {
                        onComplete()
                    }
                } label: {
                    Text(currentPage < pages.count - 1 ? "Continue →" : "Complete")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(stageColor)
                        .clipShape(Capsule())
                }
            }
            .padding(20)
        }
    }
}

private struct LessonPageCard: View {
    let page: LessonPage
    let stageColor: Color
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(stageColor.opacity(0.12))
                        .frame(height: 120)
                    Image(systemName: page.icon)
                        .font(.system(size: 52))
                        .foregroundColor(stageColor)
                }

                Text(page.heading)
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text(page.body)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .lineSpacing(6)

                if let highlight = page.highlight {
                    HStack(spacing: 12) {
                        Rectangle()
                            .fill(stageColor)
                            .frame(width: 3)
                        Text(highlight)
                            .font(.subheadline.bold())
                            .foregroundColor(stageColor)
                    }
                    .padding(16)
                    .background(stageColor.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(.bottom, 32)
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 16)
        .animation(.easeOut(duration: 0.4), value: appeared)
        .onAppear { appeared = true }
        .onDisappear { appeared = false }
    }
}
