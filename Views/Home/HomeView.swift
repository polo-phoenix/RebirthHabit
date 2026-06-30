import SwiftUI

struct HomeView: View {
    @State private var allCompletionDates: [Date] = []
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PeakFocusZonesWidget(allCompletionDates: allCompletionDates)
                    WeeklyRhythmWidget(allCompletionDates: allCompletionDates)
                }
                .padding()
            }
            .navigationTitle("Home")
            .onAppear {
                loadAllCompletionDates()
            }
        }
    }
    
    func loadAllCompletionDates() {
        var dates: [Date] = []
        
        if let habitData = UserDefaults.standard.data(forKey: "savedHabits"),
           let habits = try? JSONDecoder().decode([Habit].self, from: habitData) {
            for habit in habits {
                dates.append(contentsOf: habit.completedDates)
            }
        }
        
        if let taskData = UserDefaults.standard.data(forKey: "savedTasks"),
           let tasks = try? JSONDecoder().decode([Task].self, from: taskData) {
            for task in tasks {
                if let completedAt = task.completedAt {
                    dates.append(completedAt)
                }
            }
        }
        
        self.allCompletionDates = dates
    }
}
