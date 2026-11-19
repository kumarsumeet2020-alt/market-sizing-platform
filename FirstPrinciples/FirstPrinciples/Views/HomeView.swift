import SwiftUI

struct HomeView: View {
    @Environment(AppViewModel.self) private var vm
    @State private var selectedStage: Stage? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header card
                    headerCard

                    // XP Progress
                    XPBarView()
                        .padding(.horizontal, 20)

                    // Stage Map
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Your Journey")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)

                        StageMapView(onSelectStage: { stage in
                            selectedStage = stage
                        })
                    }

                    Spacer(minLength: 32)
                }
                .padding(.top, 16)
            }
            .background(Color(hex: "0A0A0F"))
            .navigationDestination(item: $selectedStage) { stage in
                StageDetailView(stage: stage)
            }
        }
    }

    private var headerCard: some View {
        HStack(spacing: 16) {
            // Level badge
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(colors: [Color(hex: "8B5CF6"), Color(hex: "6D28D9")],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 64, height: 64)
                    Text("\(vm.progress.level)")
                        .font(.title.bold())
                        .foregroundColor(.white)
                }
                Text(vm.levelTitle)
                    .font(.caption.bold())
                    .foregroundColor(Color(hex: "8B5CF6"))
            }

            // Stats
            VStack(alignment: .leading, spacing: 8) {
                Text("Welcome back!")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                Text(vm.levelTitle)
                    .font(.title2.bold())
                    .foregroundColor(.white)

                HStack(spacing: 16) {
                    statPill(icon: "flame.fill", value: "\(vm.progress.streak)", color: "F97316")
                    statPill(icon: "star.fill", value: "\(vm.totalStagesCompleted)/5", color: "F59E0B")
                    statPill(icon: "bolt.fill", value: "\(vm.progress.xp) XP", color: "8B5CF6")
                }
            }

            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E"))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(hex: "8B5CF6").opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal, 20)
    }

    private func statPill(icon: String, value: String, color: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(Color(hex: color))
            Text(value)
                .font(.caption.bold())
                .foregroundColor(.white)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(hex: color).opacity(0.15))
        .clipShape(Capsule())
    }
}
