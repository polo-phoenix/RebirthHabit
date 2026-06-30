import SwiftUI
import Charts

struct WeekdayCount: Identifiable {
    let id = UUID()
    let weekday: Int
    let label: String
    let count: Int
}

struct WeeklyRhythmWidget: View {
    var allCompletionDates: [Date]
    
    let shortLabels = ["", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    let fullNames = ["", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    
    var weeklyData: [WeekdayCount] {
        let calendar = Calendar.current
        var counts = [Int: Int]()
        for date in allCompletionDates {
            let weekday = calendar.component(.weekday, from: date)
            counts[weekday, default: 0] += 1
        }
        return (1...7).map { WeekdayCount(weekday: $0, label: shortLabels[$0], count: counts[$0] ?? 0) }
    }
    
    var rhythmLabel: String {
        guard let maxEntry = weeklyData.max(by: { $0.count < $1.count }), maxEntry.count > 0 else {
            return "Complete a task or habit to see your rhythm"
        }
        return "Most productive on \(fullNames[maxEntry.weekday])s"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.teal)
                Text("Weekly rhythm")
                    .font(.headline)
            }
            
            if allCompletionDates.isEmpty {
                Text("Complete a few tasks or habits to see your weekly pattern")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.vertical, 24)
            } else {
                let maxCount = weeklyData.map(\.count).max() ?? 0
                Chart(weeklyData) { item in
                    BarMark(
                        x: .value("Day", item.label),
                        y: .value("Count", item.count)
                    )
                    .foregroundStyle(item.count == maxCount && maxCount > 0 ? Color.teal : Color.teal.opacity(0.35))
                    .cornerRadius(4)
                }
                .frame(height: 120)
                
                Text(rhythmLabel)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .cornerRadius(12)
    }
}
