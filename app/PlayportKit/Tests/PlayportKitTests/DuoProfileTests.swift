// SPDX-License-Identifier: GPL-3.0-or-later
import XCTest
@testable import PlayportKit

final class DuoProfileTests: XCTestCase {
    func testImportedDefaultsRespectOverrides() throws {
        let table = try CompatDefaults.load(directory: CompatDefaultsTests.shipped)
        for (id, fps) in [(3240220, 30), (271590, 40), (2420110, 30), (1895880, 30)] {
            let profile = try XCTUnwrap(table.entry(for: "app-\(id)")).settings
            XCTAssertEqual(profile.frameLimit, fps)
            XCTAssertEqual(LaunchSettings(frameLimit: 60).over(profile).frameLimit, 60)
        }
        for (id, height) in [(2215430, "720"), (1593500, "1080"), (42700, "720"), (1174180, "720")] {
            let profile = try XCTUnwrap(table.entry(for: "app-\(id)")).settings
            XCTAssertEqual(profile.screen, height)
            XCTAssertEqual(LaunchSettings(screen: "native").over(profile).screen, "native")
        }
        let lego = try XCTUnwrap(table.entry(for: "app-578330")).settings
        let effective = LaunchSettings.resolve(game: lego, global: LaunchSettings())
        XCTAssertEqual(effective.graphics, .dxmt)
        XCTAssertEqual(effective.graphicsEnvironment["DUO_LEGO_CITY_BGRA"], "1")
        XCTAssertNil(LaunchSettings.resolve(game: nil, global: LaunchSettings()).graphicsEnvironment["DUO_LEGO_CITY_BGRA"])
    }
}
