import 'package:flutter/material.dart';

import './client_fee.dart';
import './client_fee_strings.dart';

/// Native screen that shows the client fee and asks the payer to accept it.
///
/// Pops with `true` when the payer accepts. Everything else, including the
/// system back button, means the fee was not accepted.
class ClientFeeScreen extends StatefulWidget {
  final ClientFeeDetails details;

  /// Defaults to the language of the app, see [ClientFeeStrings.forLanguage].
  final ClientFeeStrings? strings;

  const ClientFeeScreen({required this.details, this.strings, Key? key})
      : super(key: key);

  /// Opens the screen above everything else and returns the payer's decision.
  static Future<bool> show(
    BuildContext context,
    ClientFeeDetails details, {
    ClientFeeStrings? strings,
  }) async {
    final accepted =
        await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => ClientFeeScreen(details: details, strings: strings),
      ),
    );
    return accepted ?? false;
  }

  @override
  State<ClientFeeScreen> createState() => _ClientFeeScreenState();
}

class _ClientFeeScreenState extends State<ClientFeeScreen> {
  bool _accepted = true;
  bool _closed = false;

  void _close(bool accepted) {
    // A second tap during the closing animation would pop the app's own screen.
    if (_closed) {
      return;
    }
    _closed = true;
    Navigator.of(context).pop(accepted);
  }

  String _money(int minorUnits) =>
      '${(minorUnits / 100).toStringAsFixed(2)} ${widget.details.currency}';

  String _discount() {
    final details = widget.details;
    final percent = details.discountPercent;
    return [
      if (percent != 0)
        '${percent == percent.roundToDouble() ? percent.round() : percent}%',
      if (details.discountAmount != 0) _money(details.discountAmount),
    ].join(' + ');
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final strings = widget.strings ??
        ClientFeeStrings.forLanguage(
          Localizations.maybeLocaleOf(context)?.languageCode,
        );
    final hasDiscount =
        details.discountAmount != 0 || details.discountPercent != 0;

    return Scaffold(
      appBar: AppBar(
        // Shrinks a long title instead of cutting it.
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(strings.title)),
        leading: CloseButton(onPressed: () => _close(false)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (strings.notice.isNotEmpty) ...[
                Text(strings.notice),
                const SizedBox(height: 24),
              ],
              _AmountRow(strings.amount, _money(details.amount)),
              if (hasDiscount) _AmountRow(strings.discount, _discount()),
              _AmountRow(strings.fee, _money(details.feeAmount)),
              const Divider(height: 24),
              _AmountRow(
                strings.total,
                _money(details.totalAmount),
                bold: true,
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(strings.accept),
                value: _accepted,
                onChanged: (value) =>
                    setState(() => _accepted = value ?? false),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _accepted ? () => _close(true) : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    '${strings.pay} ${_money(details.totalAmount)}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _close(false),
                child: Text(strings.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _AmountRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(value, style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
