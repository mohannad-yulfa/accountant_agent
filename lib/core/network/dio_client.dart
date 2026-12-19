import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../config/server_config_service.dart';
import 'api_exception.dart';

class DioClient {
  final ServerConfigService _config;
  late final Dio _dio;

  DioClient(this._config) {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.baseUrl = _config.baseUrl;
          final src = _config.erpSource.value;
          if (src.isNotEmpty && !options.queryParameters.containsKey('source')) {
            options.queryParameters['source'] = src;
          }
          final key = _config.apiKey.value.trim();
          if (key.isNotEmpty) {
            options.headers['X-Api-Key'] = key;
          } else {
            options.headers.remove('X-Api-Key');
          }
          handler.next(options);
        },
      ),
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      return response.data;
    } on DioException catch (e) {
      throw _mapDioError(e);
    } catch (e) {
      throw ApiException('err_unexpected'.trParams({'error': e.toString()}));
    }
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
  }) async {
    try {
      final response = await _dio.post(
        path,
        queryParameters: queryParameters,
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw _mapDioError(e);
    } catch (e) {
      throw ApiException('err_unexpected'.trParams({'error': e.toString()}));
    }
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
  }) async {
    try {
      final response = await _dio.put(
        path,
        queryParameters: queryParameters,
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw _mapDioError(e);
    } catch (e) {
      throw ApiException('err_unexpected'.trParams({'error': e.toString()}));
    }
  }

  Future<void> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await _dio.delete(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _mapDioError(e);
    } catch (e) {
      throw ApiException('err_unexpected'.trParams({'error': e.toString()}));
    }
  }

  Future<Uint8List> getBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': '*/*'},
        ),
      );
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (e) {
      throw _mapDioError(e);
    } catch (e) {
      throw ApiException('err_download'.trParams({'error': e.toString()}));
    }
  }

  ApiException _mapDioError(DioException e) {
    final host = _config.host.value;
    final port = _config.port.value.toString();

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return ApiException('err_timeout'.trParams({'host': host, 'port': port}));
    }

    if (e.type == DioExceptionType.connectionError) {
      return ApiException(
        'err_connection'.trParams({'host': host, 'port': port}),
      );
    }

    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return ApiException(data['message'].toString(), statusCode: statusCode);
    }

    if (statusCode == 401) {
      return ApiException('err_unauthorized'.tr, statusCode: 401);
    }

    return ApiException(
      'err_server_code'.trParams({'code': '${statusCode ?? "unknown".tr}'}),
      statusCode: statusCode,
    );
  }
}
