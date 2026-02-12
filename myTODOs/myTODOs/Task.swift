//
//  Task.swift
//  ModernTasks
//
//  IT8108 Re-Assessment - Unique Design
//

import Foundation

// MARK: - Priority Level
enum PriorityLevel: String, Codable {
    case urgent = "🔴 Urgent"
    case high = "🟠 High"
    case medium = "🟡 Medium"
    case low = "🟢 Low"
    
    var color: (red: Double, green: Double, blue: Double) {
        switch self {
        case .urgent: return (0.95, 0.20, 0.25)
        case .high: return (1.0, 0.60, 0.0)
        case .medium: return (1.0, 0.80, 0.0)
        case .low: return (0.20, 0.80, 0.40)
        }
    }
}

// MARK: - Task Category
enum TaskCategory: String, Codable, CaseIterable {
    case work = "💼 Work"
    case personal = "🏠 Personal"
    case shopping = "🛒 Shopping"
    case health = "❤️ Health"
    case study = "📚 Study"
    case other = "📌 Other"
}

// MARK: - Task Model
struct Task: Codable, Equatable {
    let id: UUID
    var title: String
    var notes: String?
    var isCompleted: Bool
    var priority: PriorityLevel
    var category: TaskCategory
    var dueDate: Date?
    var hasReminder: Bool
    var createdDate: Date
    
    init(id: UUID = UUID(),
         title: String,
         notes: String? = nil,
         isCompleted: Bool = false,
         priority: PriorityLevel = .medium,
         category: TaskCategory = .other,
         dueDate: Date? = nil,
         hasReminder: Bool = false,
         createdDate: Date = Date()) {
        self.id = id
        self.title = title
        self.notes = notes
        self.isCompleted = isCompleted
        self.priority = priority
        self.category = category
        self.dueDate = dueDate
        self.hasReminder = hasReminder
        self.createdDate = createdDate
    }
    
    var isOverdue: Bool {
        guard let dueDate = dueDate, !isCompleted else { return false }
        return dueDate < Date()
    }
    
    var isDueSoon: Bool {
        guard let dueDate = dueDate, !isCompleted else { return false }
        let daysDifference = Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 0
        return daysDifference <= 3 && daysDifference >= 0
    }
    
    static func == (lhs: Task, rhs: Task) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - Sample Data
extension Task {
    static func loadSampleTasks() -> [Task] {
        return [
            Task(title: "Complete mobile app project", 
                 notes: "Finish the iOS development assignment",
                 priority: .urgent,
                 category: .study,
                 dueDate: Calendar.current.date(byAdding: .day, value: 2, to: Date())),
            
            Task(title: "Buy groceries",
                 notes: "Milk, eggs, bread, vegetables",
                 priority: .medium,
                 category: .shopping,
                 dueDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())),
            
            Task(title: "Morning workout",
                 priority: .high,
                 category: .health,
                 dueDate: Calendar.current.date(byAdding: .hour, value: 16, to: Date())),
            
            Task(title: "Team meeting preparation",
                 notes: "Prepare slides and review agenda",
                 priority: .high,
                 category: .work,
                 dueDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()))
        ]
    }
}
