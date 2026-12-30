// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import XCTest
@testable import PlayportKit

final class DuoRatingsTests: XCTestCase {
    func testShippedSnapshot() throws {
        let url = CompatDefaultsTests.shipped.appendingPathComponent("duo-ratings.json")
        let index = try DuoRatings(data: Data(contentsOf: url))
        XCTAssertEqual(index.count, 1021)
        let game = try XCTUnwrap(index.match(steamID: 1971650, name: "Localised name"))
        XCTAssertEqual(game.bestMatch(device: "iPhone")?.duration, "3.6 min")
        XCTAssertEqual(game.bestMatch(device: "iPad")?.duration, "16 min")
        XCTAssertEqual(game.bestMatch(device: "iPhone")?.fps, "60")
        XCTAssertNil(index.match(steamID: 921570, name: "OCTOPATH TRAVELER II"))
        XCTAssertNotNil(index.match(steamID: nil, name: " octopath traveler ii "))
        XCTAssertNil(index.match(steamID: nil, name: "octopath"))
    }

    func testAmbiguousEntriesAndFallback() throws {
        let input = """
        {"generated":"test","games":[{"title":"One","ids":[1],"results":[]},
        {"title":"one","ids":[2],"results":[{"device":"iPad","tier":"startsOnly","build":"A"}]}]}
        """
        let index = try DuoRatings(data: Data(input.utf8))
        XCTAssertNil(index.match(steamID: nil, name: "one"))
        let other = index.match(steamID: 2, name: "one")?.bestMatch(device: "iPhone")
        XCTAssertEqual(other?.line, "iPad · Starts only · A")
        XCTAssertThrowsError(try DuoRatings(data: Data()))
    }
}
