# Bước 3 – Bài tập & deadline

## Mục tiêu

Người dùng thêm, sửa, xóa và tick hoàn thành bài tập; nhìn vào danh sách là biết bài nào quá hạn, bài nào sắp đến hạn; lọc và tìm kiếm được.

Thiết kế đối chiếu: màn 04 (Bài tập) và 05 (Thêm bài tập) trong [DESIGN.md](../DESIGN.md).

## Đã làm

| Commit | Nội dung |
|---|---|
| `feat(assignments): add assignment list grouped by due date` | Danh sách nhóm theo hạn, tick hoàn thành, vuốt Xong / Xóa |
| `feat(assignments): add filters and search` | Thanh bộ lọc có badge quá hạn, tìm kiếm không dấu |
| `feat(assignments): add assignment form` | Sheet thêm / sửa bài tập |
| `test(assignments): cover grouping and filtering logic` | Test nhóm, lọc, tìm kiếm, form |
| `fix(data): save user changes immediately` | Sửa lỗi mất dữ liệu khi app bị tắt ngay sau khi Lưu |
| `fix(assignments): keep due date on a single row` | Tách ngày và giờ thành hai hàng |

### Ảnh chụp app thật

<p>
  <img src="screens/03-assignments.png" width="200" alt="Danh sách bài tập">
  <img src="screens/03-assignments-search.png" width="200" alt="Tìm kiếm không dấu">
  <img src="screens/03-assignment-form.png" width="200" alt="Form bài tập">
  <img src="screens/03-assignments-dark.png" width="200" alt="Danh sách bài tập dark mode">
</p>

*Ảnh chụp sau 20:00 nên bài essay (hạn 20:00) đã sang nhóm “Quá hạn” và badge là 2, trong khi bản thiết kế là 1.*

### 1. Nhóm theo hạn (`AssignmentsViewModel`)

| Nhóm | Điều kiện |
|---|---|
| Quá hạn | Chưa xong và đã qua hạn nộp |
| Hôm nay / Ngày mai | So theo **ngày trên lịch**, không theo “24 giờ tới” |
| Tuần này | Đến hết Chủ nhật của tuần hiện tại |
| Sau đó | Còn lại |
| Đã hoàn thành | Đã tick, mới hoàn thành nằm trên |

Ví dụ dễ sai: lúc 23:50, bài hạn 00:05 chỉ còn 15 phút nhưng vẫn là “Ngày mai”. Vì vậy code so sánh mốc 0h của hai ngày bằng `Calendar`, không lấy hiệu số giây chia 86.400.

Trong mỗi nhóm, bài đến hạn trước đứng trước; cùng hạn thì ưu tiên cao đứng trước.

### 2. Lọc và tìm kiếm

- Bộ lọc và từ khóa áp dụng **đồng thời**.
- Tìm trong tiêu đề, ghi chú và tên môn, không phân biệt hoa thường và dấu: gõ `do thi` ra “Đồ thị”.
- Chữ **đ** phải đổi riêng thành `d`. Unicode coi `đ` là một chữ cái độc lập, không phải `d` + dấu, nên `diacriticInsensitive` không xử lý được.

### 3. Form

Dùng lại cách làm của Bước 2: ViewModel giữ bản nháp, bấm **Lưu** mới ghi vào model, bấm **Hủy** không để lại gì. Bài mới mặc định có hạn 17:00 ngày mai.

Nhắc nhở **chỉ lưu cấu hình**, thông báo thật làm ở Bước 4.

### 4. Khác với bản thiết kế

| Thiết kế | App | Lý do |
|---|---|---|
| Bài đã xong nằm trong “Tuần này” | Nhóm “Đã hoàn thành” riêng ở cuối | Việc chưa làm không bị lẫn với việc đã xong |
| Ngày và giờ nộp trên một hàng | Hai hàng “Hạn nộp”, “Giờ nộp” | Ngày tiếng Việt (“ngày 30 thg 12, 2026”) quá dài, bị xuống dòng |
| Nút vuốt hình chữ nhật | Nút tròn | Kiểu mặc định của iOS 26 |

## Khó khăn: mất dữ liệu sau khi Lưu

**Hiện tượng:** thêm bài tập, bài hiện trong danh sách, nhưng tắt app ngay rồi mở lại thì không còn.

**Cách tìm:** unit test không phát hiện được vì chỉ dùng một `ModelContext` trong bộ nhớ. UI test tắt và mở lại app thì lỗi. Mở file `default.store` bằng `sqlite3` thấy bản ghi chưa được ghi xuống đĩa.

**Nguyên nhân:** autosave của SwiftData chạy trễ. App bị tắt trước lúc đó thì thay đổi mất. Form môn học ở Bước 2 cũng bị.

**Cách sửa:** gọi `ModelContext.saveChanges()` (trong `Core/Extensions/ModelContext+Save.swift`) sau mỗi thao tác thêm, sửa, xóa, tick. Hàm này ghi log nếu lưu thất bại. Test của form kiểm tra `hasChanges == false` sau khi Lưu để lỗi không quay lại.

## Kiểm tra

1. **⌘U**: toàn bộ test pass.
2. **⌘R** với `-seedSampleData`, mở tab **Bài tập**: các nhóm đúng thứ tự, số trên “Quá hạn” khớp số bài trong nhóm.
3. Gõ `do thi` vào ô tìm kiếm: ra “Đọc chương 5 – Đồ thị”.
4. Bấm `+`, để trống tiêu đề: nút Lưu bị khóa. Nhập tiêu đề, Lưu, tắt app ngay rồi mở lại: bài vẫn còn.
5. Chạm vào một bài để sửa. Chạm vòng tròn: chỉ tick, không mở form.
6. Vuốt trái: có Xong và Xóa; vuốt hết cỡ không tự xóa.

Các mục 2–5 và nút Xong / Xóa ở mục 6 đã được chạy bằng UI test tạm trên simulator iPhone 17 Pro. UI test này chưa nằm trong repo.

## Gợi ý trả lời khi phỏng vấn

- **Vì sao không so sánh ngày bằng `timeInterval / 86400`?** “Ngày mai” là khái niệm của lịch. Ở nơi có giờ mùa hè, một ngày có thể dài 23 hoặc 25 giờ. `Calendar` xử lý đúng các trường hợp đó.
- **SwiftData có autosave, sao vẫn gọi `save()`?** Autosave không đảm bảo thời điểm ghi. Khi người dùng bấm Lưu, họ kỳ vọng dữ liệu đã an toàn.
- **Lọc trong bộ nhớ hay bằng `#Predicate`?** Một sinh viên có vài chục đến vài trăm bài tập nên lọc trong bộ nhớ đủ nhanh, dễ test, và tìm kiếm không dấu cần hàm tự viết mà `#Predicate` không gọi được. Dữ liệu lớn hơn thì nên lưu sẵn một cột đã bỏ dấu để truy vấn.

## Bước tiếp theo

[Bước 4 – Thông báo cục bộ](../ROADMAP.md#bước-4--thông-báo-cục-bộ)
