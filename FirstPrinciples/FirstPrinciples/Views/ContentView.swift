import SwiftUI

struct ContentView: View {
    @Environment(AppViewModel.self) private var vm
    @State private var selectedTab = 0

    var body: some View {
        if !vm.progress.hasCompletedOnboarding {
            OnboardingView()
        } else {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tabItem { Label("Learn", systemImage: "brain") }
                    .tag(0)
                ProfileView()
                    .tabItem { Label("Profile", systemImage: "person.circle") }
                    .tag(1)
                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gear") }
                    .tag(2)
            }
            .tint(Color(hex: "8B5CF6"))
            .overlay(levelUpOverlay)
            .overlay(badgeUnlockOverlay)
        }
    }

    @ViewBuilder
    private var levelUpOverlay: some View {
        if vm.showLevelUp {
            LevelUpOverlayView(level: vm.newLevel) {
                vm.showLevelUp = false
            }
            .transition(.scale.combined(with: .opacity))
            .zIndex(100)
        }
    }

    @ViewBuilder
    private var badgeUnlockOverlay: some View {
        if vm.showBadgeUnlock, let badge = vm.newlyUnlockedBadges.first {
            BadgeUnlockOverlayView(badge: badge) {
                vm.newlyUnlockedBadges.removeFirst()
                if vm.newlyUnlockedBadges.isEmpty {
                    vm.showBadgeUnlock = false
                }
            }
            .transition(.scale.combined(with: .opacity))
            .zIndex(99)
        }
    }
}
