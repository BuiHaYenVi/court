import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../middleware/auth_middleware.dart';
import '../middleware/http_middleware.dart';
import '../repositories/auth_repository.dart';
import '../services/admin_service.dart';

class AdminRoutes {
  AdminRoutes({
    required AdminService service,
    required String jwtSecret,
    AuthRepository? authRepository,
  })  : _service = service,
        _jwtSecret = jwtSecret,
        _authRepository = authRepository;

  final AdminService _service;
  final String _jwtSecret;
  final AuthRepository? _authRepository;

  Handler _protectAdmin(Handler inner) {
    return const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addMiddleware(requireRoleMiddleware('admin'))
        .addHandler(inner);
  }

  void register(Router router) {
    router.get(
      '/admin/partner-requests',
      _protectAdmin(_handleListPartnerRequests),
    );
    router.post(
      '/admin/partner-requests/<id>/approve',
      _protectAdmin((Request request) {
        return _handleApproveRequest(request, request.params['id'] ?? '');
      }),
    );
    router.post(
      '/admin/partner-requests/<id>/reject',
      _protectAdmin((Request request) {
        return _handleRejectRequest(request, request.params['id'] ?? '');
      }),
    );
    router.get('/admin/users', _protectAdmin(_handleListUsers));
    router.patch(
      '/admin/users/<id>/status',
      _protectAdmin((Request request) {
        return _handleUpdateUserStatus(request, request.params['id'] ?? '');
      }),
    );
    router.get(
      '/admin/payouts/preview',
      _protectAdmin(_handlePreviewPayouts),
    );
    router.post(
      '/admin/payouts/generate',
      _protectAdmin(_handleGeneratePayouts),
    );
    router.get('/admin/payouts', _protectAdmin(_handleListPayouts));
    router.post(
      '/admin/payouts/<id>/mark-paid',
      _protectAdmin((Request request) {
        return _handleMarkPayoutPaid(request, request.params['id'] ?? '');
      }),
    );
    router.get('/admin/stats', _protectAdmin(_handleGetStats));
  }

  Future<Response> _handleListPartnerRequests(Request request) async {
    final String? status = request.url.queryParameters['status'];
    final Map<String, dynamic> result =
        await _service.listPartnerRequests(status);
    return jsonResponse(200, result);
  }

  Future<Response> _handleApproveRequest(
    Request request,
    String requestId,
  ) async {
    final String adminId = request.context[AuthContextKeys.userId] as String;
    try {
      final Map<String, dynamic> result = await _service.approvePartnerRequest(
        requestId: requestId,
        adminId: adminId,
      );
      return jsonResponse(200, result);
    } on AdminApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleRejectRequest(
    Request request,
    String requestId,
  ) async {
    final String adminId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic>? body = await _readJsonBody(request);
    try {
      final Map<String, dynamic> result = await _service.rejectPartnerRequest(
        requestId: requestId,
        adminId: adminId,
        reason: (body?['reason'] as String?) ?? '',
      );
      return jsonResponse(200, result);
    } on AdminApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleListUsers(Request request) async {
    final Map<String, dynamic> result = await _service.listUsers();
    return jsonResponse(200, result);
  }

  Future<Response> _handleUpdateUserStatus(
    Request request,
    String userId,
  ) async {
    final String adminId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic>? body = await _readJsonBody(request);
    final bool? isActive = body?['isActive'] as bool?;
    if (isActive == null) {
      return errorResponse(
        400,
        code: 'MISSING_IS_ACTIVE',
        message: 'Vui lòng truyền trạng thái isActive (true/false).',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.updateUserStatus(
        adminId: adminId,
        targetUserId: userId,
        isActive: isActive,
      );
      return jsonResponse(200, result);
    } on AdminApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handlePreviewPayouts(Request request) async {
    final Map<String, String> query = request.url.queryParameters;
    final Map<String, dynamic> result = await _service.previewPayouts(
      periodStart: query['periodStart'],
      periodEnd: query['periodEnd'],
    );
    return jsonResponse(200, result);
  }

  Future<Response> _handleGeneratePayouts(Request request) async {
    final Map<String, dynamic>? body = await _readJsonBody(request);
    final Map<String, dynamic> result = await _service.generatePayouts(
      periodStart: body?['periodStart'] as String?,
      periodEnd: body?['periodEnd'] as String?,
    );
    return jsonResponse(201, result);
  }

  Future<Response> _handleListPayouts(Request request) async {
    final Map<String, dynamic> result = await _service.listPayouts();
    return jsonResponse(200, result);
  }

  Future<Response> _handleMarkPayoutPaid(
    Request request,
    String payoutId,
  ) async {
    try {
      final Map<String, dynamic> result =
          await _service.markPayoutPaid(payoutId);
      return jsonResponse(200, result);
    } on AdminApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleGetStats(Request request) async {
    final Map<String, dynamic> result = await _service.getStats();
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
