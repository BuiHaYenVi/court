import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';

Response jsonResponse(
  int statusCode,
  Map<String, dynamic> body,
) {
  return Response(
    statusCode,
    body: jsonEncode(body),
    headers: const <String, String>{
      'content-type': 'application/json; charset=utf-8',
    },
  );
}

Response errorResponse(
  int statusCode, {
  required String code,
  required String message,
}) {
  return jsonResponse(statusCode, <String, dynamic>{
    'code': code,
    'message': message,
  });
}

Middleware corsMiddleware() {
  const Map<String, String> corsHeaders = <String, String>{
    'access-control-allow-origin': '*',
    'access-control-allow-methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
    'access-control-allow-headers':
        'Origin, Content-Type, Accept, Authorization, X-Client-Platform, X-Webhook-Secret',
  };

  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: corsHeaders);
      }
      final Response response = await innerHandler(request);
      return response.change(headers: corsHeaders);
    };
  };
}

Middleware errorHandlerMiddleware() {
  return (Handler innerHandler) {
    return (Request request) async {
      try {
        return await innerHandler(request);
      } catch (error, stackTrace) {
        stderr.writeln('Unhandled server error: $error');
        stderr.writeln(stackTrace);
        return errorResponse(
          500,
          code: 'INTERNAL_ERROR',
          message: 'Đã xảy ra lỗi máy chủ. Vui lòng thử lại.',
        );
      }
    };
  };
}
