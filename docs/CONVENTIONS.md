# Quy ước

## Git

### Branch

| Loại | Mẫu | Ví dụ |
|---|---|---|
| Nhánh chính, luôn build được | `main` | |
| Tính năng | `feature/<tên>` | `feature/schedule` |
| Sửa lỗi | `fix/<tên>` | `fix/pomodoro-background` |
| Tài liệu, cấu hình | `chore/<tên>` | `chore/ci` |

Mỗi bước trong [ROADMAP.md](ROADMAP.md) là một branch `feature/...`. Làm xong thì merge vào `main` (nếu dùng GitHub thì mở Pull Request để có lịch sử review).

### Commit message

Theo chuẩn [Conventional Commits](https://www.conventionalcommits.org/), viết bằng tiếng Anh:

```
<type>(<scope>): <mô tả ngắn, động từ nguyên mẫu, không viết hoa đầu câu>
```

| Type | Dùng khi |
|---|---|
| `feat` | Thêm tính năng |
| `fix` | Sửa lỗi |
| `refactor` | Đổi cấu trúc code, không đổi hành vi |
| `test` | Thêm hoặc sửa test |
| `docs` | Tài liệu |
| `style` | Định dạng code, không đổi logic |
| `chore` | Cấu hình, dependency, việc lặt vặt |
| `ci` | Pipeline CI |

Scope là tên tính năng: `schedule`, `assignments`, `focus`, `today`, `statistics`, `settings`, `data`, `notifications`, `networking`, `widget`, `design`.

Ví dụ:

```
feat(schedule): add week strip and daily timeline
fix(focus): keep timer accurate after app returns from background
test(assignments): cover grouping by due date
docs: add step 2 guide
```

**Nguyên tắc:** mỗi commit là một thay đổi nhỏ, có ý nghĩa, và **build được**. Không gộp nhiều tính năng vào một commit.

## Code Swift

- Theo [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/).
- Kiểu dữ liệu: `UpperCamelCase`; biến, hàm: `lowerCamelCase`; Bool đọc như câu hỏi: `isCompleted`, `hasReminder`.
- Một kiểu chính mỗi file, tên file trùng tên kiểu.
- View lớn hơn khoảng 150 dòng thì tách thành component con.
- Mọi View có `#Preview`, dùng dữ liệu mẫu từ `PreviewData` (từ Bước 1).
- Không dùng force unwrap (`!`) trừ khi chắc chắn và có lý do rõ ràng.
- Màu, khoảng cách, bo góc lấy từ Design System, không viết số trực tiếp.
- Chuỗi hiển thị viết bằng tiếng Việt trong code; Bước 12 sẽ thêm bản tiếng Anh qua String Catalog.
- Comment chỉ giải thích **tại sao**, không mô tả lại code làm gì.

## Đặt tên theo vai trò

| Vai trò | Hậu tố | Ví dụ |
|---|---|---|
| Màn hình | `View` | `ScheduleView` |
| Component | `View` | `ClassCardView` |
| ViewModel | `ViewModel` | `ScheduleViewModel` |
| Service | `Service` + protocol `...Servicing` | `NotificationService: NotificationServicing` |
| Bản giả trong test | `Mock` | `MockNotificationService` |
| Test | `Tests` | `ScheduleViewModelTests` |
