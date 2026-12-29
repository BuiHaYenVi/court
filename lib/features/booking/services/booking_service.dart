import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/sport_type.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/booking_payment_model.dart';
import '../models/court_detail_model.dart';

class BookingService {
  BookingService({
    required this._apiClient,
    Duration? mockDelay,
    this.simulateError = false,
    this.simulateEmptySlots = false,
  }) : _mockDelay = mockDelay ?? AppConstants.mockApiDelay;

  final ApiClient _apiClient;
  final Duration _mockDelay;
  final bool simulateError;
  final bool simulateEmptySlots;

  CourtDetailModel? _lastCourtDetail;
  List<BookingDateOption>? _cachedAvailableDates;

  String get detailEndpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.venuesEndpoint}';

  List<BookingDateOption> getAvailableDates() {
    final List<BookingDateOption>? cached = _cachedAvailableDates;
    if (cached != null && cached.isNotEmpty) {
      return List<BookingDateOption>.unmodifiable(cached);
    }

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<BookingDateOption> dates = <BookingDateOption>[];

    for (int i = 0; i < 7; i++) {
      final DateTime date = today.add(Duration(days: i));
      dates.add(
        BookingDateOption(
          id: _formatDateId(date),
          weekdayLabel: _weekdayShortLabel(date.weekday),
          dayLabel: date.day.toString().padLeft(2, '0'),
          monthYearLabel: 'Tháng ${date.month}, ${date.year}',
          date: date,
        ),
      );
    }

    return List<BookingDateOption>.unmodifiable(dates);
  }

  Future<CourtDetailModel> fetchCourtDetail(String courtId) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải thông tin chi tiết sân. Vui lòng thử lại.',
      );
    }

    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.venueDetailEndpoint(courtId),
    );
    final Object? rawVenue = response['venue'];
    if (rawVenue is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Không tìm thấy thông tin cụm sân.',
      );
    }

    final Object? rawDates = rawVenue['availableDates'];
    if (rawDates is List<Object?>) {
      final List<BookingDateOption> parsedDates = <BookingDateOption>[];
      for (final Object? item in rawDates) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        final String id = item['id'] as String? ?? '';
        final DateTime? date = DateTime.tryParse(id);
        if (date == null) {
          continue;
        }
        parsedDates.add(
          BookingDateOption(
            id: id,
            weekdayLabel:
                item['weekdayLabel'] as String? ?? _weekdayShortLabel(date.weekday),
            dayLabel: item['dayLabel'] as String? ??
                date.day.toString().padLeft(2, '0'),
            monthYearLabel: item['monthYearLabel'] as String? ??
                'Tháng ${date.month}, ${date.year}',
            date: date,
          ),
        );
      }
      if (parsedDates.isNotEmpty) {
        _cachedAvailableDates = parsedDates;
      }
    }

    final CourtDetailModel detail = CourtDetailModel.fromJson(rawVenue);
    _lastCourtDetail = detail;
    return detail;
  }

  Future<List<TimeSlotItem>> fetchTimeSlots({
    required String courtId,
    required String dateId,
  }) async {
    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải lịch khung giờ. Vui lòng thử lại.',
      );
    }

    if (simulateEmptySlots) {
      return const <TimeSlotItem>[];
    }

    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.venueAvailabilityEndpoint(courtId),
      queryParameters: <String, String>{'date': dateId},
    );

    final Object? rawSlots = response['slots'];
    if (rawSlots is! List<Object?>) {
      return const <TimeSlotItem>[];
    }

    final List<TimeSlotItem> slots = rawSlots
        .whereType<Map<String, dynamic>>()
        .map(TimeSlotItem.fromJson)
        .toList(growable: false);
    return List<TimeSlotItem>.unmodifiable(slots);
  }

  Future<CourtDetailModel> toggleFavorite(String courtId) async {
    final Map<String, dynamic> response = await _apiClient.post(
      ApiConstants.venueFavoriteEndpoint(courtId),
    );
    final bool isFavorite = response['isFavorite'] as bool? ?? false;

    final CourtDetailModel? current = _lastCourtDetail;
    if (current != null && current.id == courtId) {
      final CourtDetailModel updated =
          current.copyWith(isFavorite: isFavorite);
      _lastCourtDetail = updated;
      return updated;
    }

    final CourtDetailModel refreshed = await fetchCourtDetail(courtId);
    final CourtDetailModel updated = refreshed.copyWith(isFavorite: isFavorite);
    _lastCourtDetail = updated;
    return updated;
  }

  Future<BookingPaymentModel> createBookingHold(
    BookingHoldRequest? request,
  ) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể khởi tạo phiên giữ sân. Vui lòng thử lại.',
      );
    }

    if (request == null || request.selectedSlots.isEmpty) {
      return const BookingPaymentModel(
        bookingCode: 'SB-TEMP',
        courtName: 'Sân Cầu Lông Phú Thọ Arena',
        sportType: SportType.badminton,
        playDateLabel: '',
        courtAndTimeLabel: '',
        totalPrice: 0,
        depositAmount: 0,
        bankName: 'MB Bank (Quân Đội)',
        accountHolder: 'SPORTBOOKING',
        accountNumber: '0901234567',
        transferContent: 'SBTEMP',
        remainingSeconds: 600,
        paymentStatus: PaymentStatus.pending,
      );
    }

    final int totalPrice = request.selectedSlots.fold<int>(
      0,
      (int sum, TimeSlotItem slot) => sum + slot.price,
    );
    final int depositAmount = (totalPrice / 2).round();

    return BookingPaymentModel(
      bookingCode: 'ONTO-8492',
      courtName: request.courtDetail.name,
      sportType: request.courtDetail.sportType,
      playDateLabel: _formatPlayDate(request.selectedDate.date),
      courtAndTimeLabel: _formatCourtAndTime(request.selectedSlots),
      totalPrice: totalPrice,
      depositAmount: depositAmount,
      bankName: 'MB Bank (Quân Đội)',
      accountHolder: 'SPORTBOOKING',
      accountNumber: '0901234567',
      transferContent: 'ONTO8492',
      remainingSeconds: 600,
      paymentStatus: PaymentStatus.pending,
    );
  }

  Future<PaymentStatus> checkPaymentWebhook(String bookingCode) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Chưa thể kiểm tra trạng thái giao dịch. Vui lòng thử lại.',
      );
    }

    if (bookingCode.trim().isEmpty) {
      return PaymentStatus.pending;
    }

    return PaymentStatus.confirmed;
  }

  String _formatDateId(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _weekdayShortLabel(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'T2',
      DateTime.tuesday => 'T3',
      DateTime.wednesday => 'T4',
      DateTime.thursday => 'T5',
      DateTime.friday => 'T6',
      DateTime.saturday => 'T7',
      _ => 'CN',
    };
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

  String _formatCourtAndTime(List<TimeSlotItem> slots) {
    final Map<String, List<int>> groupedHours = <String, List<int>>{};
    for (final TimeSlotItem slot in slots) {
      final int? hour = _parseHour(slot.timeLabel);
      if (hour == null) {
        continue;
      }
      groupedHours.putIfAbsent(slot.courtName, () => <int>[]).add(hour);
    }

    final List<String> segments = <String>[];
    for (final MapEntry<String, List<int>> entry in groupedHours.entries) {
      final List<int> hours = List<int>.from(entry.value)..sort();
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
      segments.add('${entry.key} • ${ranges.join(', ')}');
    }

    return segments.join(' | ');
  }

  int? _parseHour(String timeLabel) {
    final List<String> parts = timeLabel.split(':');
    if (parts.isEmpty) {
      return null;
    }
    return int.tryParse(parts.first);
  }

  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
  }
}
