import SwiftUI

struct SettingsView: View {
    @Environment(AppViewModel.self) private var vm
    @State private var showResetAlert = false
    @State private var showResetOnboarding = false

    var body: some View {
        NavigationStack {
            List {
                Section("About") {
                    settingsRow(icon: "brain", color: "8B5CF6", title: "First Principles", subtitle: "Version 1.0")
                    settingsRow(icon: "person.fill", color: "3B82F6", title: "Level", subtitle: "\(vm.progress.level) — \(vm.levelTitle)")
                    settingsRow(icon: "bolt.fill", color: "F59E0B", title: "Total XP", subtitle: "\(vm.progress.xp) XP")
                }
                .listRowBackground(Color(hex: "1A1A2E"))

                Section("Progress") {
                    Button {
                        withAnimation { showResetOnboarding = true }
                    } label: {
                        Label("Replay Onboarding", systemImage: "arrow.counterclockwise")
                            .foregroundColor(.white)
                    }

                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Label("Reset All Progress", systemImage: "trash")
                    }
                }
                .listRowBackground(Color(hex: "1A1A2E"))

                Section("Learning Tips") {
                    tipRow(number: "1", tip: "Practice first-principles thinking daily by questioning one assumption you hold.")
                    tipRow(number: "2", tip: "Apply the 5 Whys to a real problem in your life or work this week.")
                    tipRow(number: "3", tip: "Before solving a problem, write down what you know is true vs. what you assume.")
                }
                .listRowBackground(Color(hex: "1A1A2E"))
            }
            .scrollContentBackground(.hidden)
            .background(Color(hex: "0A0A0F"))
            .navigationTitle("Settings")
            .preferredColorScheme(.dark)
        }
        .alert("Reset All Progress?", isPresented: $showResetAlert) {
            Button("Reset", role: .destructive) { vm.resetProgress() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will delete all your XP, badges, and completed lessons. This cannot be undone.")
        }
        .fullScreenCover(isPresented: $showResetOnboarding) {
            OnboardingView()
        }
    }

    private func settingsRow(icon: String, color: String, title: String, subtitle: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(Color(hex: color))
                .frame(width: 24)
            VStack(alignment: .leading) {
                Text(title).foregroundColor(.white)
                Text(subtitle).font(.caption).foregroundColor(.white.opacity(0.5))
            }
        }
    }

    private func tipRow(number: String, tip: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.caption.bold())
                .foregroundColor(Color(hex: "8B5CF6"))
                .frame(width: 20, height: 20)
                .background(Color(hex: "8B5CF6").opacity(0.15))
                .clipShape(Circle())
            Text(tip)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
