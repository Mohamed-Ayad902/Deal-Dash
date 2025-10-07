import 'package:deal_dash/core/storage/keys.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/web.dart';

import '../core/network/dio_network_provider.dart';
import '../core/network/network_provider.dart';
import '../core/storage/storage.dart';
import '../core/utils/logger.dart';

Future<void> registerNetworkModule(GetIt getIt) async {
  const baseUrl = 'https://ecommerce.routemisr.com/api/v1/';

  final dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    responseType: ResponseType.json,
  ));

  dio.interceptors.add(_AuthInterceptor(getIt));
  dio.interceptors.add(_LoggingInterceptor(Logger()));

  getIt.registerLazySingleton<Dio>(() => dio);

  getIt.registerLazySingleton<INetworkProvider>(() => DioNetworkProvider(dio: dio));
}

class _LoggingInterceptor extends Interceptor {
  final Logger logger;
  _LoggingInterceptor(this.logger);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logInfo('--> ${options.method} ${options.uri}');
    logInfo('Headers: ${options.headers}');
    logInfo('Query: ${options.queryParameters}');
    logInfo('Data: ${options.data}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    logInfo('<-- ${response.statusCode} ${response.realUri}');
    logInfo('Data: ${response.data}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logError('*** Dio error: ${err.message} (${err.response?.statusCode})');
    handler.next(err);
  }
}

class _AuthInterceptor extends Interceptor {
  final GetIt _getIt;

  _AuthInterceptor(this._getIt);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final storage = _getIt.get<IStorageKeyValue>();
      final token = await storage.getEntry(StorageKey.token.key); // implement getEntry
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (_) {
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // optionally handle 401 -> refresh token logic here
    handler.next(err);
  }
}