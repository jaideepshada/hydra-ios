import SwiftUI
import WidgetKit

struct HydraHomeWidgetView: View {
    let snapshot: WidgetSnapshot
    @Environment(\.widgetFamily) private var family

    private var progress: Double {
        guard snapshot.dailyGoalML > 0 else { return 0 }
        return Double(snapshot.todayTotalML) / Double(snapshot.dailyGoalML)
    }

    var body: some View {
        switch family {
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(spacing: 8) {
            Image(systemName: "drop.fill")
                .foregroundStyle(.blue)
            Text("\(snapshot.todayTotalML) ml")
                .font(.headline)
            Text("\(Int(progress * 100))%")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .containerBackground(for: .widget) {
            Color(.systemBackground)
        }
    }

    private var mediumView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Hydra")
                    .font(.headline)
                Text("\(snapshot.todayTotalML) / \(snapshot.dailyGoalML) ml")
                Text("Streak: \(snapshot.currentStreak) days")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Link(destination: URL(string: "hydra://add250")!) {
                Label("250 ml", systemImage: "plus")
                    .font(.caption.bold())
            }
            Link(destination: URL(string: "hydra://add500")!) {
                Label("500 ml", systemImage: "plus")
                    .font(.caption.bold())
            }
        }
        .padding()
        .containerBackground(for: .widget) {
            Color(.systemBackground)
        }
    }
}
