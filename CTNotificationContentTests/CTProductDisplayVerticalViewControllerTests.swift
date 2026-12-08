import XCTest
import UIKit
@testable import CTNotificationContent

final class CTProductDisplayVerticalViewControllerTests: XCTestCase {

    private func makeController(prices: [String: String]) throws -> CTProductDisplayVerticalViewController {
        var fields: [String: String] = [
            "pt_img1": "", "pt_img2": "", "pt_img3": "",
            "pt_bt1": "Product 1", "pt_bt2": "Product 2", "pt_bt3": "Product 3",
            "pt_st1": "Detail 1", "pt_st2": "Detail 2", "pt_st3": "Detail 3",
            "pt_dl1": "https://example.com/1", "pt_dl2": "https://example.com/2", "pt_dl3": "https://example.com/3",
            "pt_product_display_action": "Buy"
        ]
        fields.merge(prices) { _, testValue in testValue }
        let jsonData = try JSONSerialization.data(withJSONObject: fields)
        let jsonString = try XCTUnwrap(String(data: jsonData, encoding: .utf8))
        let controller = try XCTUnwrap(CTUtiltiy.getControllerType(jsonString: jsonString) as? CTProductDisplayVerticalViewController)
        controller.loadViewIfNeeded()
        return controller
    }

    private func tapThumbnail(_ thumbnail: UIImageView, on controller: CTProductDisplayVerticalViewController) throws {
        let recognizer = try XCTUnwrap(thumbnail.gestureRecognizers?.first as? UITapGestureRecognizer)
        controller.smallImageAction(recognizer)
    }

    func testPriceShownAsSentWhenNotificationOpens() throws {
        let controller = try makeController(prices: ["pt_price1": "50", "pt_price2": "$75", "pt_price3": "€99"])
        XCTAssertEqual(controller.priceLabel.text, "50")
    }

    func testPriceWithCurrencySymbolIsNotPrefixed() throws {
        let controller = try makeController(prices: ["pt_price1": "$50", "pt_price2": "€75", "pt_price3": "₹99"])
        XCTAssertEqual(controller.priceLabel.text, "$50")
    }

    func testThumbnailTapsShowEachPriceAsSent() throws {
        let controller = try makeController(prices: ["pt_price1": "50", "pt_price2": "$75", "pt_price3": "₹ 99"])

        try tapThumbnail(controller.smallImageBtn2, on: controller)
        XCTAssertEqual(controller.priceLabel.text, "$75")

        try tapThumbnail(controller.smallImageBtn3, on: controller)
        XCTAssertEqual(controller.priceLabel.text, "₹ 99")

        try tapThumbnail(controller.smallImageBtn1, on: controller)
        XCTAssertEqual(controller.priceLabel.text, "50")
    }

    func testMissingThirdPriceShowsEmptyLabel() throws {
        let controller = try makeController(prices: ["pt_price1": "50", "pt_price2": "75"])

        try tapThumbnail(controller.smallImageBtn3, on: controller)
        XCTAssertEqual(controller.priceLabel.text, "")
    }
}
