import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:shelf/shelf.dart';

import '../repositories/auth_repository.dart';
import 'http_middleware.dart';

class AuthContextKeys {
  const AuthContextKeys._();

  static const String userId = 'authUserId';
  static const String role = 'authUserRole';
}

String? _extractBearerToken(Request request) {
  final String? authHeader = request.headers['authorization'];
  if (authHeader == null || authHeader.trim().isEmpty) {
    return null;
  }
  final List<String> parts = authHeader.trim().split(RegExp(r'\s+'));
  if (parts.length != 2 || parts.first.toLowerCase() != 'bearer') {
    return null;
  }
  final String token = parts.last.trim();
  return token.isEmpty ? null : token;
}

Middleware optionalAuthMiddleware({required String jwtSecret}) {
  return (Handler innerHandler) {
    return (Request request) async {
      final String? token = _extractBearerToken(request);
      if (token == null) {
        return innerHandler(request);
      }
      Request nextRequest = request;
      try {
        final JWT jwt = JWT.verify(token, SecretKey(jwtSecret));
        final Object? payload = jwt.payload;
        if (payload is Map<String, dynamic>) {
          final String? userId = payload['sub'] as String?;
          final String? role = payload['role'] as String?;
          if (userId != null && role != null) {
            nextRequest = request.change(
              context: <String, Object>{
                AuthContextKeys.userId: userId,
                AuthContextKeys.role: role,
              },
            );
          }
        }
      } catch (_) {}
      return innerHandler(nextRequest);
    };
  };
}

Middleware requireAuthMiddleware({
  required String jwtSecret,
  AuthRepository? authRepository,
}) {
  return (Handler innerHandler) {
    return (Request request) async {
      final String? token = _extractBearerToken(request);
      if (token == null) {
        return errorResponse(
          401,
          code: 'UNAUTHORIZED',
          message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
        );
      }

      final String userId;
      String role;
      try {
        final JWT jwt = JWT.verify(token, SecretKey(jwtSecret));
        final Object? payload = jwt.payload;
        if (payload is! Map<String, dynamic>) {
          return errorResponse(
            401,
            code: 'INVALID_TOKEN',
            message: 'Phiên đăng nhập không hợp lệ.',
          );
        }
        final String? parsedUserId = payload['sub'] as String?;
        final String? parsedRole = payload['role'] as String?;
        if (parsedUserId == null ||
            parsedUserId.isEmpty ||
            parsedRole == null ||
            parsedRole.isEmpty) {
          return errorResponse(
            401,
            code: 'INVALID_TOKEN',
            message: 'Phiên đăng nhập không hợp lệ.',
          );
        }
        userId = parsedUserId;
        role = parsedRole;
      } on JWTExpiredException {
        return errorResponse(
          401,
          code: 'TOKEN_EXPIRED',
          message: 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        );
      } on JWTException {
        return errorResponse(
          401,
          code: 'INVALID_TOKEN',
          message: 'Phiên đăng nhập không hợp lệ.',
        );
      }

      if (authRepository != null) {
        final AuthUserStatus? status =
            await authRepository.findAuthStatusById(userId);
        if (status == null) {
          return errorResponse(
            401,
            code: 'ACCOUNT_NOT_FOUND',
            message: 'Tài khoản không tồn tại hoặc đã bị xóa.',
          );
        }
        if (!status.isActive) {
          return errorResponse(
            403,
            code: 'ACCOUNT_DISABLED',
            message: 'Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.',
          );
        }
        role = status.role;
      }

      return innerHandler(
        request.change(
          context: <String, Object>{
            AuthContextKeys.userId: userId,
            AuthContextKeys.role: role,
          },
        ),
      );
    };
  };
}

Middleware requireRoleMiddleware(String allowedRole) {
  return (Handler innerHandler) {
    return (Request request) async {
      final String? role = request.context[AuthContextKeys.role] as String?;
      if (role == null) {
        return errorResponse(
          401,
          code: 'UNAUTHORIZED',
          message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
        );
      }
      if (role != allowedRole) {
        return errorResponse(
          403,
          code: 'FORBIDDEN',
          message: 'Bạn không có quyền truy cập chức năng này.',
        );
      }
      return innerHandler(request);
    };
  };
}
