//
//  CarouselProperties.swift
//  CleverTap-iOS-SDK
//
//  Created by Aishwarya Nanna on 26/08/22.
//

import Foundation

struct CarouselProperties: Decodable {
    let pt_title: String?
    let pt_msg: String?
    let pt_msg_summary: String?
    let pt_dl1: String?
    let pt_dl2: String?
    let pt_dl3: String?
    let pt_big_img: String?
    let pt_img1: String?
    let pt_img2: String?
    let pt_img3: String?
    let pt_bg: String?
    let pt_title_clr: String?
    let pt_msg_clr: String?
    let pt_bg_dark: String?
    let pt_title_clr_dark: String?
    let pt_msg_clr_dark: String?
    let pt_big_img_alt_text: String?
    let pt_img1_alt_text: String?
    let pt_img2_alt_text: String?
    let pt_img3_alt_text: String?
    let pt_gif: String?
    @CTCappedStylingValue<CTCornerRadiusCap> var pt_img_corner_radius: Double?
    @CTCappedStylingValue<CTBorderWidthCap> var pt_img_border_width: Double?
    let pt_img_border_clr: String?
}
