import SwiftUI

struct HabitsView: View {
    @State private var habits: [Habit] = []
    @State private var newHabitTitle: String = ""
    @State private var selectedFrequency: HabitFrequency = .daily
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationStack {
            VStack {
                if !habits.isEmpty {
                    HabitsSummaryRing(habits: habits)
                        .padding(.top, 8)
                }
                
                if habits.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "flame")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No habits yet")
                            .foregroundColor(.gray)
                        Text("Tap + to start building a streak")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(maxHeight: .infinity, alignment: .center)
                } else {
                    List {
                        ForEach($habits) { $habit in
                            HabitRow(habit: $habit, onToggle: {
                                toggleHabit(&habit)
                            })
                        }
                        .onDelete(perform: deleteHabit)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Habits")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                addHabitSheet
            }
            .onAppear {
                loadHabits()
            }
        }
    }
    
    var addHabitSheet: some View {
        NavigationStack {
            Form {
                TextField("Habit name", text: $newHabitTitle)
                Picker("Frequency", selection: $selectedFrequency) {
                    ForEach(HabitFrequency.allCases, id: \.self) { freq in
                        Text(freq.rawValue).tag(freq)
                    }
                }
            }
            .navigationTitle("New Habit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAddSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addHabit()
                        showingAddSheet = false
                    }
                    .disabled(newHabitTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    func addHabit() {
        let habit = Habit(title: newHabitTitle, frequency: selectedFrequency)
        habits.append(habit)
        newHabitTitle = ""
        saveHabits()
    }
    
    func toggleHabit(_ habit: inout Habit) {
        if habit.isCompletedForCurrentPeriod {
            let calendar = Calendar.current
            habit.completedDates.removeAll { calendar.isDateInToday($0) }
        } else {
            habit.completedDates.append(Date())
        }
        saveHabits()
    }
    
    func deleteHabit(at offsets: IndexSet) {
        habits.remove(atOffsets: offsets)
        saveHabits()
    }
    
    func saveHabits() {
        if let encoded = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(encoded, forKey: "savedHabits")
        }
    }
    
    func loadHabits() {
        if let data = UserDefaults.standard.data(forKey: "savedHabits"),
           let decoded = try? JSONDecoder().decode([Habit].self, from: data) {
            self.habits = decoded
        }
    }
}
