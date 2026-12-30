import 'package:postgres/postgres.dart';

import '../config/database.dart';

class VenueRecord {
  const VenueRecord({
    required this.id,
    required this.slug,
    required this.name,
    required this.sportType,
    required this.district,
    required this.city,
    required this.address,
    required this.courtSummary,
    required this.distanceKm,
    required this.rating,
    required this.basePrice,
    required this.imageUrl,
    required this.amenities,
    required this.openHour,
    required this.closeHour,
    required this.isFavorite,
    this.peakStartHour,
    this.peakPricePerHour,
  });

  final String id;
  final String slug;
  final String name;
  final String sportType;
  final String district;
  final String city;
  final String address;
  final String courtSummary;
  final double distanceKm;
  final double rating;
  final int basePrice;
  final String imageUrl;
  final List<String> amenities;
  final int openHour;
  final int closeHour;
  final bool isFavorite;
  final int? peakStartHour;
  final int? peakPricePerHour;

  Map<String, dynamic> toSummaryJson() {
    return <String, dynamic>{
      'id': id,
      'slug': slug,
      'name': name,
      'sportType': sportType,
      'district': district,
      'city': city,
      'distanceKm': distanceKm,
      'courtSummary': courtSummary,
      'rating': rating,
      'pricePerHour': basePrice,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite,
    };
  }

  Map<String, dynamic> toDetailJson({
    required List<Map<String, dynamic>> courts,
    required List<Map<String, dynamic>> refundPolicies,
    required List<Map<String, dynamic>> availableDates,
  }) {
    return <String, dynamic>{
      'id': id,
      'slug': slug,
      'name': name,
      'sportType': sportType,
      'district': district,
      'city': city,
      'address': address,
      'courtSummary': courtSummary,
      'distanceKm': distanceKm,
      'rating': rating,
      'pricePerHour': basePrice,
      'imageUrl': imageUrl,
      'amenities': amenities,
      'openHour': openHour,
      'closeHour': closeHour,
      'isFavorite': isFavorite,
      'peakStartHour': peakStartHour,
      'peakPricePerHour': peakPricePerHour,
      'courts': courts,
      'refundPolicies': refundPolicies,
      'availableDates': availableDates,
    };
  }

  factory VenueRecord.fromRow(ResultRow row) {
    final Object? rawAmenities = row[12];
    final List<String> parsedAmenities = rawAmenities is List
        ? rawAmenities.map((Object? item) => item.toString()).toList()
        : <String>[];

    return VenueRecord(
      id: row[0].toString(),
      slug: row[1] as String,
      name: row[2] as String,
      sportType: row[3] as String,
      district: row[4] as String,
      city: row[5] as String,
      address: row[6] as String,
      courtSummary: row[7] as String,
      distanceKm: double.tryParse(row[8].toString()) ?? 0.0,
      rating: double.tryParse(row[9].toString()) ?? 0.0,
      basePrice: (row[10] as num).toInt(),
      imageUrl: (row[11] as String?) ?? '',
      amenities: parsedAmenities,
      openHour: (row[13] as num).toInt(),
      closeHour: (row[14] as num).toInt(),
      isFavorite: row[15] as bool? ?? false,
      peakStartHour: row.length > 16 && row[16] != null
          ? (row[16] as num).toInt()
          : null,
      peakPricePerHour: row.length > 17 && row[17] != null
          ? (row[17] as num).toInt()
          : null,
    );
  }
}

class CourtUnitRecord {
  const CourtUnitRecord({
    required this.id,
    required this.name,
    required this.surfaceNote,
  });

  final String id;
  final String name;
  final String? surfaceNote;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'surfaceNote': surfaceNote ?? '',
    };
  }

  factory CourtUnitRecord.fromRow(ResultRow row) {
    return CourtUnitRecord(
      id: row[0].toString(),
      name: row[1] as String,
      surfaceNote: row[2] as String?,
    );
  }
}

class ActiveSlotRecord {
  const ActiveSlotRecord({
    required this.courtId,
    required this.startHour,
    required this.bookingStatus,
    required this.holdExpiresAt,
  });

  final String courtId;
  final int startHour;
  final String bookingStatus;
  final DateTime? holdExpiresAt;

  factory ActiveSlotRecord.fromRow(ResultRow row) {
    final Object? rawExpires = row[3];
    return ActiveSlotRecord(
      courtId: row[0].toString(),
      startHour: (row[1] as num).toInt(),
      bookingStatus: row[2] as String,
      holdExpiresAt: rawExpires is DateTime ? rawExpires : null,
    );
  }
}

class VenueRepository {
  VenueRepository({required Database database}) : _database = database;

  final Database _database;

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  bool _isUuid(String value) => _uuidPattern.hasMatch(value.trim());

  Future<List<VenueRecord>> listVenues({
    String? sportType,
    String? city,
    String? userId,
  }) async {
    final bool hasUser = userId != null && _isUuid(userId);
    final bool hasSport =
        sportType != null && sportType.trim().isNotEmpty && sportType != 'all';
    final bool hasCity = city != null && city.trim().isNotEmpty;

    final StringBuffer sql = StringBuffer('''
      SELECT
        v.id::text,
        v.slug,
        v.name,
        v.sport_type,
        v.district,
        v.city,
        v.address,
        v.court_summary,
        v.distance_km,
        v.rating,
        v.base_price,
        v.image_url,
        v.amenities,
        v.open_hour,
        v.close_hour,
    ''');

    final Map<String, Object?> params = <String, Object?>{};
    if (hasUser) {
      sql.writeln(
        'EXISTS (SELECT 1 FROM favorites f WHERE f.user_id = @userId::uuid AND f.venue_id = v.id) AS is_favorite, v.peak_start_hour, v.peak_price_per_hour',
      );
      params['userId'] = userId.trim();
    } else {
      sql.writeln('FALSE AS is_favorite, v.peak_start_hour, v.peak_price_per_hour');
    }

    sql.writeln("FROM venues v WHERE v.approval_status = 'approved'");

    if (hasSport) {
      sql.writeln('AND v.sport_type = @sportType');
      params['sportType'] = sportType.trim().toLowerCase();
    }
    if (hasCity) {
      sql.writeln('AND LOWER(v.city) = LOWER(@city)');
      params['city'] = city.trim();
    }

    sql.writeln('ORDER BY v.rating DESC, v.distance_km ASC, v.name ASC');

    final Result result = await _database.pool.execute(
      Sql.named(sql.toString()),
      parameters: params,
    );
    return result.map(VenueRecord.fromRow).toList(growable: false);
  }

  Future<VenueRecord?> findVenueByIdOrSlug(
    String idOrSlug, {
    String? userId,
  }) async {
    final String cleanKey = idOrSlug.trim();
    final bool isUuid = _isUuid(cleanKey);
    final bool hasUser = userId != null && _isUuid(userId);

    final String favoriteExpr = hasUser
        ? 'EXISTS (SELECT 1 FROM favorites f WHERE f.user_id = @userId::uuid AND f.venue_id = v.id) AS is_favorite'
        : 'FALSE AS is_favorite';
    final String whereClause =
        isUuid ? 'v.id = @key::uuid' : 'v.slug = @key';

    final Map<String, Object?> params = <String, Object?>{
      'key': cleanKey,
      if (hasUser) 'userId': userId.trim(),
    };

    final Result result = await _database.pool.execute(
      Sql.named('''
        SELECT
          v.id::text,
          v.slug,
          v.name,
          v.sport_type,
          v.district,
          v.city,
          v.address,
          v.court_summary,
          v.distance_km,
          v.rating,
          v.base_price,
          v.image_url,
          v.amenities,
          v.open_hour,
          v.close_hour,
          $favoriteExpr,
          v.peak_start_hour,
          v.peak_price_per_hour
        FROM venues v
        WHERE $whereClause AND v.approval_status = 'approved'
        LIMIT 1
      '''),
      parameters: params,
    );

    if (result.isEmpty) {
      return null;
    }
    return VenueRecord.fromRow(result.first);
  }

  Future<List<CourtUnitRecord>> listCourtsByVenue(String venueId) async {
    final Result result = await _database.pool.execute(
      Sql.named('''
        SELECT id::text, name, surface_note
        FROM courts
        WHERE venue_id = @venueId::uuid AND is_active = TRUE
        ORDER BY name ASC
      '''),
      parameters: <String, Object?>{'venueId': venueId},
    );
    return result.map(CourtUnitRecord.fromRow).toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> listRefundPolicies() async {
    final Result result = await _database.pool.execute('''
      SELECT code, name, min_hours_before, max_hours_before, refund_percent, allow_reschedule
      FROM refund_policies
      ORDER BY sort_order ASC, min_hours_before DESC
    ''');

    return result.map((ResultRow row) {
      return <String, dynamic>{
        'code': row[0] as String,
        'name': row[1] as String,
        'minHoursBefore': (row[2] as num).toInt(),
        'maxHoursBefore': row[3] == null ? null : (row[3] as num).toInt(),
        'refundPercent': (row[4] as num).toInt(),
        'allowReschedule': row[5] as bool,
      };
    }).toList(growable: false);
  }

  Future<void> releaseExpiredHolds() async {
    await _database.pool.runTx((TxSession session) async {
      await session.execute('''
        UPDATE bookings
        SET status = 'expired', updated_at = now()
        WHERE status = 'held' AND hold_expires_at IS NOT NULL AND hold_expires_at <= now()
      ''');
      await session.execute('''
        UPDATE booking_slots bs
        SET is_active = FALSE
        FROM bookings b
        WHERE bs.booking_id = b.id
          AND b.status = 'expired'
          AND bs.is_active = TRUE
      ''');
    });
  }

  Future<List<ActiveSlotRecord>> listActiveBookedSlots({
    required String venueId,
    required String playDate,
  }) async {
    final Result result = await _database.pool.execute(
      Sql.named('''
        SELECT bs.court_id::text, bs.start_hour, b.status, b.hold_expires_at
        FROM booking_slots bs
        JOIN bookings b ON b.id = bs.booking_id
        JOIN courts c ON c.id = bs.court_id
        WHERE c.venue_id = @venueId::uuid
          AND bs.play_date = @playDate::date
          AND bs.is_active = TRUE
          AND b.status IN ('held', 'confirmed', 'checked_in', 'completed')
      '''),
      parameters: <String, Object?>{
        'venueId': venueId,
        'playDate': playDate,
      },
    );
    return result.map(ActiveSlotRecord.fromRow).toList(growable: false);
  }

  Future<bool> toggleFavorite({
    required String userId,
    required String venueId,
  }) async {
    return _database.pool.runTx((TxSession session) async {
      final Result existing = await session.execute(
        Sql.named('''
          SELECT 1 FROM favorites
          WHERE user_id = @userId::uuid AND venue_id = @venueId::uuid
          LIMIT 1
        '''),
        parameters: <String, Object?>{
          'userId': userId,
          'venueId': venueId,
        },
      );

      if (existing.isNotEmpty) {
        await session.execute(
          Sql.named('''
            DELETE FROM favorites
            WHERE user_id = @userId::uuid AND venue_id = @venueId::uuid
          '''),
          parameters: <String, Object?>{
            'userId': userId,
            'venueId': venueId,
          },
        );
        return false;
      }

      await session.execute(
        Sql.named('''
          INSERT INTO favorites (user_id, venue_id)
          VALUES (@userId::uuid, @venueId::uuid)
        '''),
        parameters: <String, Object?>{
          'userId': userId,
          'venueId': venueId,
        },
      );
      return true;
    });
  }
}
