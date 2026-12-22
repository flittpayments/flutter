import 'package:flutter_test/flutter_test.dart';

import 'package:flitt_mobile_example/main.dart';

void main() {
  testWidgets('asks to check the card before paying', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('CardNumber:'), findsOneWidget);

    final payButton = find.text('Pay 1.00 GEL by card');
    await tester.ensureVisible(payButton);
    await tester.tap(payButton);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Check the card details'), findsOneWidget);
  });
}
