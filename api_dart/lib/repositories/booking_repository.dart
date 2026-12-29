import 'dart:convert';

import 'package:postgres/postgres.dart';

import '../config/database.dart';

class BookingSlotRequest {
  const BookingSlotRequest({
    required this.courtId,
    required this.startHour,
  });

  final String courtId;
  final int startHour;
}

class BookingConflictException implements Exception {
  const BookingConflictException(this.message);

  final String message;
}

class BookingNotFoundException implements Exception {
  const BookingNotFoundException(this.message);

  final String message;
}

class BookingValidationException implements Exception {
  const BookingValidationException({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}

class CreatedHoldRecord {
  const CreatedHoldRecord({
    required this.bookingId,
    required this.bookingCode,
    required this.venueName,
    required this.sportType,
    required this.playDate,
    required this.courtAndTimeLabel,
    required this.totalAmount,
    required this.depositAmount,
    required this.holdExpiresAt,
    required this.remainingSeconds,
  });

  final String bookingId;
  final String bookingCode;
  final String venueName;
  final String sportType;
  final String playDate;
  final String courtAndTimeLabel;
  final int totalAmount;
  final int depositAmount;
  final DateTime holdExpiresAt;
  final int remainingSeconds;
}

class PaymentStatusRecord {
  const PaymentStatusRecord({
    required this.bookingId,
    required this.bookingCode,
    required this.userId,
    required this.status,
    required this.totalAmount,
    required this.depositAmount,
    required this.holdExpiresAt,
    required this.qrToken,
  });

  final String bookingId;
  final String bookingCode;
  final String? userId;
  final String status;
  final int totalAmount;
  final int depositAmount;
  final DateTime? holdExpiresAt;
  final String? qrToken;
}

class WebhookConfirmResult {
  const WebhookConfirmResult({
    required this.bookingId,
    required this.bookingCode,
    required this.status,
    required this.depositAmount,
    required this.idempotent,
    required this.qrToken,
  });

  final String bookingId;
  final String bookingCode;
  final String status;
  final int depositAmount;
  final bool idempotent;
  final String? qrToken;
}

class BookingRepository {
  BookingRepository({required Database database}) : _database = database;

  final Database _database;

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  bool _isUuid(String value) => _uuidPattern.hasMatch(value.trim());

  Future<CreatedHoldRecord> createHoldTransaction({
    required String userId,
    required String venueIdOrSlug,
    required String playDate,
    required List<BookingSlotRequest> slots,
    required String bookingCode,
    required int holdDurationMinutes,
  }) async {
    try {
      return await _database.pool.runTx((TxSession session) async {
        await _releaseExpiredHoldsTx(session);

        final bool isVenueUuid = _isUuid(venueIdOrSlug);
        final String venueWhere =
            isVenueUuid ? 'id = @key::uuid' : 'slug = @key';
        final Result venueResult = await session.execute(
          Sql.named('''
            SELECT id::text, name, sport_type, base_price, open_hour, close_hour
            FROM venues
            WHERE $venueWhere
            LIMIT 1
          '''),
          parameters: <String, Object?>{'key': venueIdOrSlug.trim()},
        );

        if (venueResult.isEmpty) {
          throw const BookingNotFoundException('Không tìm thấy thông tin cụm sân.');
        }

        final ResultRow venueRow = venueResult.first;
        final String venueId = venueRow[0].toString();
        final String venueName = venueRow[1] as String;
        final String sportType = venueRow[2] as String;
        final int unitPrice = (venueRow[3] as num).toInt();
        final int openHour = (venueRow[4] as num).toInt();
        final int closeHour = (venueRow[5] as num).toInt();

        final Result courtsResult = await session.execute(
          Sql.named('''
            SELECT id::text, name
            FROM courts
            WHERE venue_id = @venueId::uuid AND is_active = TRUE
          '''),
          parameters: <String, Object?>{'venueId': venueId},
        );
        final Map<String, String> courtNamesById = <String, String>{
          for (final ResultRow row in courtsResult)
            row[0].toString(): row[1] as String,
        };

        final Set<String> uniqueKeys = <String>{};
        final Map<String, List<int>> groupedHours = <String, List<int>>{};

        for (final BookingSlotRequest slot in slots) {
          if (!courtNamesById.containsKey(slot.courtId)) {
            throw const BookingValidationException(
              code: 'INVALID_COURT',
              message: 'Sân con không hợp lệ hoặc không thuộc cụm sân đã chọn.',
            );
          }
          if (slot.startHour < openHour || slot.startHour >= closeHour) {
            throw const BookingValidationException(
              code: 'INVALID_HOUR',
              message: 'Khung giờ nằm ngoài giờ mở cửa của sân.',
            );
          }
          final String key = '${slot.courtId}_${slot.startHour}';
          if (!uniqueKeys.add(key)) {
            continue;
          }
          final String courtName = courtNamesById[slot.courtId]!;
          groupedHours.putIfAbsent(courtName, () => <int>[]).add(slot.startHour);
        }

        if (uniqueKeys.isEmpty) {
          throw const BookingValidationException(
            code: 'EMPTY_SLOTS',
            message: 'Vui lòng chọn ít nhất một khung giờ.',
          );
        }

        final int totalAmount = uniqueKeys.length * unitPrice;
        final int depositAmount = (totalAmount / 2).round();

        final Result bookingResult = await session.execute(
          Sql.named('''
            INSERT INTO bookings (
              booking_code, user_id, venue_id, source, status,
              total_amount, deposit_amount, hold_expires_at
            )
            VALUES (
              @bookingCode, @userId::uuid, @venueId::uuid, 'online', 'held',
              @totalAmount, @depositAmount, now() + make_interval(mins => @holdMinutes)
            )
            RETURNING id::text, hold_expires_at
          '''),
          parameters: <String, Object?>{
            'bookingCode': bookingCode,
            'userId': userId,
            'venueId': venueId,
            'totalAmount': totalAmount,
            'depositAmount': depositAmount,
            'holdMinutes': holdDurationMinutes,
          },
        );

        final String bookingId = bookingResult.first[0].toString();
        final DateTime holdExpiresAt = bookingResult.first[1] as DateTime;

        for (final String key in uniqueKeys) {
          final List<String> parts = key.split('_');
          final String courtId = parts.first;
          final int startHour = int.parse(parts.last);

          await session.execute(
            Sql.named('''
              INSERT INTO booking_slots (
                booking_id, court_id, play_date, start_hour, end_hour, unit_price, is_active
              )
              VALUES (
                @bookingId::uuid, @courtId::uuid, @playDate::date, @startHour, @endHour, @unitPrice, TRUE
              )
            '''),
            parameters: <String, Object?>{
              'bookingId': bookingId,
              'courtId': courtId,
              'playDate': playDate,
              'startHour': startHour,
              'endHour': startHour + 1,
              'unitPrice': unitPrice,
            },
          );
        }

        await session.execute(
          Sql.named('''
            INSERT INTO payments (booking_id, method, amount, status, transfer_content)
            VALUES (@bookingId::uuid, 'vietqr', @amount, 'pending', @transferContent)
          '''),
          parameters: <String, Object?>{
            'bookingId': bookingId,
            'amount': depositAmount,
            'transferContent': bookingCode,
          },
        );

        final int remainingSeconds =
            holdExpiresAt.difference(DateTime.now().toUtc()).inSeconds;

        return CreatedHoldRecord(
          bookingId: bookingId,
          bookingCode: bookingCode,
          venueName: venueName,
          sportType: sportType,
          playDate: playDate,
          courtAndTimeLabel: _formatCourtAndTime(groupedHours),
          totalAmount: totalAmount,
          depositAmount: depositAmount,
          holdExpiresAt: holdExpiresAt.toUtc(),
          remainingSeconds: remainingSeconds > 0 ? remainingSeconds : 0,
        );
      });
    } on ServerException catch (error) {
      if (error.code == '23505') {
        throw const BookingConflictException(
          'Khung giờ này vừa có người khác giữ hoặc đặt. Vui lòng chọn khung giờ khác.',
        );
      }
      rethrow;
    }
  }

  Future<PaymentStatusRecord?> findBookingById(String bookingId) async {
    if (!_isUuid(bookingId)) {
      return null;
    }
    return _database.pool.runTx((TxSession session) async {
      await _releaseExpiredHoldsTx(session);

      final Result result = await session.execute(
        Sql.named('''
          SELECT id::text, booking_code, user_id::text, status,
                 total_amount, deposit_amount, hold_expires_at, qr_token
          FROM bookings
          WHERE id = @bookingId::uuid
          LIMIT 1
        '''),
        parameters: <String, Object?>{'bookingId': bookingId.trim()},
      );

      if (result.isEmpty) {
        return null;
      }

      final ResultRow row = result.first;
      return PaymentStatusRecord(
        bookingId: row[0].toString(),
        bookingCode: row[1] as String,
        userId: row[2] as String?,
        status: row[3] as String,
        totalAmount: (row[4] as num).toInt(),
        depositAmount: (row[5] as num).toInt(),
        holdExpiresAt: row[6] is DateTime ? (row[6] as DateTime).toUtc() : null,
        qrToken: row[7] as String?,
      );
    });
  }

  Future<WebhookConfirmResult> confirmPaymentTransaction({
    required String bookingCode,
    required int paidAmount,
    required String providerTxId,
    required Map<String, dynamic> rawPayload,
    required String generatedQrToken,
  }) async {
    return _database.pool.runTx((TxSession session) async {
      await _releaseExpiredHoldsTx(session);

      final String cleanCode = bookingCode.trim().toUpperCase();
      final Result existingTx = await session.execute(
        Sql.named('''
          SELECT b.id::text, b.booking_code, b.status, b.deposit_amount, b.qr_token
          FROM payments p
          JOIN bookings b ON b.id = p.booking_id
          WHERE p.provider_tx_id = @providerTxId
          LIMIT 1
        '''),
        parameters: <String, Object?>{'providerTxId': providerTxId.trim()},
      );

      if (existingTx.isNotEmpty) {
        final ResultRow row = existingTx.first;
        return WebhookConfirmResult(
          bookingId: row[0].toString(),
          bookingCode: row[1] as String,
          status: row[2] as String,
          depositAmount: (row[3] as num).toInt(),
          idempotent: true,
          qrToken: row[4] as String?,
        );
      }

      final Result bookingResult = await session.execute(
        Sql.named('''
          SELECT id::text, booking_code, status, deposit_amount, qr_token
          FROM bookings
          WHERE UPPER(booking_code) = @bookingCode
          LIMIT 1
          FOR UPDATE
        '''),
        parameters: <String, Object?>{'bookingCode': cleanCode},
      );

      if (bookingResult.isEmpty) {
        throw const BookingNotFoundException('Không tìm thấy đơn đặt sân với mã này.');
      }

      final ResultRow row = bookingResult.first;
      final String bookingId = row[0].toString();
      final String currentStatus = row[2] as String;
      final int depositAmount = (row[3] as num).toInt();
      final String? currentQrToken = row[4] as String?;

      if (currentStatus == 'confirmed' ||
          currentStatus == 'checked_in' ||
          currentStatus == 'completed') {
        return WebhookConfirmResult(
          bookingId: bookingId,
          bookingCode: row[1] as String,
          status: currentStatus,
          depositAmount: depositAmount,
          idempotent: true,
          qrToken: currentQrToken,
        );
      }

      if (currentStatus != 'held') {
        throw BookingConflictException(
          'Đơn đặt sân đang ở trạng thái "$currentStatus" nên không thể xác nhận thanh toán.',
        );
      }

      if (paidAmount < depositAmount) {
        throw BookingValidationException(
          code: 'AMOUNT_MISMATCH',
          message:
              'Số tiền chuyển ($paidAmount) nhỏ hơn tiền cọc yêu cầu ($depositAmount).',
        );
      }

      await session.execute(
        Sql.named('''
          UPDATE bookings
          SET status = 'confirmed',
              qr_token = @qrToken,
              updated_at = now()
          WHERE id = @bookingId::uuid
        '''),
        parameters: <String, Object?>{
          'bookingId': bookingId,
          'qrToken': generatedQrToken,
        },
      );

      await session.execute(
        Sql.named('''
          UPDATE payments
          SET status = 'confirmed',
              provider_tx_id = @providerTxId,
              raw_payload = @rawPayload::jsonb,
              paid_at = now()
          WHERE booking_id = @bookingId::uuid AND method = 'vietqr'
        '''),
        parameters: <String, Object?>{
          'bookingId': bookingId,
          'providerTxId': providerTxId.trim(),
          'rawPayload': jsonEncode(rawPayload),
        },
      );

      return WebhookConfirmResult(
        bookingId: bookingId,
        bookingCode: row[1] as String,
        status: 'confirmed',
        depositAmount: depositAmount,
        idempotent: false,
        qrToken: generatedQrToken,
      );
    });
  }

  Future<void> _releaseExpiredHoldsTx(TxSession session) async {
    await session.execute('''
      UPDATE bookings
      SET status = 'expired', updated_at = now()
      WHERE status = 'held'
        AND hold_expires_at IS NOT NULL
        AND hold_expires_at <= now()
    ''');
    await session.execute('''
      UPDATE booking_slots bs
      SET is_active = FALSE
      FROM bookings b
      WHERE bs.booking_id = b.id
        AND b.status = 'expired'
        AND bs.is_active = TRUE
    ''');
  }

  String _formatCourtAndTime(Map<String, List<int>> groupedHours) {
    final List<String> courtNames = groupedHours.keys.toList()..sort();
    final List<String> segments = <String>[];

    for (final String courtName in courtNames) {
      final List<int> hours = List<int>.from(groupedHours[courtName]!)..sort();
      final List<String> ranges = <String>[];
      int rangeStart = hours.first;
      int rangeEnd = rangeStart + 1;

      for (int i = 1; i < hours.length; i++) {
        if (hours[i] == rangeEnd) {
          rangeEnd = hours[i] + 1;
        } else {
          ranges.add('${_formatHour(rangeStart)} - ${_formatHour(rangeEnd)}');
          rangeStart = hours[i];
          rangeEnd = rangeStart + 1;
        }
      }
      ranges.add('${_formatHour(rangeStart)} - ${_formatHour(rangeEnd)}');
      segments.add('$courtName • ${ranges.join(', ')}');
    }

    return segments.join(' | ');
  }

  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
  }
}
