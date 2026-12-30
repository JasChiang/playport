// SPDX-License-Identifier: GPL-3.0-or-later
import XCTest
import PlayportKit

final class SteamLanguageTests: XCTestCase {
    func testGameLanguageRoundTripAndReset() throws {
        let original = LaunchSettings(steamLanguage: .tchinese)
        XCTAssertFalse(original.isEmpty)
        var copy = try JSONDecoder().decode(LaunchSettings.self, from: JSONEncoder().encode(original))
        XCTAssertEqual(copy.over(.init(steamLanguage: .english)).steamLanguage?.rawValue, "tchinese")
        copy.steamLanguage = nil
        XCTAssertTrue(copy.isEmpty)
        for json in ["{}", #"{"steamLanguage":"future"}"#] {
            XCTAssertNil(try JSONDecoder().decode(LaunchSettings.self, from: Data(json.utf8)).steamLanguage)
        }
    }
}
