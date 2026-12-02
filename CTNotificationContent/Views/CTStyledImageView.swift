import UIKit
import SDWebImage

class CTStyledImageView: SDAnimatedImageView {
    private var cornerRadiusPercent: CGFloat = 0
    private var resolvedBorderWidth: CGFloat = 0
    private var resolvedBorderColor: CGColor?
    private let visibleImageMask = CALayer()
    private let visibleImageBorder = CALayer()

    override var image: UIImage? {
        didSet { setNeedsLayout() }
    }

    override var contentMode: UIView.ContentMode {
        didSet { setNeedsLayout() }
    }

    func applyImageStyling(cornerRadius: CGFloat, borderWidth: CGFloat, borderClr: String, rootHeight: CGFloat) {
        cornerRadiusPercent = cornerRadius
        resolvedBorderWidth = CTUtiltiy.resolveBorderWidth(borderWidth, rootHeight: rootHeight)
        resolvedBorderColor = UIColor(hex: borderClr)?.cgColor ?? layer.borderColor
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateVisibleImageStyling()
    }

    static func visibleImageRect(imageSize: CGSize, in bounds: CGRect, contentMode: UIView.ContentMode) -> CGRect {
        guard contentMode == .scaleAspectFit,
              imageSize.width > 0, imageSize.height > 0,
              bounds.width > 0, bounds.height > 0 else {
            return bounds
        }
        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let fittedSize = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        return CGRect(x: bounds.midX - fittedSize.width / 2,
                      y: bounds.midY - fittedSize.height / 2,
                      width: fittedSize.width,
                      height: fittedSize.height)
    }

    static func visibleImageCornerRadius(_ value: CGFloat, in visibleRect: CGRect) -> CGFloat {
        let requestedRadius = CTUtiltiy.resolveCornerRadius(value, rootHeight: visibleRect.height)
        return min(requestedRadius, min(visibleRect.width, visibleRect.height) / 2)
    }

    private func updateVisibleImageStyling() {
        guard cornerRadiusPercent > 0 || resolvedBorderWidth > 0 else {
            return
        }
        let visibleRect = CTStyledImageView.visibleImageRect(imageSize: image?.size ?? .zero, in: bounds, contentMode: contentMode)
        let cornerRadius = CTStyledImageView.visibleImageCornerRadius(cornerRadiusPercent, in: visibleRect)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        visibleImageMask.backgroundColor = UIColor.black.cgColor
        visibleImageMask.frame = visibleRect
        visibleImageMask.cornerRadius = cornerRadius
        layer.mask = visibleImageMask
        if resolvedBorderWidth > 0 {
            visibleImageBorder.frame = visibleRect
            visibleImageBorder.cornerRadius = cornerRadius
            visibleImageBorder.borderWidth = resolvedBorderWidth
            visibleImageBorder.borderColor = resolvedBorderColor
            if visibleImageBorder.superlayer == nil {
                layer.addSublayer(visibleImageBorder)
            }
        }
        CATransaction.commit()
    }
}
