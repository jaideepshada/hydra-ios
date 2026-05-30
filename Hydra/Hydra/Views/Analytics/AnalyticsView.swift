import SwiftUI
import SwiftData
import Charts

struct AnalyticsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = AnalyticsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HStack(spacing: 12) {
                        StatCard(title: "Average", value: "\(viewModel.averageML) ml", icon: "chart.line.uptrend.xyaxis")
                        StatCard(title: "Goals Hit", value: "\(viewModel.goalHitDays)", icon: "target")
                    }

                    StatCard(title: "Best Day", value: "\(viewModel.bestDayML) ml", icon: "trophy.fill")

                    if viewModel.dailyStats.isEmpty {
                        EmptyStateView(
                            title: "Not enough data",
                            message: "Log water for a few days to see your trends.",
                            systemImage: "chart.bar"
                        )
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Last 14 Days")
                                .font(.headline)

                            Chart(viewModel.dailyStats) { stat in
                                BarMark(
                                    x: .value("Day", stat.date, unit: .day),
                                    y: .value("ML", stat.totalML)
                                )
                                .foregroundStyle(stat.goalMet ? Color.teal : Color.blue.opacity(0.7))
                            }
                            .frame(height: 220)
                            .chartYAxisLabel("ml")
                        }
                        .padding()
                        .background(.background, in: RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding()
            }
            .background(Color.hydraBackground)
            .navigationTitle("Analytics")
            .onAppear {
                viewModel.configure(modelContext: modelContext)
            }
        }
    }
}
