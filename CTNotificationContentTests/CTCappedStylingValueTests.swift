import XCTest
@testable import CTNotificationContent

final class CTCappedStylingValueTests: XCTestCase {

    // MARK: - Helpers

    private func decode<Model: Decodable>(_ type: Model.Type, _ fields: [String: Any]) throws -> Model {
        let jsonData = try JSONSerialization.data(withJSONObject: fields)
        return try JSONDecoder().decode(type, from: jsonData)
    }

    // MARK: - Capping

    func testCornerRadiusAboveTenIsCappedAtTen() throws {
        let carousel = try decode(CarouselProperties.self, ["pt_img_corner_radius": 25])
        XCTAssertEqual(carousel.pt_img_corner_radius, 10)
    }

    func testBorderWidthAboveEightIsCappedAtEight() throws {
        let carousel = try decode(CarouselProperties.self, ["pt_img_border_width": 20])
        XCTAssertEqual(carousel.pt_img_border_width, 8)
    }

    func testValuesAtTheCapsAreKept() throws {
        let carousel = try decode(CarouselProperties.self, ["pt_img_corner_radius": 10, "pt_img_border_width": "8"])
        XCTAssertEqual(carousel.pt_img_corner_radius, 10)
        XCTAssertEqual(carousel.pt_img_border_width, 8)
    }

    func testValuesBelowTheCapsAreKept() throws {
        let carousel = try decode(CarouselProperties.self, ["pt_img_corner_radius": "4", "pt_img_border_width": 2.5])
        XCTAssertEqual(carousel.pt_img_corner_radius, 4)
        XCTAssertEqual(carousel.pt_img_border_width, 2.5)
    }

    func testNegativeValuesBecomeZero() throws {
        let carousel = try decode(CarouselProperties.self, ["pt_img_corner_radius": -5, "pt_img_border_width": "-1"])
        XCTAssertEqual(carousel.pt_img_corner_radius, 0)
        XCTAssertEqual(carousel.pt_img_border_width, 0)
    }

    func testNonFiniteValuesBecomeZero() throws {
        let carousel = try decode(CarouselProperties.self, ["pt_img_corner_radius": "inf", "pt_img_border_width": "nan"])
        XCTAssertEqual(carousel.pt_img_corner_radius, 0)
        XCTAssertEqual(carousel.pt_img_border_width, 0)
    }

    func testMissingKeysDecodeAsNil() throws {
        let carousel = try decode(CarouselProperties.self, ["pt_title": "Title"])
        XCTAssertEqual(carousel.pt_title, "Title")
        XCTAssertNil(carousel.pt_img_corner_radius)
        XCTAssertNil(carousel.pt_img_border_width)
    }

    // MARK: - Every template model

    func testEveryTemplateModelCapsBothValues() throws {
        let fields: [String: Any] = ["pt_title": "Title", "pt_img_corner_radius": "25", "pt_img_border_width": "20"]

        let carousel = try decode(CarouselProperties.self, fields)
        let timer = try decode(TimerTemplateProperties.self, fields)
        let verticalImage = try decode(VerticalImageProperties.self, fields)
        let rating = try decode(RatingProperties.self, fields)

        XCTAssertEqual(carousel.pt_img_corner_radius, 10)
        XCTAssertEqual(carousel.pt_img_border_width, 8)
        XCTAssertEqual(timer.pt_img_corner_radius, 10)
        XCTAssertEqual(timer.pt_img_border_width, 8)
        XCTAssertEqual(verticalImage.pt_img_corner_radius, 10)
        XCTAssertEqual(verticalImage.pt_img_border_width, 8)
        XCTAssertEqual(rating.pt_img_corner_radius, 10)
        XCTAssertEqual(rating.pt_img_border_width, 8)
    }

    func testEveryTemplateModelDecodesWithoutStylingKeys() throws {
        let fields: [String: Any] = ["pt_title": "Title"]

        let carousel = try decode(CarouselProperties.self, fields)
        let timer = try decode(TimerTemplateProperties.self, fields)
        let verticalImage = try decode(VerticalImageProperties.self, fields)
        let rating = try decode(RatingProperties.self, fields)

        XCTAssertNil(carousel.pt_img_corner_radius)
        XCTAssertNil(carousel.pt_img_border_width)
        XCTAssertNil(timer.pt_img_corner_radius)
        XCTAssertNil(timer.pt_img_border_width)
        XCTAssertNil(verticalImage.pt_img_corner_radius)
        XCTAssertNil(verticalImage.pt_img_border_width)
        XCTAssertNil(rating.pt_img_corner_radius)
        XCTAssertNil(rating.pt_img_border_width)
    }
}
