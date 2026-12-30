import 'package:postgres/postgres.dart';

import '../config/database.dart';

class PartnerRepository {
  PartnerRepository({required Database database}) : _database = database;

  final Database _database;

  Future<Map<String, dynamic>> createRequest({
    required String userId,
    required String venueName,
    required String sportType,
    required String district,
    required String city,
    required String address,
    required int basePrice,
    int? peakStartHour,
    int? peakPricePerHour,
    required int openHour,
    required int closeHour,
    required String bankCode,
    required String bankAccountNo,
    required String bankAccountName,
  }) async {
    final Result result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO partner_requests (
          user_id, venue_name, sport_type, district, city, address,
          base_price, peak_start_hour, peak_price_per_hour, open_hour, close_hour,
          bank_code, bank_account_no, bank_account_name, status
        )
        VALUES (
          @userId::uuid, @venueName, @sportType, @district, @city, @address,
          @basePrice, @peakStartHour, @peakPricePerHour, @openHour, @closeHour,
          @bankCode, @bankAccountNo, @bankAccountName, 'pending'
        )
        RETURNING id::text, status, created_at
      '''),
      parameters: <String, Object?>{
        'userId': userId.trim(),
        'venueName': venueName.trim(),
        'sportType': sportType.trim().toLowerCase(),
        'district': district.trim(),
        'city': city.trim(),
        'address': address.trim(),
        'basePrice': basePrice,
        'peakStartHour': peakStartHour,
        'peakPricePerHour': peakPricePerHour,
        'openHour': openHour,
        'closeHour': closeHour,
        'bankCode': bankCode.trim(),
        'bankAccountNo': bankAccountNo.trim(),
        'bankAccountName': bankAccountName.trim(),
      },
    );

    final ResultRow row = result.first;
    return <String, dynamic>{
      'id': row[0].toString(),
      'venueName': venueName.trim(),
      'sportType': sportType.trim().toLowerCase(),
      'status': row[1] as String,
      'createdAt': (row[2] as DateTime).toUtc().toIso8601String(),
    };
  }

  Future<List<Map<String, dynamic>>> listMyRequests(String userId) async {
    final Result result = await _database.pool.execute(
      Sql.named('''
        SELECT id::text, venue_name, sport_type, district, city, address,
               base_price, peak_start_hour, peak_price_per_hour, open_hour, close_hour,
               bank_code, bank_account_no, bank_account_name, status, reject_reason, created_at
        FROM partner_requests
        WHERE user_id = @userId::uuid
        ORDER BY created_at DESC
      '''),
      parameters: <String, Object?>{'userId': userId.trim()},
    );

    return result.map((ResultRow row) {
      return <String, dynamic>{
        'id': row[0].toString(),
        'venueName': row[1] as String,
        'sportType': row[2] as String,
        'district': row[3] as String,
        'city': row[4] as String,
        'address': row[5] as String,
        'basePrice': (row[6] as num).toInt(),
        'peakStartHour': row[7] == null ? null : (row[7] as num).toInt(),
        'peakPricePerHour': row[8] == null ? null : (row[8] as num).toInt(),
        'openHour': (row[9] as num).toInt(),
        'closeHour': (row[10] as num).toInt(),
        'bankCode': row[11] as String,
        'bankAccountNo': row[12] as String,
        'bankAccountName': row[13] as String,
        'status': row[14] as String,
        'rejectReason': row[15] as String?,
        'createdAt': (row[16] as DateTime).toUtc().toIso8601String(),
      };
    }).toList(growable: false);
  }
}
