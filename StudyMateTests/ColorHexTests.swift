import SwiftUI
import Testing
@testable import StudyMate

struct ColorHexTests {
    @Test func parsesHexWithHashPrefix() throws {
        let rgb = try #require(Color.rgbComponents(fromHex: "#FF8000"))
        #expect(rgb.red == 1)
        #expect(abs(rgb.green - 128.0 / 255) < 0.0001)
        #expect(rgb.blue == 0)
    }

    @Test func parsesHexWithoutHashPrefix() {
        #expect(Color.rgbComponents(fromHex: "5856D6") != nil)
    }

    @Test(arguments: ["", "#FFF", "#GGGGGG", "#12345678"])
    func rejectsInvalidHex(_ hex: String) {
        #expect(Color.rgbComponents(fromHex: hex) == nil)
    }

    @Test func everyCourseColorHasValidHex() {
        for courseColor in CourseColor.allCases {
            #expect(Color(hex: courseColor.hex) != nil, "Màu \(courseColor.rawValue) có mã hex không hợp lệ")
        }
    }
}
