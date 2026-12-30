import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../middleware/auth_middleware.dart';
import '../middleware/http_middleware.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_service.dart';

class AuthRoutes {
  AuthRoutes({
    required AuthService service,
    required String jwtSecret,
    AuthRepository? authRepository,
  })  : _service = service,
        _jwtSecret = jwtSecret,
        _authRepository = authRepository;

  final AuthService _service;
  final String _jwtSecret;
  final AuthRepository? _authRepository;

  Router get router {
    final Router router = Router();

    router.post('/register', _handleRegister);
    router.post('/login', _handleLogin);

    final Handler profileHandler = const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addHandler(_handleProfile);
    router.get('/profile', profileHandler);

    return router;
  }

  Future<Response> _handleRegister(Request request) async {
    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.register(
        fullName: (body['fullName'] as String?) ?? '',
        phone: (body['phone'] as String?) ??
            (body['phoneNumber'] as String?) ??
            '',
        email: body['email'] as String?,
        password: (body['password'] as String?) ?? '',
      );
      return jsonResponse(201, result);
    } on AuthException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleLogin(Request request) async {
    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }

    final String identifier = (body['identifier'] as String?) ??
        (body['phone'] as String?) ??
        (body['email'] as String?) ??
        '';

    try {
      final Map<String, dynamic> result = await _service.login(
        identifier: identifier,
        password: (body['password'] as String?) ?? '',
      );
      return jsonResponse(200, result);
    } on AuthException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleProfile(Request request) async {
    final String? userId = request.context[AuthContextKeys.userId] as String?;
    if (userId == null || userId.isEmpty) {
      return errorResponse(
        401,
        code: 'UNAUTHORIZED',
        message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.getProfile(userId);
      return jsonResponse(200, result);
    } on AuthException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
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
