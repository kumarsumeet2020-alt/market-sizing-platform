import SwiftUI

struct XPBarView: View {
    @Environment(AppViewModel.self) private var vm
    @State private var animatedProgress: Double = 0

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.caption)
                        .foregroundColor(Color(hex: "8B5CF6"))
                    Text("Level \(vm.progress.level) — \(vm.levelTitle)")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                }
                Spacer()
                if vm.progress.level < 10 {
                    Text("\(vm.progress.xpProgressInLevel) / \(vm.progress.xpNeededForNextLevel) XP")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                } else {
                    Text("Max Level!")
                        .font(.caption.bold())
                        .foregroundColor(Color(hex: "F59E0B"))
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background track
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 10)

                    // Fill
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "8B5CF6"), Color(hex: "A78BFA"), Color(hex: "6D28D9")],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * animatedProgress, height: 10)
                        .animation(.spring(response: 0.8, dampingFraction: 0.7), value: animatedProgress)

                    // Shine
                    Capsule()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: geo.size.width * animatedProgress * 0.4, height: 4)
                        .offset(x: 4, y: -2)
                        .opacity(animatedProgress > 0 ? 1 : 0)
                }
            }
            .frame(height: 10)
        }
        .onAppear {
            animatedProgress = min(vm.progress.progressFraction, 1.0)
        }
        .onChange(of: vm.progress.xp) { _, _ in
            withAnimation {
                animatedProgress = min(vm.progress.progressFraction, 1.0)
            }
        }
    }
}
