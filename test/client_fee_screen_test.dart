import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flitt_mobile/flitt_mobile.dart';

const _details = ClientFeeDetails(
  amount: 21000,
  feeAmount: 420,
  totalAmount: 21420,
  currency: 'GEL',
);

/// A button never needs the network here, so its configuration never loads.
class _FakeCloudipsp implements Cloudipsp {
  @override
  Future<dynamic> initializePaymentConfig(Order? order, {String? token}) =>
      Completer<dynamic>().future;

  @override
  Future<bool> supportsGooglePay() async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late List<bool> results;

  Future<void> open(
    WidgetTester tester, {
    ClientFeeDetails details = _details,
    ClientFeeStrings? strings,
  }) async {
    results = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await ClientFeeScreen.show(context, details, strings: strings),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the fee is accepted by default and Pay needs it', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('210.00 GEL'), findsOneWidget);
    expect(find.text('4.20 GEL'), findsOneWidget);
    expect(find.text('214.20 GEL'), findsOneWidget);
    expect(find.text('Discount'), findsNothing);

    await tester.tap(find.text('I accept the fees'));
    await tester.pump();
    await tester.tap(find.text('Pay 214.20 GEL'));
    await tester.pumpAndSettle();
    expect(results, isEmpty);

    await tester.tap(find.text('I accept the fees'));
    await tester.pump();
    await tester.tap(find.text('Pay 214.20 GEL'));
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  testWidgets('pays with one tap', (tester) async {
    await open(tester);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.tap(find.text('Pay 214.20 GEL'));
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  testWidgets('a double tap closes only the fee screen', (tester) async {
    await open(tester);
    await tester.tap(find.text('Pay 214.20 GEL'));
    await tester.tap(find.text('Pay 214.20 GEL'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(results, [true]);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('cancel, close and system back do not accept the fee', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(results, [false]);

    await open(tester);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(results, [false]);

    await open(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(results, [false]);
  });

  testWidgets('shows the discount', (tester) async {
    await open(
      tester,
      details: const ClientFeeDetails(
        amount: 10000,
        feeAmount: 180,
        totalAmount: 9180,
        currency: 'GEL',
        discountAmount: 500,
        discountPercent: 2.5,
      ),
    );
    expect(find.text('2.5% + 5.00 GEL'), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await open(tester, strings: ClientFeeStrings.forLanguage('ka'));
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('გაუქმება'), 100);
    expect(find.text('საკომისიო'), findsNWidgets(2)); // title and fee
  });

  testWidgets('every language is complete and its title is not cut',
      (tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    expect(ClientFeeStrings.supportedLanguages, hasLength(21));
    for (final language in ClientFeeStrings.supportedLanguages) {
      final s = ClientFeeStrings.forLanguage(language);
      for (final text in [
        s.title, s.amount, s.discount, s.fee, s.total, s.accept, s.pay, //
        s.cancel
      ]) {
        expect(text.trim(), text, reason: language);
        expect(text, isNotEmpty, reason: language);
        expect(text, isNot(contains('{')), reason: language);
      }
      if (language != 'en') {
        expect(s.pay, isNot('Pay'), reason: language);
      }
      await tester.pumpWidget(MaterialApp(
          home: ClientFeeScreen(
              key: ValueKey(language), details: _details, strings: s)));
      expect(tester.takeException(), isNull, reason: language);
      final title = tester.renderObject<RenderParagraph>(find.descendant(
          of: find.byType(AppBar), matching: find.text(s.title)));
      expect(title.didExceedMaxLines, isFalse, reason: language);
      expect(title.size.width,
          greaterThanOrEqualTo(title.getMaxIntrinsicWidth(double.infinity)),
          reason: '$language title is cut');
    }
  });

  test('errors are readable when printed', () {
    expect('${CloudipspError('text')}', 'CloudipspError: text');
    expect('${CloudipspUserError('CODE', 'text')}',
        'CloudipspUserError(CODE): text');
    expect('${CloudipspUserError('CODE', null)}', 'CloudipspUserError(CODE)');
    expect('${CloudipspApiError(1, 'id', 'text')}',
        'CloudipspApiError(1): text, request id: id');
  });

  test('falls back to English for an unknown language', () {
    expect(ClientFeeStrings.forLanguage('xx').pay, 'Pay');
    expect(ClientFeeStrings.forLanguage(null).pay, 'Pay');
    expect(ClientFeeStrings.forLanguage('uk').pay, 'Сплатити');
  });

  group('GooglePayButton', () {
    late ClientFeeHandler buttonHandler;

    Widget button({ClientFeeHandler? clientFeeHandler}) => MaterialApp(
          home: GooglePayButton(
            merchantId: 1,
            token: 't',
            webViewHolder: (_) {},
            clientFeeHandler: clientFeeHandler,
            cloudipspBuilder: (_, __, handler) {
              buttonHandler = handler;
              return _FakeCloudipsp();
            },
          ),
        );

    testWidgets('opens the fee screen by itself', (tester) async {
      await tester.pumpWidget(button());
      final accepted = buttonHandler(_details);
      await tester.pumpAndSettle();
      expect(find.byType(ClientFeeScreen), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await accepted, isFalse);
    });

    testWidgets('prefers the handler of the app', (tester) async {
      await tester.pumpWidget(button(clientFeeHandler: (_) async => true));
      expect(await buttonHandler(_details), isTrue);
      expect(find.byType(ClientFeeScreen), findsNothing);
    });

    testWidgets('does not accept the fee after it is removed', (tester) async {
      await tester.pumpWidget(button());
      await tester.pumpWidget(const SizedBox());
      expect(await buttonHandler(_details), isFalse);
    });
  });
}
