import SwiftUI

struct QuickAddSection: View {
    let onAdd: (Int) -> Void
    @State private var showCustomSheet = false
    @State private var customAmount = 300

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Add")
                .font(.headline)

            HStack(spacing: 12) {
                QuickAddButton(amount: 250) { onAdd(250) }
                QuickAddButton(amount: 500) { onAdd(500) }
                Button {
                    showCustomSheet = true
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                        Text("Custom")
                            .font(.caption.bold())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
        }
        .sheet(isPresented: $showCustomSheet) {
            CustomAddSheet(amount: $customAmount) {
                onAdd(customAmount)
                showCustomSheet = false
            }
        }
    }
}

struct CustomAddSheet: View {
    @Binding var amount: Int
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Stepper("Amount: \(amount) ml", value: $amount, in: 50...2000, step: 50)
            }
            .navigationTitle("Custom Amount")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { onSave(); dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct TodayLogSection: View {
    let entries: [WaterEntry]
    let onDelete: (WaterEntry) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Log")
                .font(.headline)

            if entries.isEmpty {
                EmptyStateView(
                    title: "No entries yet",
                    message: "Tap a quick-add button to log your first drink.",
                    systemImage: "drop"
                )
            } else {
                ForEach(entries, id: \.persistentModelID) { entry in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(entry.amountML.formattedML)
                                .font(.body.bold())
                            Text(entry.timestamp, style: .time)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            onDelete(entry)
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}
