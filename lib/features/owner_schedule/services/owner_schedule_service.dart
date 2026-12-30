import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/owner_schedule_model.dart';

class OwnerScheduleService {
  OwnerScheduleService({
    required this._apiClient,
    this.mockDelay,
    this.simulateError = false,
    this.simulateEmpty = false,
  });

  final ApiClient _apiClient;
  final Duration? mockDelay;
  final bool simulateError;
  final bool simulateEmpty;

  String get endpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.ownerScheduleEndpoint}';

  Future<List<OwnerVenueOption>> fetchVenues() async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải danh sách cụm sân lúc này.',
      );
    }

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

  Future<OwnerDaySchedule> fetchDaySchedule({
    required String venueId,
    required DateTime date,
  }) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải lịch sân lúc này. Vui lòng thử lại.',
      );
    }

    final String dateStr = _dateKey(date);
    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.ownerScheduleEndpoint,
      queryParameters: <String, String>{
        'venueId': venueId,
        'date': dateStr,
      },
    );
    return OwnerDaySchedule.fromJson(response);
  }

  Future<void> blockSlot({
    required String venueId,
    required String courtId,
    required DateTime date,
    required int startHour,
    required String reason,
  }) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể khóa khung giờ lúc này.',
      );
    }

    await _apiClient.post(
      ApiConstants.ownerBlockSlotEndpoint,
      body: <String, dynamic>{
        'venueId': venueId,
        'courtId': courtId,
        'playDate': _dateKey(date),
        'startHour': startHour,
        'reason': reason.trim().isEmpty ? 'Khách walk-in' : reason.trim(),
      },
    );
  }

  Future<void> unblockSlot(String blockId) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể mở khóa khung giờ lúc này.',
      );
    }

    await _apiClient.delete(ApiConstants.ownerUnblockSlotEndpoint(blockId));
  }

  String _dateKey(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
