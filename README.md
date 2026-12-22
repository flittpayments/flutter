# Flitt Flutter SDK

Accept payments by card, Google Pay, Apple Pay and bank in a Flutter app for Android and iOS.

## Table of Contents
1. [Installation](#installation)
2. [Test Data](#test-data)
3. [Creating an Order](#creating-an-order)
4. [3-D Secure](#3-d-secure)
5. [Payment by Card](#payment-by-card)
6. [Google Pay](#google-pay)
7. [Apple Pay](#apple-pay)
8. [Payment with Bank](#payment-with-bank)
9. [Client Fee](#client-fee)
10. [Result and Errors](#result-and-errors)
11. [Troubleshooting](#troubleshooting)

A complete app is in [example/lib/main.dart](example/lib/main.dart).

## Installation

Add the SDK to `pubspec.yaml` and run `flutter pub get`:

```yaml
dependencies:
  flitt_mobile: ^2.1.0
```

Import it:

```dart
import 'package:flitt_mobile/flitt_mobile.dart';
```

### Android

Allow network access in `android/app/src/main/AndroidManifest.xml`. A new Flutter app has this
permission only in debug builds:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

For Google Pay also add this inside `<application>`:

```xml
<meta-data
    android:name="com.google.android.gms.wallet.api.enabled"
    android:value="true" />
```

and the Google Pay library to `android/app/build.gradle.kts`:

```kotlin
dependencies {
    implementation("com.google.android.gms:play-services-wallet:19.4.0")
}
```

### iOS

For Apple Pay add the Apple Pay capability with your Merchant ID in Xcode, and upload your Apple Pay
certificates in the Flitt merchant portal. See
[Testing Apple Pay in app](https://docs.flitt.com/api/testing/).

## Test Data

The examples use the public [Flitt test merchant](https://docs.flitt.com/api/testing/):

| | |
|---|---|
| Merchant ID | `1549901` |
| Payment key | `test` |

| Test card | 3-D Secure | Result |
|---|---|---|
| `4444555566661111` | Yes | Approved |
| `4444111166665555` | Yes | Declined |
| `4444555511116666` | No | Approved |
| `4444111155556666` | No | Declined |

Use any future expiry date and any CVV.

With the test merchant Google Pay runs in its `TEST` environment: the button may show a card of the
device, but the sheet offers a test card and nothing is charged.

## Creating an Order

There are two ways to create an order. For production we recommend the first one.

### On your server

Your server creates the order, signs it with the payment key and gives the app only the order token.
The payer cannot change the amount, and the payment key never leaves your server.

> Never put the payment key into the app.

```python
import hashlib, json, time, urllib.request

MERCHANT_ID = 1549901
PAYMENT_KEY = 'test'

order = {
    'merchant_id': MERCHANT_ID,
    'order_id': 'order_%d' % int(time.time() * 1000),
    'order_desc': 'Test payment',
    'amount': 100,  # 1.00 GEL, the amount is in minor units
    'currency': 'GEL',
}
# SHA-1 of the payment key and all non-empty values ordered by parameter name
values = [str(order[name]) for name in sorted(order) if str(order[name])]
order['signature'] = hashlib.sha1('|'.join([PAYMENT_KEY] + values).encode()).hexdigest()

request = urllib.request.Request(
    'https://pay.flitt.com/api/checkout/token',
    data=json.dumps({'request': order}).encode(),
    headers={'Content-Type': 'application/json'},
)
token = json.load(urllib.request.urlopen(request))['response']['token']
```

In the app use the methods that take a token: `payToken`, `applePayToken`,
`getAvailableBankListByToken`, `initiateBankPaymentByToken`, and `GooglePayButton` with `token`.

### In the app

```dart
Order createOrder() {
  return Order(
    100, // Amount in minor units, 100 is 1.00 GEL
    'GEL', // Currency code
    'order_${DateTime.now().millisecondsSinceEpoch}', // Unique order ID
    'Test payment', // Description
    'customer@example.com', // Email of the payer or null
  );
}
```

`Order` also has optional properties, for example `lang`, `serverCallbackUrl`, `merchantData`,
`preauth` and `requiredRecToken`.

## 3-D Secure

The bank may ask the payer to confirm the payment on its page. The SDK then calls your
`webViewHolder`. Show a `CloudipspWebView` there and remove it when the payment finishes:

```dart
CloudipspWebViewConfirmation? _confirmation;

void _showConfirmation(CloudipspWebViewConfirmation confirmation) {
  setState(() => _confirmation = confirmation);
}

@override
Widget build(BuildContext context) {
  final confirmation = _confirmation;
  return Stack(
    children: [
      _buildCheckout(context), // Your page with the payment buttons
      if (confirmation != null)
        Positioned.fill(
          child: CloudipspWebView(
            key: ObjectKey(confirmation),
            confirmation: confirmation,
          ),
        ),
    ],
  );
}
```

Set `_confirmation` back to `null` after a successful payment and after an error.

## Payment by Card

Create `Cloudipsp` once, for example in `initState`:

```dart
late final _cloudipsp = Cloudipsp(
  1549901, // Your merchant ID
  _showConfirmation,
  clientFeeHandler: (details) => ClientFeeScreen.show(context, details),
);
```

Show the card form:

```dart
CreditCardInputView(key: _cardKey)
```

and pay:

```dart
final _cardKey = GlobalKey();

Future<void> _payByCard() async {
  final card = (_cardKey.currentState as CreditCardInputState).getCard();
  if (!card.isValid()) {
    return; // Ask the payer to check the card
  }
  try {
    final receipt = await _cloudipsp.pay(card, createOrder());
    // or: await _cloudipsp.payToken(card, 'your_order_token');
    print('Payment ${receipt.paymentId}: ${receipt.status.name}');
  } on CloudipspError catch (error) {
    print('Payment failed: ${error.message}');
  } finally {
    setState(() => _confirmation = null);
  }
}
```

For your own layout use `CreditCardInputLayout` with `CreditCardNumberField`,
`CreditCardExpMmField`, `CreditCardExpYyField` and `CreditCardCvvField`.

## Google Pay

Add the button to your page. It is shown only on Android devices with Google Pay:

```dart
GooglePayButton(
  merchantId: 1549901, // Your merchant ID
  token: 'your_order_token', // or order: createOrder()
  webViewHolder: _showConfirmation,
  onSuccess: (Receipt receipt) {
    setState(() => _confirmation = null);
    print('Payment ${receipt.paymentId}: ${receipt.status.name}');
  },
  onError: (dynamic error) {
    setState(() => _confirmation = null);
    if (error is CloudipspUserError && error.code == 'CANCELED') {
      return; // The payer closed the Google Pay sheet
    }
    print('Payment failed: $error');
  },
)
```

Pass either `token` or `order`, not both.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| merchantId | `int` | Yes | Your Flitt merchant ID |
| webViewHolder | `void Function(CloudipspWebViewConfirmation)` | Yes | Shows the [3-D Secure](#3-d-secure) page |
| token | `String?` | Yes, or `order` | Token of an order created on your server |
| order | `Order?` | Yes, or `token` | Order created in the app |
| onSuccess | `void Function(Receipt)?` | No | The payment has finished, check `receipt.status` |
| onError | `void Function(dynamic)?` | No | The payment failed or was cancelled |
| onStart | `VoidCallback?` | No | The payer tapped the button |
| type | `ButtonType` | No | `book`, `buy`, `checkout`, `donate`, `order`, `pay` (default), `plain`, `subscribe` |
| theme | `ButtonThemes` | No | `light` (default) or `dark` |
| width | `double?` | No | Width in logical pixels |
| height | `double?` | No | Height in logical pixels, at least 48 |
| borderRadius | `double?` | No | Corner radius in logical pixels |
| clientFeeHandler | `ClientFeeHandler?` | No | Replaces the built-in [client fee](#client-fee) screen |

## Apple Pay

```dart
Future<void> _payByApplePay() async {
  if (!await _cloudipsp.supportsApplePay()) {
    return; // Not an iOS device with Apple Pay
  }
  try {
    final receipt = await _cloudipsp.applePayToken('your_order_token');
    // or: await _cloudipsp.applePay(createOrder());
    print('Payment ${receipt.paymentId}: ${receipt.status.name}');
  } on CloudipspError catch (error) {
    print('Payment failed: ${error.message}');
  } finally {
    setState(() => _confirmation = null);
  }
}
```

## Payment with Bank

Load the banks and let the payer choose one:

```dart
Future<List<Bank>> _loadBanks() {
  return _cloudipsp.getAvailableBankListByToken('your_order_token');
  // or: _cloudipsp.getAvailableBankList(createOrder());
}
```

`Bank` has `bankId`, `name`, `bankLogo`, `country` and other properties to show the list.

Then open the page of the bank:

```dart
Future<void> _payByBank(Bank bank) async {
  try {
    final details = await _cloudipsp.initiateBankPaymentByToken(
      'your_order_token',
      bank,
      autoRedirect: true, // false to open details.url yourself
    );
    print('Opened ${details.url}');
  } on CloudipspError catch (error) {
    print('Payment failed: ${error.message}');
  }
}
```

With `autoRedirect: true` the SDK opens the page in the browser. Allow this on Android 11 and newer
in `AndroidManifest.xml`, inside `<manifest>`:

```xml
<queries>
    <intent>
        <action android:name="android.intent.action.VIEW" />
        <data android:scheme="https" />
    </intent>
</queries>
```

The payer finishes the payment outside of the app, so take the result from the callback to your
server.

## Client Fee

If the client fee is activated for your merchant account, the fee is added to the order amount. It
depends on the card, so it is known only after the card, Apple Pay or Google Pay data is sent. The
SDK then shows a native screen with the amount, the fee and the total. Nothing changes if the client
fee is not activated.

| Fee | Fee and discount | Fee not accepted |
|---|---|---|
| ![The amount, the fee and the total](doc/images/client-fee.png) | ![The discount has its own row](doc/images/client-fee-discount.png) | ![Pay is disabled while the fee is not accepted](doc/images/client-fee-not-accepted.png) |

The fee is accepted by default. The payer can clear the checkbox, which disables the payment, or
cancel.

`GooglePayButton` opens the screen by itself. For `Cloudipsp` pass a `clientFeeHandler`:

```dart
final cloudipsp = Cloudipsp(
  1549901,
  _showConfirmation,
  clientFeeHandler: (details) => ClientFeeScreen.show(context, details),
);
```

The screen follows the theme of your app and its language, i.e. the locale resolved from
`supportedLocales` of your `MaterialApp`. It is available in 21 languages: `az`, `cs`, `da`, `de`,
`en`, `es`, `fi`, `fr`, `hu`, `it`, `ka`, `ko`, `lv`, `nl`, `pl`, `ro`, `ru`, `sk`, `uk`, `uz`, `zh`.
Other languages fall back to English. To always use one language, pass its texts:

```dart
Future<bool> _confirmFeeInGeorgian(ClientFeeDetails details) {
  return ClientFeeScreen.show(
    context,
    details,
    strings: ClientFeeStrings.forLanguage('ka'),
  );
}
```

Pass `strings: ClientFeeStrings(...)` to change the texts. To use your own screen, return the
decision of the payer from the handler:

```dart
Future<bool> _confirmFee(ClientFeeDetails details) async {
  // All amounts are in minor units
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text('Fee ${details.feeAmount / 100} ${details.currency}, '
          'total ${details.totalAmount / 100} ${details.currency}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Pay'),
        ),
      ],
    ),
  );
  return accepted ?? false;
}
```

If the payer does not accept the fee, the payment is cancelled and fails with the code
`ClientFeeDeclined`. The code is `ClientFeeHandlerMissing` if there is no `clientFeeHandler`. To let
the payer try again, create a new order, so that the fee is shown again.

Apple Pay and Google Pay sheets show the order amount without the fee. The Apple Pay sheet has to
close before the fee screen opens, so its "Done" mark does not mean that the payment is completed.
Always use the returned `Receipt`.

## Result and Errors

A payment returns a `Receipt`. It is paid only if `status` is `Status.approved`:

```dart
void _onResult(Receipt receipt) {
  if (receipt.status == Status.approved) {
    print('Paid ${receipt.amount / 100} ${receipt.currency}');
  } else {
    print('Not paid: ${receipt.status.name}');
  }
}
```

Before you deliver the goods, check the payment on your server, for example with the server callback.

| Error | When | Properties |
|---|---|---|
| `CloudipspApiError` | The gateway rejected the request or the payment | `code`, `requestId`, `message` |
| `CloudipspUserError` | The payer cancelled, or the payment cannot be started on the device | `code`, `message` |
| `CloudipspError` | Base class of the above and other SDK errors | `message` |

Other exceptions are possible as well, for example when there is no network.

## Troubleshooting

**The Google Pay button does not appear.** Check that:
- the device has Google Play services;
- `play-services-wallet` is in `android/app/build.gradle.kts`;
- `onError` is not called with an error.

**Payments work in debug builds only.** Add the `INTERNET` permission, see [Android](#android).

**The payment does not finish.** Check that your `webViewHolder` shows a `CloudipspWebView`.

**The order already exists.** Every payment needs a new order ID.

See the [Flitt documentation](https://docs.flitt.com) for more information.
