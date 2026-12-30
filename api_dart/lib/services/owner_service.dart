import 'dart:math';

import '../repositories/owner_repository.dart';
import '../utils/time_validator.dart';

class OwnerApiException implements Exception {
  const OwnerApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;
}

class OwnerService {
  OwnerService({required OwnerRepository repository})
      : _repository = repository;

  final OwnerRepository _repository;
  final Random _random = Random.secure();

  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static const String _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  Future<Map<String, dynamic>> listVenues(String ownerId) async {
    final List<OwnerVenueRecord> venues =
        await _repository.listVenuesForOwner(ownerId);
    return <String, dynamic>{
      'venues': venues.map((OwnerVenueRecord v) => v.toJson()).toList(),
      'total': venues.length,
    };
  }

  Future<Map<String, dynamic>> getSchedule({
    required String ownerId,
    required String venueId,
    required String? dateParam,
  }) async {
    if (venueId.trim().isEmpty) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'MISSING_VENUE_ID',
        message: 'Thiếu tham số venueId.',
      );
    }
    final String playDate = _resolveDate(dateParam);

    try {
      return await _repository.getSchedule(
        ownerId: ownerId,
        venueIdOrSlug: venueId,
        playDate: playDate,
      );
    } on OwnerNotFoundException catch (error) {
      throw OwnerApiException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: error.message,
      );
    } on OwnerForbiddenException catch (error) {
      throw OwnerApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> blockSlot({
    required String ownerId,
    required String venueId,
    required String courtId,
    required String playDate,
    required int? startHour,
    required String reason,
  }) async {
    if (venueId.trim().isEmpty || courtId.trim().isEmpty || startHour == null) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'MISSING_FIELDS',
        message: 'Vui lòng cung cấp venueId, courtId và startHour.',
      );
    }
    final String resolvedDate = _resolveDate(playDate);
    if (VietnamTime.isPastDate(resolvedDate)) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'INVALID_PAST_DATE',
        message: 'Không thể khóa sân vào ngày đã qua.',
      );
    }
    if (VietnamTime.isPastSlot(resolvedDate, startHour)) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'INVALID_PAST_SLOT',
        message: 'Không thể khóa khung giờ đã qua.',
      );
    }
    final String blockCode = _generateBlockCode();

    try {
      return await _repository.blockSlotTransaction(
        ownerId: ownerId,
        venueIdOrSlug: venueId,
        courtId: courtId,
        playDate: resolvedDate,
        startHour: startHour,
        reason: reason,
        blockCode: blockCode,
      );
    } on OwnerNotFoundException catch (error) {
      throw OwnerApiException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: error.message,
      );
    } on OwnerForbiddenException catch (error) {
      throw OwnerApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    } on OwnerValidationException catch (error) {
      throw OwnerApiException(
        statusCode: 400,
        code: error.code,
        message: error.message,
      );
    } on OwnerConflictException catch (error) {
      throw OwnerApiException(
        statusCode: 409,
        code: 'SLOT_CONFLICT',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> unblockSlot({
    required String ownerId,
    required String blockId,
  }) async {
    if (blockId.trim().isEmpty) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'MISSING_BLOCK_ID',
        message: 'Thiếu mã blockId cần mở khóa.',
      );
    }

    try {
      return await _repository.unblockSlotTransaction(
        ownerId: ownerId,
        blockId: blockId,
      );
    } on OwnerNotFoundException catch (error) {
      throw OwnerApiException(
        statusCode: 404,
        code: 'BLOCK_NOT_FOUND',
        message: error.message,
      );
    } on OwnerForbiddenException catch (error) {
      throw OwnerApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    } on OwnerConflictException catch (error) {
      throw OwnerApiException(
        statusCode: 409,
        code: 'UNBLOCK_CONFLICT',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> listBookings({
    required String ownerId,
    required String venueId,
    String? status,
    String? dateParam,
  }) async {
    if (venueId.trim().isEmpty) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'MISSING_VENUE_ID',
        message: 'Thiếu tham số venueId.',
      );
    }
    String? cleanDate;
    if (dateParam != null && dateParam.trim().isNotEmpty) {
      cleanDate = _resolveDate(dateParam);
    }

    try {
      final List<Map<String, dynamic>> bookings = await _repository.listBookings(
        ownerId: ownerId,
        venueIdOrSlug: venueId,
        statusFilter: status,
        dateFilter: cleanDate,
      );
      return <String, dynamic>{
        'bookings': bookings,
        'total': bookings.length,
      };
    } on OwnerNotFoundException catch (error) {
      throw OwnerApiException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: error.message,
      );
    } on OwnerForbiddenException catch (error) {
      throw OwnerApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> checkIn({
    required String ownerId,
    String? qrPayload,
    String? bookingCode,
  }) async {
    final bool hasQr = qrPayload != null && qrPayload.trim().isNotEmpty;
    final bool hasCode = bookingCode != null && bookingCode.trim().isNotEmpty;
    if (!hasQr && !hasCode) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'MISSING_QR_PAYLOAD',
        message: 'Vui lòng cung cấp mã QR hoặc mã đơn đặt sân.',
      );
    }

    try {
      return await _repository.checkInTransaction(
        ownerId: ownerId,
        qrPayload: qrPayload,
        bookingCode: bookingCode,
      );
    } on OwnerNotFoundException catch (error) {
      throw OwnerApiException(
        statusCode: 404,
        code: 'BOOKING_NOT_FOUND',
        message: error.message,
      );
    } on OwnerForbiddenException catch (error) {
      throw OwnerApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    } on OwnerConflictException catch (error) {
      throw OwnerApiException(
        statusCode: 409,
        code: 'CHECKIN_CONFLICT',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> getStats({
    required String ownerId,
    required String venueId,
    String? rangeParam,
  }) async {
    if (venueId.trim().isEmpty) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'MISSING_VENUE_ID',
        message: 'Thiếu tham số venueId.',
      );
    }
    final String range =
        (rangeParam ?? 'week').trim().toLowerCase() == 'month'
            ? 'month'
            : 'week';

    try {
      return await _repository.getStats(
        ownerId: ownerId,
        venueIdOrSlug: venueId,
        range: range,
      );
    } on OwnerNotFoundException catch (error) {
      throw OwnerApiException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: error.message,
      );
    } on OwnerForbiddenException catch (error) {
      throw OwnerApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> updateVenue({
    required String ownerId,
    required String venueId,
    required Map<String, dynamic> body,
  }) async {
    final int? basePrice = (body['basePrice'] as num?)?.toInt() ??
        (body['pricePerHour'] as num?)?.toInt();
    if (basePrice != null && basePrice <= 0) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'INVALID_PRICE',
        message: 'Giá sân cơ bản phải lớn hơn 0.',
      );
    }

    final int? peakStartHour = (body['peakStartHour'] as num?)?.toInt();
    final int? peakPricePerHour = (body['peakPricePerHour'] as num?)?.toInt();
    if (peakPricePerHour != null && peakPricePerHour <= 0) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'INVALID_PEAK_PRICE',
        message: 'Giá giờ cao điểm phải lớn hơn 0.',
      );
    }

    try {
      final Map<String, dynamic> updated = await _repository.updateVenue(
        ownerId: ownerId,
        venueIdOrSlug: venueId,
        name: body['name'] as String?,
        basePrice: basePrice,
        peakStartHour: peakStartHour,
        peakPricePerHour: peakPricePerHour,
        bankCode: body['bankCode'] as String?,
        bankAccountNo: body['bankAccountNo'] as String?,
        bankAccountName: body['bankAccountName'] as String?,
      );
      return <String, dynamic>{'venue': updated};
    } on OwnerNotFoundException catch (error) {
      throw OwnerApiException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: error.message,
      );
    } on OwnerForbiddenException catch (error) {
      throw OwnerApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> listPayouts(String ownerId) async {
    final List<Map<String, dynamic>> payouts =
        await _repository.listPayoutsForOwner(ownerId);
    return <String, dynamic>{
      'payouts': payouts,
      'total': payouts.length,
    };
  }

  String _resolveDate(String? rawDate) {
    final String candidate = (rawDate ?? '').trim();
    if (candidate.isEmpty) {
      final DateTime now = DateTime.now();
      return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }
    if (!_datePattern.hasMatch(candidate) ||
        DateTime.tryParse(candidate) == null) {
      throw const OwnerApiException(
        statusCode: 400,
        code: 'INVALID_DATE',
        message: 'Ngày không hợp lệ (định dạng YYYY-MM-DD).',
      );
    }
    return candidate;
  }

  String _generateBlockCode() {
    final StringBuffer buffer = StringBuffer('BLK');
    for (int i = 0; i < 6; i++) {
      buffer.write(_codeChars[_random.nextInt(_codeChars.length)]);
    }
    return buffer.toString();
  }
}
