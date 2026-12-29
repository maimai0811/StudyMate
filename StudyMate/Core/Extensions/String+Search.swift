import Foundation

extension String {
    /// Dạng chuẩn hóa để tìm kiếm: chữ thường, bỏ dấu tiếng Việt.
    /// `folding` không đổi “đ” vì đó là một chữ cái riêng chứ không phải “d” có dấu, nên phải thay thủ công.
    var searchNormalized: String {
        folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "vi_VN"))
            .replacingOccurrences(of: "đ", with: "d")
            .replacingOccurrences(of: "Đ", with: "d")
    }
}
