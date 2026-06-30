import SwiftUI

struct TasksView: View {
    @State private var tasks: [Task] = []
    @State private var newTaskTitle: String = ""
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationStack {
            VStack {
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .padding()
                
                HStack {
                    TextField("Enter task...", text: $newTaskTitle)
                        .textFieldStyle(.roundedBorder)
                        .padding()
                    
                    Button(action: addTask) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                    .padding()
                }
                
                if filteredTasks.isEmpty {
                    VStack {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No tasks for this day")
                            .foregroundColor(.gray)
                    }
                    .frame(maxHeight: .infinity, alignment: .center)
                } else {
                    List {
                        ForEach($tasks) { $task in
                            if Calendar.current.isDate(task.date, inSameDayAs: selectedDate) {
                                HStack {
                                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(task.isCompleted ? .green : .gray)
                                        .onTapGesture {
                                            task.isCompleted.toggle()
                                            task.completedAt = task.isCompleted ? Date() : nil
                                            saveTasks()
                                        }
                                    
                                    Text(task.title)
                                        .strikethrough(task.isCompleted, color: .gray)
                                        .foregroundColor(task.isCompleted ? .gray : .black)
                                    
                                    Spacer()
                                    
                                    Button(action: { deleteTask(task) }) {
                                        Image(systemName: "trash")
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Daily Tasks")
            .onAppear {
                loadTasks()
            }
        }
    }
    
    var filteredTasks: [Task] {
        tasks.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
    
    func addTask() {
        guard !newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let newTask = Task(title: newTaskTitle, date: selectedDate)
        tasks.append(newTask)
        newTaskTitle = ""
        saveTasks()
    }
    
    func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }
    
    func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: "savedTasks")
        }
    }
    
    func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: "savedTasks"),
           let decoded = try? JSONDecoder().decode([Task].self, from: data) {
            self.tasks = decoded
        }
    }
}

#Preview {
    TasksView()
}
