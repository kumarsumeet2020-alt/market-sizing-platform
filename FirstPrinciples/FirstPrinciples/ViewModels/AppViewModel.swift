import Foundation
import SwiftUI
import Observation

@Observable
final class AppViewModel {
    var progress: UserProgress
    var stages: [Stage] = GameContent.stages
    var showLevelUp: Bool = false
    var newLevel: Int = 0
    var newlyUnlockedBadges: [Badge] = []
    var showBadgeUnlock: Bool = false

    private let progressKey = "userProgress"

    init() {
        if let data = UserDefaults.standard.data(forKey: "userProgress"),
           let saved = try? JSONDecoder().decode(UserProgress.self, from: data) {
            progress = saved
        } else {
            progress = UserProgress()
        }
        updateStreak()
    }

    // MARK: - Persistence

    func save() {
        if let data = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(data, forKey: progressKey)
        }
    }

    func resetProgress() {
        progress = UserProgress()
        save()
    }

    // MARK: - Streak

    private func updateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        guard let lastActive = progress.lastActiveDate else {
            progress.lastActiveDate = today
            progress.streak = 1
            save()
            return
        }

        let lastDay = calendar.startOfDay(for: lastActive)
        let daysDiff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0

        if daysDiff == 0 {
            // Same day, no change
        } else if daysDiff == 1 {
            progress.streak += 1
            progress.lastActiveDate = today
        } else {
            progress.streak = 1
            progress.lastActiveDate = today
        }
        save()
        checkStreakBadges()
    }

    // MARK: - XP & Leveling

    func addXP(_ amount: Int) {
        let oldLevel = progress.level
        progress.xp += amount
        progress.level = computeLevel(for: progress.xp)
        save()

        if progress.level > oldLevel {
            newLevel = progress.level
            withAnimation { showLevelUp = true }
        }
    }

    private func computeLevel(for xp: Int) -> Int {
        let levels = Level.all
        var current = 1
        for level in levels {
            if xp >= level.xpRequired { current = level.number }
        }
        return current
    }

    // MARK: - Lesson Completion

    func completeLesson(lessonId: String, score: Int, stageId: String) {
        let wasAlreadyCompleted = progress.completedLessons.contains(lessonId)
        progress.completedLessons.insert(lessonId)
        progress.quizScores[lessonId] = max(progress.quizScores[lessonId] ?? 0, score)

        if !wasAlreadyCompleted {
            let lesson = stages.flatMap(\.lessons).first { $0.id == lessonId }
            let baseXP = lesson?.xpReward ?? 20
            let bonusXP = Int(Double(baseXP) * Double(score) / 100.0 * 0.5)
            addXP(baseXP + bonusXP)
        }

        checkStageCompletion(stageId: stageId)
        checkBadges(lessonId: lessonId, score: score)
        save()
    }

    // MARK: - Stage Completion

    private func checkStageCompletion(stageId: String) {
        guard let stage = stages.first(where: { $0.id == stageId }) else { return }
        let allDone = stage.lessons.allSatisfy { progress.completedLessons.contains($0.id) }

        if allDone && progress.stageStars[stageId] == nil {
            let stars = computeStars(for: stage)
            progress.stageStars[stageId] = stars
            addXP(stage.xpReward)
        }
    }

    func computeStars(for stage: Stage) -> Int {
        let scores = stage.lessons.compactMap { progress.quizScores[$0.id] }
        guard !scores.isEmpty else { return 1 }
        let avgScore = scores.reduce(0, +) / scores.count
        if avgScore >= 90 { return 3 }
        if avgScore >= 70 { return 2 }
        return 1
    }

    func stageIsUnlocked(_ stage: Stage) -> Bool {
        stage.requiredStageIds.allSatisfy { progress.stageStars[$0] != nil }
    }

    func stageIsCompleted(_ stage: Stage) -> Bool {
        progress.stageStars[stage.id] != nil
    }

    func lessonIsCompleted(_ lesson: Lesson) -> Bool {
        progress.completedLessons.contains(lesson.id)
    }

    // MARK: - Badges

    private func checkBadges(lessonId: String, score: Int) {
        // First lesson completed
        if progress.completedLessons.count == 1 {
            unlockBadge("first_step")
        }
        // Perfect score on deconstruction quiz
        if lessonId == "s2_l3" && score == 100 {
            unlockBadge("assumption_buster")
        }
        // 5 Whys exercise
        if lessonId == "s3_l2" {
            unlockBadge("five_whys_master")
        }
        // Stage 2 complete
        if progress.stageStars["stage2"] != nil {
            unlockBadge("decomposer")
        }
        // Stage 4 complete
        if progress.stageStars["stage4"] != nil {
            unlockBadge("rebuilder")
        }
        // All 5 stages
        if stages.allSatisfy({ progress.stageStars[$0.id] != nil }) {
            unlockBadge("grand_master")
        }
        // 3 perfect quiz scores
        let perfectCount = progress.quizScores.values.filter { $0 == 100 }.count
        if perfectCount >= 3 { unlockBadge("socratic_scholar") }
    }

    private func checkStreakBadges() {
        if progress.streak >= 3 { unlockBadge("streak_3") }
        if progress.streak >= 7 { unlockBadge("streak_7") }
    }

    private func unlockBadge(_ id: String) {
        guard !progress.unlockedBadges.contains(id) else { return }
        progress.unlockedBadges.insert(id)
        if let badge = Badge.all.first(where: { $0.id == id }) {
            newlyUnlockedBadges.append(badge)
            withAnimation { showBadgeUnlock = true }
        }
        save()
    }

    func allBadges() -> [Badge] {
        Badge.all.map { badge in
            var b = badge
            b.isUnlocked = progress.unlockedBadges.contains(badge.id)
            return b
        }
    }

    // MARK: - Stats

    var totalLessonsCompleted: Int { progress.completedLessons.count }
    var totalStagesCompleted: Int { progress.stageStars.count }
    var levelTitle: String { progress.levelTitle }
}
