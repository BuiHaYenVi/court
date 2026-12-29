import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    this.baseUrl = ApiConstants.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? _authToken;

  String get clientPlatform => kIsWeb ? 'web' : defaultTargetPlatform.name;

  void setAuthToken(String? token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    return _sendRequest(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _sendRequest(
      method: 'POST',
      path: path,
      body: body,
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _sendRequest(
      method: 'PATCH',
      path: path,
      body: body,
    );
  }

  Future<Map<String, dynamic>> delete(String path) async {
    return _sendRequest(
      method: 'DELETE',
      path: path,
    );
  }

  Future<Map<String, dynamic>> _sendRequest({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    final Uri uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: queryParameters == null || queryParameters.isEmpty
          ? null
          : queryParameters,
    );
    final Map<String, String> headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'X-Client-Platform': clientPlatform,
      if (_authToken != null && _authToken!.isNotEmpty)
        'Authorization': 'Bearer $_authToken',
    };

    try {
      final http.Request request = http.Request(method, uri)
        ..headers.addAll(headers);
      if (body != null) {
        request.body = jsonEncode(body);
      }

      final http.StreamedResponse streamedResponse = await _client
          .send(request)
          .timeout(ApiConstants.connectTimeout);
      final http.Response response = await http.Response.fromStream(
        streamedResponse,
      ).timeout(ApiConstants.receiveTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return <String, dynamic>{};
        }
        final Object? decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        return <String, dynamic>{'data': decoded};
      }

      throw _parseErrorResponse(response);
    } on TimeoutException {
      throw const ApiException(
        message: 'Kết nối máy chủ quá thời gian. Vui lòng thử lại.',
      );
    } on http.ClientException {
      throw const ApiException(
        message: 'Không thể kết nối mạng. Vui lòng kiểm tra đường truyền.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        message: 'Đã xảy ra lỗi không xác định. Vui lòng thử lại.',
      );
    }
  }

  ApiException _parseErrorResponse(http.Response response) {
    String message = 'Yêu cầu thất bại với mã lỗi ${response.statusCode}.';
    String? code;

    if (response.body.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final Object? rawCode = decoded['code'];
          final Object? rawMessage = decoded['message'];
          if (rawCode is String && rawCode.trim().isNotEmpty) {
            code = rawCode.trim();
          }
          if (rawMessage is String && rawMessage.trim().isNotEmpty) {
            message = rawMessage.trim();
          }
        }
      } catch (_) {}
    }

    return ApiException(
      message: message,
      statusCode: response.statusCode,
      code: code,
    );
  }

  void close() {
    _client.close();
  }
}
