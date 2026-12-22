import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:flitt_mobile/flitt_mobile.dart';
import 'package:flitt_mobile/src/api.dart';
import 'package:flitt_mobile/src/cloudipsp.dart';
import 'package:flitt_mobile/src/credit_card.dart';
import 'package:flitt_mobile/src/native.dart';
import 'package:flitt_mobile/src/platform_specific.dart';

class _Platform extends PlatformSpecific {
  final bool ios;

  _Platform({required this.ios});

  @override
  bool get isAndroid => !ios;

  @override
  bool get isIOS => ios;

  @override
  String get operatingSystem => ios ? 'ios' : 'android';
}

const _confirmFee = '/api/checkout/ajax/confirm_fee';
const _checkout = '/api/checkout/ajax';
const _getOrder = '/api/checkout/merchant/order';

const _feeRequest = {
  'action': 'show_client_fee',
  'amount': 21000,
  'fee_amount': 420,
  'tran_id': 'fee-request-1',
  'total_amount': 21420,
  'discount_amount': 0,
  'discount_percent': 0.0,
  'currency': 'GEL',
  'promo_status': null,
  'target': '_top',
  'response_status': 'success',
};

const _paid = {'action': 'redirect', 'url': 'http://callback'};

const _order = {
  'response_url': 'http://callback',
  'order_data': {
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
  },
};

const _googlePayConfig = {'payment_system': 'mobile_pay', 'data': {}};

const _mobilePay = {
  'payment_system': 'mobile_pay',
  'methods': [
    {'supportedMethods': 'https://apple.com/apple-pay', 'data': {}},
    {'supportedMethods': 'https://google.com/pay', 'data': {}},
  ],
  'details': {
    'total': {'label': 'Shop'},
  },
};

/// Runs the real SDK against a fake gateway and a fake native side.
class _Sdk {
  /// Everything that happened, in order: request paths, native calls and 'ask'.
  final events = <String>[];
  final feeRequests = <Map<String, dynamic>>[];
  final asked = <ClientFeeDetails>[];
  final webViews = <CloudipspWebViewConfirmation>[];
  late final Cloudipsp cloudipsp;

  _Sdk({
    required List<Object> checkout,
    List<Object> confirm = const [_paid],
    Future<bool> Function(ClientFeeDetails)? answer,
    bool withHandler = true,
    bool ios = true,
  }) {
    final checkoutResponses = [...checkout];
    final confirmResponses = [...confirm];
    final client = MockClient((request) async {
      final path = request.url.path;
      events.add(path);
      Object response;
      if (path == _checkout) {
        response = checkoutResponses.removeAt(0);
      } else if (path == _confirmFee) {
        feeRequests.add(jsonDecode(request.body)['request']);
        response = confirmResponses.removeAt(0);
      } else if (path == _getOrder) {
        response = _order;
      } else if (path == '/api/checkout/token') {
        response = {'token': 'order-token'};
      } else if (path == '/api/checkout/ajax/mobile_pay') {
        response = _mobilePay;
      } else if (path == '/api/checkout/ajax/info') {
        response = {
          'order_data': {
            'merchant_id': 1,
            'amount': '21000',
            'currency': 'GEL',
          },
        };
      } else {
        return http.Response('<html></html>', 200);
      }
      if (response is Exception) throw response;
      return http.Response(jsonEncode({'response': response}), 200);
    });

    const channel = MethodChannel('client_fee_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      events.add(
        call.method == 'applePayComplete'
            ? 'applePayComplete ${call.arguments['success']}'
            : call.method,
      );
      return call.method == 'googlePay' ? '{}' : <String, Object>{};
    });

    cloudipsp = CloudipspImpl.withMocks(
      merchantId: 1,
      cloudipspWebViewHolder: webViews.add,
      api: Api.withHttpClient(_Platform(ios: ios), client, false),
      native: Native.withChannel(channel),
      platformSpecific: _Platform(ios: ios),
      clientFeeHandler: withHandler
          ? (details) {
              events.add('ask');
              asked.add(details);
              return answer == null ? Future.value(true) : answer(details);
            }
          : null,
    );
  }
}

Matcher _userError(String code) =>
    throwsA(isA<CloudipspUserError>().having((e) => e.code, 'code', code));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PackageInfo.setMockInitialValues(
      appName: 'app',
      packageName: 'com.example',
      version: '1',
      buildNumber: '1',
      buildSignature: '');

  final card = PrivateCreditCard('4444555566661111', 12, 40, '123');
  Order order() => Order(21000, 'GEL', 'id', 'description', 'a@example.com');

  group('merchant without the client fee', () {
    test('card payment sends the same requests as before', () async {
      final sdk = _Sdk(checkout: [_paid]);
      final receipt = await sdk.cloudipsp.pay(card, order());
      expect(receipt.status, Status.approved);
      expect(sdk.events, ['/api/checkout/token', _checkout, _getOrder]);
    });

    test('Apple Pay closes the sheet once, after the payment', () async {
      final sdk = _Sdk(checkout: [_paid]);
      await sdk.cloudipsp.applePayToken('t');
      expect(sdk.events, [
        '/api/checkout/ajax/mobile_pay',
        _getOrder,
        'applePay',
        _checkout,
        _getOrder,
        'applePayComplete true',
      ]);
    });

    test('Apple Pay reports a failure to the sheet', () async {
      final sdk = _Sdk(checkout: [Exception('offline')]);
      await expectLater(sdk.cloudipsp.applePayToken('t'), throwsException);
      expect(sdk.events.last, 'applePayComplete false');
    });

    test('works without a handler', () async {
      final sdk = _Sdk(checkout: [_paid], withHandler: false);
      expect((await sdk.cloudipsp.payToken(card, 't')).status, Status.approved);
    });
  });

  group('accepted fee', () {
    test('card payment is confirmed with the shown amounts', () async {
      final sdk = _Sdk(checkout: [_feeRequest]);
      final receipt = await sdk.cloudipsp.payToken(card, 't');

      expect(receipt.actualAmount, 21420);
      expect(sdk.asked.single.amount, 21000);
      expect(sdk.asked.single.feeAmount, 420);
      expect(sdk.asked.single.totalAmount, 21420);
      expect(sdk.asked.single.currency, 'GEL');
      expect(sdk.feeRequests, [
        {'token': 't', 'tran_id': 'fee-request-1', 'status': 'confirm'},
      ]);
    });

    test('Google Pay is confirmed', () async {
      final sdk = _Sdk(checkout: [_feeRequest], ios: false);
      await sdk.cloudipsp.googlePayToken('t', _googlePayConfig);
      expect(sdk.events, [
        _getOrder,
        'googlePay',
        _checkout,
        'ask',
        _confirmFee,
        _getOrder,
      ]);
    });

    test('Apple Pay sheet is closed before asking, and only once', () async {
      final sdk = _Sdk(checkout: [_feeRequest]);
      await sdk.cloudipsp.applePay(order());
      expect(sdk.events, [
        '/api/checkout/ajax/mobile_pay',
        'applePay',
        '/api/checkout/token',
        _checkout,
        'applePayComplete true',
        'ask',
        _confirmFee,
        _getOrder,
      ]);
    });

    test('3-D Secure follows the confirmation', () async {
      final sdk = _Sdk(
        checkout: [_feeRequest],
        confirm: [
          {
            'action': 'submit',
            'url': 'https://acs.example.com',
            'send_data': {'MD': 'm', 'PaReq': 'p', 'TermUrl': 'u'},
          },
        ],
      );
      final payment = sdk.cloudipsp.payToken(card, 't');
      while (sdk.webViews.isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      (sdk.webViews.single as PrivateCloudipspWebViewConfirmation)
          .completer
          .complete(null);
      expect((await payment).status, Status.approved);
    });

    test('the payer is asked again when the fee changes', () async {
      final sdk = _Sdk(
        checkout: [_feeRequest],
        confirm: [
          {..._feeRequest, 'tran_id': 'fee-request-2', 'fee_amount': 500},
          _paid,
        ],
      );
      await sdk.cloudipsp.payToken(card, 't');
      expect(sdk.asked.map((d) => d.feeAmount), [420, 500]);
      expect(sdk.feeRequests.map((r) => r['tran_id']), [
        'fee-request-1',
        'fee-request-2',
      ]);
    });

    test('payment with bank is confirmed', () async {
      final sdk = _Sdk(
        checkout: [_feeRequest],
        confirm: [
          {
            'action': 'redirect',
            'url': 'https://bank.example.com',
            'response_status': 'success',
          },
        ],
      );
      final details = await sdk.cloudipsp.initiateBankPaymentByToken(
        't',
        _bank,
        autoRedirect: false,
      );
      expect(details.url, 'https://bank.example.com');
      expect(sdk.feeRequests.single['status'], 'confirm');
    });
  });

  group('fee that is not accepted', () {
    test('is cancelled on the gateway', () async {
      final sdk = _Sdk(checkout: [_feeRequest], answer: (_) async => false);
      await expectLater(
        sdk.cloudipsp.payToken(card, 't'),
        _userError('ClientFeeDeclined'),
      );
      expect(sdk.feeRequests, [
        {'token': 't', 'tran_id': 'fee-request-1', 'status': 'cancel'},
      ]);
    });

    test('does not touch the closed Apple Pay sheet again', () async {
      final sdk = _Sdk(checkout: [_feeRequest], answer: (_) async => false);
      await expectLater(
        sdk.cloudipsp.applePayToken('t'),
        _userError('ClientFeeDeclined'),
      );
      expect(sdk.events.where((e) => e.startsWith('applePayComplete')), [
        'applePayComplete true',
      ]);
    });

    test('keeps the reason when the cancellation fails', () async {
      final sdk = _Sdk(
        checkout: [_feeRequest],
        confirm: [Exception('offline')],
        answer: (_) async => false,
      );
      await expectLater(
        sdk.cloudipsp.payToken(card, 't'),
        _userError('ClientFeeDeclined'),
      );
    });

    test('is never charged when there is no handler', () async {
      final sdk = _Sdk(checkout: [_feeRequest], withHandler: false);
      await expectLater(
        sdk.cloudipsp.payToken(card, 't'),
        _userError('ClientFeeHandlerMissing'),
      );
      expect(sdk.feeRequests.single['status'], 'cancel');
    });

    test('is never charged when the handler fails', () async {
      final sdk = _Sdk(
        checkout: [_feeRequest],
        answer: (_) async => throw StateError('x'),
      );
      await expectLater(sdk.cloudipsp.payToken(card, 't'), throwsStateError);
      expect(sdk.feeRequests.single['status'], 'cancel');
    });

    test('is never charged when an amount is missing', () async {
      final sdk = _Sdk(
        checkout: [
          {..._feeRequest, 'total_amount': null},
        ],
      );
      await expectLater(
        sdk.cloudipsp.payToken(card, 't'),
        _userError('ClientFeeInvalid'),
      );
      expect(sdk.asked, isEmpty);
      expect(sdk.feeRequests.single['status'], 'cancel');
    });

    test('keeps its error code for payment with bank', () async {
      final sdk = _Sdk(checkout: [_feeRequest], answer: (_) async => false);
      await expectLater(
        sdk.cloudipsp.initiateBankPaymentByToken(
          't',
          _bank,
          autoRedirect: false,
        ),
        _userError('ClientFeeDeclined'),
      );
    });
  });
}

final _bank = Bank(
  bankId: '1',
  countryPriority: 0,
  userPriority: 0,
  quickMethod: false,
  userPopular: false,
  name: 'Bank',
  country: 'GE',
  bankLogo: '',
  alias: 'bank',
);
