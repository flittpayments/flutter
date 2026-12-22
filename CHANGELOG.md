## 2.1.0
* Added the client fee confirmation. When a fee is charged on top of the order amount, the payer now
  sees the fee and the total on a native Flutter screen (`ClientFeeScreen`) and accepts or cancels
  it. Works for cards, Apple Pay, Google Pay and payment with bank, in 21 languages.
  * `GooglePayButton` opens the screen by itself, no changes are needed.
  * `Cloudipsp` has a new optional `clientFeeHandler` parameter, see "Client Fee" in the README.
    Without it such a payment is now cancelled at once with a clear error. Before, it failed with
    a type error and the order stayed in processing until it timed out.
  * Nothing changes for merchants without the client fee.
* Fixed payments for an order created on your server (`payToken`, `googlePayToken`,
  `applePayToken`, `GooglePayButton` with `token`):
  * With a `response_url` the payment never finished after 3-D Secure on Android, and `payToken`
    also failed without 3-D Secure.
  * Without a `response_url` the wallet payments skipped 3-D Secure and returned the order as
    `processing`.
  * After a declined 3-D Secure the web view stayed on the Flitt payment page. Now the payment fails
    with a `CloudipspApiError`, and the payer can try again with the same token.
* Security: the SDK no longer writes card data, tokens and the device fingerprint to the log.
* SDK errors are readable when printed, instead of `Instance of 'CloudipspUserError'`. Closing the
  Google Pay sheet now has a message as well, its code is still `CANCELED`.
* iOS: fixed a crash when the Apple Pay sheet is confirmed and a token field is empty (#12).
* iOS: fixed `applePay`/`applePayToken` never completing when the Apple Pay sheet was closed by
  the system before the payment finished.
* iOS: the plugin now builds for arm64 simulators (#13).
* Android: opening Google Pay twice no longer replaces the payment in progress.
* Fixed `setState() called after dispose()` when `GooglePayButton` is removed while loading.
* The SDK reports its real version to the gateway.
* Rewrote the README and the example app. The example is now a single screen.

## 2.0.1
* Fixed the Google Pay button never rendering: the `google_pay_button_view` platform view is
  now registered by the main plugin (`FlittMobilePlugin`), so it is actually loaded by the
  engine. Previously the factory lived in a plugin class that was never registered.
* Fixed the Google Pay button rendering blank due to a race: the native button is now created
  only after the payment configuration has loaded.
* Fixed the native Google Pay button failing to compile: `GooglePayButtonFactory`'s
  constructor is now `public`, so `FlittMobilePlugin` can register the
  `google_pay_button_view` platform view across packages.
* Fixed the Google Pay button throwing "RenderAndroidView was given an infinite size" when
  placed in a `Column`/`ScrollView`: the platform view is now wrapped in a height-bounded
  `SizedBox` (honors an explicit `height`, else the standard 48dp Google Pay button height).
* Fixed the Google Pay button rendering as a thin/narrow strip. It now fills the host width by
  default (was `WRAP_CONTENT`, which clamped it to ~168dp and left-aligned it), and the native
  side converts the Dart logical-pixel (dp) `width`/`height` to physical pixels before applying
  them — previously e.g. `height: 48` was treated as 48px (~16dp on a 3x screen). The button is
  centered and filled to the full brand-guide height, with a 48dp minimum enforced Dart-side.
  See https://developers.google.com/pay/api/web/guides/brand-guidelines
* Kept the native Google Pay button (Google's `PayButton` via the `google_pay_button_view`
  platform view); deliberately did not migrate to the `pay` package, which would raise the
  Android floor to `minSdkVersion 23`. The plugin keeps `minSdkVersion 21` and declares the
  Google Pay libraries as `compileOnly`, so it imposes no Google-Pay-related floor. Note that
  `play-services-wallet:19.4.0` itself supports `minSdk 21`.
* Modernized the Android toolchain to build under recent Flutter/AGP: plugin `compileSdk` 31 → 35.
* Note on effective `minSdk`: the app-level floor is whatever the app's Flutter version
  requires. Flutter 3.44 raised its own minimum to `minSdkVersion 24` (Android 7.0), so apps
  built with Flutter 3.44+ get 24 regardless of this plugin; older Flutter versions retain 21.

## 2.0.0
* Migrated from `webview_flutter` pre-4.x to 4.x+ (breaking change)
* Updated Dart SDK constraint to support Dart 3.x
* Internal improvements and cleanup

## 1.1.0
* Updated Dart SDK constraint to support Dart 3.x
* Internal improvements and cleanup

## 0.4.1
* Fixed issue with google pay

## 0.4.0
* Added extended cookie handling for android 3DS extra cases
* Formatted code

## 0.3.0
* Migrated to null-safety

## 0.0.1

* First release of mobile cloudipsp functionality
