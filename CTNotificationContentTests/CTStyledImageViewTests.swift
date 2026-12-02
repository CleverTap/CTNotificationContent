import XCTest
import UIKit
@testable import CTNotificationContent

final class CTStyledImageViewTests: XCTestCase {

    private let sixteenByNineBounds = CGRect(x: 0, y: 0, width: 400, height: 225)

    private func makeImage(width: CGFloat, height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    private func makeStyledView(image: UIImage?, contentMode: UIView.ContentMode = .scaleAspectFit) -> CTStyledImageView {
        let styledView = CTStyledImageView(frame: sixteenByNineBounds)
        styledView.contentMode = contentMode
        styledView.image = image
        return styledView
    }

    private func borderLayer(of styledView: CTStyledImageView) -> CALayer? {
        return styledView.layer.sublayers?.first { $0.borderWidth > 0 }
    }

    // MARK: - Visible image rect

    func testSquareImageSitsInTheMiddleOfTheBox() {
        let visibleRect = CTStyledImageView.visibleImageRect(imageSize: CGSize(width: 800, height: 800), in: sixteenByNineBounds, contentMode: .scaleAspectFit)
        XCTAssertEqual(visibleRect, CGRect(x: 87.5, y: 0, width: 225, height: 225))
    }

    func testWideImageSitsInTheMiddleOfTheBox() {
        let visibleRect = CTStyledImageView.visibleImageRect(imageSize: CGSize(width: 1000, height: 500), in: sixteenByNineBounds, contentMode: .scaleAspectFit)
        XCTAssertEqual(visibleRect, CGRect(x: 0, y: 12.5, width: 400, height: 200))
    }

    func testSixteenByNineImageFillsTheBox() {
        let visibleRect = CTStyledImageView.visibleImageRect(imageSize: CGSize(width: 800, height: 450), in: sixteenByNineBounds, contentMode: .scaleAspectFit)
        XCTAssertEqual(visibleRect, sixteenByNineBounds)
    }

    func testAspectFillImageFillsTheBox() {
        let visibleRect = CTStyledImageView.visibleImageRect(imageSize: CGSize(width: 800, height: 800), in: sixteenByNineBounds, contentMode: .scaleAspectFill)
        XCTAssertEqual(visibleRect, sixteenByNineBounds)
    }

    func testMissingImageUsesTheBox() {
        let visibleRect = CTStyledImageView.visibleImageRect(imageSize: .zero, in: sixteenByNineBounds, contentMode: .scaleAspectFit)
        XCTAssertEqual(visibleRect, sixteenByNineBounds)
    }

    // MARK: - Corner radius

    func testCornerRadiusIsAPercentOfTheVisibleImageHeight() {
        let cornerRadius = CTStyledImageView.visibleImageCornerRadius(20, in: CGRect(x: 0, y: 12.5, width: 400, height: 200))
        XCTAssertEqual(cornerRadius, 40)
    }

    func testCornerRadiusIsCappedAtHalfTheShorterSide() {
        let cornerRadius = CTStyledImageView.visibleImageCornerRadius(20, in: CGRect(x: 162.5, y: 0, width: 75, height: 225))
        XCTAssertEqual(cornerRadius, 37.5)
    }

    // MARK: - View styling

    func testRoundingFollowsTheVisibleImage() throws {
        let styledView = makeStyledView(image: makeImage(width: 800, height: 800))
        styledView.applyImageStyling(cornerRadius: 20, borderWidth: 0, borderClr: ConstantKeys.kDefaultBorderColor, rootHeight: 300)
        styledView.layoutIfNeeded()

        let mask = try XCTUnwrap(styledView.layer.mask)
        XCTAssertEqual(mask.frame, CGRect(x: 87.5, y: 0, width: 225, height: 225))
        XCTAssertEqual(mask.cornerRadius, 45)
        XCTAssertEqual(styledView.layer.cornerRadius, 0)
        XCTAssertNil(borderLayer(of: styledView))
    }

    func testBorderFollowsTheVisibleImage() throws {
        let styledView = makeStyledView(image: makeImage(width: 800, height: 800))
        styledView.applyImageStyling(cornerRadius: 20, borderWidth: 10, borderClr: "#FF0000", rootHeight: 300)
        styledView.layoutIfNeeded()

        let border = try XCTUnwrap(borderLayer(of: styledView))
        XCTAssertEqual(border.frame, CGRect(x: 87.5, y: 0, width: 225, height: 225))
        XCTAssertEqual(border.cornerRadius, 45)
        XCTAssertEqual(border.borderWidth, 3)
        XCTAssertEqual(border.borderColor, UIColor(hex: "#FF0000")?.cgColor)
        XCTAssertEqual(styledView.layer.borderWidth, 0)
    }

    func testStylingMovesWhenTheImageChanges() throws {
        let styledView = makeStyledView(image: makeImage(width: 800, height: 800))
        styledView.applyImageStyling(cornerRadius: 20, borderWidth: 10, borderClr: "#FF0000", rootHeight: 300)
        styledView.layoutIfNeeded()

        styledView.image = makeImage(width: 1000, height: 500)
        styledView.layoutIfNeeded()

        let mask = try XCTUnwrap(styledView.layer.mask)
        XCTAssertEqual(mask.frame, CGRect(x: 0, y: 12.5, width: 400, height: 200))
        XCTAssertEqual(mask.cornerRadius, 40)
        XCTAssertEqual(try XCTUnwrap(borderLayer(of: styledView)).frame, mask.frame)
    }

    func testStylingMovesWhenTheContentModeChanges() throws {
        let styledView = makeStyledView(image: makeImage(width: 800, height: 800))
        styledView.applyImageStyling(cornerRadius: 20, borderWidth: 0, borderClr: ConstantKeys.kDefaultBorderColor, rootHeight: 300)
        styledView.layoutIfNeeded()

        styledView.contentMode = .scaleAspectFill
        styledView.layoutIfNeeded()

        XCTAssertEqual(try XCTUnwrap(styledView.layer.mask).frame, sixteenByNineBounds)
    }

    func testNoStylingLeavesTheViewAlone() {
        let styledView = makeStyledView(image: makeImage(width: 800, height: 800))
        styledView.applyImageStyling(cornerRadius: 0, borderWidth: 0, borderClr: ConstantKeys.kDefaultBorderColor, rootHeight: 300)
        styledView.layoutIfNeeded()

        XCTAssertNil(styledView.layer.mask)
        XCTAssertNil(borderLayer(of: styledView))
    }
}
