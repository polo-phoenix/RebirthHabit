import SwiftUI
import Charts

struct HourlyCount: Identifiable {
    let id = UUID()
    let hour: Int
    let count: Int
}

struct PeakFocusZonesWidget: View {
    var allCompletionDates: [Date]
    
    var hourlyData: [HourlyCount] {
        let calendar = Calendar.current
        var counts = [Int: Int]()
        for date in allCompletionDates {
            let hour = calendar.component(.hour, from: date)
            counts[hour, default: 0] += 1
        }
        return (0..<24).map { HourlyCount(hour: $0, count: counts[$0] ?? 0) }
    }
    
    var peakLabel: String {
        guard let maxEntry = hourlyData.max(by: { $0.count < $1.count }), maxEntry.count > 0 else {
            return "Complete a task or habit to see your pattern"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        let date = Calendar.current.date(bySettingHour: maxEntry.hour, minute: 0, second: 0, of: Date()) ?? Date()
        return "Most active around \(formatter.string(from: date))"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.purple)
                Text("Peak focus zones")
                    .font(.headline)
            }
            
            if allCompletionDates.isEmpty {
                Text("Complete a few tasks or habits to see your peak hours")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.vertical, 24)
            } else {
                let maxCount = hourlyData.map(\.count).max() ?? 0
                Chart(hourlyData) { item in
                    BarMark(
                        x: .value("Hour", item.hour),
                        y: .value("Count", item.count)
                    )
                    .foregroundStyle(item.count == maxCount && maxCount > 0 ? Color.purple : Color.purple.opacity(0.35))
                    .cornerRadius(3)
                }
                .frame(height: 120)
                .chartXAxis {
                    AxisMarks(values: [0, 6, 12, 18, 23]) { value in
                        if let hour = value.as(Int.self) {
                            AxisValueLabel(hourLabel(hour))
                        }
                    }
                }
                
                Text(peakLabel)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .cornerRadius(12)
    }
    
    func hourLabel(_ hour: Int) -> String {
        switch hour {
        case 0: return "12am"
        case 6: return "6am"
        case 12: return "12pm"
        case 18: return "6pm"
        case 23: return "11pm"
        default: return "\(hour)"
        }
    }
}
