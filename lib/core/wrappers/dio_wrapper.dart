import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/network/api_data.dart';
import 'package:flyert/core/wrappers/app_info.dart';

class FKApiConfig {
  static const String baseUrl = 'https://www.flyert.com.cn/';

  static const int connectTimeout = 25;
  static const int receiveTimeout = 25;

  static const String contentType = 'application/json';

  // static const String proxyHost = '192.168.0.48';
  static const String proxyHost = '';
  static const String proxyPort = '8888';
}

class FKNetworkingWrapper {
  static final FKNetworkingWrapper _instance = FKNetworkingWrapper._internal();
  late Dio _dio;
  late String _userAgent;

  factory FKNetworkingWrapper() => _instance;

  FKNetworkingWrapper._internal() {
    _initDio();
  }

  void _initDio() {
    //FKForum/1.0.0 (Redmi gold; Android 13; Scale/2.75; lite; debug)
    //FKForum/1.0.0 (nova 13; OpenHarmony-5.0.5.316; Scale/3.0; lite; debug)
    String debugStr = '';
    if (kDebugMode) {
      debugStr = '; debug';
    }

    _userAgent =
        'FKForum/${FKAppInfo.version} (${FKAppInfo.deviceName}; ${FKAppInfo.osVersion}; Scale/${FKAppInfo.screenScale}; flavor/${FKAppInfo.flavor}; channel/${FKAppInfo.channel}; build/${FKAppInfo.buildNumber}$debugStr)';

    FKPrint.error('设备userAgent- $_userAgent');
    _dio = Dio(BaseOptions(
      baseUrl: FKApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: FKApiConfig.connectTimeout),
      receiveTimeout: const Duration(seconds: FKApiConfig.receiveTimeout),
      contentType: FKApiConfig.contentType,
    ));
    _addProxy(_dio);
    // 添加拦截器
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: _requestInterceptor,
      onResponse: _responseInterceptor,
      onError: _errorInterceptor,
    ));

    // 日志拦截器
    // _dio.interceptors.add(LogInterceptor(
    //   request: false,
    //   responseBody: false,
    //   requestBody: false,
    //   error: false,
    //   logPrint: (object) => FKPrint.info('$object'),
    // ));
  }

  void _addProxy(Dio dio) {
    // 仅在调试模式启用代理
    if (!kDebugMode) return;
    var proxyHost = FKApiConfig.proxyHost;
    if (proxyHost.isEmpty) return;
    // 创建新的HttpClient适配器
    final adapter = IOHttpClientAdapter();

    adapter.createHttpClient = () {
      final client = HttpClient();
      // 设置代理规则
      client.findProxy = (uri) => 'PROXY $proxyHost:${FKApiConfig.proxyPort}';
      // 绕过HTTPS证书验证
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };
    dio.httpClientAdapter = adapter;
  }

  /// 请求拦截器
  void _requestInterceptor(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // 添加token
    final token = await _getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    // options.queryParameters['appversion'] = FKAppInfo.version;
    options.queryParameters['appversion'] = _apiAppVersion();
    options.headers['user-agent'] = _userAgent;
    handler.next(options);
  }

  String _apiAppVersion() {
    //固定增加1.0.0 6.50.0
    const add = '6.50.0';
    final appversion = FKAppInfo.version;
    final addList = add.split('.');
    final versionList = appversion.split('.');
    if (addList.length == 3 && versionList.length == 3) {
      String apiVersion = '';
      for (var index = 0; index < 3; index++) {
        final addNum = int.tryParse(addList[index]) ?? 0;
        final verNum = int.tryParse(versionList[index]) ?? 0;
        if (apiVersion.isNotEmpty && !apiVersion.endsWith('.')) {
          apiVersion += '.';
        }
        apiVersion += '${min(99, addNum + verNum)}';
      }
      return apiVersion;
    }
    return '7.50.0';
  }

  /// 响应拦截器
  void _responseInterceptor(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    // 统一处理响应
    if (response.statusCode == 200) {
      handler.next(response);
    } else {
      FKPrint.error(
          '_responseInterceptorError statusCode: ${response.statusCode} responseRealUri: ${response.realUri} ');
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    }
  }

  /// 错误拦截器
  void _errorInterceptor(
    DioException error,
    ErrorInterceptorHandler handler,
  ) {
    //Unauthorized 未授权
    if (error.response?.statusCode == 401) {
      // await _refreshToken();
      // return handler.resolve(await _retry(error.requestOptions));
    }
    // 统一处理错误
    // switch (error.type) {
    //   case DioExceptionType.connectionTimeout:
    //     throw '连接超时';
    //   case DioExceptionType.receiveTimeout:
    //     throw '接收超时';
    //   case DioExceptionType.sendTimeout:
    //     throw '发送超时';
    //   case DioExceptionType.cancel:
    //     throw '请求取消';
    //   default:
    //     throw '未知错误';
    // }
    handler.next(error);
  }

  /// 获取token
  Future<String?> _getToken() async {
    // 从本地存储获取token
    return null;
  }

  /// GET请求
  Future<FKApiResponse> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      Map<String, dynamic> para = {};
      if (queryParameters != null) {
        para.addAll(queryParameters);
      }

      final response = await _dio.get(
        path,
        queryParameters: para,
        options: options,
        cancelToken: cancelToken,
      );
      return _handleResponse(response);
    } catch (err) {
      throw _handleError(err);
    }
  }

  /// POST请求
  Future<FKApiResponse> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return _handleResponse(response);
    } catch (err) {
      throw _handleError(err);
    }
  }

  /// 处理响应数据
  Future<FKApiResponse> _handleResponse(Response response) async {
    try {
      var rawData = response.data;
      if (rawData is Map<String, dynamic>) {
        return FKApiResponse.fromJson(rawData);
      }
      throw FKApiError(
          type: FKApiErrorType.badResponse, message: '数据类型返回错误_handleResponse');
    } catch (e) {
      throw FKApiError(type: FKApiErrorType.unknown, message: '$e');
    }
  }

  /// 统一处理错误
  FKApiError _handleError(dynamic error) {
    if (error is DioException) {
      FKApiErrorType type;
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          type = FKApiErrorType.connectionTimeout;
          break;
        case DioExceptionType.receiveTimeout:
          type = FKApiErrorType.receiveTimeout;
          break;
        case DioExceptionType.sendTimeout:
          type = FKApiErrorType.sendTimeout;
          break;
        case DioExceptionType.cancel:
          type = FKApiErrorType.cancel;
          break;
        default:
          type = FKApiErrorType.unknown;
          break;
      }
      return FKApiError.fromType(type);
    }
    if (error is FKApiError) {
      return error;
    }
    return FKApiError.fromType(FKApiErrorType.unknown, message: '$error');
  }
}
