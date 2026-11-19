import SwiftUI

struct StageDetailView: View {
    @Environment(AppViewModel.self) private var vm
    let stage: Stage
    @State private var selectedLesson: Lesson? = nil

    var completedCount: Int {
        stage.lessons.filter { vm.lessonIsCompleted($0) }.count
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "0A0A0F").ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Hero header
                    heroHeader
                        .padding(.bottom, 24)

                    // Progress summary
                    progressBar
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)

                    // Lessons
                    VStack(spacing: 12) {
                        ForEach(stage.lessons) { lesson in
                            LessonRowView(
                                lesson: lesson,
                                isCompleted: vm.lessonIsCompleted(lesson),
                                score: vm.progress.quizScores[lesson.id]
                            )
                            .onTapGesture { selectedLesson = lesson }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationTitle("Stage \(stage.number)")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $selectedLesson) { lesson in
            LessonView(stage: stage, lesson: lesson)
        }
    }

    private var heroHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(stage.color.opacity(0.15))
                    .frame(width: 100, height: 100)
                Image(systemName: stage.icon)
                    .font(.system(size: 48))
                    .foregroundColor(stage.color)
            }

            VStack(spacing: 8) {
                Text(stage.title)
                    .font(.title2.bold())
                    .foregroundColor(.white)
                Text(stage.subtitle)
                    .font(.subheadline)
                    .foregroundColor(stage.color)
                Text(stage.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            // XP reward
            HStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .foregroundColor(Color(hex: "F59E0B"))
                Text("+\(stage.xpReward) XP on completion")
                    .font(.caption.bold())
                    .foregroundColor(Color(hex: "F59E0B"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(hex: "F59E0B").opacity(0.12))
            .clipShape(Capsule())
        }
        .padding(.top, 24)
    }

    private var progressBar: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Progress")
                    .font(.caption.bold())
                    .foregroundColor(.white.opacity(0.6))
                Spacer()
                Text("\(completedCount)/\(stage.totalLessons) lessons")
                    .font(.caption.bold())
                    .foregroundColor(stage.color)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.1)).frame(height: 6)
                    Capsule()
                        .fill(LinearGradient(colors: [stage.color, stage.color.opacity(0.7)],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * Double(completedCount) / Double(stage.totalLessons), height: 6)
                        .animation(.spring(response: 0.5), value: completedCount)
                }
            }
            .frame(height: 6)

            // Stars
            if let stars = vm.progress.stageStars[stage.id] {
                HStack(spacing: 4) {
                    Text("Completed!")
                        .font(.caption.bold())
                        .foregroundColor(.white.opacity(0.6))
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < stars ? "star.fill" : "star")
                            .font(.caption)
                            .foregroundColor(i < stars ? Color(hex: "F59E0B") : Color.white.opacity(0.2))
                    }
                }
            }
        }
    }
}

private struct LessonRowView: View {
    let lesson: Lesson
    let isCompleted: Bool
    let score: Int?

    var lessonTypeIcon: String {
        switch lesson.type {
        case .text: return "doc.text"
        case .quiz: return "checkmark.circle"
        case .fiveWhys: return "questionmark.circle"
        case .dragDrop: return "hand.draw"
        case .reflection: return "pencil.and.outline"
        case .caseStudy: return "books.vertical"
        case .bossChallenge: return "flame"
        }
    }

    var lessonTypeLabel: String {
        switch lesson.type {
        case .text: return "Lesson"
        case .quiz: return "Quiz"
        case .fiveWhys: return "Exercise"
        case .dragDrop: return "Interactive"
        case .reflection: return "Reflection"
        case .caseStudy: return "Case Study"
        case .bossChallenge: return "Boss"
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            // Status icon
            ZStack {
                Circle()
                    .fill(isCompleted ? Color(hex: "10B981").opacity(0.2) : Color(hex: "1A1A2E"))
                    .frame(width: 44, height: 44)
                Image(systemName: isCompleted ? "checkmark" : lessonTypeIcon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(isCompleted ? Color(hex: "10B981") : .white.opacity(0.6))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.title)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    Label(lessonTypeLabel, systemImage: lessonTypeIcon)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                    Text("·")
                        .foregroundColor(.white.opacity(0.3))
                    Label("\(lesson.estimatedMinutes) min", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                    if let score = score {
                        Text("·")
                            .foregroundColor(.white.opacity(0.3))
                        Text("\(score)%")
                            .font(.caption.bold())
                            .foregroundColor(score >= 80 ? Color(hex: "10B981") : Color(hex: "F59E0B"))
                    }
                }
            }

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .font(.caption2)
                    .foregroundColor(Color(hex: "F59E0B"))
                Text("+\(lesson.xpReward)")
                    .font(.caption.bold())
                    .foregroundColor(Color(hex: "F59E0B"))
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "1A1A2E"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isCompleted ? Color(hex: "10B981").opacity(0.3) : Color.white.opacity(0.05), lineWidth: 1)
                )
        )
    }
}
