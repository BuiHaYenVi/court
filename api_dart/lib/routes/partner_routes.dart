import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../middleware/auth_middleware.dart';
import '../middleware/http_middleware.dart';
import '../repositories/auth_repository.dart';
import '../services/partner_service.dart';

class PartnerRoutes {
  PartnerRoutes({
    required PartnerService service,
    required String jwtSecret,
    AuthRepository? authRepository,
  })  : _service = service,
        _jwtSecret = jwtSecret,
        _authRepository = authRepository;

  final PartnerService _service;
  final String _jwtSecret;
  final AuthRepository? _authRepository;

  Handler _protect(Handler inner) {
    return const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addHandler(inner);
  }

  void register(Router router) {
    router.post('/partner-requests', _protect(_handleCreateRequest));
    router.get('/partner-requests/me', _protect(_handleListMyRequests));
  }

  Future<Response> _handleCreateRequest(Request request) async {
    final String userId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.submitRequest(
        userId: userId,
        body: body,
      );
      return jsonResponse(201, result);
    } on PartnerApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleListMyRequests(Request request) async {
    final String userId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic> result = await _service.listMyRequests(userId);
    return jsonResponse(200, result);
  }

  Future<Map<String, dynamic>?> _readJsonBody(Request request) async {
    try {
      final String raw = await request.readAsString();
      if (raw.trim().isEmpty) {
        return <String, dynamic>{};
      }
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
