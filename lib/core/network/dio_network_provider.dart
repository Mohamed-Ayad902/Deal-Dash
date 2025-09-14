import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../exceptions/exceptions.dart';
import 'network_provider.dart';


class DioNetworkProvider implements INetworkProvider {
  final Dio _dio;

  DioNetworkProvider({
    required Dio dio,
    String? baseUrl,
  }) : _dio = dio..options.baseUrl = baseUrl ?? dio.options.baseUrl;

  // common response handling
  T _parseResponse<T>(Response response, T Function(dynamic json)? parser) {
    // no content
    if (response.statusCode == 204 || response.data == null) {
      // If T is void or Null, return a casted Unit
      // Caller should call with T = void to ignore response body
      return (null as dynamic) as T;
    }

    dynamic decoded = response.data;
    // Dio may already decode JSON depending on options; ensure it's a decoded object
    if (decoded is String) {
      decoded = jsonDecode(decoded);
    }

    if (parser != null) {
      return parser(decoded);
    }

    // fallback: return decoded as T if types match (e.g. Map)
    return decoded as T;
  }


  Future<HeaderResponse<T>> _safeRequestWithHeader<T>(
    Future<Response> Function() fn,
    T Function(dynamic json)? parser,
  ) async {
    try {
      final response = await fn();

      // handle no-content / 204
      if (response.statusCode == 204 || response.data == null) {
        final headersMap =
            response.headers.map.map((k, v) => MapEntry(k, v.join(',')));
        // When no content, return HeaderResponse with data = null casted to T
        return HeaderResponse((null as dynamic) as T, headersMap);
      }

      var decoded = response.data;
      if (decoded is String) decoded = jsonDecode(decoded);

      final parsed = parser != null ? parser(decoded) : (decoded as T);
      final headersMap =
          response.headers.map.map((k, v) => MapEntry(k, v.join(',')));
      return HeaderResponse(parsed, headersMap);
    } on DioException catch (e) {
      throw _mapDioExceptionToCustom(e);
    } on SocketException {
      throw NetworkRetrial(null, 'network_retrial_message');
    } on IOException catch (e) {
      throw LocalIOOperation(e.toString());
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  Future<Response> _rawRequest(
    String path, {
    required String method,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    dynamic data,
  }) {
    return _dio.request<dynamic>(
      path,
      data: data,
      options: Options(method: method, headers: headers),
      queryParameters: queryParameters,
    );
  }

  @override
  Future<T> get<T>(String path,
      {Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      T Function(dynamic json)? parser}) {
    return _safeRequest<T>(
        () => _dio.get(path,
            queryParameters: queryParameters,
            options: Options(headers: headers)),
        parser);
  }

  // Example request wrapper using the mapping:
  Future<T> _safeRequest<T>(
    Future<Response> Function() fn,
    T Function(dynamic json)? parser,
  ) async {
    try {
      final response = await fn();
      if (response.statusCode == 204 || response.data == null) {
        // no content: return null as T (caller should call with T = void/Unit if expecting none)
        return (null as dynamic) as T;
      }
      var decoded = response.data;
      if (decoded is String) decoded = jsonDecode(decoded);
      if (parser != null) {
        return parser(decoded);
      }
      return decoded as T;
    } on DioException catch (e) {
      // map and rethrow as CustomException
      throw _mapDioExceptionToCustom(e);
    } on SocketException {
      throw NetworkRetrial(null, 'network_retrial_message');
    } on IOException catch (e) {
      throw LocalIOOperation(e.toString());
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  @override
  Future<HeaderResponse<T>> getWithHeader<T>(String path,
      {Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      T Function(dynamic json)? parser}) {
    return _safeRequestWithHeader<T>(
      () => _rawRequest(path,
          method: 'GET', headers: headers, queryParameters: queryParameters),
      parser,
    );
  }

  @override
  Future<T> post<T, B>(String path,
      {B? body,
      Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      T Function(dynamic json)? parser}) {
    return _safeRequest<T>(
      () => _rawRequest(path,
          method: 'POST',
          headers: headers,
          queryParameters: queryParameters,
          data: body),
      parser,
    );
  }

  @override
  Future<HeaderResponse<T>> postWithHeader<T, B>(String path,
      {B? body,
      Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      T Function(dynamic json)? parser}) {
    return _safeRequestWithHeader<T>(
      () => _rawRequest(path,
          method: 'POST',
          headers: headers,
          queryParameters: queryParameters,
          data: body),
      parser,
    );
  }

  @override
  Future<T> put<T, B>(String path,
      {B? body,
      Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      T Function(dynamic json)? parser}) {
    return _safeRequest<T>(
      () => _rawRequest(path,
          method: 'PUT',
          headers: headers,
          queryParameters: queryParameters,
          data: body),
      parser,
    );
  }

  @override
  Future<T> patch<T, B>(String path,
      {B? body,
      Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      T Function(dynamic json)? parser}) {
    return _safeRequest<T>(
      () => _rawRequest(path,
          method: 'PATCH',
          headers: headers,
          queryParameters: queryParameters,
          data: body),
      parser,
    );
  }

  @override
  Future<T> delete<T, B>(String path,
      {B? body,
      Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      T Function(dynamic json)? parser}) {
    return _safeRequest<T>(
      () => _rawRequest(path,
          method: 'DELETE',
          headers: headers,
          queryParameters: queryParameters,
          data: body),
      parser,
    );
  }

  @override
  Future<T> postMultipart<T>(String path,
      {Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? fields,
      required Map<String, File> files,
      T Function(dynamic json)? parser}) {
    final form = FormData();
    fields?.forEach((k, v) => form.fields.add(MapEntry(k, v.toString())));
    // build files into MultipartFile instances
    for (final entry in files.entries) {
      final file = MultipartFile.fromFileSync(entry.value.path,
          filename: entry.value.path.split(Platform.pathSeparator).last);
      form.files.add(MapEntry(entry.key, file));
    }

    return _safeRequest<T>(
      () => _rawRequest(path,
          method: 'POST',
          headers: headers,
          queryParameters: queryParameters,
          data: form),
      parser,
    );
  }

  @override
  Future<T> putMultipart<T>(String path,
      {Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? fields,
      required Map<String, File> files,
      T Function(dynamic json)? parser}) async {
    try {
      final form = FormData();
      fields?.forEach((k, v) {
        form.fields.add(MapEntry(k, v.toString()));
      });
      for (final entry in files.entries) {
        final file = await MultipartFile.fromFile(entry.value.path,
            filename: entry.value.path.split(Platform.pathSeparator).last);
        form.files.add(MapEntry(entry.key, file));
      }

      final res = await _rawRequest(path,
          method: 'PUT',
          headers: headers,
          queryParameters: queryParameters,
          data: form);
      return _parseResponse<T>(res, parser);
    } on DioException catch (e) {
      throw _mapDioExceptionToCustom(e);
    }
  }

  CustomException _mapDioExceptionToCustom(DioException e) {
    // timeout / connectivity issues
    final type = e.type;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.connectionError) {
      return NetworkRetrial(null, 'network_retrial_message');
    }

    final resp = e.response;
    if (type == DioExceptionType.badResponse && resp != null) {
      final status = resp.statusCode ?? 0;
      final body = resp.data;

      if (status == 401) {
        return ClientUnauthorized();
      }

      // Try to detect validation errors in body (common shape: { "errors": { "field": "msg" } })
      try {
        dynamic decoded = body;
        if (decoded is String) decoded = jsonDecode(decoded);

        if (decoded is Map && decoded.containsKey('errors')) {
          final errorsRaw = decoded['errors'];
          if (errorsRaw is Map) {
            final errors = Map<String, String>.from(
              errorsRaw.map((k, v) => MapEntry(k.toString(), v.toString())),
            );
            return ClientResponseValidation(errors, decoded['message']?.toString());
          }
        }
      } catch (_) {}

      if (status >= 400 && status < 500) {
        return ClientUnhandled(status, resp.statusMessage ?? 'Client error');
      }


      if (status >= 500 && status < 600) {
        return ServerInternal(status, resp.statusMessage ?? 'Server error');
      }
    }

    if (type == DioExceptionType.cancel) {
      return UnknownException('Request cancelled');
    }

    return UnknownException(e.message);
  }
}
