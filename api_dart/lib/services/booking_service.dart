import 'dart:math';

import '../config/app_config.dart';
import '../repositories/booking_repository.dart';
import '../utils/time_validator.dart';

class BookingApiException implements Exception {
  const BookingApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;
}

class BookingService {
  BookingService({
    required BookingRepository repository,
    required AppConfig config,
  })  : _repository = repository,
        _config = config;

  final BookingRepository _repository;
  final AppConfig _config;
  final Random _random = Random.secure();

  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static const String _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  Future<Map<String, dynamic>> createHold({
    required String userId,
    required String venueId,
    required String playDate,
    required List<BookingSlotRequest> slots,
  }) async {
    final String cleanVenueId = venueId.trim();
    final String cleanDate = playDate.trim();

    if (cleanVenueId.isEmpty) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'MISSING_VENUE_ID',
        message: 'Thiếu thông tin cụm sân.',
      );
    }
    if (!_datePattern.hasMatch(cleanDate) ||
        DateTime.tryParse(cleanDate) == null) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'INVALID_DATE',
        message: 'Ngày đặt sân không hợp lệ (định dạng YYYY-MM-DD).',
      );
    }
    if (VietnamTime.isPastDate(cleanDate)) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'INVALID_PAST_DATE',
        message: 'Không thể đặt sân vào ngày đã qua.',
      );
    }
    if (slots.isEmpty) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'EMPTY_SLOTS',
        message: 'Vui lòng chọn ít nhất một khung giờ.',
      );
    }
    for (final BookingSlotRequest slot in slots) {
      if (VietnamTime.isPastSlot(cleanDate, slot.startHour)) {
        throw const BookingApiException(
          statusCode: 400,
          code: 'INVALID_PAST_SLOT',
          message: 'Không thể đặt khung giờ đã qua.',
        );
      }
    }

    final String bookingCode = _generateBookingCode();
    try {
      final CreatedHoldRecord created = await _repository.createHoldTransaction(
        userId: userId,
        venueIdOrSlug: cleanVenueId,
        playDate: cleanDate,
        slots: slots,
        bookingCode: bookingCode,
        holdDurationMinutes: _config.holdDurationMinutes,
      );

      final String vietQrUrl = _buildVietQrUrl(
        amount: created.depositAmount,
        bookingCode: created.bookingCode,
      );

      return <String, dynamic>{
        'bookingId': created.bookingId,
        'bookingCode': created.bookingCode,
        'courtName': created.venueName,
        'sportType': created.sportType,
        'playDate': created.playDate,
        'playDateLabel': _formatPlayDate(DateTime.parse(created.playDate)),
        'courtAndTimeLabel': created.courtAndTimeLabel,
        'totalPrice': created.totalAmount,
        'depositAmount': created.depositAmount,
        'bankBin': _config.bankBin,
        'bankName': _config.bankName,
        'accountHolder': _config.bankAccountName,
        'accountNumber': _config.bankAccountNo,
        'transferContent': created.bookingCode,
        'vietQrUrl': vietQrUrl,
        'expiresAt': created.holdExpiresAt.toIso8601String(),
        'remainingSeconds': created.remainingSeconds,
        'paymentStatus': 'pending',
        'bookingStatus': 'holding',
      };
    } on BookingConflictException catch (error) {
      throw BookingApiException(
        statusCode: 409,
        code: 'SLOT_CONFLICT',
        message: error.message,
      );
    } on BookingNotFoundException catch (error) {
      throw BookingApiException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: error.message,
      );
    } on BookingValidationException catch (error) {
      throw BookingApiException(
        statusCode: 400,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> getPaymentStatus({
    required String bookingId,
    required String userId,
  }) async {
    final PaymentStatusRecord? record =
        await _repository.findBookingById(bookingId);
    if (record == null) {
      throw const BookingApiException(
        statusCode: 404,
        code: 'BOOKING_NOT_FOUND',
        message: 'Không tìm thấy đơn đặt sân.',
      );
    }
    if (record.userId != userId) {
      throw const BookingApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: 'Bạn không có quyền xem đơn đặt sân này.',
      );
    }

    final int remainingSeconds = record.holdExpiresAt == null
        ? 0
        : record.holdExpiresAt!.difference(DateTime.now().toUtc()).inSeconds;

    final String apiStatus =
        record.status == 'held' ? 'holding' : record.status;

    return <String, dynamic>{
      'bookingId': record.bookingId,
      'bookingCode': record.bookingCode,
      'status': apiStatus,
      'totalPrice': record.totalAmount,
      'depositAmount': record.depositAmount,
      'expiresAt': record.holdExpiresAt?.toIso8601String(),
      'remainingSeconds': remainingSeconds > 0 ? remainingSeconds : 0,
      if (record.qrToken != null) 'qrToken': record.qrToken,
    };
  }

  Future<Map<String, dynamic>> handleVietQrWebhook({
    required String? webhookSecretHeader,
    required Map<String, dynamic> payload,
  }) async {
    if (!_verifyWebhookSecret(webhookSecretHeader)) {
      throw const BookingApiException(
        statusCode: 401,
        code: 'INVALID_WEBHOOK_SECRET',
        message: 'Webhook secret không hợp lệ.',
      );
    }

    final String rawBookingCode = ((payload['bookingCode'] as String?) ??
            (payload['transferContent'] as String?) ??
            (payload['addInfo'] as String?) ??
            '')
        .trim();
    final String cleanCode = rawBookingCode.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');

    final num? rawAmount = payload['amount'] as num?;
    final int paidAmount = rawAmount?.toInt() ?? 0;

    final String providerTxId = ((payload['providerTxId'] as String?) ??
            (payload['transactionId'] as String?) ??
            'TX-$cleanCode')
        .trim();

    if (cleanCode.isEmpty) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'MISSING_BOOKING_CODE',
        message: 'Thiếu mã đơn (bookingCode / transferContent).',
      );
    }
    if (paidAmount <= 0) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'INVALID_AMOUNT',
        message: 'Số tiền thanh toán không hợp lệ.',
      );
    }

    try {
      final String qrToken = _generateQrToken(cleanCode);
      final WebhookConfirmResult result =
          await _repository.confirmPaymentTransaction(
        bookingCode: cleanCode,
        paidAmount: paidAmount,
        providerTxId: providerTxId,
        rawPayload: payload,
        generatedQrToken: qrToken,
      );

      return <String, dynamic>{
        'bookingId': result.bookingId,
        'bookingCode': result.bookingCode,
        'status': result.status,
        'depositAmount': result.depositAmount,
        'idempotent': result.idempotent,
        if (result.qrToken != null) 'qrToken': result.qrToken,
      };
    } on BookingNotFoundException catch (error) {
      throw BookingApiException(
        statusCode: 404,
        code: 'BOOKING_NOT_FOUND',
        message: error.message,
      );
    } on BookingConflictException catch (error) {
      throw BookingApiException(
        statusCode: 409,
        code: 'BOOKING_STATE_CONFLICT',
        message: error.message,
      );
    } on BookingValidationException catch (error) {
      throw BookingApiException(
        statusCode: 400,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> listMyBookings(String userId) async {
    final List<MyBookingRecord> records =
        await _repository.listBookingsForUser(userId);
    return <String, dynamic>{
      'bookings': records.map(_toMyBookingJson).toList(growable: false),
      'total': records.length,
    };
  }

  Future<Map<String, dynamic>> cancelBooking({
    required String bookingId,
    required String userId,
  }) async {
    try {
      final CancelBookingRecord result =
          await _repository.cancelBookingTransaction(
        bookingId: bookingId,
        userId: userId,
        nowUtc: DateTime.now().toUtc(),
      );
      return <String, dynamic>{
        'booking': _toMyBookingJson(result.booking),
        'refund': <String, dynamic>{
          'policyCode': result.refund.policyCode,
          'policyName': result.refund.policyName,
          'hoursBefore':
              double.parse(result.refund.hoursBefore.toStringAsFixed(2)),
          'refundPercent': result.refund.refundPercent,
          'refundAmount': result.refund.refundAmount,
        },
      };
    } on BookingNotFoundException catch (error) {
      throw BookingApiException(
        statusCode: 404,
        code: 'BOOKING_NOT_FOUND',
        message: error.message,
      );
    } on BookingForbiddenException catch (error) {
      throw BookingApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    } on BookingConflictException catch (error) {
      throw BookingApiException(
        statusCode: 409,
        code: 'BOOKING_STATE_CONFLICT',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> rescheduleBooking({
    required String bookingId,
    required String userId,
    required String playDate,
    required List<BookingSlotRequest> slots,
  }) async {
    final String cleanDate = playDate.trim();
    if (!_datePattern.hasMatch(cleanDate) ||
        DateTime.tryParse(cleanDate) == null) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'INVALID_DATE',
        message: 'Ngày đổi lịch không hợp lệ (định dạng YYYY-MM-DD).',
      );
    }
    if (VietnamTime.isPastDate(cleanDate)) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'INVALID_PAST_DATE',
        message: 'Không thể đổi lịch sang ngày đã qua.',
      );
    }
    if (slots.isEmpty) {
      throw const BookingApiException(
        statusCode: 400,
        code: 'EMPTY_SLOTS',
        message: 'Vui lòng chọn ít nhất một khung giờ mới.',
      );
    }
    for (final BookingSlotRequest slot in slots) {
      if (VietnamTime.isPastSlot(cleanDate, slot.startHour)) {
        throw const BookingApiException(
          statusCode: 400,
          code: 'INVALID_PAST_SLOT',
          message: 'Không thể đổi lịch sang khung giờ đã qua.',
        );
      }
    }

    try {
      final MyBookingRecord updated =
          await _repository.rescheduleBookingTransaction(
        bookingId: bookingId,
        userId: userId,
        newPlayDate: cleanDate,
        newSlots: slots,
        nowUtc: DateTime.now().toUtc(),
      );
      return <String, dynamic>{
        'booking': _toMyBookingJson(updated),
      };
    } on BookingNotFoundException catch (error) {
      throw BookingApiException(
        statusCode: 404,
        code: 'BOOKING_NOT_FOUND',
        message: error.message,
      );
    } on BookingForbiddenException catch (error) {
      throw BookingApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: error.message,
      );
    } on BookingConflictException catch (error) {
      throw BookingApiException(
        statusCode: 409,
        code: 'RESCHEDULE_CONFLICT',
        message: error.message,
      );
    } on BookingValidationException catch (error) {
      throw BookingApiException(
        statusCode: 400,
        code: error.code,
        message: error.message,
      );
    }
  }

  Map<String, dynamic> _toMyBookingJson(MyBookingRecord record) {
    final String tabStatus = switch (record.status) {
      'completed' => 'completed',
      'cancelled' || 'expired' => 'cancelled',
      _ => 'upcoming',
    };
    final String itemStatus = switch (record.status) {
      'held' => 'pending_deposit',
      'completed' => 'completed',
      'cancelled' || 'expired' => 'cancelled',
      _ => 'confirmed',
    };

    String timeLabel = record.courtAndTimeLabel;
    if (record.playDate.isNotEmpty) {
      final DateTime? parsedDate = DateTime.tryParse(record.playDate);
      if (parsedDate != null) {
        final String formattedDate = _formatPlayDate(parsedDate);
        timeLabel = timeLabel.isEmpty
            ? formattedDate
            : '$formattedDate • $timeLabel';
      }
    }

    return <String, dynamic>{
      'id': record.id,
      'bookingCode': '#${record.bookingCode}',
      'venueId': record.venueId,
      'courtName': record.venueName,
      'timeLabel': timeLabel,
      'playDate': record.playDate,
      'slotCount': record.slotCount,
      'address': record.address,
      'qrPayload': record.qrToken ?? '',
      'tabStatus': tabStatus,
      'itemStatus': itemStatus,
      'depositAmount': record.depositAmount,
      'totalAmount': record.totalAmount,
    };
  }

  String _buildVietQrUrl({
    required int amount,
    required String bookingCode,
  }) {
    final String encodedName = Uri.encodeQueryComponent(_config.bankAccountName);
    final String encodedInfo = Uri.encodeQueryComponent(bookingCode);
    return 'https://img.vietqr.io/image/'
        '${_config.bankBin}-${_config.bankAccountNo}-compact2.png'
        '?amount=$amount&addInfo=$encodedInfo&accountName=$encodedName';
  }

  String _generateBookingCode() {
    final StringBuffer buffer = StringBuffer('SB');
    for (int i = 0; i < 6; i++) {
      buffer.write(_codeChars[_random.nextInt(_codeChars.length)]);
    }
    return buffer.toString();
  }

  String _generateQrToken(String bookingCode) {
    final StringBuffer suffix = StringBuffer();
    for (int i = 0; i < 6; i++) {
      suffix.write(_codeChars[_random.nextInt(_codeChars.length)]);
    }
    return 'SBCHECKIN-$bookingCode-$suffix';
  }

  bool _verifyWebhookSecret(String? received) {
    if (received == null || received.isEmpty) {
      return false;
    }
    final String expected = _config.vietqrWebhookSecret;
    if (received.length != expected.length) {
      return false;
    }
    int diff = 0;
    for (int i = 0; i < expected.length; i++) {
      diff |= received.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    return diff == 0;
  }

  String _formatPlayDate(DateTime date) {
    final String weekday = switch (date.weekday) {
      DateTime.monday => 'Thứ 2',
      DateTime.tuesday => 'Thứ 3',
      DateTime.wednesday => 'Thứ 4',
      DateTime.thursday => 'Thứ 5',
      DateTime.friday => 'Thứ 6',
      DateTime.saturday => 'Thứ 7',
      _ => 'Chủ nhật',
    };
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$weekday, $day/$month/${date.year}';
  }
}
