Change Log
==========
Version 2.0.1 (10 December, 2026)
-----------------------------------------------
- **Bug Fixes:**
  - Fixed the vertical Product Display template so prices show exactly as sent, without adding `₹` in front. If your app relied on the symbol, include it in the price, for example `₹50`.
  - Fixed the image corner radius and border in the Basic, Auto Carousel, Manual Carousel, Timer and Vertical Image templates so they are drawn on the image itself instead of the empty space around it.
  - The Vertical Image template no longer rounds the image corners by default. The default corner radius is now 0 when it is not set.

Version 2.0.0 (23 November, 2026)
-----------------------------------------------
- **CocoaPods sunset:** The podspec and README now carry a sunset notice. CocoaPods trunk becomes read-only on December 2, 2026, and CleverTap releases published after that date go to our own specs repo. Add `source 'https://github.com/CleverTap/podspecs.git'` and `source 'https://cdn.cocoapods.org/'` to the top of your Podfile to keep receiving updates. Existing installs are unaffected.
- **Xcode 27 and iOS 27 support:** CTNotificationContent builds with Xcode 27 and runs on iOS 27.
  - The minimum deployment target is now **iOS 15.0** (previously iOS 10.0). Xcode 27 does not build targets below that version.
  - CocoaPods users may also need a `post_install` hook that raises every pod target to iOS 15, because dependencies such as `SDWebImage` carry their own lower minimums. See the [README](./README.md#cocoapods).
  - Apps built against the iOS 26 or 27 SDK must adopt the UIScene lifecycle or iOS terminates them at launch. The three sample apps now use it. Notification content extensions are unaffected, since extensions do not need a scene manifest.
- **Debug logs:** The SDK can now write logs to the unified logging system under the `com.clevertap.sdk` subsystem, prefixed with `[CleverTap][CTNotificationContent]`. Logs are off by default, so updating adds nothing to your device logs. Use `CTContentLog.setDebugLevel(_:)` (`CTNotificationContentLogger` in Objective-C) inside your Notification Content Extension to turn them on: `-1` off (default), `0` a short trail plus errors, `1` verbose. Level `0` writes no payload values or notification text, and shows only the scheme and host of a url. See [Debug Logs](./README.md#debug-logs).
- **SDK Version Tracking:** When the CleverTap iOS SDK is integrated in the Notification Content Extension, CTNotificationContent now shares its name and version with it, so CleverTap can see which CTNotificationContent version your app uses. The version is registered when the library loads, so it is included in the first request the CleverTap iOS SDK sends from the extension. No setup is needed.
- **Bug Fixes:**
  - Fixed the `pt_timer` template so its countdown stops when the notification closes. Before, it kept running in the background until it reached zero, then rendered the expired state and downloaded the expired image for a view that was no longer on screen.
  - Fixed the `pt_zero_bezel` template so its title and message stay readable when there is no image, or the image fails to load. Before, the default white text sat on the white notification background in light mode and could not be seen. Without an image, unset colours now fall back to the dark text the other templates use, and colours set in the payload are kept.
  - Fixed the `pt_zero_bezel` template's dark fade behind the text. When a `pt_gif` loaded from the image cache, the fade was drawn as a thin band or not at all, so white text could be hard to read. It now always covers the bottom of the image.
  - Fixed invalid colour values in the `pt_zero_bezel` template, such as `notacolor` or `#GGGGGG`. They turned the text black. They are now ignored and the template's own colours are used.

Version 1.6.0 (30 September, 2026)
-----------------------------------------------
- **Icons Template:** Adds a new `Icons` push notification template (`pt_icons`) that displays a row of 3 to 5 tappable icons, each with its own optional deep link and alt text. Falls back to a title/message text layout when fewer than 3 icons can be loaded.
- **Image Border & Corner Radius:** Adds image corner radius and border customisation via `pt_img_corner_radius`, `pt_img_border_width`, and `pt_img_border_clr` in the Basic, Auto Carousel, Manual Carousel, Timer, Rating, and Vertical Image templates.

Version 1.5.1 (27 August, 2026)
-----------------------------------------------
- **Bug Fixes:**
  - Fixed per-page deep links in `pt_carousel` and `pt_manual_carousel` templates so `pt_dl2` and `pt_dl3` are honoured and each page opens its own deep link instead of always falling back to `pt_dl1`.

Version 1.5.0 (28 July, 2026)
-----------------------------------------------
- **Accessibility Enhancements:**
  - Adds accessibility identifiers and labels for Carousel template buttons, play/pause button in Auto Carousel, and star buttons in Rating and Product Display template action buttons.

Version 1.4.0 (4 June, 2026)
-----------------------------------------------
- **Timer Template Enhancements:**
  - Adds timer box background styling via `pt_chrono_bg_clr` / `pt_chrono_bg_clr_dark` with support for solid color, linear gradient, and radial gradient (`pt_chrono_style`, `pt_chrono_grad_clr1`, `pt_chrono_grad_clr2`, `pt_chrono_grad_dir`).
  - Adds timer box border customisation via `pt_chrono_border_clr` / `pt_chrono_border_clr_dark`, `pt_chrono_border_width`, and `pt_chrono_border_radius`.
  - Fixed timer state persistence: the countdown correctly reflects elapsed time since notification delivery when the notification is expanded.
  - Improved visual consistency in Rating and Zero Bezel templates and padding in templates.

Version 1.3.0 (17 April, 2026)
-----------------------------------------------
- **Image with CTA:** Adds a new `Vertical Image` push notification template - support images and GIF.

Version 1.2.0 (19 Feb, 2026)
-----------------------------------------------
- Adds support to display GIFs in `Basic`, `Timer`, `Zero Bezel` and `Rating` templates.
- Adds support for transparency of title, message and background color.

Version 1.1.0 (27 June, 2025)
-----------------------------------------------
- Adds Accessibility support for all Push Templates.

Version 1.0.0 (20 June, 2025)
-----------------------------------------------

- Implemented new color attributes with _dark suffix for theming:

`pt_title_clr_dark` - For title text in dark mode
`pt_msg_clr_dark` - For message text in dark mode
`pt_bg_dark` - For background in dark mode
`pt_chrono_title_clr_dark` - For timer text in dark mode
`pt_product_display_action_clr_dark` - For action buttons in product display templates
`pt_product_display_action_text_clr_dark` - For action button text in product display templates

- Implemented a dynamic color selection system that adapts to the device's UI mode. If no colours are passed in the payload then the default colours will be picked for iOS 13+

Version 0.3.0 (10 April, 2025)
-----------------------------------------------
- Added support for bold, italic, underline, and strikethrough HTML tags in title and message for rich push notifications.

Version 0.2.7 (17 April, 2024)
-----------------------------------------------
- Fixes a build error related to privacy manifests when statically linking the SDK using Cocoapods.
- Fixes the error "Missing an expected key: 'NSPrivacyCollectedDataTypes'" when generating a privacy report.
- Fixes a location mismatch between the podspec and the privacy manifest location.

Version 0.2.6 (20 March, 2024)
-----------------------------------------------
- Adds privacy manifests.

Version 0.2.5 (23 October, 2023)
-----------------------------------------------
- Fixes push notifications not being removed from notification center when clicked on expanded view.
- Fixes carousel not shown correctly for the first time when app is installed.

Version 0.2.4 (17 January, 2023)
-----------------------------------------------
- Adds support for importing from static libraries and frameworks.

Version 0.2.3 (28 October, 2022)
-----------------------------------------------
- Fixes a potential crash for the content slider template.

Version 0.2.2 (20 October, 2022)
-----------------------------------------------
- Supports new templates - Rating, Product Catalog and WebView

Version 0.2.1 (30 August, 2022)
-----------------------------------------------
- Supports a new template - Zero Bezel

Version 0.2.0 *(24 June, 2022)*
-----------------------------------------------
- Supports new templates - Basic, Auto carousel, Manual carousel and Timer
- Backward compatible with Rich Media Push Notifications (Single Image and Content Slider)
- Compatible with CleverTap iOS SDK v4.1.0

Version 0.1.5 *(3 December, 2021)*
-----------------------------------------------
- Adds support for installation via Swift Package Manager
- Update Starter Applications

Version 0.1.4 *(8 July, 2020)*
-------------------------------------------
- Add a method to return Push Notification response

Version 0.1.3 *(24 October, 2017)*
-------------------------------------------
- Update podspec to weak link UIkit framework to allow safe linking to < iOS 10 targets

Version 0.1.2 *(19 September, 2017)*
-------------------------------------------
- Update podspec to weak link UserNotifications framework to allow safe linking to < iOS 10 targets

Version 0.1.1 *(23 July, 2017)*
-------------------------------------------
- Add support for Back button in slideshow
- Add autoDismiss flag for granular control of notification dismissal on action url click
- Tweaks to item caption, subcaption, and imageview border display

Version 0.1.0 *(8 March, 2017)*
-------------------------------------------
- Initial release.
