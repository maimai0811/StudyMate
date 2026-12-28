# Bước 2 – Lịch học

## Mục tiêu

Người dùng xem được thời khóa biểu theo ngày và theo tuần, thêm/sửa/xóa môn học. Đây là màn hình đầu tiên đọc dữ liệu SwiftData thật.

Thiết kế đối chiếu: màn [02 · Lịch học](../DESIGN.md#02--lịch-học-bước-2) và [03 · Thêm môn học](../DESIGN.md#03--thêm-môn-học-bước-2).

## Đã làm

| Commit | Nội dung |
|---|---|
| `feat(schedule): add week strip and daily timeline` | Thanh tuần, timeline ngày, vạch “bây giờ”, chế độ Tuần |
| `feat(schedule): add course form with validation` | Sheet thêm môn học, validate tên và giờ |
| `feat(schedule): support edit and delete course` | Menu ngữ cảnh Sửa / Xóa, hộp thoại xác nhận |
| `test(schedule): cover schedule view model` | Test ViewModel lịch học và form |

### Ảnh chụp app thật

<p>
  <img src="screens/02-schedule-day.png" width="200" alt="Lịch học theo ngày">
  <img src="screens/02-schedule-week.png" width="200" alt="Lịch học theo tuần">
  <img src="screens/02-course-form.png" width="200" alt="Form môn học">
  <img src="screens/02-schedule-day-dark.png" width="200" alt="Lịch học dark mode">
</p>

*Ảnh chụp lúc 22:38 nên mọi buổi trong ngày đã qua (làm mờ) và vạch đỏ nằm cuối danh sách. Ban ngày sẽ thấy badge “Tiếp theo” / “Đang diễn ra” giống bản thiết kế.*

### 1. ViewModel (`ScheduleViewModel`)

Giữ state của màn hình: ngày đang chọn, chế độ Ngày/Tuần, sheet đang mở. Các hàm thuần nhận `now` và danh sách buổi học nên test được với thời gian cố định:

| Hàm | Việc làm |
|---|---|
| `meetings(on:from:)` | Lọc theo thứ, sắp theo giờ bắt đầu |
| `status(of:on:now:)` | `past` / `ongoing` / `upcoming` |
| `highlightedMeeting(...)` | Buổi đang diễn ra, nếu không có thì buổi sắp tới |
| `nowLineIndex(...)` | Vị trí chèn vạch đỏ; `nil` nếu không xem hôm nay |
| `goToPreviousWeek` / `goToNextWeek` | Đổi tuần, giữ nguyên thứ đang chọn |

Tuần luôn bắt đầu từ **Thứ 2** nhờ `Calendar.studyMate`, không phụ thuộc máy đang để Chủ nhật là ngày đầu tuần.

### 2. Giao diện

- `WeekStripView`: 7 ngày, vòng tròn ngày đang chọn, chấm nhỏ nếu ngày đó có lịch. Vuốt ngang để đổi tuần.
- `ClassCardView`: viền trái màu môn, nền gradient nhạt, badge “Tiếp theo” hoặc “Đang diễn ra”. Buổi đã qua opacity 50%.
- `NowLineView`: giờ hiện tại + đường đỏ. `TimelineView(.everyMinute)` cập nhật lại mỗi phút mà không cần Timer tự viết.
- `WeekGridView`: 7 cột, cuộn ngang trên iPhone. Nhấn một ngày để về chế độ Ngày.
- Trạng thái rỗng: chưa có môn học (có nút Thêm), hoặc ngày đang chọn không có buổi nào.

### 3. Form môn học

Form làm việc trên **bản nháp** (`MeetingDraft`), không sửa model cho đến khi bấm Lưu. Nhờ vậy bấm Hủy không để lại dữ liệu dở.

Validate trước khi bật nút Lưu:

- Tên môn không được để trống (sau khi cắt khoảng trắng).
- Phải có ít nhất một buổi học.
- Giờ kết thúc phải **sau** giờ bắt đầu.

Khi sửa, form nạp lại dữ liệu môn hiện tại rồi **thay toàn bộ** danh sách buổi học. Cách này đơn giản hơn so khớp từng dòng, và delete rule cascade sẽ xóa các buổi cũ.

Nhắc nhở trên form **chỉ lưu cấu hình**. Việc lên lịch thông báo thật làm ở Bước 4.

### 4. Sửa và xóa

Nhấn giữ thẻ buổi học (chế độ Ngày hoặc Tuần) mở menu **Sửa môn học** / **Xóa môn học**. Xóa luôn hỏi lại. Buổi học bị xóa theo môn; bài tập và phiên Pomodoro được giữ, chỉ mất liên kết — đúng delete rule đã đặt ở Bước 1.

### 5. Test

| File | Kiểm tra |
|---|---|
| `ScheduleViewModelTests` | Tuần bắt đầu Thứ 2, đổi tuần, lọc/sắp xếp, trạng thái buổi học, môn tiếp theo, vạch bây giờ |
| `CourseFormViewModelTests` | Validate, lưu môn mới, sửa thì thay buổi học và giữ nguyên môn |
| `CalendarWeekTests` | Chủ nhật thuộc tuần bắt đầu từ Thứ 2 trước đó |

## Kiểm tra

1. **⌘U**: toàn bộ test pass.
2. **⌘R** với `-seedSampleData`: tab Lịch học hiện thanh tuần và các buổi của hôm nay.
3. Bấm `+`, để trống tên → nút Lưu bị khóa. Nhập tên, chỉnh giờ kết thúc trước giờ bắt đầu → hiện lỗi, không lưu được.
4. Thêm một môn, tắt app, mở lại: môn vẫn còn.
5. Nhấn giữ một thẻ → Sửa, đổi phòng học, Lưu: timeline cập nhật. Xóa môn: có hộp thoại xác nhận.
6. Chuyển sang Tuần, vuốt xem các cột. Bật dark mode: chữ và thẻ vẫn đọc được.

## Gợi ý trả lời khi phỏng vấn

- **Vì sao form dùng bản nháp thay vì `@Bindable` thẳng vào `Course`?** `@Bindable` ghi ngay vào SwiftData; nếu người dùng bấm Hủy sẽ khó hoàn tác. Bản nháp tách “đang sửa” khỏi “đã lưu”.
- **Vì sao `TimelineView` chứ không phải `Timer`?** `TimelineView` do SwiftUI quản lý vòng đời, tự dừng khi view biến mất, và code đọc theo hướng khai báo.
- **Logic lọc nằm ở ViewModel, còn `@Query` nằm ở View. Vì sao?** `@Query` là property wrapper của SwiftUI, gắn với vòng đời View và tự refresh. ViewModel nhận mảng đã fetch để lọc/sắp xếp — phần đó test được mà không cần dựng UI.

## Bước tiếp theo

[Bước 3 – Bài tập & deadline](../ROADMAP.md#bước-3--bài-tập--deadline)
