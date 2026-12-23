import Foundation
import SwiftData

/// Container in-memory cho SwiftUI Preview. Dùng: `.modelContainer(PreviewData.container)`.
enum PreviewData {
    static let container: ModelContainer = {
        do {
            let container = try AppModelContainer.make(inMemory: true)
            SampleData.insert(into: container.mainContext)
            return container
        } catch {
            fatalError("Không tạo được container cho Preview: \(error)")
        }
    }()

    static let emptyContainer: ModelContainer = {
        do {
            return try AppModelContainer.make(inMemory: true)
        } catch {
            fatalError("Không tạo được container cho Preview: \(error)")
        }
    }()

    static var course: Course {
        let courses = (try? container.mainContext.fetch(FetchDescriptor<Course>(sortBy: [SortDescriptor(\.name)]))) ?? []
        return courses.first ?? Course(name: "Lập trình iOS")
    }

    static var assignment: Assignment {
        let assignments = (try? container.mainContext.fetch(FetchDescriptor<Assignment>(sortBy: [SortDescriptor(\.dueDate)]))) ?? []
        return assignments.first ?? Assignment(title: "Báo cáo Lab 3", dueDate: .now)
    }
}
