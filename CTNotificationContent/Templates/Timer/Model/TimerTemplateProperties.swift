//
//  TimerTemplateProperties.swift
//  CleverTap-iOS-SDK
//
//  Created by Aishwarya Nanna on 26/08/22.
//

import Foundation

struct TimerTemplateProperties: Decodable {
    let pt_title: String?
    let pt_title_alt: String?
    let pt_msg: String?
    let pt_msg_alt: String?
    let pt_msg_summary: String?
    let pt_dl1: String?
    let pt_big_img: String?
    let pt_big_img_alt: String?
    let pt_bg: String?
    let pt_bg_dark: String?
    let pt_chrono_title_clr: String?
    let pt_chrono_title_clr_dark: String?
    let pt_timer_threshold: Int?
    let pt_timer_end: Int?
    let pt_title_clr: String?
    let pt_title_clr_dark: String?
    let pt_msg_clr: String?
    let pt_msg_clr_dark: String?
    let pt_big_img_alt_text: String?
    let pt_big_img_alt_alt_text: String?
    let pt_gif: String?
    let pt_gif_alt: String?

    // Timer box background
    let pt_chrono_bg_clr: String?
    let pt_chrono_bg_clr_dark: String?
    let pt_chrono_grad_clr1: String?
    let pt_chrono_grad_clr2: String?
    let pt_chrono_grad_dir: String?

    // Timer box style ("solid" | "gradient_linear" | "gradient_radial", default "solid")
    let pt_chrono_style: String?

    // Timer box border
    let pt_chrono_border_clr: String?
    let pt_chrono_border_clr_dark: String?
    let pt_chrono_border_width: FlexibleDouble?
    let pt_chrono_border_radius: FlexibleDouble?

    // Image styling
    @CTCappedStylingValue<CTCornerRadiusCap> var pt_img_corner_radius: Double?
    @CTCappedStylingValue<CTBorderWidthCap> var pt_img_border_width: Double?
    let pt_img_border_clr: String?

    enum CodingKeys: String, CodingKey {
        case pt_title, pt_title_alt, pt_msg, pt_msg_alt, pt_msg_summary, pt_dl1, pt_big_img, pt_big_img_alt, pt_bg, pt_bg_dark, pt_chrono_title_clr, pt_chrono_title_clr_dark, pt_timer_threshold, pt_timer_end, pt_title_clr, pt_title_clr_dark, pt_msg_clr, pt_msg_clr_dark, pt_big_img_alt_text, pt_big_img_alt_alt_text, pt_gif, pt_gif_alt
        case pt_chrono_bg_clr, pt_chrono_bg_clr_dark
        case pt_chrono_grad_clr1, pt_chrono_grad_clr2
        case pt_chrono_grad_dir
        case pt_chrono_style
        case pt_chrono_border_clr, pt_chrono_border_clr_dark
        case pt_chrono_border_width, pt_chrono_border_radius
        case pt_img_corner_radius, pt_img_border_width, pt_img_border_clr
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        pt_title = try container.decodeIfPresent(String.self, forKey: .pt_title)
        pt_title_alt = try container.decodeIfPresent(String.self, forKey: .pt_title_alt)
        pt_msg = try container.decodeIfPresent(String.self, forKey: .pt_msg)
        pt_msg_alt = try container.decodeIfPresent(String.self, forKey: .pt_msg_alt)
        pt_msg_summary = try container.decodeIfPresent(String.self, forKey: .pt_msg_summary)
        pt_dl1 = try container.decodeIfPresent(String.self, forKey: .pt_dl1)
        pt_big_img = try container.decodeIfPresent(String.self, forKey: .pt_big_img)
        pt_big_img_alt = try container.decodeIfPresent(String.self, forKey: .pt_big_img_alt)
        pt_bg = try container.decodeIfPresent(String.self, forKey: .pt_bg)
        pt_bg_dark = try container.decodeIfPresent(String.self, forKey: .pt_bg_dark)
        pt_chrono_title_clr = try container.decodeIfPresent(String.self, forKey: .pt_chrono_title_clr)
        pt_chrono_title_clr_dark = try container.decodeIfPresent(String.self, forKey: .pt_chrono_title_clr_dark)
        pt_title_clr = try container.decodeIfPresent(String.self, forKey: .pt_title_clr)
        pt_msg_clr = try container.decodeIfPresent(String.self, forKey: .pt_msg_clr)
        pt_title_clr_dark = try container.decodeIfPresent(String.self, forKey: .pt_title_clr_dark)
        pt_msg_clr_dark = try container.decodeIfPresent(String.self, forKey: .pt_msg_clr_dark)
        pt_big_img_alt_text = try container.decodeIfPresent(String.self, forKey: .pt_big_img_alt_text)
        pt_big_img_alt_alt_text = try container.decodeIfPresent(String.self, forKey: .pt_big_img_alt_alt_text)
        pt_gif = try container.decodeIfPresent(String.self, forKey: .pt_gif)
        pt_gif_alt = try container.decodeIfPresent(String.self, forKey: .pt_gif_alt)

        pt_chrono_bg_clr = try container.decodeIfPresent(String.self, forKey: .pt_chrono_bg_clr)
        pt_chrono_bg_clr_dark = try container.decodeIfPresent(String.self, forKey: .pt_chrono_bg_clr_dark)
        pt_chrono_grad_clr1 = try container.decodeIfPresent(String.self, forKey: .pt_chrono_grad_clr1)
        pt_chrono_grad_clr2 = try container.decodeIfPresent(String.self, forKey: .pt_chrono_grad_clr2)
        pt_chrono_grad_dir = try container.decodeIfPresent(String.self, forKey: .pt_chrono_grad_dir)
        pt_chrono_style = try container.decodeIfPresent(String.self, forKey: .pt_chrono_style)
        pt_chrono_border_clr = try container.decodeIfPresent(String.self, forKey: .pt_chrono_border_clr)
        pt_chrono_border_clr_dark = try container.decodeIfPresent(String.self, forKey: .pt_chrono_border_clr_dark)
        pt_chrono_border_width = try container.decodeIfPresent(FlexibleDouble.self, forKey: .pt_chrono_border_width)
        pt_chrono_border_radius = try container.decodeIfPresent(FlexibleDouble.self, forKey: .pt_chrono_border_radius)

        _pt_img_corner_radius = try container.decode(CTCappedStylingValue<CTCornerRadiusCap>.self, forKey: .pt_img_corner_radius)
        _pt_img_border_width = try container.decode(CTCappedStylingValue<CTBorderWidthCap>.self, forKey: .pt_img_border_width)
        pt_img_border_clr = try container.decodeIfPresent(String.self, forKey: .pt_img_border_clr)

        // Value for pt_timer_threshold and pt_timer_end key can be Int or String if received from JSON data or individual keys respectively, so checked for both case if present or else nil.
        var thresholdValue: Int? = nil
        do {
            if let intValue = try container.decodeIfPresent(Int.self, forKey: .pt_timer_threshold) {
                thresholdValue = intValue
            }
        } catch {
            if let stringValue = try container.decodeIfPresent(String.self, forKey: .pt_timer_threshold) {
                thresholdValue = Int(stringValue)
            }
        }
        pt_timer_threshold = thresholdValue
        
        var timerEndValue: Int? = nil
        do {
            if let intValue = try container.decodeIfPresent(Int.self, forKey: .pt_timer_end) {
                timerEndValue = intValue
            }
        } catch {
            if let stringValue = try container.decodeIfPresent(String.self, forKey: .pt_timer_end) {
                timerEndValue = Int(stringValue)
            }
        }
        pt_timer_end = timerEndValue
    }
}
