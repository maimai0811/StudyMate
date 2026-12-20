# Bước 0 – Khởi tạo dự án & Design System

## Mục tiêu

Dựng “bộ khung” cho toàn dự án trước khi viết tính năng:

- Project chạy được trên simulator, có sẵn target unit test.
- Cấu trúc thư mục rõ ràng, dễ mở rộng.
- Design System dùng chung để mọi màn hình nhất quán.
- Bản thiết kế UI làm chuẩn đối chiếu cho các bước sau.

## Đã làm

### 1. Project Xcode

| Thiết lập | Giá trị | Lý do |
|---|---|---|
| Deployment target | iOS 17.0 | Mức tối thiểu cho SwiftData và `@Observable`, vẫn chạy trên phần lớn iPhone hiện nay |
| Thiết bị | iPhone (dọc) + iPad | iPhone là chính, iPad chạy được |
| Swift | 5 + `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` | Cấu hình mặc định của Xcode 26, an toàn cho UI |
| Bundle ID | `com.maimai.StudyMate` | Đổi thành ID của bạn nếu cần ký app lên máy thật |
| Ngôn ngữ phát triển | Tiếng Việt | Bước 12 thêm tiếng Anh |
| Test | Swift Testing | Framework test mới của Apple, cú pháp gọn |

Project dùng **thư mục đồng bộ** (File System Synchronized Groups): chỉ cần tạo file trong đúng thư mục là Xcode tự thêm vào target.

Scheme `StudyMate` được **chia sẻ** (`xcshareddata`) để CI và người khác clone về dùng được ngay.

### 2. Cấu trúc thư mục

```
StudyMate/
├── App/              StudyMateApp, AppTab, RootTabView
├── Core/
│   ├── DesignSystem/ AppColor, Layout (Spacing, Radius)
│   ├── Components/   CardStyle, EmptyStateView, SectionHeader, TagChip,
│   │                 PrimaryButtonStyle, ProgressRing
│   └── Extensions/   Color+Hex
├── Features/         Today, Schedule, Assignments, Focus, Statistics, Settings
└── Resources/        Assets.xcassets (AppIcon, AccentColor)
StudyMateTests/       ColorHexTests
```

### 3. Design System

- `AppColor`: màu ngữ nghĩa (primary, background, surface, success, warning, danger…). Dựa trên màu hệ thống nên **tự hỗ trợ dark mode**.
- `CourseColor`: 8 màu cho môn học, mỗi màu có mã `hex` để lưu vào database ở Bước 1.
- `Spacing`, `Radius`: lưới 4pt.
- `AccentColor` trong Assets: indigo `#5856D6` (dark: `#5E5CE6`).

### 4. Component dùng chung

Mỗi component đều có `#Preview` để xem riêng trong Xcode Canvas:

```swift
Text("Nội dung").cardStyle()

EmptyStateView(title: "Chưa có môn học", systemImage: "calendar.badge.plus",
               message: "Thêm môn học đầu tiên.", actionTitle: "Thêm", action: {})

TagChip(text: "Lập trình iOS", color: CourseColor.blue.color)

ProgressRing(progress: 0.4) { Text("40%") }
```

### 5. Điều hướng

`AppTab` (enum) định nghĩa 5 tab với tên và icon; `RootTabView` duyệt qua `AppTab.allCases` để tạo `TabView`. Thêm hoặc bỏ tab chỉ cần sửa enum.

Mỗi tính năng có màn hình giữ chỗ dùng `EmptyStateView`, ghi rõ sẽ làm ở bước nào. Màn Hôm nay có nút cài đặt mở sheet `SettingsView`.

### 6. Thiết kế UI

10 màn hình trong `docs/design/`, mô tả chi tiết ở [DESIGN.md](../DESIGN.md).

## Kiểm tra

1. Mở `StudyMate.xcodeproj`, chọn simulator iPhone 17 Pro, nhấn **⌘R**: app hiện 5 tab, mỗi tab có màn hình giữ chỗ, tab Hôm nay mở được Cài đặt.
2. Nhấn **⌘U**: 7 test pass.
3. Đổi simulator sang dark mode (**⌘⇧A** trong Simulator): giao diện vẫn đọc tốt.

## Commit

Đây là commit đầu tiên của repo, **bạn tự thực hiện**:

```bash
cd StudyMate
git init -b main
git add .
git commit -m "chore: initial project setup"
```

Nếu muốn đẩy lên GitHub:

```bash
git remote add origin https://github.com/<username>/StudyMate.git
git push -u origin main
```

## Gợi ý trả lời khi phỏng vấn

- **Vì sao làm Design System từ đầu?** Để mọi màn hình dùng chung màu, khoảng cách và component, khi đổi thiết kế chỉ sửa một chỗ, và dark mode gần như không tốn công.
- **Vì sao chọn iOS 17?** SwiftData và Observation framework cần iOS 17, mà hai thứ này giúp code gọn hơn nhiều so với Core Data và `ObservableObject`.
- **Vì sao tab được định nghĩa bằng enum?** Toàn bộ thông tin của tab nằm một chỗ, compiler kiểm tra `switch` đủ trường hợp, sau này deep link từ thông báo hay widget sang tab chỉ cần một giá trị `AppTab`.

## Bước tiếp theo

[Bước 1 – Tầng dữ liệu (SwiftData)](../ROADMAP.md#bước-1--tầng-dữ-liệu-swiftdata)
