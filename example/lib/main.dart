import 'package:flitt_mobile/flitt_mobile.dart';
import 'package:flutter/material.dart';

/// The Flitt test merchant, replace it with your own merchant ID.
const merchantId = 1549901;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(title: 'Flitt SDK example', home: CheckoutPage());
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({Key? key}) : super(key: key);

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _cardKey = GlobalKey();
  late final Cloudipsp _cloudipsp;
  late Order _order;
  bool _supportsApplePay = false;

  // The 3-D Secure page to show, if any.
  CloudipspWebViewConfirmation? _confirmation;

  @override
  void initState() {
    super.initState();
    _order = _createOrder();
    _cloudipsp = Cloudipsp(
      merchantId,
      _showConfirmation,
      clientFeeHandler: (details) => ClientFeeScreen.show(context, details),
    );
    _cloudipsp.supportsApplePay().then((supported) {
      if (mounted) setState(() => _supportsApplePay = supported);
    });
  }

  Order _createOrder() => Order(
        100, // 1.00 GEL, the amount is in minor units
        'GEL',
        'order_${DateTime.now().millisecondsSinceEpoch}',
        'Test payment',
        'customer@example.com',
      );

  void _showConfirmation(CloudipspWebViewConfirmation confirmation) =>
      setState(() => _confirmation = confirmation);

  Future<void> _payByCard() async {
    final card = (_cardKey.currentState as CreditCardInputState).getCard();
    if (!card.isValid()) {
      _showMessage('Check the card details');
      return;
    }
    await _pay(() => _cloudipsp.pay(card, _order));
  }

  Future<void> _pay(Future<Receipt> Function() payment) async {
    try {
      _onSuccess(await payment());
    } catch (error) {
      _onError(error);
    }
  }

  void _onSuccess(Receipt receipt) =>
      _finish('Payment ${receipt.paymentId}: ${receipt.status.name}');

  void _onError(dynamic error) =>
      _finish(error is CloudipspError ? error.message : '$error');

  void _finish(String message) {
    if (!mounted) return;
    setState(() {
      _confirmation = null;
      _order = _createOrder(); // every payment needs a new order ID
    });
    _showMessage(message);
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final confirmation = _confirmation;
    return Scaffold(
      appBar: AppBar(title: const Text('Flitt SDK example')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CreditCardInputView(
                key: _cardKey,
                inputDecoration:
                    const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _payByCard,
                child: const Text('Pay 1.00 GEL by card'),
              ),
              const SizedBox(height: 16),
              // Shown only on Android devices with Google Pay.
              GooglePayButton(
                merchantId: merchantId,
                order: _order,
                webViewHolder: _showConfirmation,
                onSuccess: _onSuccess,
                onError: _onError,
              ),
              if (_supportsApplePay)
                ElevatedButton(
                  onPressed: () => _pay(() => _cloudipsp.applePay(_order)),
                  child: const Text('Pay with Apple Pay'),
                ),
            ],
          ),
          if (confirmation != null)
            Positioned.fill(
              child: CloudipspWebView(
                key: ObjectKey(confirmation),
                confirmation: confirmation,
              ),
            ),
        ],
      ),
    );
  }
}
