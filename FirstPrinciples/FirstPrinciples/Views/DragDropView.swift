import SwiftUI

struct DragDropView: View {
    let scenario: DragDropScenario
    let stageColor: Color
    let onComplete: (Int) -> Void

    @State private var assignments: [String: Bool?] = [:] // itemId -> isFundamentalFact (nil = unassigned)
    @State private var submitted = false
    @State private var score = 0

    private var allAssigned: Bool {
        scenario.items.allSatisfy { assignments[$0.id] != nil }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 20) {
                    // Instructions
                    Text(scenario.instructions)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    // Column headers
                    HStack(spacing: 12) {
                        ColumnHeader(title: "Fundamental Fact", icon: "checkmark.seal.fill", color: "10B981")
                        ColumnHeader(title: "Assumption", icon: "questionmark.circle.fill", color: "F59E0B")
                    }
                    .padding(.horizontal, 20)

                    // Items
                    ForEach(scenario.items) { item in
                        ItemCard(
                            item: item,
                            assignment: assignments[item.id] ?? nil,
                            isSubmitted: submitted,
                            onAssign: { isFact in
                                withAnimation(.spring(response: 0.3)) {
                                    assignments[item.id] = isFact
                                }
                            }
                        )
                        .padding(.horizontal, 20)
                    }

                    Spacer(minLength: 40)
                }
            }

            if submitted {
                VStack(spacing: 8) {
                    Text("\(score)% Correct")
                        .font(.title2.bold())
                        .foregroundColor(score >= 80 ? Color(hex: "10B981") : Color(hex: "F59E0B"))
                    Button(action: { onComplete(score) }) {
                        Text("Continue →")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(stageColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            } else {
                Button {
                    calculateScore()
                    submitted = true
                } label: {
                    Text(allAssigned ? "Submit Answers" : "Assign all items first")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(allAssigned ? stageColor : Color.gray.opacity(0.3))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(!allAssigned)
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
    }

    private func calculateScore() {
        let correct = scenario.items.filter { item in
            assignments[item.id] == item.isFundamentalFact
        }.count
        score = Int(Double(correct) / Double(scenario.items.count) * 100)
    }
}

private struct ColumnHeader: View {
    let title: String
    let icon: String
    let color: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(Color(hex: color))
            Text(title)
                .font(.caption.bold())
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(hex: color).opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(hex: color).opacity(0.3), lineWidth: 1))
    }
}

private struct ItemCard: View {
    let item: DragDropItem
    let assignment: Bool?
    let isSubmitted: Bool
    let onAssign: (Bool) -> Void

    var correctness: Bool? {
        guard isSubmitted, let a = assignment else { return nil }
        return a == item.isFundamentalFact
    }

    var body: some View {
        VStack(spacing: 10) {
            Text(item.text)
                .font(.subheadline)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            // Result badge when submitted
            if let correct = correctness {
                HStack(spacing: 4) {
                    Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                    Text(correct ? "Correct!" : "Should be: \(item.isFundamentalFact ? "Fundamental Fact" : "Assumption")")
                }
                .font(.caption.bold())
                .foregroundColor(correct ? Color(hex: "10B981") : Color(hex: "EF4444"))
            }

            // Assignment buttons
            HStack(spacing: 8) {
                AssignButton(
                    label: "Fact",
                    icon: "checkmark.seal.fill",
                    color: "10B981",
                    isSelected: assignment == true,
                    isDisabled: isSubmitted
                ) { onAssign(true) }

                AssignButton(
                    label: "Assumption",
                    icon: "questionmark.circle.fill",
                    color: "F59E0B",
                    isSelected: assignment == false,
                    isDisabled: isSubmitted
                ) { onAssign(false) }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: "1A1A2E"))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            correctness == true ? Color(hex: "10B981").opacity(0.5) :
                            correctness == false ? Color(hex: "EF4444").opacity(0.5) :
                            Color.white.opacity(0.08),
                            lineWidth: 1.5
                        )
                )
        )
    }
}

private struct AssignButton: View {
    let label: String
    let icon: String
    let color: String
    let isSelected: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
                    .font(.caption.bold())
            }
            .foregroundColor(isSelected ? .white : Color(hex: color))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color(hex: color) : Color(hex: color).opacity(0.1))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color(hex: color).opacity(0.4), lineWidth: 1))
        }
        .disabled(isDisabled)
        .frame(maxWidth: .infinity)
    }
}
