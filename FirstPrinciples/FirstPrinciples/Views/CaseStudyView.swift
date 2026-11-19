import SwiftUI

struct CaseStudyView: View {
    let caseStudy: CaseStudy
    let stageColor: Color
    let stageColorHex: String
    let onComplete: (Int) -> Void

    @State private var phase: Phase = .reading
    @State private var quizScore = 0

    enum Phase { case reading, quiz }

    var body: some View {
        switch phase {
        case .reading:
            readingPhase
        case .quiz:
            QuizView(questions: caseStudy.quiz, stageColor: stageColor) { score in
                quizScore = score
                onComplete(score)
            }
        }
    }

    private var readingPhase: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Title
                VStack(alignment: .leading, spacing: 6) {
                    Text("Case Study")
                        .font(.caption.bold())
                        .foregroundColor(stageColor)
                    Text(caseStudy.title)
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                // Context
                ContentBlock(title: "Context", body: caseStudy.context, icon: "doc.text", color: "8B5CF6")

                // Conventional approach
                ContentBlock(title: "The Conventional Approach", body: caseStudy.conventionalApproach, icon: "arrow.circlepath", color: "6B7280")

                // First principles approach
                ContentBlock(title: "The First-Principles Approach", body: caseStudy.firstPrinciplesApproach, icon: "brain", color: stageColorHex)

                // Result
                VStack(alignment: .leading, spacing: 8) {
                    Label("The Result", systemImage: "star.fill")
                        .font(.subheadline.bold())
                        .foregroundColor(Color(hex: "F59E0B"))
                    Text(caseStudy.result)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.85))
                        .lineSpacing(4)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "F59E0B").opacity(0.08))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "F59E0B").opacity(0.3), lineWidth: 1))
                )
                .padding(.horizontal, 20)

                Button {
                    withAnimation { phase = .quiz }
                } label: {
                    Text("Take the Quiz →")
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

private struct ContentBlock: View {
    let title: String
    let body: String
    let icon: String
    let color: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundColor(Color(hex: color))
            Text(body)
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
                .lineSpacing(4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "1A1A2E"))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: color).opacity(0.2), lineWidth: 1))
        )
        .padding(.horizontal, 20)
    }
}
