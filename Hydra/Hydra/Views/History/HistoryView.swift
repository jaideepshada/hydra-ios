import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var logs: [DailyLog] = []
    @State private var selectedLog: DailyLog?

    var body: some View {
        NavigationStack {
            Group {
                if logs.isEmpty {
                    EmptyStateView(
                        title: "No history yet",
                        message: "Your daily totals will appear here as you log water.",
                        systemImage: "calendar"
                    )
                } else {
                    List(logs, id: \.persistentModelID) { log in
                        Button {
                            selectedLog = log
                        } label: {
                            HistoryRow(log: log)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("History")
            .onAppear(perform: loadLogs)
            .sheet(item: $selectedLog) { log in
                DayDetailView(log: log)
            }
        }
    }

    private func loadLogs() {
        let service = HydrationService(modelContext: modelContext)
        logs = (try? service.dailyLogs(limit: 60)) ?? []
    }
}

private struct HistoryRow: View {
    let log: DailyLog

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(log.date, format: .dateTime.weekday(.wide).month().day())
                    .font(.headline)
                Text("\(log.totalML) / \(log.goalML) ml")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if log.goalMet {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.teal)
            }
        }
    }
}

struct DayDetailView: View {
    let log: DailyLog
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                ProgressRingView(
                    progress: Double(log.totalML) / Double(max(log.goalML, 1)),
                    lineWidth: 14
                )
                .frame(width: 140, height: 140)
                .overlay {
                    Text("\(Int((Double(log.totalML) / Double(max(log.goalML, 1))) * 100))%")
                        .font(.title2.bold())
                }

                VStack(spacing: 8) {
                    Text(log.date, format: .dateTime.weekday(.wide).month().day().year())
                        .font(.title3.bold())
                    Text("\(log.totalML) ml logged")
                    Text(log.goalMet ? "Goal met" : "Goal missed")
                        .foregroundStyle(log.goalMet ? .teal : .secondary)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Day Detail")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
