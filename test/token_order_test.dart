import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flitt_mobile/flitt_mobile.dart';
import 'package:flitt_mobile/src/api.dart';
import 'package:flitt_mobile/src/cloudipsp.dart';
import 'package:flitt_mobile/src/cloudipsp_web_view_confirmation.dart';
import 'package:flitt_mobile/src/credit_card.dart';
import 'package:flitt_mobile/src/native.dart';
import 'package:flitt_mobile/src/platform_specific.dart';

class _Android extends PlatformSpecific {
  @override
  bool get isAndroid => true;

  @override
  bool get isIOS => false;

  @override
  String get operatingSystem => 'android';
}

const _merchantUrl = 'https://shop.example.com/result';
const _gatewayUrl = 'https://pay.flitt.com/api/checkout/redirect/callback';

/// Orders created by the merchant's backend, i.e. paid by a token.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final card = PrivateCreditCard('4444555566661111', 12, 40, '123');
  late List<PrivateCloudipspWebViewConfirmation> webViews;

  Cloudipsp sdk(
      {required String responseUrl,
      required Map checkout,
      Map order = _order}) {
    webViews = [];
    const channel = MethodChannel('token_order_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => '{}');
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path == '/api/checkout/ajax') {
        return http.Response(jsonEncode({'response': checkout}), 200);
      } else if (path == '/api/checkout/merchant/order') {
        return http.Response(
            jsonEncode({
              'response': {'response_url': responseUrl, 'order_data': order}
            }),
            200);
      }
      return http.Response('<html></html>', 200);
    });
    return CloudipspImpl.withMocks(
      merchantId: 1,
      cloudipspWebViewHolder: (confirmation) =>
          webViews.add(confirmation as PrivateCloudipspWebViewConfirmation),
      api: Api.withHttpClient(_Android(), client, false),
      native: Native.withChannel(channel),
      platformSpecific: _Android(),
    );
  }

  final payments = <String, Future<Receipt> Function(Cloudipsp)>{
    'payToken': (sdk) => sdk.payToken(card, 't'),
    'googlePayToken': (sdk) => sdk.googlePayToken(
        't', {'payment_system': 'mobile_pay', 'data': <String, Object>{}}),
  };

  for (final status in ['processing', 'declined']) {
    test('a declined 3-D Secure of a $status order', () async {
      final payment =
          payments['payToken']!(sdk(responseUrl: _merchantUrl, checkout: {
        'action': 'submit',
        'url': 'https://pay.flitt.com/acs/1',
        'send_data': {'MD': 'm', 'PaReq': 'p', 'TermUrl': 'u'}
      }, order: {
        ..._order,
        'order_status': status,
        'response_code': 1097
      }));
      for (var i = 0; i < 50 && webViews.isEmpty; ++i) {
        await Future<void>.delayed(Duration.zero);
      }
      webViews.single.completer.completeError(ReturnedToCheckoutPage());
      if (status == 'declined') {
        expect((await payment).status, Status.declined);
      } else {
        await expectLater(
            payment,
            throwsA(
                isA<CloudipspApiError>().having((e) => e.code, 'code', 1097)));
      }
    });
  }

  payments.forEach((name, pay) {
    for (final entry in {
      _merchantUrl: _merchantUrl,
      '': _gatewayUrl,
    }.entries) {
      final order = entry.key.isEmpty ? 'no response_url' : 'a response_url';

      test('$name of an order with $order waits for 3-D Secure', () async {
        final payment = pay(sdk(responseUrl: entry.key, checkout: {
          'action': 'submit',
          'url': 'https://pay.flitt.com/acs/1',
          'send_data': {'MD': 'm', 'PaReq': 'p', 'TermUrl': 'u'}
        }));
        for (var i = 0; i < 50 && webViews.isEmpty; ++i) {
          await Future<void>.delayed(Duration.zero);
        }
        expect(webViews.single.callbackUrl, entry.value);
        webViews.single.completer.complete(null);
        expect((await payment).status, Status.approved);
      });

      test('$name of an order with $order finishes without 3-D Secure',
          () async {
        final receipt = await pay(sdk(responseUrl: entry.key, checkout: {
          'action': 'redirect',
          'url': entry.key.isEmpty ? '$_gatewayUrl/1/2' : _merchantUrl,
          'send_data': <String, Object>{}
        }));
        expect(receipt.status, Status.approved);
        expect(webViews, isEmpty);
      });
    }
  });
}

const _order = {
  'masked_card': '444455XXXXXX1111',
  'card_bin': 444455,
  'amount': '21000',
  'payment_id': 1,
  'currency': 'GEL',
  'order_status': 'approved',
  'tran_type': 'purchase',
  'sender_cell_phone': '',
  'sender_account': '',
  'card_type': 'VISA',
  'rrn': '',
  'approval_code': '',
  'response_code': '',
  'product_id': '',
  'rectoken': '',
  'rectoken_lifetime': '',
  'reversal_amount': '0',
  'settlement_amount': '0',
  'settlement_currency': '',
  'settlement_date': '',
  'eci': '',
  'fee': '',
  'actual_amount': '21420',
  'actual_currency': 'GEL',
  'payment_system': 'card',
  'verification_status': '',
  'signature': '',
};
