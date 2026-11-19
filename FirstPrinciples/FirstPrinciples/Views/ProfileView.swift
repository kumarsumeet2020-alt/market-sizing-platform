import SwiftUI

struct ProfileView: View {
    @Environment(AppViewModel.self) private var vm

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile header
                    profileHeader
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    // Stats grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatCard(title: "Total XP", value: "\(vm.progress.xp)", icon: "bolt.fill", color: "8B5CF6")
                        StatCard(title: "Level", value: "\(vm.progress.level)", icon: "crown.fill", color: "F59E0B")
                        StatCard(title: "Streak", value: "\(vm.progress.streak)d", icon: "flame.fill", color: "F97316")
                        StatCard(title: "Stages Done", value: "\(vm.totalStagesCompleted)/5", icon: "flag.fill", color: "10B981")
                        StatCard(title: "Lessons Done", value: "\(vm.totalLessonsCompleted)", icon: "checkmark.circle.fill", color: "3B82F6")
                        StatCard(title: "Badges", value: "\(vm.progress.unlockedBadges.count)", icon: "shield.fill", color: "EC4899")
                    }
                    .padding(.horizontal, 20)

                    // XP bar
                    XPBarView()
                        .padding(.horizontal, 20)

                    // Badges
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Achievements")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(vm.allBadges()) { badge in
                                BadgeCard(badge: badge)
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    Spacer(minLength: 32)
                }
            }
            .background(Color(hex: "0A0A0F"))
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var profileHeader: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(colors: [Color(hex: "8B5CF6"), Color(hex: "6D28D9")],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 72, height: 72)
                Text(String(vm.progress.level))
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(vm.levelTitle)
                    .font(.title2.bold())
                    .foregroundColor(.white)
                Text("First-Principles Thinker")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.5))

                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(Color(hex: "F97316"))
                    Text("\(vm.progress.streak)-day streak")
                        .font(.caption.bold())
                        .foregroundColor(.white.opacity(0.7))
                }
            }

            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E"))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color(hex: "8B5CF6").opacity(0.3), lineWidth: 1))
        )
    }
}

private struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color(hex: color))
            Text(value)
                .font(.title2.bold())
                .foregroundColor(.white)
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "1A1A2E"))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: color).opacity(0.2), lineWidth: 1))
        )
    }
}

private struct BadgeCard: View {
    let badge: Badge

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color(hex: badge.colorHex).opacity(badge.isUnlocked ? 0.2 : 0.05))
                    .frame(width: 56, height: 56)
                Image(systemName: badge.icon)
                    .font(.system(size: 26))
                    .foregroundColor(badge.isUnlocked ? Color(hex: badge.colorHex) : Color.white.opacity(0.15))
                if !badge.isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.3))
                        .offset(x: 18, y: 18)
                }
            }

            VStack(spacing: 2) {
                Text(badge.title)
                    .font(.caption.bold())
                    .foregroundColor(badge.isUnlocked ? .white : .white.opacity(0.3))
                    .multilineTextAlignment(.center)
                Text(badge.description)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.3))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: "1A1A2E"))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(badge.isUnlocked ? Color(hex: badge.colorHex).opacity(0.4) : Color.white.opacity(0.05), lineWidth: 1.5)
                )
        )
        .opacity(badge.isUnlocked ? 1 : 0.6)
    }
}
