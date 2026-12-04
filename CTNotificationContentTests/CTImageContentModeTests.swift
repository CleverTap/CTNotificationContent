import XCTest
import UIKit
import SDWebImage
@testable import CTNotificationContent

final class CTImageContentModeTests: XCTestCase {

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
            .appendingPathComponent("image_content_mode_\(Int(width))x\(Int(height))_\(UUID().uuidString).png")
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

    private func jsonString(_ fields: [String: Any]) throws -> String {
        let jsonData = try JSONSerialization.data(withJSONObject: fields)
        return try XCTUnwrap(String(data: jsonData, encoding: .utf8))
    }

    private func makeCarouselController(templateType: String, fields: [String: Any]) throws -> CTCarouselController {
        let controller = CTCarouselController()
        controller.templateType = templateType
        controller.data = try jsonString(fields)
        return controller
    }

    private func makeTimerController(fields: [String: Any]) throws -> CTTimerTemplateController {
        var timerFields: [String: Any] = [
            "pt_title": "Running title",
            "pt_msg": "Running message",
            "pt_timer_threshold": "60"
        ]
        timerFields.merge(fields) { _, testValue in testValue }
        let controller = CTTimerTemplateController()
        controller.data = try jsonString(timerFields)
        controller.notificationDeliveryDate = Date()
        return controller
    }

    @discardableResult
    private func runLoop(until condition: () -> Bool, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() && Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        return condition()
    }

    private func imageContentMode(of itemView: CTCaptionedImageView) throws -> UIView.ContentMode {
        return try XCTUnwrap(itemView.subviews.compactMap { $0 as? UIImageView }.first).contentMode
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

    private func loadedImageItemViews(of controller: CTCarouselController) -> [CTCaptionedImageView] {
        return controller.itemViews.filter { !$0.components.imageUrl.isEmpty }
    }

    // MARK: - Captioned image view

    func testCaptionedImageViewFits() throws {
        let itemView = CTCaptionedImageView(components: CaptionedImageViewComponents(), isGifSupported: false)
        XCTAssertEqual(try imageContentMode(of: itemView), .scaleAspectFit)
    }

    // MARK: - Basic template

    func testBasicTemplateFits() throws {
        let imageUrl = try writeImageFile(width: 1200, height: 800)
        let controller = try makeCarouselController(templateType: TemplateConstants.kTemplateBasic,
                                                    fields: ["pt_title": "Title", "pt_big_img": imageUrl])
        controller.loadViewIfNeeded()

        XCTAssertTrue(runLoop(until: { !loadedImageItemViews(of: controller).isEmpty }, timeout: 5))
        XCTAssertEqual(try imageContentMode(of: try XCTUnwrap(loadedImageItemViews(of: controller).first)), .scaleAspectFit)
    }

    func testBasicTemplateIgnoresCenterCrop() throws {
        let imageUrl = try writeImageFile(width: 1000, height: 500)
        let controller = try makeCarouselController(templateType: TemplateConstants.kTemplateBasic,
                                                    fields: ["pt_title": "Title", "pt_big_img": imageUrl, "pt_scale_type": "CENTER_CROP"])
        controller.loadViewIfNeeded()

        XCTAssertTrue(runLoop(until: { !loadedImageItemViews(of: controller).isEmpty }, timeout: 5))
        XCTAssertEqual(try imageContentMode(of: try XCTUnwrap(loadedImageItemViews(of: controller).first)), .scaleAspectFit)
    }

    // MARK: - Carousels

    func testManualCarouselFitsEverySlide() throws {
        let firstImageUrl = try writeImageFile(width: 1200, height: 800)
        let secondImageUrl = try writeImageFile(width: 1000, height: 500)
        let controller = try makeCarouselController(templateType: TemplateConstants.kTemplateManualCarousel,
                                                    fields: ["pt_title": "Title", "pt_img1": firstImageUrl, "pt_img2": secondImageUrl])
        controller.loadViewIfNeeded()

        XCTAssertTrue(runLoop(until: { loadedImageItemViews(of: controller).count == 2 }, timeout: 5))
        for itemView in loadedImageItemViews(of: controller) {
            XCTAssertEqual(try imageContentMode(of: itemView), .scaleAspectFit)
        }
    }

    func testAutoCarouselIgnoresCenterCrop() throws {
        let firstImageUrl = try writeImageFile(width: 1200, height: 800)
        let secondImageUrl = try writeImageFile(width: 1600, height: 900)
        let controller = try makeCarouselController(templateType: TemplateConstants.kTemplateAutoCarousel,
                                                    fields: ["pt_title": "Title", "pt_img1": firstImageUrl, "pt_img2": secondImageUrl, "pt_scale_type": "CENTER_CROP"])
        controller.loadViewIfNeeded()

        XCTAssertTrue(runLoop(until: { loadedImageItemViews(of: controller).count == 2 }, timeout: 5))
        controller.timer?.invalidate()
        controller.timer = nil
        for itemView in loadedImageItemViews(of: controller) {
            XCTAssertEqual(try imageContentMode(of: itemView), .scaleAspectFit)
        }
    }

    // MARK: - Timer template

    func testTimerImageFits() throws {
        let controller = try makeTimerController(fields: [:])
        controller.loadViewIfNeeded()

        let timerImageView = try XCTUnwrap(animatedImageViews(in: controller.view).first)
        XCTAssertEqual(timerImageView.contentMode, .scaleAspectFit)
    }

    func testTimerImageIgnoresCenterCrop() throws {
        let controller = try makeTimerController(fields: ["pt_scale_type": "CENTER_CROP"])
        controller.loadViewIfNeeded()

        let timerImageView = try XCTUnwrap(animatedImageViews(in: controller.view).first)
        XCTAssertEqual(timerImageView.contentMode, .scaleAspectFit)
    }

    // MARK: - Vertical image template

    private func verticalImageContentMode(scaleType: String?) throws -> UIView.ContentMode {
        let imageUrl = try writeImageFile(width: 600, height: 900)
        var fields: [String: Any] = ["pt_title": "Title", "pt_msg": "Message", "pt_big_img": imageUrl]
        if let scaleType = scaleType {
            fields["pt_scale_type"] = scaleType
        }
        let controller = CTVerticalImageController()
        controller.data = try jsonString(fields)
        controller.loadViewIfNeeded()

        let bigImageView = try XCTUnwrap(animatedImageViews(in: controller.view).first)
        XCTAssertTrue(runLoop(until: { bigImageView.image != nil }, timeout: 5))
        runLoop(until: { false }, timeout: 0.2)
        return bigImageView.contentMode
    }

    func testVerticalImageFillsByDefault() throws {
        XCTAssertEqual(try verticalImageContentMode(scaleType: nil), .scaleAspectFill)
    }

    func testVerticalImageFitsWithFitCenter() throws {
        XCTAssertEqual(try verticalImageContentMode(scaleType: "FIT_CENTER"), .scaleAspectFit)
    }
}
