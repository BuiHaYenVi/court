import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/my_booking_model.dart';

class MyBookingsService {
  MyBookingsService({
    required this._apiClient,
    this.mockDelay,
    this.simulateError = false,
  });

  final ApiClient _apiClient;
  final Duration? mockDelay;
  final bool simulateError;

  String get endpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.myBookingsEndpoint}';

  Future<List<MyBookingItem>> fetchBookings() async {
    if (mockDelay != null && mockDelay! > Duration.zero) {
      await Future<void>.delayed(mockDelay!);
    }
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải danh sách lịch đặt sân. Vui lòng thử lại.',
      );
    }

    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.myBookingsEndpoint,
    );
    final Object? rawBookings = response['bookings'];
    if (rawBookings is! List<Object?>) {
      return const <MyBookingItem>[];
    }

    final List<MyBookingItem> items = rawBookings
        .whereType<Map<String, dynamic>>()
        .map(MyBookingItem.fromJson)
        .toList(growable: false);
    return List<MyBookingItem>.unmodifiable(items);
  }

  Future<CancelBookingResult> cancelBooking(String bookingId) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể hủy lịch lúc này. Vui lòng thử lại.',
      );
    }

    final Map<String, dynamic> response = await _apiClient.post(
      ApiConstants.bookingCancelEndpoint(bookingId),
    );
    return CancelBookingResult.fromJson(response);
  }

  Future<List<RescheduleSlotOption>> fetchAvailableSlots({
    required String venueId,
    required String playDate,
  }) async {
    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.venueAvailabilityEndpoint(venueId),
      queryParameters: <String, String>{'date': playDate},
    );
    final Object? rawSlots = response['slots'];
    if (rawSlots is! List<Object?>) {
      return const <RescheduleSlotOption>[];
    }
    final List<RescheduleSlotOption> available = rawSlots
        .whereType<Map<String, dynamic>>()
        .map(RescheduleSlotOption.fromJson)
        .where((RescheduleSlotOption slot) => slot.isAvailable)
        .toList(growable: false);
    return List<RescheduleSlotOption>.unmodifiable(available);
  }

  Future<MyBookingItem> rescheduleBooking(
    String bookingId, {
    required String playDate,
    required List<RescheduleSlotOption> slots,
  }) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể đổi lịch lúc này. Vui lòng thử lại.',
      );
    }

    final Map<String, dynamic> response = await _apiClient.post(
      ApiConstants.bookingRescheduleEndpoint(bookingId),
      body: <String, dynamic>{
        'playDate': playDate,
        'slots': slots
            .map(
              (RescheduleSlotOption slot) => <String, dynamic>{
                'courtId': slot.courtId,
                'startHour': slot.startHour,
              },
            )
            .toList(growable: false),
      },
    );
    final Object? rawBooking = response['booking'];
    if (rawBooking is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Không thể cập nhật thông tin lịch đặt sân.',
      );
    }
    return MyBookingItem.fromJson(rawBooking);
  }
}
