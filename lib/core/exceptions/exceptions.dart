sealed class CustomException implements Exception {
  final String? message;
  const CustomException([this.message]);
}

// Network
class NetworkRetrial extends CustomException {
  final int? messageRes;
  const NetworkRetrial(this.messageRes, [String? message]) : super(message);
}

class NetworkUnhandled extends CustomException {
  final int? messageRes;
  const NetworkUnhandled(this.messageRes, [String? message]) : super(message);
}

// Client
class ClientUnauthorized extends CustomException {
  const ClientUnauthorized() : super('Unauthorized Access.');
}

class ClientResponseValidation extends CustomException {
  final Map<String, String> errors;
  const ClientResponseValidation(this.errors, [String? message]) : super(message);
}

class ClientUnhandled extends CustomException {
  final int httpErrorCode;
  const ClientUnhandled(this.httpErrorCode, [String? message]) : super(message);
}

// Server
class ServerInternal extends CustomException {
  final int httpErrorCode;
  const ServerInternal(this.httpErrorCode, [String? message]) : super(message);
}

// Local
class LocalRequestValidation extends CustomException {
  final Type clazz;
  const LocalRequestValidation(this.clazz, [String? message]) : super(message);
}

class LocalIOOperation extends CustomException {
  const LocalIOOperation([super.message]);
}

// Unknown
class UnknownException extends CustomException {
  const UnknownException([super.message]);
}