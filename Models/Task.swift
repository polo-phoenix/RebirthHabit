import Foundation

struct Task: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
    var date: Date
    var completedAt: Date? = nil
    
    init(title: String, date: Date = Date()) {
        self.title = title
        self.date = date
    }
}
