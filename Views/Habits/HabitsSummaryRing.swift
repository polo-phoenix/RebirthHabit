import SwiftUI

struct HabitsSummaryRing: View {
    var habits: [Habit]
    
    var completedToday: Int {
        habits.filter { $0.isCompletedForCurrentPeriod }.count
    }
    
    var progress: Double {
        habits.isEmpty ? 0 : Double(completedToday) / Double(habits.count)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.15), lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.orange, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut, value: progress)
                
                Text("\(Int(progress * 100))%")
                    .font(.caption)
                    .fontWeight(.bold)
            }
            .frame(width: 60, height: 60)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Today's progress")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text("\(completedToday) of \(habits.count) habits done")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}
