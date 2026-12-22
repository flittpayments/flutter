class CloudipspError extends Error {
  String message;

  CloudipspError(this.message);

  @override
  String toString() => 'CloudipspError: $message';
}

class CloudipspUserError extends CloudipspError {
  String code;

  CloudipspUserError(this.code, String? message)
      : super(message == null ? '' : message);

  @override
  String toString() => message.isEmpty
      ? 'CloudipspUserError($code)'
      : 'CloudipspUserError($code): $message';
}

class CloudipspApiError extends CloudipspError {
  int code;
  String requestId;

  CloudipspApiError(this.code, this.requestId, String message) : super(message);

  @override
  String toString() =>
      'CloudipspApiError($code): $message, request id: $requestId';
}
