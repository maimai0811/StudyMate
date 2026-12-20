# Thiết kế UI

Bản thiết kế này là **chuẩn đối chiếu** cho mọi bước phát triển. Khi làm xong một màn hình, chạy app cạnh ảnh thiết kế để so sánh bố cục, màu, khoảng cách và các trạng thái.

- Mockup gốc (HTML/CSS, sửa được): [`docs/design/mockups/index.html`](design/mockups/index.html). Mở bằng trình duyệt để xem tất cả màn hình.
- Ảnh xuất ra: `docs/design/screens/`.
- Sau khi sửa mockup, xuất lại ảnh bằng lệnh: `swift docs/design/export-screens.swift`

Thiết kế bám theo [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines) của Apple: dùng component hệ thống (`List`, `Form`, `TabView`, sheet), font SF Pro, icon SF Symbols. Mockup chỉ mô phỏng gần đúng; khi code luôn ưu tiên component chuẩn của SwiftUI.

## 1. Design System

### Màu sắc

Tất cả màu dùng qua `AppColor` và `CourseColor` (`Core/DesignSystem/AppColor.swift`), **không hard-code mã màu trong View**.

| Token | Light | Dark | Dùng cho |
|---|---|---|---|
| `primary` (AccentColor) | `#5856D6` | `#5E5CE6` | Nút chính, tab đang chọn, vòng tiến độ |
| `background` | `systemGroupedBackground` | ← | Nền màn hình |
| `surface` | `secondarySystemGroupedBackground` | ← | Nền thẻ |
| `success` | xanh lá hệ thống | ← | Hoàn thành, ưu tiên thấp |
| `warning` | cam hệ thống | ← | Ưu tiên trung bình, mục tiêu |
| `danger` | đỏ hệ thống | ← | Quá hạn, ưu tiên cao, xóa |

Màu môn học (`CourseColor`): indigo `#5856D6`, blue `#007AFF`, teal `#30B0C7`, green `#34C759`, orange `#FF9500`, red `#FF3B30`, pink `#FF2D55`, purple `#AF52DE`.

Quy tắc dùng màu môn học: viền trái của thẻ buổi học, chip tên môn (chữ màu môn, nền màu môn 15%), chấm màu trong danh sách chọn.

### Chữ

Dùng text style hệ thống để tự hỗ trợ Dynamic Type:

| Vị trí | Style |
|---|---|
| Tiêu đề màn hình | `.largeTitle` (navigation title) |
| Lời chào màn Hôm nay | `.title.bold()` |
| Tiêu đề section | `.title3.weight(.semibold)` |
| Tên môn / tên bài tập | `.headline` / `.body.weight(.medium)` |
| Thông tin phụ | `.subheadline`, `.footnote`, màu `textSecondary` |
| Đồng hồ Pomodoro | `.system(size: 64, weight: .bold, design: .rounded)` + `.monospacedDigit()` |

### Khoảng cách & bo góc

| Token | Giá trị | | Token | Giá trị |
|---|---|---|---|---|
| `Spacing.xxs` | 4 | | `Radius.sm` | 8 |
| `Spacing.xs` | 8 | | `Radius.md` | 12 |
| `Spacing.sm` | 12 | | `Radius.lg` | 16 (thẻ) |
| `Spacing.md` | 16 (lề màn hình) | | `Radius.xl` | 24 |
| `Spacing.lg` | 24 | | | |
| `Spacing.xl` | 32 | | | |

### Component dùng chung

| Component | Mô tả | Dùng ở |
|---|---|---|
| `.cardStyle()` | Nền surface, padding 16, bo 16 | Mọi thẻ |
| `EmptyStateView` | Icon + tiêu đề + mô tả + nút | Mọi danh sách rỗng |
| `SectionHeader` | Tiêu đề section + nút “Xem tất cả” | Hôm nay |
| `TagChip` | Nhãn bo tròn có màu | Môn học, ưu tiên |
| `PrimaryButtonStyle` | Nút nền màu chính | Nút hành động |
| `ProgressRing` | Vòng tiến độ | Hôm nay, Tập trung, Widget |

### Icon (SF Symbols)

| Ý nghĩa | Symbol |
|---|---|
| Tab Hôm nay / Lịch học / Bài tập / Tập trung / Thống kê | `house.fill` / `calendar` / `checklist` / `timer` / `chart.bar.fill` |
| Thêm, cài đặt | `plus`, `gearshape` |
| Giờ, địa điểm | `clock`, `mappin.and.ellipse` |
| Ưu tiên, chuỗi ngày | `flag.fill`, `flame.fill` |
| Điều khiển Pomodoro | `play.fill`, `pause.fill`, `arrow.counterclockwise`, `forward.fill` |

## 2. Điều hướng

```mermaid
flowchart TD
    Tab[TabView] --> Today[Hôm nay]
    Tab --> Schedule[Lịch học]
    Tab --> Assign[Bài tập]
    Tab --> Focus[Tập trung]
    Tab --> Stats[Thống kê]
    Today -. sheet .-> Settings[Cài đặt]
    Today -. chuyển tab .-> Assign
    Schedule -. sheet .-> CourseForm[Thêm/Sửa môn học]
    Assign -. sheet .-> AssignForm[Thêm/Sửa bài tập]
```

Mỗi tab có một `NavigationStack` riêng. Form thêm/sửa luôn mở dạng sheet, có nút “Hủy” và “Lưu”.

## 3. Đặc tả từng màn hình

### 01 · Hôm nay (Bước 6)

<img src="design/screens/01-today.png" width="260" align="right">

1. Dòng ngày (chữ in hoa, màu phụ) và lời chào theo buổi; avatar chữ cái đầu bên phải, nhấn để mở Cài đặt.
2. **Thẻ môn học tiếp theo:** viền trái màu môn, tên môn, giờ, phòng, giảng viên; badge “Sau X phút” hoặc “Đang diễn ra”.
3. **Hai thẻ nhỏ:** vòng tiến độ thời gian học hôm nay so với mục tiêu; số bài có hạn trong tuần.
4. **Deadline sắp tới:** tối đa 3 bài chưa xong, sắp theo hạn; “Xem tất cả” chuyển sang tab Bài tập.
5. **Thẻ câu trích dẫn:** nền gradient indigo → tím (Bước 8).

**Trạng thái rỗng:** không còn môn nào hôm nay thì hiện “Hôm nay không còn lịch học”; không có deadline thì hiện “Bạn đã hoàn thành hết bài tập”.

<br clear="right">

### 02 · Lịch học (Bước 2)

<img src="design/screens/02-schedule.png" width="260" align="right">

1. Nút `+` trên toolbar mở form thêm môn học.
2. Segmented **Ngày / Tuần**.
3. **Thanh tuần:** T2 → CN, ngày đang chọn là hình tròn màu chính, chấm nhỏ dưới ngày có lịch. Vuốt ngang để đổi tuần.
4. **Timeline:** giờ bắt đầu bên trái, thẻ buổi học bên phải (viền trái màu môn, nền gradient nhạt). Buổi đã qua có độ mờ 50%. Vạch đỏ thể hiện thời điểm hiện tại. Buổi kế tiếp có badge “Tiếp theo”.
5. Nhấn giữ thẻ: menu Sửa / Xóa.

<br clear="right">

### 03 · Thêm môn học (Bước 2)

<img src="design/screens/03-course-form.png" width="260" align="right">

Dạng `Form` trong sheet:
- **Thông tin:** tên môn (bắt buộc), mã môn, giảng viên, phòng.
- **Màu sắc:** 8 vòng màu, màu đang chọn có viền ngoài.
- **Buổi học trong tuần:** mỗi dòng là thứ + giờ bắt đầu – kết thúc, nút xóa; “+ Thêm buổi học”.
- **Nhắc nhở:** toggle và thời gian nhắc (5/10/15/30 phút).
- Nút “Lưu” bị vô hiệu hóa khi dữ liệu chưa hợp lệ.

<br clear="right">

### 04 · Bài tập (Bước 3)

<img src="design/screens/04-assignments.png" width="260" align="right">

1. Thanh tìm kiếm (`.searchable`).
2. Chip lọc: Tất cả / Sắp tới / Quá hạn (badge đỏ số lượng) / Hoàn thành.
3. Danh sách nhóm theo **Quá hạn** (tiêu đề đỏ), **Hôm nay**, **Ngày mai**, **Tuần này**, **Sau đó**.
4. Mỗi dòng: vòng tick có viền theo màu ưu tiên (đỏ / cam / xanh), tiêu đề, chip môn, hạn nộp (đỏ nếu quá hạn), cờ ưu tiên.
5. Vuốt trái: “Xong” (xanh) và “Xóa” (đỏ). Bài đã xong: gạch ngang, mờ.

<br clear="right">

### 05 · Thêm bài tập (Bước 3)

<img src="design/screens/05-assignment-form.png" width="260" align="right">

- Tiêu đề (bắt buộc) và ghi chú nhiều dòng.
- **Chi tiết:** chọn môn học (`Picker`, có chấm màu), hạn nộp (`DatePicker` ngày + giờ).
- **Mức ưu tiên:** segmented Thấp / Trung bình / Cao.
- **Nhắc nhở:** toggle và thời gian nhắc (30 phút, 1 giờ, 1 ngày).

<br clear="right">

### 06 · Tập trung (Bước 5)

<img src="design/screens/06-focus.png" width="260" align="right">

1. Segmented chế độ: Tập trung / Nghỉ ngắn / Nghỉ dài (màu vòng: chính / teal / xanh lá).
2. Nút chọn môn học dạng viên thuốc.
3. **Vòng tiến độ 270pt**, đồng hồ đếm ngược ở giữa, “Phiên 2 / 4”.
4. 4 chấm thể hiện các phiên trong một chu kỳ.
5. Điều khiển: đặt lại – **bắt đầu/tạm dừng (84pt)** – bỏ qua.
6. Thẻ tóm tắt: số phiên hôm nay, tổng thời gian, chuỗi ngày.

<br clear="right">

### 07 · Thống kê (Bước 7)

<img src="design/screens/07-statistics.png" width="260" align="right">

1. Segmented Tuần / Tháng; chuyển kỳ bằng mũi tên (không cho đi tới tương lai).
2. **4 thẻ KPI:** tổng giờ học (kèm % so với kỳ trước), số phiên Pomodoro, bài tập hoàn thành (thanh tiến độ), chuỗi ngày học.
3. **Biểu đồ cột** thời gian học mỗi ngày, cột hôm nay đậm hơn, đường nét đứt màu cam là mục tiêu.
4. **Theo môn học:** thanh ngang theo màu môn, sắp giảm dần.

<br clear="right">

### 08 · Cài đặt (Bước 9)

<img src="design/screens/08-settings.png" width="260" align="right">

Sheet mở từ màn Hôm nay, dạng `Form` với icon vuông màu kiểu app Cài đặt của iOS:
- Hồ sơ: tên, mô tả (năm học, ngành).
- **Pomodoro:** thời lượng tập trung, nghỉ ngắn, nghỉ dài, mục tiêu mỗi ngày.
- **Thông báo:** nhắc giờ học, nhắc deadline, âm thanh khi hết giờ.
- **Giao diện:** chế độ hiển thị (Hệ thống / Sáng / Tối), ngôn ngữ.
- **Khác:** giới thiệu, phiên bản.

<br clear="right">

### 09 · Widget & Live Activity (Bước 10, 11)

<img src="design/screens/09-widgets.png" width="260" align="right">

- **Widget nhỏ – Tiếp theo:** tên môn, giờ, phòng, badge thời gian còn lại.
- **Widget nhỏ – Tiến độ:** vòng tiến độ thời gian học hôm nay.
- **Widget vừa:** môn tiếp theo bên trái, 3 deadline bên phải.
- **Live Activity:** môn học, phiên, đồng hồ đếm ngược, thanh tiến độ, nút Tạm dừng / Kết thúc.
- **Dynamic Island compact:** icon timer bên trái, thời gian còn lại bên phải.

<br clear="right">

### 10 · Dark Mode (Bước 12)

<img src="design/screens/10-today-dark.png" width="260" align="right">

Mọi màn hình phải hiển thị đúng ở dark mode. Vì chỉ dùng màu ngữ nghĩa (`AppColor`) và màu hệ thống nên phần lớn tự động đúng. Cần kiểm tra thêm: độ tương phản của chip màu, gradient, bóng đổ.

<br clear="right">

## 4. Checklist đối chiếu khi xong mỗi màn hình

- [ ] Bố cục và thứ tự thành phần giống thiết kế.
- [ ] Chỉ dùng token màu, spacing, radius; không có số “thần kỳ” trong View.
- [ ] Có trạng thái rỗng, đang tải, lỗi (nếu có).
- [ ] Light và dark mode đều ổn.
- [ ] Cỡ chữ lớn (Dynamic Type) không làm vỡ layout.
- [ ] Icon không có chữ đi kèm thì có `accessibilityLabel`.
- [ ] Đã chụp ảnh màn hình thật để đưa vào `docs/steps/`.
