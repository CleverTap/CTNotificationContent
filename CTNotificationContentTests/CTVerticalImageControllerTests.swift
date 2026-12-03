import XCTest
import UIKit
import SDWebImage
@testable import CTNotificationContent

final class CTVerticalImageControllerTests: XCTestCase {

    private let viewWidth: CGFloat = 390
    private var temporaryFiles: [URL] = []

    override func tearDown() {
        for fileURL in temporaryFiles {
            try? FileManager.default.removeItem(at: fileURL)
        }
        temporaryFiles = []
        super.tearDown()
    }

    // MARK: - Helpers

    private func writeImageFile(width: CGFloat, height: CGFloat) throws -> String {
        let imageFile = FileManager.default.temporaryDirectory
            .appendingPathComponent("vertical_image_\(UUID().uuidString).png")
        let rendererFormat = UIGraphicsImageRendererFormat()
        rendererFormat.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: rendererFormat).image { context in
            UIColor.blue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
        try XCTUnwrap(image.pngData()).write(to: imageFile)
        temporaryFiles.append(imageFile)
        return imageFile.absoluteString
    }

    @discardableResult
    private func runLoop(until condition: () -> Bool, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() && Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        return condition()
    }

    private func animatedImageViews(in view: UIView) -> [SDAnimatedImageView] {
        var animatedViews: [SDAnimatedImageView] = []
        if let animatedView = view as? SDAnimatedImageView {
            animatedViews.append(animatedView)
        }
        for subview in view.subviews {
            animatedViews.append(contentsOf: animatedImageViews(in: subview))
        }
        return animatedViews
    }

    private func loadedBigImageView(imageWidth: CGFloat = 600, imageHeight: CGFloat = 900,
                                    styleFields: [String: Any]) throws -> SDAnimatedImageView {
        var templateFields: [String: Any] = ["pt_title": "Title", "pt_msg": "Message",
                                             "pt_big_img": try writeImageFile(width: imageWidth, height: imageHeight)]
        templateFields.merge(styleFields) { _, testValue in testValue }
        let jsonData = try JSONSerialization.data(withJSONObject: templateFields)

        let controller = CTVerticalImageController()
        controller.data = try XCTUnwrap(String(data: jsonData, encoding: .utf8))
        controller.loadViewIfNeeded()
        controller.view.frame = CGRect(x: 0, y: 0, width: viewWidth, height: 400)

        let bigImageView = try XCTUnwrap(animatedImageViews(in: controller.view).first)
        XCTAssertTrue(runLoop(until: { bigImageView.image != nil }, timeout: 5))
        runLoop(until: { false }, timeout: 0.2)
        controller.view.layoutIfNeeded()
        return bigImageView
    }

    private func border(of imageView: UIImageView) -> CALayer? {
        return imageView.layer.sublayers?.first { $0.borderWidth > 0 }
    }

    // MARK: - Corner radius and border

    func testImageHasNoStylingWhenPayloadHasNone() throws {
        let bigImageView = try loadedBigImageView(styleFields: [:])

        XCTAssertNil(bigImageView.layer.mask)
        XCTAssertNil(border(of: bigImageView))
        XCTAssertEqual(bigImageView.layer.cornerRadius, 0)
    }

    func testCornersAndBorderCoverTheFilledBox() throws {
        let bigImageView = try loadedBigImageView(styleFields: [
            "pt_img_corner_radius": "10",
            "pt_img_border_width": "8",
            "pt_img_border_clr": "#4233d0ff"
        ])

        let imageHeight = viewWidth * 0.38 * 4 / 3
        let rootHeight = 10 + imageHeight + 10
        XCTAssertEqual(bigImageView.bounds.height, imageHeight, accuracy: 0.5)
        let mask = try XCTUnwrap(bigImageView.layer.mask)
        XCTAssertEqual(mask.frame, bigImageView.bounds)
        XCTAssertEqual(mask.cornerRadius, bigImageView.bounds.height * 10 / 100, accuracy: 0.01)
        let imageBorder = try XCTUnwrap(border(of: bigImageView))
        XCTAssertEqual(imageBorder.frame, mask.frame)
        XCTAssertEqual(imageBorder.borderWidth, rootHeight * 8 / 1000, accuracy: 0.01)
        XCTAssertEqual(imageBorder.borderColor, UIColor(hex: "#4233d0ff")?.cgColor)
    }

    func testCornersAndBorderAboveTheCapsRenderAtTheCaps() throws {
        let bigImageView = try loadedBigImageView(styleFields: [
            "pt_img_corner_radius": "25",
            "pt_img_border_width": "20"
        ])

        let rootHeight = 10 + viewWidth * 0.38 * 4 / 3 + 10
        let mask = try XCTUnwrap(bigImageView.layer.mask)
        XCTAssertEqual(mask.cornerRadius, bigImageView.bounds.height * 10 / 100, accuracy: 0.01)
        XCTAssertEqual(try XCTUnwrap(border(of: bigImageView)).borderWidth, rootHeight * 8 / 1000, accuracy: 0.01)
    }

    func testCornersAndBorderFollowAWideImageWithFitCenter() throws {
        let bigImageView = try loadedBigImageView(imageWidth: 900, imageHeight: 600, styleFields: [
            "pt_scale_type": "FIT_CENTER",
            "pt_img_corner_radius": "10",
            "pt_img_border_width": "8"
        ])

        let boxBounds = bigImageView.bounds
        let visibleHeight = boxBounds.width * 600 / 900
        let mask = try XCTUnwrap(bigImageView.layer.mask)
        XCTAssertEqual(mask.frame.width, boxBounds.width, accuracy: 0.01)
        XCTAssertEqual(mask.frame.height, visibleHeight, accuracy: 0.01)
        XCTAssertEqual(mask.frame.midY, boxBounds.midY, accuracy: 0.01)
        XCTAssertEqual(mask.cornerRadius, visibleHeight * 10 / 100, accuracy: 0.01)
        XCTAssertEqual(try XCTUnwrap(border(of: bigImageView)).frame, mask.frame)
    }
}
