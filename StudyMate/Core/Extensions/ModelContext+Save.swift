import OSLog
import SwiftData

extension ModelContext {
    /// Ghi ngay xuống đĩa. Autosave của SwiftData chạy trễ, nên nếu app bị tắt
    /// ngay sau khi người dùng bấm Lưu thì thay đổi có thể bị mất.
    func saveChanges() {
        do {
            try save()
        } catch {
            Logger(subsystem: "com.maimai.StudyMate", category: "persistence")
                .error("Không lưu được dữ liệu: \(error)")
        }
    }
}
