# Lộ trình phát triển StudyMate

Tài liệu này là **kế hoạch tổng** của dự án. Mỗi bước là một đơn vị công việc độc lập: có mục tiêu, danh sách việc cần làm, kỹ năng thể hiện, tiêu chí hoàn thành và commit gợi ý. Làm xong bước nào thì đánh dấu ✅, viết hướng dẫn chi tiết vào `docs/steps/` và commit.

Bản thiết kế dùng để đối chiếu nằm ở [DESIGN.md](DESIGN.md) và `docs/design/screens/`.

## Tổng quan

| Bước | Tên | Màn hình đối chiếu | Ước lượng | Trạng thái |
|---|---|---|---|---|
| 0 | Khởi tạo dự án & Design System | Toàn bộ (khung) | 1 ngày | ✅ |
| 1 | Tầng dữ liệu (SwiftData) | – | 1–2 ngày | ✅ |
| 2 | Lịch học | 02, 03 | 3 ngày | ✅ |
| 3 | Bài tập & deadline | 04, 05 | 3 ngày | ✅ |
| 4 | Thông báo cục bộ | 03, 05 | 1–2 ngày | ⏳ |
| 5 | Pomodoro | 06 | 3 ngày | ⏳ |
| 6 | Tổng quan “Hôm nay” | 01 | 2 ngày | ⏳ |
| 7 | Thống kê (Swift Charts) | 07 | 2 ngày | ⏳ |
| 8 | Networking – câu trích dẫn | 01 | 1–2 ngày | ⏳ |
| 9 | Cài đặt | 08 | 1–2 ngày | ⏳ |
| 10 | Widget | 09 | 2–3 ngày | ⏳ |
| 11 | Live Activity & Dynamic Island | 09 | 2–3 ngày | ⏳ |
| 12 | Hoàn thiện: đa ngôn ngữ, Accessibility, Dark Mode, App Icon | 10 | 2 ngày | ⏳ |
| 13 | Kiểm thử, CI, phát hành | – | 2 ngày | ⏳ |

Tổng: khoảng **5–6 tuần** nếu làm bán thời gian.

Các bước 1–7 là **MVP**: làm xong là đủ để demo. Các bước 8–13 là phần nâng cao tạo điểm nhấn.

## Quy trình cho mỗi bước

1. Tạo branch: `git checkout -b feature/<tên-bước>` (ví dụ `feature/schedule`).
2. Đọc mục của bước đó trong file này và màn hình thiết kế tương ứng.
3. Code từng phần nhỏ, **mỗi phần một commit** theo [CONVENTIONS.md](CONVENTIONS.md).
4. Viết unit test cho logic (ViewModel, Service).
5. Chạy app và so sánh với ảnh thiết kế: bố cục, màu, khoảng cách, trạng thái rỗng, dark mode.
6. Kiểm tra lại các tiêu chí hoàn thành ở dưới.
7. Viết `docs/steps/NN-<tên>.md`: đã làm gì, vì sao, khó khăn, ảnh chụp màn hình.
8. Merge về `main`, cập nhật bảng trạng thái trong file này và trong `README.md`.

---

## Bước 0 – Khởi tạo dự án & Design System ✅

**Mục tiêu:** có một app chạy được, cấu trúc thư mục rõ ràng, bộ component dùng chung và bản thiết kế UI để đối chiếu.

**Việc đã làm:**
- Tạo project Xcode (app + unit test target), iOS 17+, bundle id `com.maimai.StudyMate`.
- Tạo cấu trúc thư mục `App / Core / Features / Resources`.
- Design System: `AppColor`, `CourseColor`, `Spacing`, `Radius`.
- Component: `cardStyle()`, `EmptyStateView`, `SectionHeader`, `TagChip`, `PrimaryButtonStyle`, `ProgressRing`.
- `RootTabView` với 5 tab và màn hình giữ chỗ cho từng tính năng.
- Mockup UI 10 màn hình (`docs/design/`).
- Unit test đầu tiên cho `Color(hex:)`.

**Kỹ năng thể hiện:** thiết lập dự án, tổ chức code, tư duy Design System, SwiftUI cơ bản.

**Commit:** `chore: initial project setup` (bạn tự commit).

Chi tiết: [steps/00-base-app.md](steps/00-base-app.md)

---

## Bước 1 – Tầng dữ liệu (SwiftData) ✅

**Mục tiêu:** định nghĩa mô hình dữ liệu và cấu hình lưu trữ cho cả app.

**Việc đã làm:**
- `@Model`: `Course`, `ClassMeeting`, `Assignment`, `FocusSession` (xem [ARCHITECTURE.md](ARCHITECTURE.md#mô-hình-dữ-liệu)).
- Kiểu giá trị `TimeOfDay`, `Weekday`, `Priority`, `FocusKind`; enum lưu dưới dạng raw value.
- `AppModelContainer` dùng chung, gắn vào `StudyMateApp` bằng `.modelContainer(...)`.
- `SampleData` (dữ liệu giống bản thiết kế) và `PreviewData` (container in-memory cho Preview).
- Launch argument `-seedSampleData`, `-inMemoryStore`.

**Kỹ năng:** SwiftData, quan hệ một-nhiều, delete rule, `#Predicate`, dữ liệu mẫu cho Preview, test với thời gian cố định.

**Tiêu chí hoàn thành:**
- [x] App build và chạy được với container thật.
- [x] Xóa một `Course` thì các `ClassMeeting` của nó bị xóa theo; `Assignment` vẫn còn nhưng mất liên kết.
- [x] Unit test với container in-memory: tạo, truy vấn, xóa dây chuyền.

**Commit:**
- `feat(data): add time of day, weekday, priority and focus kind types`
- `feat(data): add SwiftData models`
- `feat(data): configure model container and sample data`
- `test(data): cover value types, models and delete rules`

Chi tiết: [steps/01-data-layer.md](steps/01-data-layer.md)

---

## Bước 2 – Lịch học ✅

**Thiết kế:** màn 02 (Lịch học), 03 (Thêm môn học).

**Việc đã làm:**
- `ScheduleViewModel`: ngày đang chọn, lọc/sắp xếp buổi học, môn tiếp theo, vạch “bây giờ”.
- `WeekStripView` với chấm báo ngày có lịch; vuốt ngang để đổi tuần.
- Timeline ngày (`ClassCardView`, `NowLineView`); buổi đã qua làm mờ.
- Chế độ Tuần: lưới 7 cột (`WeekGridView`).
- Sheet `CourseFormView` thêm/sửa: thông tin, chọn màu, buổi học, nhắc nhở (chỉ lưu cấu hình).
- Menu ngữ cảnh Sửa / Xóa; hộp thoại xác nhận khi xóa.
- Trạng thái rỗng khi chưa có môn học hoặc ngày không có lịch.

**Kỹ năng:** `@Query`, form và validation, sheet, bản nháp trên form, tách component.

**Tiêu chí hoàn thành:**
- [x] Thêm, sửa, xóa môn học; dữ liệu còn sau khi tắt mở app.
- [x] Không lưu được nếu tên trống hoặc giờ kết thúc ≤ giờ bắt đầu.
- [x] Giao diện khớp màn 02 và 03, cả light lẫn dark mode.
- [x] Unit test cho ViewModel: lọc theo ngày, sắp xếp, tìm môn tiếp theo.

**Commit:**
- `feat(schedule): add week strip and daily timeline`
- `feat(schedule): add course form with validation`
- `feat(schedule): support edit and delete course`
- `test(schedule): cover schedule view model`

Chi tiết: [steps/02-schedule.md](steps/02-schedule.md)

---

## Bước 3 – Bài tập & deadline ✅

**Thiết kế:** màn 04 (Bài tập), 05 (Thêm bài tập).

**Việc đã làm:**
- `AssignmentsViewModel`: bộ lọc (Tất cả / Sắp tới / Quá hạn / Hoàn thành), tìm kiếm, nhóm theo hạn (Quá hạn, Hôm nay, Ngày mai, Tuần này, Sau đó).
- `AssignmentRowView`: vòng tròn tick theo màu ưu tiên, chip môn học, hạn nộp, cờ ưu tiên.
- `.searchable`, swipe action “Xong” / “Xóa”, hiệu ứng khi tick hoàn thành.
- Sheet `AssignmentFormView`: tiêu đề, ghi chú, môn học, hạn nộp, mức ưu tiên, nhắc nhở.

**Kỹ năng:** lọc và nhóm dữ liệu, `searchable`, `swipeActions`, xử lý ngày giờ bằng `Calendar`.

**Tiêu chí hoàn thành:**
- [x] CRUD đầy đủ, tick hoàn thành và bỏ tick.
- [x] Bộ lọc và tìm kiếm cho kết quả đúng; badge đếm số bài quá hạn.
- [x] Giao diện khớp màn 04 và 05.
- [x] Unit test: nhóm theo ngày (kể cả ranh giới nửa đêm), lọc, tìm kiếm.

**Commit:**
- `feat(assignments): add assignment list grouped by due date`
- `feat(assignments): add filters and search`
- `feat(assignments): add assignment form`
- `test(assignments): cover grouping and filtering logic`
- `fix(assignments): keep due date on a single row`
- `fix(data): save user changes immediately`

Chi tiết: [steps/03-assignments.md](steps/03-assignments.md)

---

## Bước 4 – Thông báo cục bộ

**Việc cần làm:**
- `NotificationService` (protocol + bản thật dùng `UNUserNotificationCenter`).
- Xin quyền vào thời điểm hợp lý (khi người dùng bật nhắc nhở lần đầu), không xin ngay khi mở app.
- Lên lịch nhắc lặp hằng tuần cho buổi học, nhắc một lần cho deadline.
- Cập nhật hoặc hủy thông báo khi sửa, xóa hay hoàn thành.
- Nhấn vào thông báo thì mở đúng tab.

**Kỹ năng:** UserNotifications, trigger theo lịch, thiết kế service qua protocol để test được.

**Tiêu chí hoàn thành:**
- [ ] Nhận được thông báo đúng giờ trên simulator.
- [ ] Sửa hoặc xóa thì thông báo cũ bị hủy.
- [ ] Unit test với `MockNotificationService`.

**Commit gợi ý:** `feat(notifications): schedule class and deadline reminders`

---

## Bước 5 – Pomodoro

**Thiết kế:** màn 06.

**Việc cần làm:**
- `PomodoroEngine`: máy trạng thái (idle → running → paused → finished), chuyển phiên tập trung / nghỉ ngắn / nghỉ dài, sau 4 phiên thì nghỉ dài.
- Tính thời gian còn lại dựa trên **`Date` kết thúc**, không đếm từng giây, để đúng cả khi app vào nền.
- `FocusView`: vòng tiến độ lớn, chọn môn học, nút bắt đầu/tạm dừng/đặt lại/bỏ qua, chấm báo phiên.
- Lưu `FocusSession` khi kết thúc một phiên tập trung.
- Gửi thông báo khi hết giờ (dùng lại service ở Bước 4).

**Kỹ năng:** máy trạng thái, xử lý thời gian, vòng đời app (`scenePhase`), animation, test logic phụ thuộc thời gian (inject `Clock` hoặc `now`).

**Tiêu chí hoàn thành:**
- [ ] Đồng hồ chạy đúng sau khi khóa máy hoặc chuyển app rồi quay lại.
- [ ] Phiên được lưu đúng thời lượng và môn học.
- [ ] Unit test cho engine với thời gian giả lập.

**Commit gợi ý:**
- `feat(focus): add pomodoro engine`
- `feat(focus): build focus screen`
- `feat(focus): persist focus sessions`
- `test(focus): cover pomodoro state transitions`

---

## Bước 6 – Tổng quan “Hôm nay”

**Thiết kế:** màn 01.

**Việc cần làm:**
- Lời chào theo buổi (sáng / chiều / tối) và ngày hiện tại.
- Thẻ môn học tiếp theo, kèm “Sau 45 phút” hoặc “Đang diễn ra”.
- Hai thẻ nhỏ: thời gian học hôm nay so với mục tiêu, số bài hạn trong tuần.
- 3 deadline gần nhất, nhấn “Xem tất cả” để chuyển sang tab Bài tập.
- Chỗ dành sẵn cho thẻ câu trích dẫn (hoàn thiện ở Bước 8).
- Nút cài đặt mở sheet Settings.

**Kỹ năng:** tổng hợp dữ liệu từ nhiều nguồn, điều hướng giữa các tab bằng state dùng chung.

**Tiêu chí hoàn thành:**
- [ ] Số liệu khớp với dữ liệu ở các tab khác.
- [ ] Có trạng thái rỗng cho từng thẻ.
- [ ] Unit test cho `TodayViewModel`.

**Commit gợi ý:** `feat(today): build today dashboard`

---

## Bước 7 – Thống kê

**Thiết kế:** màn 07.

**Việc cần làm:**
- `StatisticsViewModel`: tổng hợp theo tuần/tháng, so sánh với kỳ trước, chuỗi ngày học liên tiếp.
- 4 thẻ KPI, biểu đồ cột theo ngày (Swift Charts, có đường mục tiêu), thanh ngang theo môn.
- Chuyển kỳ trước/sau.

**Kỹ năng:** Swift Charts, gom nhóm dữ liệu theo ngày, thuật toán tính chuỗi ngày.

**Tiêu chí hoàn thành:**
- [ ] Biểu đồ đúng với dữ liệu mẫu.
- [ ] Unit test cho phần tổng hợp và tính chuỗi ngày.

**Commit gợi ý:** `feat(statistics): add weekly and monthly charts`

---

## Bước 8 – Networking: câu trích dẫn động lực

**Việc cần làm:**
- `QuoteService` (protocol) và bản thật dùng `URLSession` + `async/await` + `Codable`.
- Cache câu trích dẫn theo ngày (mỗi ngày gọi API tối đa một lần), có câu dự phòng khi offline.
- Trạng thái loading / thành công / lỗi trên thẻ ở màn Hôm nay.

**Kỹ năng:** networking, xử lý lỗi, dependency injection, mock `URLProtocol` trong test.

**Tiêu chí hoàn thành:**
- [ ] Hiển thị được khi có mạng, không crash khi mất mạng.
- [ ] Unit test cho decode JSON và luồng xử lý lỗi.

**Commit gợi ý:** `feat(networking): fetch daily quote with caching`

---

## Bước 9 – Cài đặt

**Thiết kế:** màn 08.

**Việc cần làm:**
- `AppSettings` dùng `@AppStorage`: tên người dùng, thời lượng Pomodoro, mục tiêu mỗi ngày, các toggle thông báo, chế độ hiển thị.
- Áp dụng `preferredColorScheme` toàn app.
- Màn “Giới thiệu”: phiên bản, link GitHub.

**Kỹ năng:** `@AppStorage`, truyền cấu hình qua `Environment`.

**Commit gợi ý:** `feat(settings): add settings screen`

---

## Bước 10 – Widget

**Thiết kế:** màn 09 (widget nhỏ và vừa).

**Việc cần làm:**
- Thêm target Widget Extension.
- Bật App Group, chuyển SwiftData store sang container chung để widget đọc được.
- Widget nhỏ: môn học tiếp theo. Widget vừa: môn tiếp theo + 3 deadline.
- Gọi `WidgetCenter.shared.reloadAllTimelines()` khi dữ liệu thay đổi.

**Kỹ năng:** WidgetKit, `TimelineProvider`, App Group, chia sẻ code giữa các target.

**Commit gợi ý:** `feat(widget): add next class and deadlines widgets`

---

## Bước 11 – Live Activity & Dynamic Island

**Thiết kế:** màn 09 (Live Activity, Dynamic Island).

**Việc cần làm:**
- Định nghĩa `ActivityAttributes` cho phiên Pomodoro.
- Bắt đầu, cập nhật, kết thúc Live Activity theo `PomodoroEngine`.
- Giao diện màn hình khóa, Dynamic Island compact / expanded / minimal.
- Dùng `Text(timerInterval:)` để đồng hồ tự chạy mà không cần cập nhật liên tục.

**Kỹ năng:** ActivityKit, thiết kế cho nhiều kích thước hiển thị.

**Commit gợi ý:** `feat(focus): add pomodoro live activity`

---

## Bước 12 – Hoàn thiện

**Thiết kế:** màn 10 (dark mode) và toàn bộ.

**Việc cần làm:**
- Đa ngôn ngữ tiếng Việt / tiếng Anh bằng String Catalog.
- Accessibility: `accessibilityLabel` cho icon, hỗ trợ Dynamic Type, đủ độ tương phản.
- Rà soát dark mode toàn bộ màn hình.
- App Icon, haptic feedback khi hoàn thành bài tập hoặc phiên Pomodoro.

**Commit gợi ý:** `feat(i18n): add english localization`, `fix(a11y): improve voiceover labels`, `chore: add app icon`

---

## Bước 13 – Kiểm thử, CI và phát hành

**Việc cần làm:**
- Bổ sung test còn thiếu; thêm vài UI test cho luồng chính (thêm môn, thêm bài tập).
- GitHub Actions: build và chạy test mỗi khi push hoặc mở pull request.
- README hoàn chỉnh: ảnh GIF demo, sơ đồ kiến trúc, mục “Khó khăn & cách giải quyết”.
- Quay video demo 1–2 phút; phát hành TestFlight nếu có tài khoản Apple Developer.

**Commit gợi ý:** `ci: add github actions workflow`, `docs: finalize readme with demo`
