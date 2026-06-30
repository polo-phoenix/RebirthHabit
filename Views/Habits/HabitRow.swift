import SwiftUI

struct HabitRow: View {
    @Binding var habit: Habit
    var onToggle: () -> Void

    let dayLabels = ["S", "M", "T", "W", "T", "F", "S"]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.title)
                        .font(.headline)

                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                        Text("\(habit.currentStreak) day streak")
                            .font(.caption)
                            .foregroundColor(.gray)

                        if habit.longestStreak > habit.currentStreak {
                            Text("· best: \(habit.longestStreak)")
                                .font(.caption)
                                .foregroundColor(.gray.opacity(0.7))
                        }
                    }
                }

                Spacer()

                Button(action: onToggle) {
                    Image(systemName: habit.isCompletedForCurrentPeriod ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(habit.isCompletedForCurrentPeriod ? .green : .gray)
                }
            }

            HStack(spacing: 6) {
                ForEach(Array(habit.last7Days.enumerated()), id: \.offset) { index, completed in
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(completed ? Color.orange : Color.gray.opacity(0.15))
                            .frame(width: 28, height: 28)
                        Text(dayLabels[index])
                            .font(.system(size: 9))
                            .foregroundColor(.gray)
                    }
                }
                Spacer()
            }
        }
        .padding(.vertical, 6)
    }
}
