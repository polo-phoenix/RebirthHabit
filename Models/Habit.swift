import Foundation

enum HabitFrequency: String, Codable, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
}

struct Habit: Identifiable, Codable {
    var id = UUID()
    var title: String
    var frequency: HabitFrequency = .daily
    var createdDate: Date = Date()
    var completedDates: [Date] = []

    init(title: String, frequency: HabitFrequency = .daily) {
        self.title = title
        self.frequency = frequency
    }

    var isCompletedForCurrentPeriod: Bool {
        let calendar = Calendar.current
        if frequency == .daily {
            return completedDates.contains { calendar.isDateInToday($0) }
        } else {
            guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start else { return false }
            return completedDates.contains { $0 >= weekStart }
        }
    }

    var currentStreak: Int {
        let calendar = Calendar.current
        let sortedDates = completedDates
            .map { calendar.startOfDay(for: $0) }
            .sorted(by: >)

        guard !sortedDates.isEmpty else { return 0 }

        var streak = 0
        var expectedDate = calendar.startOfDay(for: Date())

        if !sortedDates.contains(expectedDate) {
            expectedDate = calendar.date(byAdding: .day, value: -1, to: expectedDate) ?? expectedDate
        }

        for date in sortedDates {
            if calendar.isDate(date, inSameDayAs: expectedDate) {
                streak += 1
                expectedDate = calendar.date(byAdding: .day, value: -1, to: expectedDate) ?? expectedDate
            } else if date < expectedDate {
                break
            }
        }

        return streak
    }

    var longestStreak: Int {
        let calendar = Calendar.current
        let sortedDates = completedDates
            .map { calendar.startOfDay(for: $0) }
            .sorted()

        guard !sortedDates.isEmpty else { return 0 }

        var longest = 1
        var current = 1

        for i in 1..<sortedDates.count {
            let previous = sortedDates[i - 1]
            let date = sortedDates[i]
            if let dayDiff = calendar.dateComponents([.day], from: previous, to: date).day, dayDiff == 1 {
                current += 1
                longest = max(longest, current)
            } else if date != previous {
                current = 1
            }
        }

        return longest
    }

    // Returns a 7-element array (oldest → newest) indicating completion for each of the last 7 days
    var last7Days: [Bool] {
        let calendar = Calendar.current
        return (0..<7).reversed().map { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: Date()) else { return false }
            return completedDates.contains { calendar.isDate($0, inSameDayAs: day) }
        }
    }
}
