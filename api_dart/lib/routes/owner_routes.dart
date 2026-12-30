import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../middleware/auth_middleware.dart';
import '../middleware/http_middleware.dart';
import '../repositories/auth_repository.dart';
import '../services/owner_service.dart';

class OwnerRoutes {
  OwnerRoutes({
    required OwnerService service,
    required String jwtSecret,
    AuthRepository? authRepository,
  })  : _service = service,
        _jwtSecret = jwtSecret,
        _authRepository = authRepository;

  final OwnerService _service;
  final String _jwtSecret;
  final AuthRepository? _authRepository;

  Router get router {
    final Router router = Router();
    register(router);
    return router;
  }

  Handler _protectOwner(Handler inner) {
    return const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addMiddleware(requireRoleMiddleware('owner'))
        .addHandler(inner);
  }

  void register(Router router) {
    router.get('/owner/venues', _protectOwner(_handleListVenues));
    router.patch(
      '/owner/venues/<id>',
      _protectOwner((Request request) {
        return _handleUpdateVenue(request, request.params['id'] ?? '');
      }),
    );
    router.get('/owner/payouts', _protectOwner(_handleListPayouts));
    router.get('/owner/schedule', _protectOwner(_handleGetSchedule));
    router.post('/owner/slots/block', _protectOwner(_handleBlockSlot));
    router.post('/owner/slots/unblock', _protectOwner(_handleUnblockSlotPost));
    router.delete(
      '/owner/slots/block/<blockId>',
      _protectOwner((Request request) {
        final String blockId = request.params['blockId'] ?? '';
        return _handleUnblockSlotById(request, blockId);
      }),
    );
    router.get('/owner/bookings', _protectOwner(_handleListBookings));
    router.post('/owner/check-in', _protectOwner(_handleCheckIn));
    router.get('/owner/stats', _protectOwner(_handleGetStats));
  }

  Future<Response> _handleUpdateVenue(
    Request request,
    String venueId,
  ) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.updateVenue(
        ownerId: ownerId,
        venueId: venueId,
        body: body,
      );
      return jsonResponse(200, result);
    } on OwnerApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleListPayouts(Request request) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic> result = await _service.listPayouts(ownerId);
    return jsonResponse(200, result);
  }

  Future<Response> _handleListVenues(Request request) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic> result = await _service.listVenues(ownerId);
    return jsonResponse(200, result);
  }

  Future<Response> _handleGetSchedule(Request request) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    final Map<String, String> query = request.url.queryParameters;

    try {
      final Map<String, dynamic> result = await _service.getSchedule(
        ownerId: ownerId,
        venueId: query['venueId'] ?? '',
        dateParam: query['date'],
      );
      return jsonResponse(200, result);
    } on OwnerApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleBlockSlot(Request request) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.blockSlot(
        ownerId: ownerId,
        venueId: (body['venueId'] as String?) ?? '',
        courtId: (body['courtId'] as String?) ?? '',
        playDate: (body['playDate'] as String?) ?? '',
        startHour: (body['startHour'] as num?)?.toInt(),
        reason: (body['reason'] as String?) ?? '',
      );
      return jsonResponse(201, result);
    } on OwnerApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleUnblockSlotPost(Request request) async {
    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }
    return _handleUnblockSlotById(
      request,
      (body['blockId'] as String?) ?? '',
    );
  }

  Future<Response> _handleUnblockSlotById(
    Request request,
    String blockId,
  ) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    try {
      final Map<String, dynamic> result = await _service.unblockSlot(
        ownerId: ownerId,
        blockId: blockId,
      );
      return jsonResponse(200, result);
    } on OwnerApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleListBookings(Request request) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    final Map<String, String> query = request.url.queryParameters;

    try {
      final Map<String, dynamic> result = await _service.listBookings(
        ownerId: ownerId,
        venueId: query['venueId'] ?? '',
        status: query['status'],
        dateParam: query['date'],
      );
      return jsonResponse(200, result);
    } on OwnerApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleCheckIn(Request request) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.checkIn(
        ownerId: ownerId,
        qrPayload: body['qrPayload'] as String?,
        bookingCode: body['bookingCode'] as String?,
      );
      return jsonResponse(200, result);
    } on OwnerApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleGetStats(Request request) async {
    final String ownerId = request.context[AuthContextKeys.userId] as String;
    final Map<String, String> query = request.url.queryParameters;

    try {
      final Map<String, dynamic> result = await _service.getStats(
        ownerId: ownerId,
        venueId: query['venueId'] ?? '',
        rangeParam: query['range'],
      );
      return jsonResponse(200, result);
    } on OwnerApiException catch (error) {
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
