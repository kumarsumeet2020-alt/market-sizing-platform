import SwiftUI

struct OnboardingView: View {
    @Environment(AppViewModel.self) private var vm
    @State private var page = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "brain.head.profile",
            iconColor: "8B5CF6",
            title: "Think From First Principles",
            body: "The world's greatest innovators — Elon Musk, Aristotle, Richard Feynman — share one superpower: they don't accept the world as given. They reason from the ground up.",
            accent: "Used by the best minds in history"
        ),
        OnboardingPage(
            icon: "gamecontroller.fill",
            iconColor: "10B981",
            title: "Level Up Your Mind",
            body: "Earn XP, unlock badges, and climb from Novice to Grand Master across 5 progressive stages. Each stage builds real cognitive tools you'll use for life.",
            accent: "5 stages · 15 lessons · 10 levels"
        ),
        OnboardingPage(
            icon: "crown.fill",
            iconColor: "F59E0B",
            title: "Become Unstoppable",
            body: "When you can break any problem to its atoms and rebuild the solution from scratch, no challenge is too complex. Start your journey now.",
            accent: "Your first lesson takes 4 minutes"
        ),
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, p in
                        OnboardingPageView(page: p).tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(maxHeight: .infinity)

                // Page dots
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Circle()
                            .fill(i == page ? Color(hex: "8B5CF6") : Color.white.opacity(0.3))
                            .frame(width: i == page ? 10 : 6, height: i == page ? 10 : 6)
                            .animation(.spring(response: 0.3), value: page)
                    }
                }
                .padding(.bottom, 32)

                // CTA
                Button {
                    if page < pages.count - 1 {
                        withAnimation { page += 1 }
                    } else {
                        withAnimation {
                            vm.progress.hasCompletedOnboarding = true
                            vm.save()
                        }
                    }
                } label: {
                    Text(page < pages.count - 1 ? "Next" : "Start Learning")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(colors: [Color(hex: "8B5CF6"), Color(hex: "6D28D9")],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}

private struct OnboardingPage {
    let icon: String
    let iconColor: String
    let title: String
    let body: String
    let accent: String
}

private struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color(hex: page.iconColor).opacity(0.15))
                    .frame(width: 160, height: 160)
                Circle()
                    .fill(Color(hex: page.iconColor).opacity(0.08))
                    .frame(width: 200, height: 200)
                Image(systemName: page.icon)
                    .font(.system(size: 70))
                    .foregroundColor(Color(hex: page.iconColor))
                    .scaleEffect(appeared ? 1 : 0.3)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1), value: appeared)
            }

            VStack(spacing: 16) {
                Text(page.title)
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text(page.body)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Text(page.accent)
                    .font(.caption.bold())
                    .foregroundColor(Color(hex: page.iconColor))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Color(hex: page.iconColor).opacity(0.15))
                    .clipShape(Capsule())
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)
            .animation(.easeOut(duration: 0.5).delay(0.2), value: appeared)

            Spacer()
        }
        .onAppear { appeared = true }
        .onDisappear { appeared = false }
    }
}
