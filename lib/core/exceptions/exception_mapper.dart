import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import 'exceptions.dart';

CustomException toCustomException(Object? error, [StackTrace? st]) {
  if (error is CustomException) return error;

  if (error is DioException) {
    final type = error.type;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.connectionError) {
      return NetworkRetrial(null, 'network_retrial_message');
    }

    final resp = error.response;
    if (type == DioExceptionType.badResponse && resp != null) {
      final status = resp.statusCode ?? 0;
      final body = resp.data;
      if (status == 401) return ClientUnauthorized();

      try {
        dynamic decoded = body;
        if (decoded is String && decoded.isNotEmpty) decoded = jsonDecode(decoded);

        if (decoded is Map && decoded.containsKey('errors')) {
          final errorsRaw = decoded['errors'];
          if (errorsRaw is Map) {
            final errors = Map<String, String>.from(
              errorsRaw.map((k, v) => MapEntry(k.toString(), v.toString())),
            );
            return ClientResponseValidation(errors, decoded['message']?.toString());
          }
        }
      } catch (_) {
        // ignore parse errors
      }

      if (status >= 400 && status < 500) return ClientUnhandled(status, resp.statusMessage);
      if (status >= 500) return ServerInternal(status, resp.statusMessage);
    }

    if (type == DioExceptionType.cancel) return UnknownException('Request cancelled');
    return UnknownException(error.message ?? error.toString());
  }

  if (error is SocketException) {
    return NetworkRetrial(null, 'network_retrial_message');
  }

  if (error is TimeoutException) {
    return NetworkRetrial(null, 'network_timeout_message');
  }

  if (error is IOException) {
    return LocalIOOperation(error.toString());
  }

  return UnknownException(error?.toString() ?? 'Unknown error');
}