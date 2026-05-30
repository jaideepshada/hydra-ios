import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appSettings: AppSettings
    @StateObject private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    StudyModeBanner(isEnabled: viewModel.studyModeEnabled) {
                        viewModel.toggleStudyMode()
                    }

                    VStack(spacing: 8) {
                        ProgressRingView(progress: viewModel.progress, lineWidth: 16)
                            .frame(width: 180, height: 180)
                            .overlay {
                                VStack(spacing: 4) {
                                    Text("\(viewModel.todayTotalML)")
                                        .font(.system(size: 36, weight: .bold, design: .rounded))
                                    Text("of \(viewModel.dailyGoalML) ml")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }

                        if viewModel.remainingML > 0 {
                            Text("\(viewModel.remainingML) ml to go")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Daily goal complete!")
                                .font(.subheadline.bold())
                                .foregroundStyle(.teal)
                        }
                    }
                    .padding(.top, 8)

                    HStack(spacing: 12) {
                        StatCard(title: "Streak", value: "\(viewModel.currentStreak) days", icon: "flame.fill")
                        StatCard(title: "Entries", value: "\(viewModel.todayEntries.count)", icon: "list.bullet")
                    }

                    QuickAddSection { amount in
                        viewModel.quickAdd(amountML: amount)
                    }

                    TodayLogSection(entries: viewModel.todayEntries) { entry in
                        viewModel.deleteEntry(entry)
                    }
                }
                .padding()
            }
            .background(Color.hydraBackground)
            .navigationTitle("Hydra")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.toggleStudyMode()
                    } label: {
                        Image(systemName: viewModel.studyModeEnabled ? "book.fill" : "book")
                    }
                }
            }
            .onAppear {
                viewModel.configure(modelContext: modelContext)
            }
            .sheet(isPresented: $appSettings.showGoalCelebration) {
                GoalCelebrationView(isPresented: $appSettings.showGoalCelebration)
            }
        }
    }
}
