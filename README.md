# StudyMate

Ứng dụng iOS giúp sinh viên quản lý **thời khóa biểu**, **deadline bài tập** và **tập trung học bằng Pomodoro**, kèm thống kê, widget và Live Activity.

> Dự án portfolio cho vị trí **iOS Developer Intern**, được xây dựng từng bước theo [lộ trình phát triển](docs/ROADMAP.md).

<p align="center">
  <img src="docs/design/screens/01-today.png" width="200" alt="Hôm nay">
  <img src="docs/design/screens/02-schedule.png" width="200" alt="Lịch học">
  <img src="docs/design/screens/04-assignments.png" width="200" alt="Bài tập">
  <img src="docs/design/screens/06-focus.png" width="200" alt="Tập trung">
</p>

*Ảnh trên là bản thiết kế. Khi hoàn thiện sẽ thay bằng ảnh chụp app thật.*

## Tính năng

| Tính năng | Trạng thái |
|---|---|
| Khung app, Design System, điều hướng 5 tab | ✅ Bước 0 |
| Lưu dữ liệu bằng SwiftData | ✅ Bước 1 |
| Thời khóa biểu (ngày / tuần) | ⏳ Bước 2 |
| Bài tập & deadline: thêm, sửa, lọc, tìm kiếm | ⏳ Bước 3 |
| Thông báo nhắc giờ học và deadline | ⏳ Bước 4 |
| Đồng hồ Pomodoro | ⏳ Bước 5 |
| Màn hình tổng quan “Hôm nay” | ⏳ Bước 6 |
| Thống kê bằng Swift Charts | ⏳ Bước 7 |
| Câu trích dẫn từ API (async/await) | ⏳ Bước 8 |
| Cài đặt | ⏳ Bước 9 |
| Widget màn hình chính | ⏳ Bước 10 |
| Live Activity & Dynamic Island | ⏳ Bước 11 |
| Đa ngôn ngữ, Accessibility, App Icon | ⏳ Bước 12 |
| CI, kiểm thử, phát hành TestFlight | ⏳ Bước 13 |

## Công nghệ

- **Swift 5**, **SwiftUI**, iOS 17+
- **Kiến trúc MVVM** với `@Observable`
- **SwiftData** để lưu dữ liệu trên máy
- **Swift Charts**, **WidgetKit**, **ActivityKit**, **UserNotifications**
- **Swift Testing** cho unit test
- Không dùng thư viện bên thứ ba

## Chạy dự án

Yêu cầu: macOS và **Xcode 26** trở lên.

```bash
git clone <repo-url>
cd StudyMate
open StudyMate.xcodeproj
```

Chọn scheme **StudyMate**, chọn một simulator (ví dụ iPhone 17 Pro) rồi nhấn **⌘R**. Nhấn **⌘U** để chạy test.

Chạy từ dòng lệnh:

```bash
xcodebuild -project StudyMate.xcodeproj -scheme StudyMate \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```

## Tài liệu

| Tài liệu | Nội dung |
|---|---|
| [docs/ROADMAP.md](docs/ROADMAP.md) | Lộ trình 14 bước, mục tiêu và tiêu chí hoàn thành từng bước |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Kiến trúc, cấu trúc thư mục, mô hình dữ liệu |
| [docs/DESIGN.md](docs/DESIGN.md) | Design System và đặc tả UI từng màn hình |
| [docs/CONVENTIONS.md](docs/CONVENTIONS.md) | Quy ước code, Git và commit |
| [docs/steps/](docs/steps) | Hướng dẫn chi tiết cho từng bước đã hoàn thành |
