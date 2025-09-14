// lib/network/i_network_provider.dart
import 'dart:io';

/// When a response should include headers as well as the model.
class HeaderResponse<T> {
  final T data;
  final Map<String, String> headers;
  HeaderResponse(this.data, this.headers);
}

abstract class INetworkProvider {
  /// Generic GET that parses JSON with [parser] to T.
  Future<T> get<T>(
      String path, {
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        T Function(dynamic json)? parser,
      });

  Future<HeaderResponse<T>> getWithHeader<T>(
      String path, {
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        T Function(dynamic json)? parser,
      });

  Future<T> post<T, B>(
      String path, {
        B? body,
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        T Function(dynamic json)? parser,
      });

  Future<T> put<T, B>(
      String path, {
        B? body,
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        T Function(dynamic json)? parser,
      });

  Future<T> patch<T, B>(
      String path, {
        B? body,
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        T Function(dynamic json)? parser,
      });

  Future<T> delete<T, B>(
      String path, {
        B? body,
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        T Function(dynamic json)? parser,
      });

  Future<T> postMultipart<T>(
      String path, {
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? fields,
        required Map<String, File> files, // fieldName -> File
        T Function(dynamic json)? parser,
      });

  Future<T> putMultipart<T>(
      String path, {
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? fields,
        required Map<String, File> files, // fieldName -> File
        T Function(dynamic json)? parser,
      });

  /// Post and return the headers + parsed body
  Future<HeaderResponse<T>> postWithHeader<T, B>(
      String path, {
        B? body,
        Map<String, dynamic>? headers,
        Map<String, dynamic>? queryParameters,
        T Function(dynamic json)? parser,
      });

}
