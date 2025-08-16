import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:task_manager_without_getx/core/services/api_service/response_model.dart';

import '../../../app.dart';
import '../../../feature/authentication/presentation/views/sign_in_screen.dart';
import '../auth_service.dart';



class ApiClient {
  static const String _defaultErrorMessage = 'Something went wrong';
  static const String _unAuthorizeMessage = 'Un-authorized token';

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  )..interceptors.add(
    PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
      compact: true,
      maxWidth: 90,
    ),
  );

  /// GET request
  static Future<NetworkResponse> getRequest({required String url}) async {
    try {
      final headers = {
        'token': AuthController.accessToken ?? '',
      };

      _logRequest(url, null, headers);
      final response = await _dio.get(url, options: Options(headers: headers));
      _logResponse(url, response);

      return _handleResponse(response, isFromLogin: false);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// POST request
  static Future<NetworkResponse> postRequest({
    required String url,
    Map<String, dynamic>? body,
    bool isFromLogin = false,
  }) async {
    try {
      final headers = {
        'content-type': 'application/json',
        'token': AuthController.accessToken ?? '',
      };

      _logRequest(url, body, headers);
      final response = await _dio.post(
        url,
        data: body,
        options: Options(headers: headers),
      );
      _logResponse(url, response);

      return _handleResponse(response, isFromLogin: isFromLogin);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Common Response Handler
  static NetworkResponse _handleResponse(Response response, {bool isFromLogin = false}) {
    final statusCode = response.statusCode ?? -1;

    if (statusCode == 200) {
      return NetworkResponse(
        isSuccess: true,
        statusCode: statusCode,
        body: Map<String, dynamic>.from(response.data),
      );
    } else if (statusCode == 401 || statusCode == 404) {
      if (!isFromLogin) _onUnAuthorize();
      return NetworkResponse(
        isSuccess: false,
        statusCode: statusCode,
        errorMessage: _unAuthorizeMessage,
      );
    } else {
      return NetworkResponse(
        isSuccess: false,
        statusCode: statusCode,
        errorMessage: response.data['data'] ?? _defaultErrorMessage,
      );
    }
  }

  /// Common Error Handler
  static NetworkResponse _handleError(Object e) {
    if (e is DioError) {
      return NetworkResponse(
        isSuccess: false,
        statusCode: e.response?.statusCode ?? -1,
        errorMessage: e.message,
      );
    }
    return NetworkResponse(
      isSuccess: false,
      statusCode: -1,
      errorMessage: e.toString(),
    );
  }

  /// Logs
  static void _logRequest(String url, dynamic body, Map<String, String>? headers) {
    debugPrint('================== REQUEST ========================\n'
        'URL: $url\n'
        'HEADERS: $headers\n'
        'BODY: $body\n'
        '=============================================');
  }

  static void _logResponse(String url, Response response) {
    debugPrint('=================== RESPONSE =======================\n'
        'URL: $url\n'
        'STATUS CODE: ${response.statusCode}\n'
        'BODY: ${response.data}\n'
        '=============================================');
  }

  /// Handle unauthorized token
  static Future<void> _onUnAuthorize() async {
    await AuthController.clearData();
    Navigator.of(TaskManagerApp.navigator.currentContext!)
        .pushNamedAndRemoveUntil(SignInScreen.name, (predicate) => false);
  }
}
