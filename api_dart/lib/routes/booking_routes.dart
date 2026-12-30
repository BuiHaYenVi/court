import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../middleware/auth_middleware.dart';
import '../middleware/http_middleware.dart';
import '../repositories/auth_repository.dart';
import '../repositories/booking_repository.dart';
import '../services/booking_service.dart';

class BookingRoutes {
  BookingRoutes({
    required BookingService service,
    required String jwtSecret,
    AuthRepository? authRepository,
  })  : _service = service,
        _jwtSecret = jwtSecret,
        _authRepository = authRepository;

  final BookingService _service;
  final String _jwtSecret;
  final AuthRepository? _authRepository;

  Router get router {
    final Router router = Router();
    register(router);
    return router;
  }

  void register(Router router) {

    final Handler holdHandler = const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addMiddleware(requireRoleMiddleware('player'))
        .addHandler(_handleCreateHold);
    router.post('/bookings/hold', holdHandler);

    final Handler paymentStatusHandler = const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addMiddleware(requireRoleMiddleware('player'))
        .addHandler((Request request) {
      final String bookingId = request.params['id'] ?? '';
      return _handleGetPaymentStatus(request, bookingId);
    });
    router.get('/bookings/<id>/payment-status', paymentStatusHandler);

    final Handler myBookingsHandler = const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addMiddleware(requireRoleMiddleware('player'))
        .addHandler(_handleListMyBookings);
    router.get('/bookings/me', myBookingsHandler);

    final Handler cancelHandler = const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addMiddleware(requireRoleMiddleware('player'))
        .addHandler((Request request) {
      final String bookingId = request.params['id'] ?? '';
      return _handleCancelBooking(request, bookingId);
    });
    router.post('/bookings/<id>/cancel', cancelHandler);

    final Handler rescheduleHandler = const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addMiddleware(requireRoleMiddleware('player'))
        .addHandler((Request request) {
      final String bookingId = request.params['id'] ?? '';
      return _handleRescheduleBooking(request, bookingId);
    });
    router.post('/bookings/<id>/reschedule', rescheduleHandler);

    router.post('/payments/vietqr-webhook', _handleVietQrWebhook);
  }

  Future<Response> _handleCreateHold(Request request) async {
    final String? userId = request.context[AuthContextKeys.userId] as String?;
    if (userId == null || userId.isEmpty) {
      return errorResponse(
        401,
        code: 'UNAUTHORIZED',
        message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
      );
    }

    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }

    final String venueId = (body['venueId'] as String?) ?? '';
    final String playDate = (body['playDate'] as String?) ?? '';
    final Object? rawSlots = body['slots'];

    final List<BookingSlotRequest> slots = <BookingSlotRequest>[];
    if (rawSlots is List<Object?>) {
      for (final Object? item in rawSlots) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        final String courtId = (item['courtId'] as String?) ?? '';
        final int? startHour = (item['startHour'] as num?)?.toInt();
        if (courtId.isNotEmpty && startHour != null) {
          slots.add(
            BookingSlotRequest(
              courtId: courtId,
              startHour: startHour,
            ),
          );
        }
      }
    }

    try {
      final Map<String, dynamic> result = await _service.createHold(
        userId: userId,
        venueId: venueId,
        playDate: playDate,
        slots: slots,
      );
      return jsonResponse(201, result);
    } on BookingApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleGetPaymentStatus(
    Request request,
    String bookingId,
  ) async {
    final String? userId = request.context[AuthContextKeys.userId] as String?;
    if (userId == null || userId.isEmpty) {
      return errorResponse(
        401,
        code: 'UNAUTHORIZED',
        message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.getPaymentStatus(
        bookingId: bookingId,
        userId: userId,
      );
      return jsonResponse(200, result);
    } on BookingApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleListMyBookings(Request request) async {
    final String? userId = request.context[AuthContextKeys.userId] as String?;
    if (userId == null || userId.isEmpty) {
      return errorResponse(
        401,
        code: 'UNAUTHORIZED',
        message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
      );
    }

    final Map<String, dynamic> result = await _service.listMyBookings(userId);
    return jsonResponse(200, result);
  }

  Future<Response> _handleCancelBooking(
    Request request,
    String bookingId,
  ) async {
    final String? userId = request.context[AuthContextKeys.userId] as String?;
    if (userId == null || userId.isEmpty) {
      return errorResponse(
        401,
        code: 'UNAUTHORIZED',
        message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.cancelBooking(
        bookingId: bookingId,
        userId: userId,
      );
      return jsonResponse(200, result);
    } on BookingApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleRescheduleBooking(
    Request request,
    String bookingId,
  ) async {
    final String? userId = request.context[AuthContextKeys.userId] as String?;
    if (userId == null || userId.isEmpty) {
      return errorResponse(
        401,
        code: 'UNAUTHORIZED',
        message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
      );
    }

    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu gửi lên không hợp lệ.',
      );
    }

    final String playDate = (body['playDate'] as String?) ?? '';
    final Object? rawSlots = body['slots'];
    final List<BookingSlotRequest> slots = <BookingSlotRequest>[];
    if (rawSlots is List<Object?>) {
      for (final Object? item in rawSlots) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        final String courtId = (item['courtId'] as String?) ?? '';
        final int? startHour = (item['startHour'] as num?)?.toInt();
        if (courtId.isNotEmpty && startHour != null) {
          slots.add(
            BookingSlotRequest(
              courtId: courtId,
              startHour: startHour,
            ),
          );
        }
      }
    }

    try {
      final Map<String, dynamic> result = await _service.rescheduleBooking(
        bookingId: bookingId,
        userId: userId,
        playDate: playDate,
        slots: slots,
      );
      return jsonResponse(200, result);
    } on BookingApiException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleVietQrWebhook(Request request) async {
    final Map<String, dynamic>? body = await _readJsonBody(request);
    if (body == null) {
      return errorResponse(
        400,
        code: 'INVALID_JSON',
        message: 'Dữ liệu webhook không hợp lệ.',
      );
    }

    final String? secret = request.headers['x-webhook-secret'];
    try {
      final Map<String, dynamic> result = await _service.handleVietQrWebhook(
        webhookSecretHeader: secret,
        payload: body,
      );
      return jsonResponse(200, result);
    } on BookingApiException catch (error) {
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
