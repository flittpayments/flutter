import 'dart:async';

import 'package:flitt_mobile/src/native.dart';
import 'package:http/http.dart' as http;

import './receipt.dart';

abstract class CloudipspWebViewConfirmation {}

typedef void SuccessCallback();

/// 3-D Secure ended on the Flitt payment page, i.e. the attempt was declined.
class ReturnedToCheckoutPage implements Exception {}

class PrivateCloudipspWebViewConfirmation extends CloudipspWebViewConfirmation {
  final Native native;
  final String apiHost;
  final String baseUrl;
  final String callbackUrl;
  final http.Response response;
  final Completer<Receipt?> completer;

  PrivateCloudipspWebViewConfirmation(this.native, this.apiHost, this.baseUrl,
      this.callbackUrl, this.response, this.completer);
}
