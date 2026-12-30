import 'package:postgres/postgres.dart';

import '../config/database.dart';

class OwnerForbiddenException implements Exception {
  const OwnerForbiddenException(this.message);

  final String message;
}

class OwnerNotFoundException implements Exception {
  const OwnerNotFoundException(this.message);

  final String message;
}

class OwnerConflictException implements Exception {
  const OwnerConflictException(this.message);

  final String message;
}

class OwnerValidationException implements Exception {
  const OwnerValidationException({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}

class OwnerVenueRecord {
  const OwnerVenueRecord({
    required this.id,
    required this.slug,
    required this.ownerId,
    required this.name,
    required this.sportType,
    required this.district,
    required this.address,
    required this.basePrice,
    required this.openHour,
    required this.closeHour,
    required this.courts,
  });

  final String id;
  final String slug;
  final String ownerId;
  final String name;
  final String sportType;
  final String district;
  final String address;
  final int basePrice;
  final int openHour;
  final int closeHour;
  final List<Map<String, dynamic>> courts;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'slug': slug,
      'name': name,
      'sportType': sportType,
      'district': district,
      'address': address,
      'pricePerHour': basePrice,
      'openHour': openHour,
      'closeHour': closeHour,
      'courts': courts,
    };
  }
}

class OwnerRepository {
  OwnerRepository({required Database database}) : _database = database;

  final Database _database;

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  bool _isUuid(String value) => _uuidPattern.hasMatch(value.trim());

  Future<List<OwnerVenueRecord>> listVenuesForOwner(String ownerId) async {
    final Result venueRows = await _database.pool.execute(
      Sql.named('''
        SELECT id::text, slug, owner_id::text, name, sport_type,
               district, address, base_price, open_hour, close_hour
        FROM venues
        WHERE owner_id = @ownerId::uuid
        ORDER BY name ASC
      '''),
      parameters: <String, Object?>{'ownerId': ownerId.trim()},
    );

    final List<OwnerVenueRecord> venues = <OwnerVenueRecord>[];
    for (final ResultRow row in venueRows) {
      final String venueId = row[0].toString();
      final Result courtRows = await _database.pool.execute(
        Sql.named('''
          SELECT id::text, name, surface_note
          FROM courts
          WHERE venue_id = @venueId::uuid AND is_active = TRUE
          ORDER BY name ASC
        '''),
        parameters: <String, Object?>{'venueId': venueId},
      );
      final List<Map<String, dynamic>> courts = courtRows
          .map(
            (ResultRow cRow) => <String, dynamic>{
              'id': cRow[0].toString(),
              'name': cRow[1] as String,
              'surfaceNote': (cRow[2] as String?) ?? '',
            },
          )
          .toList(growable: false);

      venues.add(
        OwnerVenueRecord(
          id: venueId,
          slug: row[1] as String,
          ownerId: row[2].toString(),
          name: row[3] as String,
          sportType: row[4] as String,
          district: row[5] as String,
          address: row[6] as String,
          basePrice: (row[7] as num).toInt(),
          openHour: (row[8] as num).toInt(),
          closeHour: (row[9] as num).toInt(),
          courts: courts,
        ),
      );
    }

    return venues;
  }

  Future<OwnerVenueRecord> _requireOwnedVenueTx(
    TxSession session, {
    required String venueIdOrSlug,
    required String ownerId,
  }) async {
    final String cleanKey = venueIdOrSlug.trim();
    final bool isUuid = _isUuid(cleanKey);
    final String where = isUuid ? 'id = @key::uuid' : 'slug = @key';

    final Result venueRows = await session.execute(
      Sql.named('''
        SELECT id::text, slug, owner_id::text, name, sport_type,
               district, address, base_price, open_hour, close_hour
        FROM venues
        WHERE $where
        LIMIT 1
      '''),
      parameters: <String, Object?>{'key': cleanKey},
    );

    if (venueRows.isEmpty) {
      throw const OwnerNotFoundException('Không tìm thấy cụm sân.');
    }

    final ResultRow row = venueRows.first;
    final String venueOwnerId = row[2].toString();
    if (venueOwnerId != ownerId) {
      throw const OwnerForbiddenException(
        'Bạn không có quyền quản lý cụm sân này.',
      );
    }

    final String venueId = row[0].toString();
    final Result courtRows = await session.execute(
      Sql.named('''
        SELECT id::text, name, surface_note
        FROM courts
        WHERE venue_id = @venueId::uuid AND is_active = TRUE
        ORDER BY name ASC
      '''),
      parameters: <String, Object?>{'venueId': venueId},
    );

    return OwnerVenueRecord(
      id: venueId,
      slug: row[1] as String,
      ownerId: venueOwnerId,
      name: row[3] as String,
      sportType: row[4] as String,
      district: row[5] as String,
      address: row[6] as String,
      basePrice: (row[7] as num).toInt(),
      openHour: (row[8] as num).toInt(),
      closeHour: (row[9] as num).toInt(),
      courts: courtRows
          .map(
            (ResultRow cRow) => <String, dynamic>{
              'id': cRow[0].toString(),
              'name': cRow[1] as String,
              'surfaceNote': (cRow[2] as String?) ?? '',
            },
          )
          .toList(growable: false),
    );
  }

  Future<Map<String, dynamic>> getSchedule({
    required String ownerId,
    required String venueIdOrSlug,
    required String playDate,
  }) async {
    return _database.pool.runTx((TxSession session) async {
      await _releaseExpiredHoldsTx(session);

      final OwnerVenueRecord venue = await _requireOwnedVenueTx(
        session,
        venueIdOrSlug: venueIdOrSlug,
        ownerId: ownerId,
      );

      final Result activeRows = await session.execute(
        Sql.named('''
          SELECT
            bs.court_id::text,
            bs.start_hour,
            b.id::text,
            b.booking_code,
            b.source,
            b.status,
            b.hold_expires_at,
            COALESCE(u.full_name, b.customer_name, '') AS customer_name,
            COALESCE(u.phone, b.customer_phone, '') AS customer_phone,
            COALESCE(b.customer_note, '') AS customer_note
          FROM booking_slots bs
          JOIN bookings b ON b.id = bs.booking_id
          JOIN courts c ON c.id = bs.court_id
          LEFT JOIN users u ON u.id = b.user_id
          WHERE c.venue_id = @venueId::uuid
            AND bs.play_date = @playDate::date
            AND bs.is_active = TRUE
            AND b.status IN ('held', 'confirmed', 'checked_in', 'completed')
        '''),
        parameters: <String, Object?>{
          'venueId': venue.id,
          'playDate': playDate,
        },
      );

      final Map<String, ResultRow> slotMap = <String, ResultRow>{
        for (final ResultRow row in activeRows)
          '${row[0]}_${row[1]}': row,
      };

      final List<Map<String, dynamic>> slots = <Map<String, dynamic>>[];
      int totalSessionsToday = 0;

      for (final Map<String, dynamic> court in venue.courts) {
        final String courtId = court['id'] as String;
        final String courtName = court['name'] as String;

        for (int hour = venue.openHour; hour < venue.closeHour; hour++) {
          final ResultRow? active = slotMap['${courtId}_$hour'];
          final String timeLabel = _formatHour(hour);

          if (active == null) {
            slots.add(<String, dynamic>{
              'id': '${playDate}_${courtId}_$hour',
              'courtId': courtId,
              'courtName': courtName,
              'timeLabel': timeLabel,
              'startHour': hour,
              'status': 'available',
            });
            continue;
          }

          totalSessionsToday++;
          final String bookingId = active[2].toString();
          final String bookingCode = active[3] as String;
          final String source = active[4] as String;
          final String rawStatus = active[5] as String;
          final DateTime? expiresAt = active[6] is DateTime
              ? (active[6] as DateTime).toUtc()
              : null;
          final String customerName = active[7] as String;
          final String customerPhone = active[8] as String;
          final String note = active[9] as String;

          final bool isBlocked = source == 'walk_in' || source == 'fixed';
          final String slotStatus = isBlocked
              ? 'blocked'
              : switch (rawStatus) {
                  'held' => 'holding',
                  'checked_in' => 'checked_in',
                  _ => 'confirmed',
                };

          if (isBlocked) {
            slots.add(<String, dynamic>{
              'id': '${playDate}_${courtId}_$hour',
              'courtId': courtId,
              'courtName': courtName,
              'timeLabel': timeLabel,
              'startHour': hour,
              'status': 'blocked',
              'blockId': bookingId,
              'reason': note.isEmpty ? 'Khách walk-in / Bảo trì' : note,
            });
          } else {
            final int remainingSeconds = expiresAt == null
                ? 0
                : expiresAt.difference(DateTime.now().toUtc()).inSeconds;
            slots.add(<String, dynamic>{
              'id': '${playDate}_${courtId}_$hour',
              'courtId': courtId,
              'courtName': courtName,
              'timeLabel': timeLabel,
              'startHour': hour,
              'status': slotStatus,
              'bookingId': bookingId,
              'bookingCode': '#$bookingCode',
              'bookingStatus': rawStatus == 'held' ? 'holding' : rawStatus,
              'customerName': customerName,
              'customerPhone': customerPhone,
              if (slotStatus == 'holding' && remainingSeconds > 0)
                'remainingSeconds': remainingSeconds,
            });
          }
        }
      }

      return <String, dynamic>{
        'venueId': venue.id,
        'venueName': venue.name,
        'date': playDate,
        'timeRangeLabel':
            '${_formatHour(venue.openHour)} - ${_formatHour(venue.closeHour)}',
        'totalSessionsToday': totalSessionsToday,
        'courts': venue.courts,
        'slots': slots,
      };
    });
  }

  Future<Map<String, dynamic>> blockSlotTransaction({
    required String ownerId,
    required String venueIdOrSlug,
    required String courtId,
    required String playDate,
    required int startHour,
    required String reason,
    required String blockCode,
  }) async {
    if (!_isUuid(courtId)) {
      throw const OwnerValidationException(
        code: 'INVALID_COURT_ID',
        message: 'Mã sân con không hợp lệ.',
      );
    }

    try {
      return await _database.pool.runTx((TxSession session) async {
        await _releaseExpiredHoldsTx(session);

        final OwnerVenueRecord venue = await _requireOwnedVenueTx(
          session,
          venueIdOrSlug: venueIdOrSlug,
          ownerId: ownerId,
        );

        final bool courtBelongs = venue.courts.any(
          (Map<String, dynamic> c) => c['id'] == courtId.trim(),
        );
        if (!courtBelongs) {
          throw const OwnerValidationException(
            code: 'INVALID_COURT',
            message: 'Sân con không thuộc cụm sân này.',
          );
        }

        if (startHour < venue.openHour || startHour >= venue.closeHour) {
          throw const OwnerValidationException(
            code: 'INVALID_HOUR',
            message: 'Khung giờ nằm ngoài giờ mở cửa của sân.',
          );
        }

        final String cleanReason = reason.trim().isEmpty
            ? 'Khách walk-in / Bảo trì'
            : reason.trim();

        final Result bookingResult = await session.execute(
          Sql.named('''
            INSERT INTO bookings (
              booking_code, user_id, venue_id, source, status,
              total_amount, deposit_amount, customer_name, customer_note
            )
            VALUES (
              @bookingCode, NULL, @venueId::uuid, 'walk_in', 'confirmed',
              0, 0, @customerName, @customerNote
            )
            RETURNING id::text
          '''),
          parameters: <String, Object?>{
            'bookingCode': blockCode,
            'venueId': venue.id,
            'customerName': cleanReason,
            'customerNote': cleanReason,
          },
        );

        final String blockId = bookingResult.first[0].toString();

        await session.execute(
          Sql.named('''
            INSERT INTO booking_slots (
              booking_id, court_id, play_date, start_hour, end_hour, unit_price, is_active
            )
            VALUES (
              @bookingId::uuid, @courtId::uuid, @playDate::date, @startHour, @endHour, 0, TRUE
            )
          '''),
          parameters: <String, Object?>{
            'bookingId': blockId,
            'courtId': courtId.trim(),
            'playDate': playDate,
            'startHour': startHour,
            'endHour': startHour + 1,
          },
        );

        return <String, dynamic>{
          'blockId': blockId,
          'bookingCode': '#$blockCode',
          'venueId': venue.id,
          'courtId': courtId.trim(),
          'playDate': playDate,
          'startHour': startHour,
          'status': 'blocked',
          'reason': cleanReason,
        };
      });
    } on ServerException catch (error) {
      if (error.code == '23505') {
        throw const OwnerConflictException(
          'Khung giờ này đã có khách đặt/giữ hoặc đã bị khóa trước đó.',
        );
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> unblockSlotTransaction({
    required String ownerId,
    required String blockId,
  }) async {
    if (!_isUuid(blockId)) {
      throw const OwnerNotFoundException('Không tìm thấy bản ghi khóa slot.');
    }

    return _database.pool.runTx((TxSession session) async {
      final Result result = await session.execute(
        Sql.named('''
          SELECT b.id::text, b.source, b.status, v.owner_id::text
          FROM bookings b
          JOIN venues v ON v.id = b.venue_id
          WHERE b.id = @blockId::uuid
          LIMIT 1
          FOR UPDATE
        '''),
        parameters: <String, Object?>{'blockId': blockId.trim()},
      );

      if (result.isEmpty) {
        throw const OwnerNotFoundException('Không tìm thấy bản ghi khóa slot.');
      }

      final ResultRow row = result.first;
      final String source = row[1] as String;
      final String status = row[2] as String;
      final String venueOwnerId = row[3].toString();

      if (venueOwnerId != ownerId) {
        throw const OwnerForbiddenException(
          'Bạn không có quyền mở khóa slot của cụm sân này.',
        );
      }

      if (source != 'walk_in' && source != 'fixed') {
        throw const OwnerConflictException(
          'Không thể mở khóa đơn đặt online bằng API unblock.',
        );
      }

      if (status != 'cancelled') {
        await session.execute(
          Sql.named('''
            UPDATE bookings
            SET status = 'cancelled', updated_at = now()
            WHERE id = @blockId::uuid
          '''),
          parameters: <String, Object?>{'blockId': blockId.trim()},
        );

        await session.execute(
          Sql.named('''
            UPDATE booking_slots
            SET is_active = FALSE
            WHERE booking_id = @blockId::uuid AND is_active = TRUE
          '''),
          parameters: <String, Object?>{'blockId': blockId.trim()},
        );
      }

      return <String, dynamic>{
        'blockId': blockId.trim(),
        'status': 'available',
        'message': 'Đã mở khóa khung giờ thành công.',
      };
    });
  }

  Future<List<Map<String, dynamic>>> listBookings({
    required String ownerId,
    required String venueIdOrSlug,
    String? statusFilter,
    String? dateFilter,
  }) async {
    return _database.pool.runTx((TxSession session) async {
      await _releaseExpiredHoldsTx(session);

      final OwnerVenueRecord venue = await _requireOwnedVenueTx(
        session,
        venueIdOrSlug: venueIdOrSlug,
        ownerId: ownerId,
      );

      final StringBuffer sql = StringBuffer('''
        SELECT
          b.id::text,
          b.booking_code,
          b.status,
          b.source,
          b.total_amount,
          b.deposit_amount,
          b.qr_token,
          b.hold_expires_at,
          COALESCE(u.full_name, b.customer_name, 'Khách vãng lai') AS customer_name,
          COALESCE(u.phone, b.customer_phone, '') AS customer_phone,
          b.created_at
        FROM bookings b
        LEFT JOIN users u ON u.id = b.user_id
        WHERE b.venue_id = @venueId::uuid
          AND b.source = 'online'
      ''');

      final Map<String, Object?> params = <String, Object?>{
        'venueId': venue.id,
      };

      final String normalizedStatus = (statusFilter ?? 'all').trim().toLowerCase();
      if (normalizedStatus != 'all' && normalizedStatus.isNotEmpty) {
        final String dbStatus =
            normalizedStatus == 'holding' ? 'held' : normalizedStatus;
        sql.writeln('AND b.status = @status');
        params['status'] = dbStatus;
      }

      if (dateFilter != null && dateFilter.trim().isNotEmpty) {
        sql.writeln('''
          AND EXISTS (
            SELECT 1 FROM booking_slots bs_f
            WHERE bs_f.booking_id = b.id AND bs_f.play_date = @playDate::date
          )
        ''');
        params['playDate'] = dateFilter.trim();
      }

      sql.writeln('ORDER BY b.created_at DESC');

      final Result rows = await session.execute(
        Sql.named(sql.toString()),
        parameters: params,
      );

      final List<Map<String, dynamic>> bookings = <Map<String, dynamic>>[];
      for (final ResultRow row in rows) {
        final String bookingId = row[0].toString();
        final Result slotRows = await session.execute(
          Sql.named('''
            SELECT c.name, bs.play_date::text, bs.start_hour, bs.is_active
            FROM booking_slots bs
            JOIN courts c ON c.id = bs.court_id
            WHERE bs.booking_id = @bookingId::uuid
            ORDER BY bs.is_active DESC, bs.play_date ASC, bs.start_hour ASC
          '''),
          parameters: <String, Object?>{'bookingId': bookingId},
        );

        final List<ResultRow> activeSlots =
            slotRows.where((ResultRow s) => s[3] as bool).toList();
        final List<ResultRow> targetSlots =
            activeSlots.isNotEmpty ? activeSlots : slotRows.toList();

        final Map<String, List<int>> groupedHours = <String, List<int>>{};
        String playDate = '';
        for (final ResultRow sRow in targetSlots) {
          final String cName = sRow[0] as String;
          if (playDate.isEmpty) {
            playDate = sRow[1].toString();
          }
          groupedHours
              .putIfAbsent(cName, () => <int>[])
              .add((sRow[2] as num).toInt());
        }

        final String rawStatus = row[2] as String;
        final String apiStatus = rawStatus == 'held' ? 'holding' : rawStatus;
        final DateTime? expiresAt = row[7] is DateTime
            ? (row[7] as DateTime).toUtc()
            : null;
        final int remainingSeconds = expiresAt == null
            ? 0
            : expiresAt.difference(DateTime.now().toUtc()).inSeconds;

        bookings.add(<String, dynamic>{
          'id': bookingId,
          'bookingCode': '#${row[1]}',
          'status': apiStatus,
          'customerName': row[8] as String,
          'customerPhone': row[9] as String,
          'playDate': playDate,
          'courtAndTimeLabel': groupedHours.isEmpty
              ? ''
              : _formatCourtAndTime(groupedHours),
          'totalAmount': (row[4] as num).toInt(),
          'depositAmount': (row[5] as num).toInt(),
          'qrPayload': (row[6] as String?) ?? '',
          if (apiStatus == 'holding' && remainingSeconds > 0)
            'remainingSeconds': remainingSeconds,
        });
      }

      return bookings;
    });
  }

  Future<Map<String, dynamic>> checkInTransaction({
    required String ownerId,
    String? qrPayload,
    String? bookingCode,
  }) async {
    return _database.pool.runTx((TxSession session) async {
      await _releaseExpiredHoldsTx(session);

      final String cleanQr = (qrPayload ?? '').trim();
      final String cleanCode = (bookingCode ?? '')
          .trim()
          .replaceAll('#', '')
          .toUpperCase();

      final Result result;
      if (cleanQr.isNotEmpty) {
        result = await session.execute(
          Sql.named('''
            SELECT b.id::text, b.booking_code, b.status, b.total_amount,
                   b.deposit_amount, v.owner_id::text, v.name,
                   COALESCE(u.full_name, b.customer_name, '') AS customer_name
            FROM bookings b
            JOIN venues v ON v.id = b.venue_id
            LEFT JOIN users u ON u.id = b.user_id
            WHERE b.qr_token = @qrToken
            LIMIT 1
            FOR UPDATE OF b
          '''),
          parameters: <String, Object?>{'qrToken': cleanQr},
        );
      } else {
        result = await session.execute(
          Sql.named('''
            SELECT b.id::text, b.booking_code, b.status, b.total_amount,
                   b.deposit_amount, v.owner_id::text, v.name,
                   COALESCE(u.full_name, b.customer_name, '') AS customer_name
            FROM bookings b
            JOIN venues v ON v.id = b.venue_id
            LEFT JOIN users u ON u.id = b.user_id
            WHERE UPPER(b.booking_code) = @bookingCode
            LIMIT 1
            FOR UPDATE OF b
          '''),
          parameters: <String, Object?>{'bookingCode': cleanCode},
        );
      }

      if (result.isEmpty) {
        throw const OwnerNotFoundException(
          'Không tìm thấy đơn đặt sân khớp mã QR / mã đơn.',
        );
      }

      final ResultRow row = result.first;
      final String venueOwnerId = row[5].toString();
      if (venueOwnerId != ownerId) {
        throw const OwnerForbiddenException(
          'Đơn đặt sân này không thuộc cụm sân bạn quản lý.',
        );
      }

      final String bookingId = row[0].toString();
      final String status = row[2] as String;
      final int totalAmount = (row[3] as num).toInt();
      final int depositAmount = (row[4] as num).toInt();

      if (status == 'checked_in') {
        throw const OwnerConflictException(
          'Đơn đã được check-in trước đó.',
        );
      }

      if (status != 'confirmed') {
        final String displayStatus = status == 'held' ? 'pending_deposit' : status;
        throw OwnerConflictException(
          'Không thể check-in đơn đang ở trạng thái "$displayStatus".',
        );
      }

      final Result updated = await session.execute(
        Sql.named('''
          UPDATE bookings
          SET status = 'checked_in',
              checked_in_at = now(),
              updated_at = now()
          WHERE id = @bookingId::uuid
          RETURNING checked_in_at
        '''),
        parameters: <String, Object?>{'bookingId': bookingId},
      );

      final DateTime? checkedInAt = updated.first[0] is DateTime
          ? (updated.first[0] as DateTime).toUtc()
          : null;

      return <String, dynamic>{
        'bookingId': bookingId,
        'bookingCode': '#${row[1]}',
        'venueName': row[6] as String,
        'customerName': row[7] as String,
        'status': 'checked_in',
        'totalAmount': totalAmount,
        'depositAmount': depositAmount,
        'remainingAmount':
            (totalAmount - depositAmount) > 0 ? (totalAmount - depositAmount) : 0,
        'checkedInAt': checkedInAt?.toIso8601String(),
      };
    });
  }

  Future<Map<String, dynamic>> getStats({
    required String ownerId,
    required String venueIdOrSlug,
    required String range,
  }) async {
    return _database.pool.runTx((TxSession session) async {
      await _releaseExpiredHoldsTx(session);

      final OwnerVenueRecord venue = await _requireOwnedVenueTx(
        session,
        venueIdOrSlug: venueIdOrSlug,
        ownerId: ownerId,
      );

      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final DateTime startDate = range == 'month'
          ? DateTime(today.year, today.month, 1)
          : today.subtract(Duration(days: today.weekday - 1));
      final DateTime endDate = range == 'month'
          ? DateTime(today.year, today.month + 1, 0)
          : startDate.add(const Duration(days: 6));

      final String startStr = _formatDateId(startDate);
      final String endStr = _formatDateId(endDate);
      final int dayCount = endDate.difference(startDate).inDays + 1;

      final Result statsResult = await session.execute(
        Sql.named('''
          SELECT
            COUNT(*)::int AS total_bookings,
            COUNT(*) FILTER (WHERE b.status = 'confirmed')::int AS confirmed_count,
            COUNT(*) FILTER (WHERE b.status IN ('checked_in', 'completed'))::int AS checked_in_count,
            COUNT(*) FILTER (WHERE b.status IN ('cancelled', 'expired'))::int AS cancelled_count,
            COALESCE(SUM(b.deposit_amount) FILTER (WHERE b.status IN ('confirmed', 'checked_in', 'completed', 'cancelled')), 0)::int AS gross_deposit
          FROM bookings b
          WHERE b.venue_id = @venueId::uuid
            AND b.source = 'online'
            AND EXISTS (
              SELECT 1 FROM booking_slots bs
              WHERE bs.booking_id = b.id
                AND bs.play_date BETWEEN @startDate::date AND @endDate::date
            )
        '''),
        parameters: <String, Object?>{
          'venueId': venue.id,
          'startDate': startStr,
          'endDate': endStr,
        },
      );

      final Result refundResult = await session.execute(
        Sql.named('''
          SELECT COALESCE(SUM(br.refund_amount), 0)::int AS refunded_amount
          FROM booking_refunds br
          JOIN bookings b ON b.id = br.booking_id
          WHERE b.venue_id = @venueId::uuid
            AND br.action_type = 'refund'
            AND EXISTS (
              SELECT 1 FROM booking_slots bs
              WHERE bs.booking_id = b.id
                AND bs.play_date BETWEEN @startDate::date AND @endDate::date
            )
        '''),
        parameters: <String, Object?>{
          'venueId': venue.id,
          'startDate': startStr,
          'endDate': endStr,
        },
      );

      final Result occupiedSlotsResult = await session.execute(
        Sql.named('''
          SELECT COUNT(*)::int AS occupied_slots
          FROM booking_slots bs
          JOIN bookings b ON b.id = bs.booking_id
          JOIN courts c ON c.id = bs.court_id
          WHERE c.venue_id = @venueId::uuid
            AND bs.is_active = TRUE
            AND bs.play_date BETWEEN @startDate::date AND @endDate::date
            AND b.status IN ('confirmed', 'checked_in', 'completed')
        '''),
        parameters: <String, Object?>{
          'venueId': venue.id,
          'startDate': startStr,
          'endDate': endStr,
        },
      );

      final ResultRow sRow = statsResult.first;
      final int totalBookings = (sRow[0] as num).toInt();
      final int confirmedCount = (sRow[1] as num).toInt();
      final int checkedInCount = (sRow[2] as num).toInt();
      final int cancelledCount = (sRow[3] as num).toInt();
      final int grossDeposit = (sRow[4] as num).toInt();
      final int refundedAmount = (refundResult.first[0] as num).toInt();
      final int netRevenue =
          (grossDeposit - refundedAmount) > 0 ? (grossDeposit - refundedAmount) : 0;

      final int occupiedSlots = (occupiedSlotsResult.first[0] as num).toInt();
      final int hoursPerDay = venue.closeHour - venue.openHour;
      final int totalCapacitySlots = venue.courts.length * hoursPerDay * dayCount;
      final double occupancyRate = totalCapacitySlots > 0
          ? double.parse(((occupiedSlots / totalCapacitySlots) * 100).toStringAsFixed(1))
          : 0.0;

      return <String, dynamic>{
        'venueId': venue.id,
        'venueName': venue.name,
        'range': range,
        'startDate': startStr,
        'endDate': endStr,
        'totalBookings': totalBookings,
        'confirmedCount': confirmedCount,
        'checkedInCount': checkedInCount,
        'cancelledCount': cancelledCount,
        'grossDeposit': grossDeposit,
        'refundedAmount': refundedAmount,
        'netRevenue': netRevenue,
        'occupiedSlots': occupiedSlots,
        'totalCapacitySlots': totalCapacitySlots,
        'occupancyRate': occupancyRate,
      };
    });
  }

  Future<Map<String, dynamic>> updateVenue({
    required String ownerId,
    required String venueIdOrSlug,
    String? name,
    int? basePrice,
    int? peakStartHour,
    int? peakPricePerHour,
    String? bankCode,
    String? bankAccountNo,
    String? bankAccountName,
  }) async {
    return _database.pool.runTx((TxSession session) async {
      final OwnerVenueRecord venue = await _requireOwnedVenueTx(
        session,
        venueIdOrSlug: venueIdOrSlug,
        ownerId: ownerId,
      );

      final Result rows = await session.execute(
        Sql.named('''
          UPDATE venues
          SET name = COALESCE(@name, name),
              base_price = COALESCE(@basePrice, base_price),
              peak_start_hour = @peakStartHour,
              peak_price_per_hour = @peakPricePerHour,
              bank_code = COALESCE(@bankCode, bank_code),
              bank_account_no = COALESCE(@bankAccountNo, bank_account_no),
              bank_account_name = COALESCE(@bankAccountName, bank_account_name)
          WHERE id = @venueId::uuid
          RETURNING id::text, name, base_price, peak_start_hour, peak_price_per_hour,
                    COALESCE(bank_code, ''), COALESCE(bank_account_no, ''), COALESCE(bank_account_name, '')
        '''),
        parameters: <String, Object?>{
          'venueId': venue.id,
          'name': name == null || name.trim().isEmpty ? null : name.trim(),
          'basePrice': basePrice,
          'peakStartHour': peakStartHour,
          'peakPricePerHour': peakPricePerHour,
          'bankCode': bankCode?.trim(),
          'bankAccountNo': bankAccountNo?.trim(),
          'bankAccountName': bankAccountName?.trim(),
        },
      );

      final ResultRow row = rows.first;
      return <String, dynamic>{
        'id': row[0].toString(),
        'name': row[1] as String,
        'pricePerHour': (row[2] as num).toInt(),
        'peakStartHour': row[3] == null ? null : (row[3] as num).toInt(),
        'peakPricePerHour': row[4] == null ? null : (row[4] as num).toInt(),
        'bankCode': row[5] as String,
        'bankAccountNo': row[6] as String,
        'bankAccountName': row[7] as String,
      };
    });
  }

  Future<List<Map<String, dynamic>>> listPayoutsForOwner(String ownerId) async {
    final Result rows = await _database.pool.execute(
      Sql.named('''
        SELECT p.id::text, p.venue_id::text, v.name, p.period_start::text, p.period_end::text,
               p.booking_count, p.gross_deposit, p.refund_amount,
               p.commission_amount, p.net_payout, p.status, p.paid_at, p.created_at
        FROM payouts p
        JOIN venues v ON v.id = p.venue_id
        WHERE p.owner_id = @ownerId::uuid
        ORDER BY p.created_at DESC
      '''),
      parameters: <String, Object?>{'ownerId': ownerId.trim()},
    );

    return rows.map((ResultRow row) {
      return <String, dynamic>{
        'id': row[0].toString(),
        'venueId': row[1].toString(),
        'venueName': row[2] as String,
        'periodStart': row[3].toString(),
        'periodEnd': row[4].toString(),
        'bookingCount': (row[5] as num).toInt(),
        'grossDeposit': (row[6] as num).toInt(),
        'refundAmount': (row[7] as num).toInt(),
        'commissionAmount': (row[8] as num).toInt(),
        'netPayout': (row[9] as num).toInt(),
        'status': row[10] as String,
        'paidAt': row[11] is DateTime
            ? (row[11] as DateTime).toUtc().toIso8601String()
            : null,
        'createdAt': (row[12] as DateTime).toUtc().toIso8601String(),
      };
    }).toList(growable: false);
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

  String _formatDateId(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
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
}
