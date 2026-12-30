import 'dart:math';

import 'package:postgres/postgres.dart';

import '../config/database.dart';
import '../utils/payout_calculator.dart';

class AdminNotFoundException implements Exception {
  const AdminNotFoundException(this.message);

  final String message;
}

class AdminConflictException implements Exception {
  const AdminConflictException(this.message);

  final String message;
}

class AdminRepository {
  AdminRepository({required Database database}) : _database = database;

  final Database _database;
  final Random _random = Random.secure();

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  bool _isUuid(String value) => _uuidPattern.hasMatch(value.trim());

  Future<List<Map<String, dynamic>>> listPartnerRequests({
    String statusFilter = 'all',
  }) async {
    final String cleanStatus = statusFilter.trim().toLowerCase();
    final bool hasFilter = cleanStatus.isNotEmpty && cleanStatus != 'all';

    final StringBuffer sql = StringBuffer('''
      SELECT pr.id::text, pr.user_id::text, u.full_name, u.phone,
             pr.venue_name, pr.sport_type, pr.district, pr.city, pr.address,
             pr.base_price, pr.peak_start_hour, pr.peak_price_per_hour,
             pr.open_hour, pr.close_hour, pr.bank_code, pr.bank_account_no,
             pr.bank_account_name, pr.status, pr.reject_reason, pr.created_at
      FROM partner_requests pr
      JOIN users u ON u.id = pr.user_id
    ''');
    final Map<String, Object?> params = <String, Object?>{};
    if (hasFilter) {
      sql.writeln('WHERE pr.status = @status');
      params['status'] = cleanStatus;
    }
    sql.writeln('ORDER BY pr.created_at DESC');

    final Result rows = await _database.pool.execute(
      Sql.named(sql.toString()),
      parameters: params,
    );

    return rows.map((ResultRow row) {
      return <String, dynamic>{
        'id': row[0].toString(),
        'userId': row[1].toString(),
        'applicantName': row[2] as String,
        'applicantPhone': row[3] as String,
        'venueName': row[4] as String,
        'sportType': row[5] as String,
        'district': row[6] as String,
        'city': row[7] as String,
        'address': row[8] as String,
        'basePrice': (row[9] as num).toInt(),
        'peakStartHour': row[10] == null ? null : (row[10] as num).toInt(),
        'peakPricePerHour': row[11] == null ? null : (row[11] as num).toInt(),
        'openHour': (row[12] as num).toInt(),
        'closeHour': (row[13] as num).toInt(),
        'bankCode': row[14] as String,
        'bankAccountNo': row[15] as String,
        'bankAccountName': row[16] as String,
        'status': row[17] as String,
        'rejectReason': row[18] as String?,
        'createdAt': (row[19] as DateTime).toUtc().toIso8601String(),
      };
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>> approvePartnerRequest({
    required String requestId,
    required String adminId,
  }) async {
    if (!_isUuid(requestId)) {
      throw const AdminNotFoundException('Không tìm thấy hồ sơ đối tác.');
    }

    return _database.pool.runTx((TxSession session) async {
      final Result rows = await session.execute(
        Sql.named('''
          SELECT id::text, user_id::text, venue_name, sport_type, district, city,
                 address, base_price, peak_start_hour, peak_price_per_hour,
                 open_hour, close_hour, bank_code, bank_account_no, bank_account_name,
                 status
          FROM partner_requests
          WHERE id = @id::uuid
          LIMIT 1
          FOR UPDATE
        '''),
        parameters: <String, Object?>{'id': requestId.trim()},
      );

      if (rows.isEmpty) {
        throw const AdminNotFoundException('Không tìm thấy hồ sơ đối tác.');
      }

      final ResultRow row = rows.first;
      final String currentStatus = row[15] as String;
      if (currentStatus != 'pending') {
        throw AdminConflictException(
          'Hồ sơ này đã được xử lý trước đó ($currentStatus).',
        );
      }

      final String userId = row[1].toString();
      final String venueName = row[2] as String;
      final String sportType = row[3] as String;
      final String slug =
          'venue_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(999)}';
      final String imageUrl = switch (sportType) {
        'pickleball' => 'assets/images/pickleball_hub.jpg',
        'football' => 'assets/images/football_star.jpg',
        _ => 'assets/images/badminton_arena.jpg',
      };

      await session.execute(
        Sql.named('''
          UPDATE partner_requests
          SET status = 'approved',
              reviewed_by = @adminId::uuid,
              reviewed_at = now()
          WHERE id = @id::uuid
        '''),
        parameters: <String, Object?>{
          'id': requestId.trim(),
          'adminId': adminId.trim(),
        },
      );

      await session.execute(
        Sql.named('''
          UPDATE users
          SET role = 'owner'
          WHERE id = @userId::uuid AND role = 'player'
        '''),
        parameters: <String, Object?>{'userId': userId},
      );

      final Result venueResult = await session.execute(
        Sql.named('''
          INSERT INTO venues (
            slug, owner_id, name, sport_type, district, city, address,
            court_summary, distance_km, rating, base_price, image_url,
            amenities, open_hour, close_hour, approval_status,
            peak_start_hour, peak_price_per_hour,
            bank_code, bank_account_no, bank_account_name
          )
          VALUES (
            @slug, @ownerId::uuid, @name, @sportType, @district, @city, @address,
            'Sân 1 tiêu chuẩn', 1.5, 4.8, @basePrice, @imageUrl,
            '["parking", "free_wifi"]'::jsonb, @openHour, @closeHour, 'approved',
            @peakStartHour, @peakPricePerHour,
            @bankCode, @bankAccountNo, @bankAccountName
          )
          RETURNING id::text
        '''),
        parameters: <String, Object?>{
          'slug': slug,
          'ownerId': userId,
          'name': venueName,
          'sportType': sportType,
          'district': row[4] as String,
          'city': row[5] as String,
          'address': row[6] as String,
          'basePrice': (row[7] as num).toInt(),
          'imageUrl': imageUrl,
          'openHour': (row[10] as num).toInt(),
          'closeHour': (row[11] as num).toInt(),
          'peakStartHour': row[8] == null ? null : (row[8] as num).toInt(),
          'peakPricePerHour': row[9] == null ? null : (row[9] as num).toInt(),
          'bankCode': row[12] as String,
          'bankAccountNo': row[13] as String,
          'bankAccountName': row[14] as String,
        },
      );

      final String venueId = venueResult.first[0].toString();

      await session.execute(
        Sql.named('''
          INSERT INTO courts (venue_id, name, surface_note, is_active)
          VALUES (@venueId::uuid, 'Sân 1', 'Sân mặc định', TRUE)
        '''),
        parameters: <String, Object?>{'venueId': venueId},
      );

      return <String, dynamic>{
        'requestId': requestId.trim(),
        'status': 'approved',
        'userId': userId,
        'venueId': venueId,
        'venueName': venueName,
      };
    });
  }

  Future<Map<String, dynamic>> rejectPartnerRequest({
    required String requestId,
    required String adminId,
    required String reason,
  }) async {
    if (!_isUuid(requestId)) {
      throw const AdminNotFoundException('Không tìm thấy hồ sơ đối tác.');
    }

    return _database.pool.runTx((TxSession session) async {
      final Result rows = await session.execute(
        Sql.named('''
          SELECT status FROM partner_requests
          WHERE id = @id::uuid
          LIMIT 1
          FOR UPDATE
        '''),
        parameters: <String, Object?>{'id': requestId.trim()},
      );

      if (rows.isEmpty) {
        throw const AdminNotFoundException('Không tìm thấy hồ sơ đối tác.');
      }
      final String currentStatus = rows.first[0] as String;
      if (currentStatus != 'pending') {
        throw AdminConflictException(
          'Hồ sơ này đã được xử lý trước đó ($currentStatus).',
        );
      }

      await session.execute(
        Sql.named('''
          UPDATE partner_requests
          SET status = 'rejected',
              reject_reason = @reason,
              reviewed_by = @adminId::uuid,
              reviewed_at = now()
          WHERE id = @id::uuid
        '''),
        parameters: <String, Object?>{
          'id': requestId.trim(),
          'reason': reason.trim(),
          'adminId': adminId.trim(),
        },
      );

      return <String, dynamic>{
        'requestId': requestId.trim(),
        'status': 'rejected',
        'rejectReason': reason.trim(),
      };
    });
  }

  Future<List<Map<String, dynamic>>> listUsers() async {
    final Result rows = await _database.pool.execute('''
      SELECT id::text, full_name, phone, email, role, is_active, created_at
      FROM users
      ORDER BY created_at DESC
    ''');

    return rows.map((ResultRow row) {
      return <String, dynamic>{
        'id': row[0].toString(),
        'fullName': row[1] as String,
        'phoneNumber': row[2] as String,
        'email': (row[3] as String?) ?? '',
        'role': row[4] as String,
        'isActive': row[5] as bool? ?? true,
        'createdAt': (row[6] as DateTime).toUtc().toIso8601String(),
      };
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>> updateUserActiveStatus({
    required String userId,
    required bool isActive,
  }) async {
    if (!_isUuid(userId)) {
      throw const AdminNotFoundException('Không tìm thấy tài khoản.');
    }

    final Result rows = await _database.pool.execute(
      Sql.named('''
        UPDATE users
        SET is_active = @isActive
        WHERE id = @userId::uuid
        RETURNING id::text, full_name, phone, role, is_active
      '''),
      parameters: <String, Object?>{
        'userId': userId.trim(),
        'isActive': isActive,
      },
    );

    if (rows.isEmpty) {
      throw const AdminNotFoundException('Không tìm thấy tài khoản.');
    }
    final ResultRow row = rows.first;
    return <String, dynamic>{
      'id': row[0].toString(),
      'fullName': row[1] as String,
      'phoneNumber': row[2] as String,
      'role': row[3] as String,
      'isActive': row[4] as bool,
    };
  }

  Future<List<Map<String, dynamic>>> previewPayouts({
    required String periodStart,
    required String periodEnd,
  }) async {
    final Result rows = await _database.pool.execute(
      Sql.named('''
        SELECT
          v.id::text AS venue_id,
          v.name AS venue_name,
          v.owner_id::text AS owner_id,
          u.full_name AS owner_name,
          COALESCE(v.bank_code, '') AS bank_code,
          COALESCE(v.bank_account_no, '') AS bank_account_no,
          COALESCE(v.bank_account_name, '') AS bank_account_name,
          COUNT(b.id)::int AS booking_count,
          COALESCE(SUM(b.deposit_amount), 0)::int AS gross_deposit,
          COALESCE(SUM(b.total_amount), 0)::int AS total_amount
        FROM bookings b
        JOIN venues v ON v.id = b.venue_id
        JOIN users u ON u.id = v.owner_id
        WHERE b.source = 'online'
          AND b.status IN ('checked_in', 'completed')
          AND b.payout_id IS NULL
          AND EXISTS (
            SELECT 1 FROM booking_slots bs
            WHERE bs.booking_id = b.id
              AND bs.play_date BETWEEN @startDate::date AND @endDate::date
          )
        GROUP BY v.id, v.name, v.owner_id, u.full_name, v.bank_code, v.bank_account_no, v.bank_account_name
        ORDER BY v.name ASC
      '''),
      parameters: <String, Object?>{
        'startDate': periodStart,
        'endDate': periodEnd,
      },
    );

    return rows.map((ResultRow row) {
      final int grossDeposit = (row[8] as num).toInt();
      final int totalAmount = (row[9] as num).toInt();
      final int commission = (totalAmount * defaultCommissionRate).round();
      final int netPayout = grossDeposit - commission;

      return <String, dynamic>{
        'venueId': row[0].toString(),
        'venueName': row[1] as String,
        'ownerId': row[2].toString(),
        'ownerName': row[3] as String,
        'bankCode': row[4] as String,
        'bankAccountNo': row[5] as String,
        'bankAccountName': row[6] as String,
        'bookingCount': (row[7] as num).toInt(),
        'grossDeposit': grossDeposit,
        'refundAmount': 0,
        'commissionAmount': commission,
        'netPayout': netPayout,
      };
    }).toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> generatePayoutsTransaction({
    required String periodStart,
    required String periodEnd,
  }) async {
    return _database.pool.runTx((TxSession session) async {
      final Result eligible = await session.execute(
        Sql.named('''
          SELECT b.id::text, b.venue_id::text, v.owner_id::text, v.name,
                 b.total_amount, b.deposit_amount, b.status
          FROM bookings b
          JOIN venues v ON v.id = b.venue_id
          WHERE b.source = 'online'
            AND b.status IN ('checked_in', 'completed')
            AND b.payout_id IS NULL
            AND EXISTS (
              SELECT 1 FROM booking_slots bs
              WHERE bs.booking_id = b.id
                AND bs.play_date BETWEEN @startDate::date AND @endDate::date
            )
          FOR UPDATE OF b
        '''),
        parameters: <String, Object?>{
          'startDate': periodStart,
          'endDate': periodEnd,
        },
      );

      final Map<String, List<ResultRow>> byVenue = <String, List<ResultRow>>{};
      for (final ResultRow row in eligible) {
        final String venueId = row[1].toString();
        byVenue.putIfAbsent(venueId, () => <ResultRow>[]).add(row);
      }

      final List<Map<String, dynamic>> createdPayouts = <Map<String, dynamic>>[];

      for (final MapEntry<String, List<ResultRow>> entry in byVenue.entries) {
        final String venueId = entry.key;
        final List<ResultRow> venueBookings = entry.value;
        final String ownerId = venueBookings.first[2].toString();
        final String venueName = venueBookings.first[3] as String;

        int grossDeposit = 0;
        int commissionTotal = 0;
        int netTotal = 0;

        for (final ResultRow bRow in venueBookings) {
          final int totalAmount = (bRow[4] as num).toInt();
          final int depositAmount = (bRow[5] as num).toInt();
          final String status = bRow[6] as String;
          final PayoutBreakdown breakdown = calculateBookingPayout(
            totalAmount: totalAmount,
            depositAmount: depositAmount,
            refundAmount: 0,
            status: status,
          );
          grossDeposit += depositAmount;
          commissionTotal += breakdown.commissionAmount;
          netTotal += breakdown.netPayout;
        }

        final Result payoutRow = await session.execute(
          Sql.named('''
            INSERT INTO payouts (
              owner_id, venue_id, period_start, period_end,
              booking_count, gross_deposit, refund_amount,
              commission_amount, net_payout, status
            )
            VALUES (
              @ownerId::uuid, @venueId::uuid, @startDate::date, @endDate::date,
              @bookingCount, @grossDeposit, 0,
              @commissionAmount, @netPayout, 'pending'
            )
            RETURNING id::text
          '''),
          parameters: <String, Object?>{
            'ownerId': ownerId,
            'venueId': venueId,
            'startDate': periodStart,
            'endDate': periodEnd,
            'bookingCount': venueBookings.length,
            'grossDeposit': grossDeposit,
            'commissionAmount': commissionTotal,
            'netPayout': netTotal,
          },
        );

        final String payoutId = payoutRow.first[0].toString();

        for (final ResultRow bRow in venueBookings) {
          final int totalAmount = (bRow[4] as num).toInt();
          final int commission = (totalAmount * defaultCommissionRate).round();
          await session.execute(
            Sql.named('''
              UPDATE bookings
              SET payout_id = @payoutId::uuid,
                  commission_amount = @commission,
                  updated_at = now()
              WHERE id = @bookingId::uuid
            '''),
            parameters: <String, Object?>{
              'payoutId': payoutId,
              'commission': commission,
              'bookingId': bRow[0].toString(),
            },
          );
        }

        createdPayouts.add(<String, dynamic>{
          'id': payoutId,
          'venueId': venueId,
          'venueName': venueName,
          'periodStart': periodStart,
          'periodEnd': periodEnd,
          'bookingCount': venueBookings.length,
          'grossDeposit': grossDeposit,
          'commissionAmount': commissionTotal,
          'netPayout': netTotal,
          'status': 'pending',
        });
      }

      return createdPayouts;
    });
  }

  Future<List<Map<String, dynamic>>> listPayouts() async {
    final Result rows = await _database.pool.execute('''
      SELECT p.id::text, p.venue_id::text, v.name, p.owner_id::text, u.full_name,
             p.period_start::text, p.period_end::text, p.booking_count,
             p.gross_deposit, p.refund_amount, p.commission_amount,
             p.net_payout, p.status, p.paid_at, p.created_at
      FROM payouts p
      JOIN venues v ON v.id = p.venue_id
      JOIN users u ON u.id = p.owner_id
      ORDER BY p.created_at DESC
    ''');

    return rows.map((ResultRow row) {
      return <String, dynamic>{
        'id': row[0].toString(),
        'venueId': row[1].toString(),
        'venueName': row[2] as String,
        'ownerId': row[3].toString(),
        'ownerName': row[4] as String,
        'periodStart': row[5].toString(),
        'periodEnd': row[6].toString(),
        'bookingCount': (row[7] as num).toInt(),
        'grossDeposit': (row[8] as num).toInt(),
        'refundAmount': (row[9] as num).toInt(),
        'commissionAmount': (row[10] as num).toInt(),
        'netPayout': (row[11] as num).toInt(),
        'status': row[12] as String,
        'paidAt': row[13] is DateTime
            ? (row[13] as DateTime).toUtc().toIso8601String()
            : null,
        'createdAt': (row[14] as DateTime).toUtc().toIso8601String(),
      };
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>> markPayoutPaid(String payoutId) async {
    if (!_isUuid(payoutId)) {
      throw const AdminNotFoundException('Không tìm thấy kỳ đối soát.');
    }

    final Result rows = await _database.pool.execute(
      Sql.named('''
        UPDATE payouts
        SET status = 'paid',
            paid_at = COALESCE(paid_at, now())
        WHERE id = @id::uuid
        RETURNING id::text, status, paid_at
      '''),
      parameters: <String, Object?>{'id': payoutId.trim()},
    );

    if (rows.isEmpty) {
      throw const AdminNotFoundException('Không tìm thấy kỳ đối soát.');
    }

    final ResultRow row = rows.first;
    return <String, dynamic>{
      'id': row[0].toString(),
      'status': row[1] as String,
      'paidAt': row[2] is DateTime
          ? (row[2] as DateTime).toUtc().toIso8601String()
          : null,
    };
  }

  Future<Map<String, dynamic>> getPlatformStats() async {
    final Result summary = await _database.pool.execute('''
      SELECT
        (SELECT COUNT(*)::int FROM users) AS total_users,
        (SELECT COUNT(*)::int FROM venues WHERE approval_status = 'approved') AS total_venues,
        (SELECT COUNT(*)::int FROM partner_requests WHERE status = 'pending') AS pending_requests,
        (SELECT COUNT(*)::int FROM bookings WHERE source = 'online' AND status IN ('confirmed', 'checked_in', 'completed')) AS active_bookings,
        (SELECT COALESCE(SUM(commission_amount), 0)::int FROM payouts) AS total_commission,
        (SELECT COALESCE(SUM(net_payout), 0)::int FROM payouts WHERE status = 'paid') AS total_paid_out
    ''');

    final ResultRow row = summary.first;
    return <String, dynamic>{
      'totalUsers': (row[0] as num).toInt(),
      'totalVenues': (row[1] as num).toInt(),
      'pendingPartnerRequests': (row[2] as num).toInt(),
      'activeBookings': (row[3] as num).toInt(),
      'totalCommission': (row[4] as num).toInt(),
      'totalPaidOut': (row[5] as num).toInt(),
    };
  }
}
