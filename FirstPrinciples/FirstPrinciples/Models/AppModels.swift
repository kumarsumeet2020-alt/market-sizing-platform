import Foundation
import SwiftUI

// MARK: - User Progress (persisted via UserDefaults)

struct UserProgress: Codable {
    var xp: Int = 0
    var level: Int = 1
    var streak: Int = 0
    var lastActiveDate: Date?
    var completedLessons: Set<String> = []
    var stageStars: [String: Int] = [:]
    var unlockedBadges: Set<String> = []
    var hasCompletedOnboarding: Bool = false
    var quizScores: [String: Int] = [:] // lessonId -> score (0-100)

    var levelTitle: String { Level.all[min(level - 1, Level.all.count - 1)].title }
    var xpForCurrentLevel: Int { Level.all[min(level - 1, Level.all.count - 1)].xpRequired }
    var xpForNextLevel: Int {
        guard level < Level.all.count else { return xpForCurrentLevel }
        return Level.all[level].xpRequired
    }
    var xpProgressInLevel: Int { xp - xpForCurrentLevel }
    var xpNeededForNextLevel: Int { xpForNextLevel - xpForCurrentLevel }
    var progressFraction: Double {
        guard xpNeededForNextLevel > 0 else { return 1.0 }
        return Double(xpProgressInLevel) / Double(xpNeededForNextLevel)
    }
}

// MARK: - Levels

struct Level {
    let number: Int
    let title: String
    let xpRequired: Int
    let icon: String

    static let all: [Level] = [
        Level(number: 1,  title: "Novice",       xpRequired: 0,    icon: "seedling"),
        Level(number: 2,  title: "Apprentice",   xpRequired: 100,  icon: "book"),
        Level(number: 3,  title: "Thinker",      xpRequired: 250,  icon: "lightbulb"),
        Level(number: 4,  title: "Analyst",      xpRequired: 450,  icon: "magnifyingglass"),
        Level(number: 5,  title: "Strategist",   xpRequired: 700,  icon: "chess.knight"),
        Level(number: 6,  title: "Philosopher",  xpRequired: 1000, icon: "brain"),
        Level(number: 7,  title: "Architect",    xpRequired: 1350, icon: "building.columns"),
        Level(number: 8,  title: "Visionary",    xpRequired: 1750, icon: "eye"),
        Level(number: 9,  title: "Sage",         xpRequired: 2200, icon: "sparkles"),
        Level(number: 10, title: "Grand Master", xpRequired: 2700, icon: "crown"),
    ]
}

// MARK: - Badges

struct Badge: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let colorHex: String
    var isUnlocked: Bool = false

    static let all: [Badge] = [
        Badge(id: "first_step",       title: "First Step",          description: "Complete your first lesson",                    icon: "figure.walk",         colorHex: "8B5CF6"),
        Badge(id: "decomposer",       title: "Decomposer",          description: "Complete Stage 2: Deconstruction",              icon: "square.split.2x2",    colorHex: "3B82F6"),
        Badge(id: "five_whys_master", title: "5 Whys Master",       description: "Complete the 5 Whys exercise",                  icon: "questionmark.circle", colorHex: "10B981"),
        Badge(id: "assumption_buster",title: "Assumption Buster",   description: "Score 100% on the Deconstruction quiz",         icon: "bolt.shield",         colorHex: "F59E0B"),
        Badge(id: "rebuilder",        title: "Rebuilder",           description: "Complete Stage 4: Rebuilding from Scratch",     icon: "wrench.and.screwdriver", colorHex: "EF4444"),
        Badge(id: "socratic_scholar", title: "Socratic Scholar",    description: "Answer 3 quizzes with perfect score",           icon: "scroll",              colorHex: "8B5CF6"),
        Badge(id: "streak_3",         title: "Hat Trick",           description: "Maintain a 3-day streak",                      icon: "flame",               colorHex: "F97316"),
        Badge(id: "streak_7",         title: "Week Warrior",        description: "Maintain a 7-day streak",                      icon: "flame.fill",          colorHex: "EF4444"),
        Badge(id: "grand_master",     title: "Grand Master",        description: "Complete all 5 stages",                         icon: "crown.fill",          colorHex: "F59E0B"),
        Badge(id: "speed_demon",      title: "Speed Demon",         description: "Complete the boss challenge in under 2 minutes", icon: "timer",               colorHex: "06B6D4"),
    ]
}

// MARK: - Stage

struct Stage: Identifiable {
    let id: String
    let number: Int
    let title: String
    let subtitle: String
    let description: String
    let icon: String
    let colorHex: String
    let lessons: [Lesson]
    let xpReward: Int
    let requiredStageIds: [String]

    var color: Color { Color(hex: colorHex) }
    var totalLessons: Int { lessons.count }
}

// MARK: - Lesson

struct Lesson: Identifiable {
    let id: String
    let title: String
    let type: LessonType
    let xpReward: Int
    let estimatedMinutes: Int
}

// MARK: - Lesson Types

enum LessonType {
    case text(pages: [LessonPage])
    case quiz(questions: [QuizQuestion])
    case fiveWhys(scenario: FiveWhysScenario)
    case dragDrop(scenario: DragDropScenario)
    case reflection(prompt: ReflectionPrompt)
    case caseStudy(content: CaseStudy)
    case bossChallenge(challenge: BossChallenge)
}

struct LessonPage: Identifiable {
    let id: String
    let heading: String
    let body: String
    let icon: String
    let highlight: String?
}

struct QuizQuestion: Identifiable {
    let id: String
    let question: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
}

struct FiveWhysScenario {
    let problem: String
    let whyPrompts: [String]
    let guidanceAnswers: [String]
    let finalInsight: String
}

struct DragDropScenario {
    let instructions: String
    let items: [DragDropItem]
}

struct DragDropItem: Identifiable {
    let id: String
    let text: String
    let isFundamentalFact: Bool
}

struct ReflectionPrompt {
    let prompt: String
    let subPrompts: [String]
    let sampleAnswer: String
}

struct CaseStudy {
    let title: String
    let context: String
    let conventionalApproach: String
    let firstPrinciplesApproach: String
    let result: String
    let quiz: [QuizQuestion]
}

struct BossChallenge {
    let title: String
    let scenario: String
    let timeLimitSeconds: Int
    let steps: [ChallengeStep]
}

struct ChallengeStep: Identifiable {
    let id: String
    let instruction: String
    let placeholder: String
    let hint: String
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
