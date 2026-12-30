import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../owner_schedule/models/owner_schedule_model.dart';
import '../models/owner_booking_model.dart';
import '../models/owner_stats_model.dart';
import '../models/qr_checkin_result_model.dart';

class OwnerBookingsService {
  OwnerBookingsService({
    required this._apiClient,
    this.mockDelay,
    this.simulateError = false,
  });

  final ApiClient _apiClient;
  final Duration? mockDelay;
  final bool simulateError;

  String get endpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.ownerBookingsEndpoint}';

  Future<List<OwnerVenueOption>> fetchVenues() async {
    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.ownerVenuesEndpoint,
    );
    final Object? rawVenues = response['venues'];
    if (rawVenues is! List<Object?>) {
      return const <OwnerVenueOption>[];
    }
    return rawVenues
        .whereType<Map<String, dynamic>>()
        .map(OwnerVenueOption.fromJson)
        .toList(growable: false);
  }

  Future<List<OwnerBookingItem>> fetchBookings({
    required String venueId,
    String status = 'all',
    String? date,
  }) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải danh sách đơn đặt sân. Vui lòng thử lại.',
      );
    }

    final Map<String, String> queryParams = <String, String>{
      'venueId': venueId,
      'status': status,
      if (date != null && date.trim().isNotEmpty) 'date': date.trim(),
    };

    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.ownerBookingsEndpoint,
      queryParameters: queryParams,
    );
    final Object? rawBookings = response['bookings'];
    if (rawBookings is! List<Object?>) {
      return const <OwnerBookingItem>[];
    }

    return rawBookings
        .whereType<Map<String, dynamic>>()
        .map(OwnerBookingItem.fromJson)
        .toList(growable: false);
  }

  Future<QrCheckinResultModel> checkIn({
    String? qrPayload,
    String? bookingCode,
  }) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể check-in lúc này. Vui lòng thử lại.',
      );
    }

    final Map<String, dynamic> response = await _apiClient.post(
      ApiConstants.ownerCheckInEndpoint,
      body: <String, dynamic>{
        if (qrPayload != null && qrPayload.trim().isNotEmpty)
          'qrPayload': qrPayload.trim(),
        if (bookingCode != null && bookingCode.trim().isNotEmpty)
          'bookingCode': bookingCode.trim(),
      },
    );
    return QrCheckinResultModel.fromJson(response);
  }

  Future<Map<String, dynamic>> updateVenue({
    required String venueId,
    required Map<String, dynamic> payload,
  }) async {
    return _apiClient.patch(
      ApiConstants.ownerVenueUpdateEndpoint(venueId),
      body: payload,
    );
  }

  Future<List<Map<String, dynamic>>> fetchPayouts() async {
    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.ownerPayoutsEndpoint,
    );
    final Object? raw = response['payouts'];
    if (raw is! List<Object?>) {
      return const <Map<String, dynamic>>[];
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<OwnerDashboardStats> fetchDashboardStats({
    required String venueId,
    String range = 'week',
  }) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải số liệu thống kê lúc này. Vui lòng thử lại.',
      );
    }

    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.ownerStatsEndpoint,
      queryParameters: <String, String>{
        'venueId': venueId,
        'range': range,
      },
    );
    return OwnerDashboardStats.fromJson(response);
  }
}
