import './cloudipsp_error.dart';

/// Amounts of a payment that carries a client fee, i.e. a fee paid by the payer
/// on top of the order amount.
///
/// All amounts are in minor units (cents, tetri), the same as `Order.amount`.
class ClientFeeDetails {
  /// The order amount, without the discount and the fee.
  final int amount;

  /// The fee the payer is asked to accept.
  final int feeAmount;

  /// The fixed discount, 0 when there is none.
  final int discountAmount;

  /// The discount in percent, 0 when there is none.
  final num discountPercent;

  /// What the payer will be charged.
  final int totalAmount;

  final String currency;

  const ClientFeeDetails({
    required this.amount,
    required this.feeAmount,
    required this.totalAmount,
    required this.currency,
    this.discountAmount = 0,
    this.discountPercent = 0,
  });
}

/// Asks the payer to accept the client fee.
///
/// Return `true` to charge [ClientFeeDetails.totalAmount], `false` to cancel
/// the payment. Called only for merchants with the client fee activated.
typedef ClientFeeHandler = Future<bool> Function(ClientFeeDetails details);

/// Reads the amounts out of the gateway response.
///
/// The payer agrees to exactly these numbers, so a missing one is an error and
/// is never replaced with a default.
ClientFeeDetails parseClientFeeDetails(Map<dynamic, dynamic> response) {
  int minorUnits(String name) {
    final value = response[name];
    if (value is! num) {
      throw CloudipspUserError(
          'ClientFeeInvalid', 'Client fee response has no valid "$name"');
    }
    return value.round();
  }

  final currency = response['currency'];
  if (currency is! String || currency.isEmpty) {
    throw CloudipspUserError(
        'ClientFeeInvalid', 'Client fee response has no valid "currency"');
  }
  final discountAmount = response['discount_amount'];
  final discountPercent = response['discount_percent'];
  return ClientFeeDetails(
    amount: minorUnits('amount'),
    feeAmount: minorUnits('fee_amount'),
    totalAmount: minorUnits('total_amount'),
    currency: currency,
    discountAmount: discountAmount is num ? discountAmount.round() : 0,
    discountPercent: discountPercent is num ? discountPercent : 0,
  );
}
