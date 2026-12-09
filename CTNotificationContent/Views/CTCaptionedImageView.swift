import UIKit
import AVFoundation
import SDWebImage

struct CaptionedImageViewComponents {
    var caption: String = ""
    var subcaption: String = ""
    var imageUrl: String = ""
    var actionUrl: String = ""
    var bgColor: String = ""
    var captionColor: String = ""
    var subcaptionColor: String = ""
    var bgColorDark: String = ""
    var captionColorDark: String = ""
    var subcaptionColorDark: String = ""
    var imageDescription: String = ""
    var imgCornerRadius: CGFloat = 0
    var imgBorderWidth: CGFloat = 0
    var imgBorderClr: String = ConstantKeys.kDefaultBorderColor
    var rootHeight: CGFloat = 0
}

protocol CTImageStyling: AnyObject {
    func applyImageStyling(cornerRadius: CGFloat, borderWidth: CGFloat, borderClr: String, rootHeight: CGFloat)
}

func makeStyledImageView() -> SDAnimatedImageView & CTImageStyling {
    return CTStyledImageView()
}

fileprivate final class CTStyledImageView: SDAnimatedImageView, CTImageStyling {
    private var cornerRadiusPercent: CGFloat = 0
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
        visibleImageBorder.borderWidth = CTUtiltiy.resolveBorderWidth(borderWidth, rootHeight: rootHeight)
        visibleImageBorder.borderColor = UIColor(hex: borderClr)?.cgColor ?? UIColor.lightGray.cgColor
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard cornerRadiusPercent > 0 || visibleImageBorder.borderWidth > 0 else {
            return
        }
        var visibleRect = bounds
        if contentMode == .scaleAspectFit, let imageSize = image?.size, imageSize.width > 0, imageSize.height > 0 {
            visibleRect = AVMakeRect(aspectRatio: imageSize, insideRect: bounds)
        }
        let cornerRadius = min(CTUtiltiy.resolveCornerRadius(cornerRadiusPercent, rootHeight: visibleRect.height),
                               min(visibleRect.width, visibleRect.height) / 2)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        visibleImageMask.backgroundColor = UIColor.black.cgColor
        visibleImageMask.frame = visibleRect
        visibleImageMask.cornerRadius = cornerRadius
        layer.mask = visibleImageMask
        visibleImageBorder.frame = visibleRect
        visibleImageBorder.cornerRadius = cornerRadius
        if visibleImageBorder.superlayer == nil {
            layer.addSublayer(visibleImageBorder)
        }
        CATransaction.commit()
    }
}

class CTCaptionedImageView : UIView {
    var components = CaptionedImageViewComponents()
    var isGifSupported: Bool = false

    private var imageView: SDAnimatedImageView & CTImageStyling = {
        let imageView = makeStyledImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.layer.masksToBounds = true
        imageView.isAccessibilityElement = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    private var captionLabel: UILabel = {
        let captionLabel = UILabel()
        captionLabel.textAlignment = .left
        captionLabel.adjustsFontSizeToFitWidth = false
        captionLabel.font = UIFont.boldSystemFont(ofSize: 16.0)
        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        return captionLabel
    }()
    private var subcaptionLabel: UILabel = {
        let subcaptionLabel = UILabel()
        subcaptionLabel.textAlignment = .left
        subcaptionLabel.adjustsFontSizeToFitWidth = false
        subcaptionLabel.font = UIFont.systemFont(ofSize: 12.0)
        subcaptionLabel.translatesAutoresizingMaskIntoConstraints = false
        return subcaptionLabel
    }()

    init(components: CaptionedImageViewComponents, isGifSupported: Bool) {
        super.init(frame: .zero)

        self.components = components
        self.isGifSupported = isGifSupported
        setUpViews()
        setupConstraints()
    }
    
    override init(frame: CGRect) {
        super.init(frame: .zero)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setUpViews() {
        addSubview(imageView)
        addSubview(captionLabel)
        addSubview(subcaptionLabel)

        if isGifSupported {
            // No early return here. The caption, subcaption and colours are set
            // after this if/else, and they must be set even when the gif is not.
            if let url = URL(string: components.imageUrl) {
                self.imageView.sd_setImage(with: url, completed: { [weak self] (image, error, _, _) in
                    guard let self = self else {
                        CTContentLog.debug("View deallocated before gif arrived")
                        return
                    }
                    guard image != nil else {
                        CTContentLog.error("Gif load failed, rendering caption only, url=\(CTContentLog.loggableURL(self.components.imageUrl)), error=\(error?.localizedDescription ?? "nil image, no error")")
                        return
                    }
                    CTContentLog.debug("Gif loaded, url=\(self.components.imageUrl)")
                    self.imageView.accessibilityLabel = self.components.imageDescription
                    self.applyImageStyling()
                    self.activateImageViewContraints()
                })
            } else {
                CTContentLog.error("Gif url parse failed, rendering caption only, url=\(CTContentLog.loggableURL(components.imageUrl))")
            }
        } else if !components.imageUrl.isEmpty {
            // An empty url is the text only view that templates fall back to.
            // There is nothing to download, so there is nothing to log either.
            CTUtiltiy.checkImageUrlValid(imageUrl: components.imageUrl) { [weak self] (imageData) in
                DispatchQueue.main.async {
                    guard let self = self else {
                        CTContentLog.debug("View deallocated before image arrived")
                        return
                    }
                    guard let imageData = imageData else {
                        CTContentLog.error("Nil image data, rendering caption only, url=\(CTContentLog.loggableURL(self.components.imageUrl))")
                        return
                    }
                    self.imageView.image = imageData
                    self.imageView.accessibilityLabel = self.components.imageDescription
                    self.applyImageStyling()
                    self.activateImageViewContraints()
                }
            }
        }
        captionLabel.setHTMLText(components.caption)
        subcaptionLabel.setHTMLText(components.subcaption)
        updateInterfaceColors()
    }
    
    @objc public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
            super.traitCollectionDidChange(previousTraitCollection)
            
            if traitCollection.userInterfaceStyle != previousTraitCollection?.userInterfaceStyle {
                updateInterfaceColors()
            }
    }
    
    func updateInterfaceColors() {
        let isDarkMode = traitCollection.userInterfaceStyle == .dark
        
        imageView.backgroundColor = UIColor(hex: isDarkMode ? components.bgColorDark : components.bgColor)
        captionLabel.textColor = UIColor(hex: isDarkMode ? components.captionColorDark : components.captionColor)
        subcaptionLabel.textColor = UIColor(hex: isDarkMode ? components.subcaptionColorDark : components.subcaptionColor)
    }
    
    private func applyImageStyling() {
        imageView.applyImageStyling(
            cornerRadius: components.imgCornerRadius,
            borderWidth: components.imgBorderWidth,
            borderClr: components.imgBorderClr,
            rootHeight: components.rootHeight
        )
    }

    func setupConstraints() {
        NSLayoutConstraint.activate([
            captionLabel.topAnchor.constraint(equalTo: bottomAnchor, constant: -(CTUtiltiy.getCaptionHeight() - Constraints.kCaptionTopPadding)),
               captionLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constraints.kCaptionLeftPadding),
               captionLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constraints.kCaptionLeftPadding),
               captionLabel.heightAnchor.constraint(equalToConstant: Constraints.kCaptionHeight),
               
               subcaptionLabel.topAnchor.constraint(equalTo: bottomAnchor, constant: -(Constraints.kSubCaptionHeight + Constraints.kSubCaptionTopPadding)),
               subcaptionLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constraints.kCaptionLeftPadding),
               subcaptionLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constraints.kCaptionLeftPadding),
               subcaptionLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Constraints.kSubCaptionTopPadding),
               subcaptionLabel.heightAnchor.constraint(equalToConstant: Constraints.kSubCaptionHeight)
           ])
    }
    
    func activateImageViewContraints() {
        NSLayoutConstraint.activate([
           imageView.topAnchor.constraint(equalTo: topAnchor, constant: -Constraints.kImageBorderWidth),
           imageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: -Constraints.kImageBorderWidth),
           imageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: Constraints.kImageBorderWidth),
           imageView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -CTUtiltiy.getCaptionHeight())
        ])
    }
}

extension UIColor {
    public convenience init?(hex: String) {
        let red, green, blue, alpha: CGFloat

        var hexString = hex
        if hexString.hasPrefix("#") {
            hexString.remove(at: hexString.startIndex)
        }

        // Must be 6 or 8 characters
        guard hexString.count == 6 || hexString.count == 8 else {
            if !hex.isEmpty {
                // An empty value is normal. It means the payload left the colour
                // out, and the view keeps its own default.
                CTContentLog.error("Invalid hex color, expected 6 or 8 digits, using default, value=\(hex)")
            }
            return nil
        }

        let scanner = Scanner(string: hexString)
        var hexNumber: UInt64 = 0

        if scanner.scanHexInt64(&hexNumber) {
            if hexString.count == 8 {
                red = CGFloat((hexNumber & 0xFF000000) >> 24) / 255
                green = CGFloat((hexNumber & 0x00FF0000) >> 16) / 255
                blue = CGFloat((hexNumber & 0x0000FF00) >> 8) / 255
                alpha = CGFloat(hexNumber & 0x000000FF) / 255
            } else {
                red = CGFloat((hexNumber & 0xFF0000) >> 16) / 255
                green = CGFloat((hexNumber & 0x00FF00) >> 8) / 255
                blue = CGFloat(hexNumber & 0x0000FF) / 255
                alpha = 1.0
            }

            self.init(red: red, green: green, blue: blue, alpha: alpha)
            return
        }

        CTContentLog.error("Hex color parse failed, using default, value=\(hex)")
        return nil
    }
}
