# Kiến trúc

## Tổng quan

StudyMate dùng **MVVM** trên nền SwiftUI:

```mermaid
flowchart LR
    View["View (SwiftUI)"] -->|gọi hành động| VM["ViewModel (@Observable)"]
    VM -->|state| View
    VM --> Services["Services (protocol)"]
    VM --> Store["SwiftData (ModelContext)"]
    Services --> System["Hệ thống: Notifications, URLSession, ActivityKit..."]
```

| Lớp | Trách nhiệm | Không được làm |
|---|---|---|
| **View** | Hiển thị state, nhận thao tác người dùng | Chứa logic nghiệp vụ, gọi API trực tiếp |
| **ViewModel** | Biến đổi dữ liệu thành state cho View, xử lý hành động | Tham chiếu tới View cụ thể, tự tạo Service thật bên trong |
| **Model** | Cấu trúc dữ liệu (`@Model` của SwiftData) | Chứa logic hiển thị |
| **Service** | Bọc framework hệ thống sau một `protocol` | Giữ state của màn hình |

Mỗi Service có một `protocol` để ViewModel phụ thuộc vào protocol chứ không phụ thuộc bản cài đặt thật. Nhờ vậy, khi test có thể truyền vào bản giả (mock).

**Khi nào không cần ViewModel?** Màn hình chỉ hiển thị dữ liệu từ `@Query` mà không có logic thì để View tự xử lý, tránh tạo lớp thừa. ViewModel chỉ xuất hiện khi có logic cần test (lọc, nhóm, tính toán, máy trạng thái).

## Cấu trúc thư mục

```
StudyMate/
├── StudyMate.xcodeproj
├── StudyMate/
│   ├── App/                    # Điểm khởi chạy, điều hướng gốc, launch argument
│   │   ├── StudyMateApp.swift
│   │   ├── AppTab.swift
│   │   ├── LaunchArguments.swift
│   │   └── RootTabView.swift
│   ├── Core/
│   │   ├── DesignSystem/       # Màu, khoảng cách, bo góc, màu của model
│   │   ├── Components/         # View dùng lại ở nhiều tính năng
│   │   ├── Extensions/         # Color+Hex, Calendar+Week, String+Search, ModelContext+Save
│   │   ├── Models/             # @Model SwiftData và kiểu giá trị
│   │   ├── Persistence/        # AppModelContainer, SampleData, PreviewData
│   │   └── Services/           # Notification, Quote...      (Bước 4, 8)
│   ├── Features/
│   │   ├── Today/
│   │   ├── Schedule/
│   │   ├── Assignments/
│   │   ├── Focus/
│   │   ├── Statistics/
│   │   └── Settings/
│   └── Resources/
│       └── Assets.xcassets
├── StudyMateTests/             # Unit test (Swift Testing)
├── StudyMateWidget/            # Widget + Live Activity       (Bước 10, 11)
└── docs/
```

Mỗi thư mục trong `Features/` chứa View và ViewModel của tính năng đó, ví dụ:

```
Features/Schedule/
├── ScheduleView.swift
├── ScheduleViewModel.swift
├── ScheduleMode.swift
├── Components/
│   ├── WeekStripView.swift
│   ├── ClassCardView.swift
│   ├── NowLineView.swift
│   ├── DayTimelineView.swift
│   └── WeekGridView.swift
└── CourseForm/
    ├── CourseFormView.swift
    ├── CourseFormViewModel.swift
    ├── MeetingDraft.swift
    ├── MeetingEditorRow.swift
    └── CourseColorPicker.swift
```

Project dùng **thư mục đồng bộ** của Xcode 16+ (*File System Synchronized Groups*): thêm file vào đúng thư mục trên ổ đĩa là Xcode tự nhận, không cần kéo thả vào project.

## Mô hình dữ liệu

Đã triển khai ở Bước 1 (`Core/Models/`). Enum được lưu bằng raw value (`weekdayRaw`, `priorityRaw`, `kindRaw`) để dùng được trong `#Predicate`; code bên ngoài dùng computed property có kiểu (`weekday`, `priority`, `kind`).

```mermaid
erDiagram
    Course ||--o{ ClassMeeting : "có (cascade)"
    Course |o--o{ Assignment : "thuộc (nullify)"
    Course |o--o{ FocusSession : "học cho (nullify)"

    Course {
        UUID id
        String name
        String code
        String teacher
        String room
        String colorHex
        Bool remindBeforeClass
        Int reminderMinutes
        Date createdAt
    }
    ClassMeeting {
        Int weekdayRaw "1 = CN ... 7 = T7 (theo Calendar)"
        Int startMinute "số phút từ 0h"
        Int endMinute
    }
    Assignment {
        UUID id
        String title
        String notes
        Date dueDate
        Int priorityRaw "0 thấp, 1 trung bình, 2 cao"
        Bool isCompleted
        Date completedAt
        Int reminderMinutes "nil = không nhắc"
        Date createdAt
    }
    FocusSession {
        Date startedAt
        Int durationSeconds
        String kindRaw "focus, shortBreak, longBreak"
    }
```

**Lý do thiết kế:**
- `ClassMeeting` lưu **thứ + số phút từ 0h** thay vì `Date`, vì buổi học lặp lại hằng tuần, không gắn với một ngày cụ thể.
- Màu môn học lưu dạng **hex** để dữ liệu không phụ thuộc vào enum trong code.
- Xóa môn học thì **xóa luôn buổi học** (cascade), nhưng **giữ lại bài tập và phiên học** (nullify) để thống kê không bị mất.
- Sau mỗi thao tác của người dùng, gọi `modelContext.saveChanges()` để **ghi ngay**, không chờ autosave (xem [Bước 3](steps/03-assignments.md#khó-khăn-mất-dữ-liệu-sau-khi-lưu)).

## Quản lý state

| Công cụ | Dùng khi |
|---|---|
| `@State` | State cục bộ của một View |
| `@Binding` / `@Bindable` | View con sửa state của View cha / sửa model `@Observable` |
| `@Observable` class | ViewModel |
| `@Environment` | Giá trị dùng chung toàn app: `modelContext`, cài đặt, các service |
| `@Query` | Đọc dữ liệu SwiftData trực tiếp trong View |
| `@AppStorage` | Cài đặt người dùng (Bước 9) |

## Concurrency

Project bật `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` (mặc định của Xcode 26): mọi code mặc định chạy trên main actor, an toàn cho UI. Việc nặng hoặc gọi mạng dùng `async/await` và đánh dấu `nonisolated` hay `@concurrent` khi cần chạy ngoài main thread.

## Kiểm thử

- Dùng **Swift Testing** (`import Testing`, `@Test`, `#expect`).
- Test tập trung vào ViewModel, Service và các hàm xử lý ngày giờ.
- Dữ liệu dùng `ModelContainer` in-memory; thời gian được inject (`now: Date`) để test ổn định.
- Đặt tên file test theo đối tượng được test: `ScheduleViewModelTests.swift`.
