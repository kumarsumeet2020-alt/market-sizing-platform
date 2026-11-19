import SwiftUI

struct StageMapView: View {
    @Environment(AppViewModel.self) private var vm
    let onSelectStage: (Stage) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(Array(vm.stages.enumerated()), id: \.element.id) { index, stage in
                    HStack(spacing: 0) {
                        StageNodeView(
                            stage: stage,
                            isUnlocked: vm.stageIsUnlocked(stage),
                            isCompleted: vm.stageIsCompleted(stage),
                            stars: vm.progress.stageStars[stage.id] ?? 0,
                            onTap: { onSelectStage(stage) }
                        )

                        if index < vm.stages.count - 1 {
                            ConnectorView(isCompleted: vm.stageIsCompleted(stage))
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
    }
}

private struct StageNodeView: View {
    let stage: Stage
    let isUnlocked: Bool
    let isCompleted: Bool
    let stars: Int
    let onTap: () -> Void

    @State private var pulsing = false

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 10) {
                // Stars above
                HStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < stars ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundColor(i < stars ? Color(hex: "F59E0B") : Color.white.opacity(0.2))
                    }
                }
                .frame(height: 14)

                // Main circle
                ZStack {
                    Circle()
                        .fill(
                            isCompleted
                            ? LinearGradient(colors: [stage.color, stage.color.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : isUnlocked
                            ? LinearGradient(colors: [Color(hex: "1A1A2E"), Color(hex: "0D0D1A")], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : LinearGradient(colors: [Color(hex: "111118"), Color(hex: "0A0A10")], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 72, height: 72)
                        .overlay(
                            Circle()
                                .stroke(
                                    isCompleted ? stage.color : isUnlocked ? stage.color.opacity(0.5) : Color.white.opacity(0.1),
                                    lineWidth: isUnlocked && !isCompleted ? 2 : 1.5
                                )
                        )
                        .shadow(color: isCompleted ? stage.color.opacity(0.4) : .clear, radius: 12)

                    if isUnlocked && !isCompleted {
                        Circle()
                            .stroke(stage.color.opacity(pulsing ? 0 : 0.3), lineWidth: 8)
                            .frame(width: 80, height: 80)
                            .scaleEffect(pulsing ? 1.15 : 1)
                            .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulsing)
                    }

                    if isUnlocked {
                        Image(systemName: isCompleted ? "checkmark" : stage.icon)
                            .font(.system(size: isCompleted ? 26 : 24, weight: .bold))
                            .foregroundColor(isCompleted ? .white : stage.color)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.2))
                    }
                }

                // Stage number + name
                VStack(spacing: 2) {
                    Text("Stage \(stage.number)")
                        .font(.caption2.bold())
                        .foregroundColor(isUnlocked ? stage.color : .white.opacity(0.2))
                    Text(stage.title)
                        .font(.caption2)
                        .foregroundColor(isUnlocked ? .white.opacity(0.8) : .white.opacity(0.2))
                        .multilineTextAlignment(.center)
                        .frame(width: 80)
                        .lineLimit(2)
                }
            }
        }
        .disabled(!isUnlocked)
        .onAppear {
            if isUnlocked && !isCompleted { pulsing = true }
        }
    }
}

private struct ConnectorView: View {
    let isCompleted: Bool

    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(width: 40, height: 3)

            Rectangle()
                .fill(
                    LinearGradient(colors: [Color(hex: "8B5CF6"), Color(hex: "8B5CF6").opacity(0)],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .frame(width: isCompleted ? 40 : 0, height: 3)
                .animation(.easeInOut(duration: 0.5), value: isCompleted)
        }
        .offset(y: -32) // align with circles
    }
}
