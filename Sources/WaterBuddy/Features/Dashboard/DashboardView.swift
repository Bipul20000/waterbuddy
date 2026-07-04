import SwiftUI
import Charts

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 20) {
            Text("Your Progress")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.top)

            // Circular progress ring
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 20)
                
                let fraction = min(Double(appState.todayCount) / Double(max(appState.dailyGoalGlasses, 1)), 1.0)
                Circle()
                    .trim(from: 0, to: CGFloat(fraction))
                    .stroke(Color.blue, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(), value: fraction)
                
                VStack {
                    Text("\(appState.todayCount) / \(appState.dailyGoalGlasses)")
                        .font(.title)
                        .fontWeight(.bold)
                    Text("Glasses")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 150, height: 150)

            // Streak
            Text("🔥 \(appState.currentStreak) day streak")
                .font(.headline)

            // Chart
            if #available(macOS 13.0, *) {
                Chart {
                    ForEach(sortedHistory, id: \.date) { item in
                        BarMark(
                            x: .value("Day", item.date, unit: .day),
                            y: .value("Glasses", item.count)
                        )
                        .foregroundStyle(Color.blue)
                        .cornerRadius(4)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { value in
                        AxisValueLabel(format: .dateTime.weekday(.short))
                    }
                }
                .frame(height: 120)
                .padding()
            } else {
                Text("Charts require macOS 13+")
            }

            Spacer()
        }
        .frame(width: 320, height: 420)
    }
    
    private var sortedHistory: [(date: Date, count: Int)] {
        appState.last7DaysHistory.map { (date: $0.key, count: $0.value) }
            .sorted(by: { $0.date < $1.date })
    }
}
