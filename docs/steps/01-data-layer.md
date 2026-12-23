# Bước 1 – Tầng dữ liệu (SwiftData)

## Mục tiêu

Định nghĩa toàn bộ dữ liệu của app và cách lưu trữ, trước khi làm bất kỳ màn hình nào. Các bước sau (Lịch học, Bài tập, Pomodoro, Thống kê) chỉ việc đọc/ghi các model này.

## Đã làm

| Commit | Nội dung |
|---|---|
| `feat(data): add time of day, weekday, priority and focus kind types` | Các kiểu giá trị dùng trong model |
| `feat(data): add SwiftData models` | `Course`, `ClassMeeting`, `Assignment`, `FocusSession` |
| `feat(data): configure model container and sample data` | `AppModelContainer`, `SampleData`, `PreviewData`, launch argument |
| `test(data): cover value types, models and delete rules` | 29 test case |

### 1. Kiểu giá trị (`Core/Models/`)

| Kiểu | Vai trò |
|---|---|
| `TimeOfDay` | Giờ trong ngày (không gắn ngày), lưu bằng số phút từ 0h. Có `formatted` (`09:30`), chuyển qua lại với `Date`. |
| `Weekday` | Thứ trong tuần. Raw value trùng `Calendar` (1 = CN, 2 = T2…), nên **“Thứ N” của tiếng Việt chính là raw value N**. Có `mondayFirst` để hiển thị tuần bắt đầu từ Thứ 2. |
| `Priority` | Thấp / Trung bình / Cao, raw value `Int` để so sánh và sắp xếp. |
| `FocusKind` | Tập trung / Nghỉ ngắn / Nghỉ dài. |

Màu của `Priority`, `FocusKind`, `Course` nằm trong `Core/DesignSystem/ModelStyle.swift`, **tách khỏi model** để model không phụ thuộc SwiftUI.

### 2. Model SwiftData

```mermaid
erDiagram
    Course ||--o{ ClassMeeting : "cascade"
    Course |o--o{ Assignment : "nullify"
    Course |o--o{ FocusSession : "nullify"
```

Một số quyết định đáng chú ý:

- **Enum lưu dưới dạng raw value** (`weekdayRaw`, `priorityRaw`, `kindRaw`) kèm computed property có kiểu rõ ràng (`weekday`, `priority`, `kind`). Lý do: `#Predicate` của SwiftData chỉ lọc được trên thuộc tính lưu trữ kiểu cơ bản.

  ```swift
  let friday = Weekday.friday.rawValue
  FetchDescriptor<ClassMeeting>(predicate: #Predicate { $0.weekdayRaw == friday })
  ```

- **Mọi thuộc tính đều có giá trị mặc định.** Khi sau này thêm thuộc tính mới, SwiftData tự migrate nhẹ (lightweight migration) mà không cần viết code chuyển đổi. Đây cũng là yêu cầu nếu muốn đồng bộ qua CloudKit.
- **Delete rule:** xóa môn học thì buổi học bị xóa theo (cascade), còn bài tập và phiên học được giữ lại, chỉ mất liên kết (nullify), để thống kê không bị sai.
- **Logic nhỏ đặt trong model** vì dùng ở nhiều nơi: `Assignment.isOverdue(now:)`, `setCompleted(_:at:)`, `Course.sortedMeetings`. Các hàm nhận `now` làm tham số để test được với thời gian cố định.

### 3. Lưu trữ (`Core/Persistence/`)

- `AppModelContainer.make(inMemory:)`: nơi duy nhất khai báo schema. App, Preview và test đều tạo container qua đây.
- `SampleData`: dữ liệu giống bản thiết kế (5 môn, 15 buổi, 7 bài tập, 20 phiên Pomodoro). Ngày giờ được tính **tương đối so với hôm nay**, nên lúc nào mở app cũng có lịch học hôm nay, có bài quá hạn và bài sắp tới.
- `PreviewData.container`: container in-memory có sẵn dữ liệu mẫu cho `#Preview`.

  ```swift
  #Preview {
      ScheduleView()
          .modelContainer(PreviewData.container)
  }
  ```

### 4. Launch argument

| Argument | Tác dụng | Mặc định trong scheme |
|---|---|---|
| `-seedSampleData` | Chèn dữ liệu mẫu nếu database trống | Bật |
| `-inMemoryStore` | Dùng database trong bộ nhớ, dữ liệu mất khi tắt app | Tắt |

Bật/tắt tại **Product → Scheme → Edit Scheme… → Run → Arguments**. Muốn xem trạng thái rỗng thì tắt `-seedSampleData` rồi xóa app khỏi simulator.

Khi chạy test, scheme **không** truyền các argument này (`shouldUseLaunchSchemeArgsEnv = NO`), để test không ghi dữ liệu mẫu vào database thật.

### 5. Test

| File | Kiểm tra |
|---|---|
| `TimeOfDayTests` | Tách giờ/phút, định dạng, giới hạn giá trị, chuyển đổi với `Date`, so sánh |
| `WeekdayTests` | Tên tiếng Việt, thứ tự tuần, đọc thứ từ ngày |
| `ModelTests` | Computed property, sắp xếp buổi học, quá hạn, hoàn thành |
| `PersistenceTests` | Lưu/đọc, delete rule, `#Predicate`, dữ liệu mẫu, không chèn trùng |

Mỗi test tự tạo một container in-memory riêng nên chạy song song không ảnh hưởng nhau. `TestSupport.calendar` cố định múi giờ `Asia/Ho_Chi_Minh` để kết quả giống nhau trên mọi máy.

> **Lưu ý:** phải giữ biến `container` sống suốt test. Nếu viết `let context = try makeContainer().mainContext`, container bị giải phóng ngay và context có thể crash.

## Kiểm tra

1. **⌘U**: 29 test case pass.
2. **⌘R**: app chạy bình thường. Màn hình vẫn là placeholder, nhưng database đã có dữ liệu mẫu (sẽ hiển thị từ Bước 2).
3. Mở Preview của `RootTabView`: chạy được với `PreviewData.container`.

## Gợi ý trả lời khi phỏng vấn

- **Vì sao chọn SwiftData thay vì Core Data?** Khai báo model bằng Swift thuần với `@Model`, không cần file `.xcdatamodeld`; tích hợp sẵn với SwiftUI qua `@Query` và `.modelContainer`. Đổi lại, SwiftData cần iOS 17 và một số tính năng còn hạn chế so với Core Data, ví dụ `#Predicate` không lọc trực tiếp được trên enum.
- **Vì sao lưu giờ học bằng số phút thay vì `Date`?** Buổi học lặp lại hằng tuần, không thuộc về một ngày cụ thể. Lưu `Date` sẽ kéo theo ngày, tháng, năm thừa và dễ lỗi khi đổi múi giờ hoặc giờ mùa hè.
- **Làm sao test code phụ thuộc thời gian?** Truyền `now` và `calendar` vào hàm thay vì gọi `Date()` bên trong, nên test dùng được thời điểm cố định.

## Bước tiếp theo

[Bước 2 – Lịch học](../ROADMAP.md#bước-2--lịch-học)
