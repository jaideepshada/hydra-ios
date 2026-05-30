import SwiftUI

struct StudyModeBanner: View {
    let isEnabled: Bool
    let onToggle: () -> Void

    var body: some View {
        if isEnabled {
            HStack {
                Image(systemName: "book.fill")
                VStack(alignment: .leading, spacing: 2) {
                    Text("Study Mode Active")
                        .font(.subheadline.bold())
                    Text("Reminders every ~90 min: drink 500 ml + stretch")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Off", action: onToggle)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
            .padding()
            .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        }
    }
}

struct GoalCelebrationView: View {
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "party.popper.fill")
                .font(.system(size: 48))
                .foregroundStyle(.teal)
            Text("Goal reached!")
                .font(.title2.bold())
            Text("Great job staying hydrated today.")
                .foregroundStyle(.secondary)
            Button("Nice!") { isPresented = false }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
        }
        .padding(24)
        .presentationDetents([.medium])
    }
}
