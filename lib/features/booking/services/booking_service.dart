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

  static const List<String> _courtNames = <String>[
    'Sân 1',
    'Sân 2',
    'Sân 3',
  ];

  static const List<String> _timeLabels = <String>[
    '17:00',
    '18:00',
    '19:00',
    '20:00',
  ];

  final Map<String, CourtDetailModel> _mockCourtDetails =
      <String, CourtDetailModel>{
    'court_phu_tho_arena': const CourtDetailModel(
      id: 'court_phu_tho_arena',
      name: 'Sân Cầu Lông Phú Thọ Arena',
      address: '215A Lý Thường Kiệt, P.15, Quận 11, TP.HCM',
      rating: 4.9,
      imageUrl: ApiConstants.badmintonCourtImage,
      amenities: <CourtAmenity>[
        CourtAmenity.parking,
        CourtAmenity.freeWifi,
        CourtAmenity.drinks,
        CourtAmenity.racketRental,
      ],
      isFavorite: true,
      pricePerHour: 120000,
      sportType: SportType.badminton,
    ),
    'court_thao_dien_hub': const CourtDetailModel(
      id: 'court_thao_dien_hub',
      name: 'CLB Pickleball Thảo Điền Hub',
      address: '18 Xuân Thủy, Thảo Điền, TP. Thủ Đức, TP.HCM',
      rating: 4.8,
      imageUrl: ApiConstants.pickleballCourtImage,
      amenities: <CourtAmenity>[
        CourtAmenity.parking,
        CourtAmenity.freeWifi,
        CourtAmenity.drinks,
        CourtAmenity.racketRental,
      ],
      isFavorite: true,
      pricePerHour: 160000,
      sportType: SportType.pickleball,
    ),
    'court_saigon_star': const CourtDetailModel(
      id: 'court_saigon_star',
      name: 'Sân Bóng Đá Saigon Star',
      address: '45 Nguyễn Thị Thập, Tân Phú, Quận 7, TP.HCM',
      rating: 4.7,
      imageUrl: ApiConstants.footballCourtImage,
      amenities: <CourtAmenity>[
        CourtAmenity.parking,
        CourtAmenity.freeWifi,
        CourtAmenity.drinks,
        CourtAmenity.ballRental,
      ],
      isFavorite: false,
      pricePerHour: 320000,
      sportType: SportType.football,
    ),
  };

  String get detailEndpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.courtDetailEndpoint}';

  List<BookingDateOption> getAvailableDates() {
    return <BookingDateOption>[
      BookingDateOption(
        id: '2026-12-28',
        weekdayLabel: 'T2',
        dayLabel: '28',
        monthYearLabel: 'Tháng 12, 2026',
        date: DateTime(2026, 12, 28),
      ),
      BookingDateOption(
        id: '2026-12-29',
        weekdayLabel: 'T3',
        dayLabel: '29',
        monthYearLabel: 'Tháng 12, 2026',
        date: DateTime(2026, 12, 29),
      ),
      BookingDateOption(
        id: '2026-12-30',
        weekdayLabel: 'T4',
        dayLabel: '30',
        monthYearLabel: 'Tháng 12, 2026',
        date: DateTime(2026, 12, 30),
      ),
      BookingDateOption(
        id: '2026-12-31',
        weekdayLabel: 'T5',
        dayLabel: '31',
        monthYearLabel: 'Tháng 12, 2026',
        date: DateTime(2026, 12, 31),
      ),
      BookingDateOption(
        id: '2027-01-01',
        weekdayLabel: 'T6',
        dayLabel: '01',
        monthYearLabel: 'Tháng 12, 2026',
        date: DateTime(2027, 1, 1),
      ),
      BookingDateOption(
        id: '2027-01-02',
        weekdayLabel: 'T7',
        dayLabel: '02',
        monthYearLabel: 'Tháng 12, 2026',
        date: DateTime(2027, 1, 2),
      ),
      BookingDateOption(
        id: '2027-01-03',
        weekdayLabel: 'CN',
        dayLabel: '03',
        monthYearLabel: 'Tháng 12, 2026',
        date: DateTime(2027, 1, 3),
      ),
    ];
  }

  Future<CourtDetailModel> fetchCourtDetail(String courtId) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải thông tin chi tiết sân. Vui lòng thử lại.',
      );
    }

    return _mockCourtDetails[courtId] ??
        _mockCourtDetails['court_phu_tho_arena']!;
  }

  Future<List<TimeSlotItem>> fetchTimeSlots({
    required String courtId,
    required String dateId,
  }) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải lịch khung giờ. Vui lòng thử lại.',
      );
    }

    if (simulateEmptySlots) {
      return const <TimeSlotItem>[];
    }

    final CourtDetailModel court = _mockCourtDetails[courtId] ??
        _mockCourtDetails['court_phu_tho_arena']!;
    final List<List<SlotStatus>> statusGrid = _buildStatusGridForDate(dateId);

    final List<TimeSlotItem> items = <TimeSlotItem>[];
    for (int rowIndex = 0; rowIndex < _courtNames.length; rowIndex++) {
      final String courtName = _courtNames[rowIndex];
      for (int colIndex = 0; colIndex < _timeLabels.length; colIndex++) {
        final String timeLabel = _timeLabels[colIndex];
        items.add(
          TimeSlotItem(
            id: '${dateId}_${courtName}_$timeLabel',
            courtName: courtName,
            timeLabel: timeLabel,
            price: court.pricePerHour,
            status: statusGrid[rowIndex][colIndex],
          ),
        );
      }
    }

    return List<TimeSlotItem>.unmodifiable(items);
  }

  Future<CourtDetailModel> toggleFavorite(String courtId) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final String resolvedId = _mockCourtDetails.containsKey(courtId)
        ? courtId
        : 'court_phu_tho_arena';
    final CourtDetailModel current = _mockCourtDetails[resolvedId]!;
    final CourtDetailModel updated =
        current.copyWith(isFavorite: !current.isFavorite);
    _mockCourtDetails[resolvedId] = updated;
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
        bookingCode: 'ONTO-8492',
        courtName: 'Sân Cầu Lông Phú Thọ Arena',
        sportType: SportType.badminton,
        playDateLabel: 'Thứ 2, 28/12/2026',
        courtAndTimeLabel: 'Sân 2 • 18:00 - 20:00',
        totalPrice: 240000,
        depositAmount: 120000,
        bankName: 'MB Bank (Quân Đội)',
        accountHolder: 'ONTO SPORTS',
        accountNumber: '0901234567',
        transferContent: 'ONTO8492',
        remainingSeconds: 578,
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
      accountHolder: 'ONTO SPORTS',
      accountNumber: '0901234567',
      transferContent: 'ONTO8492',
      remainingSeconds: 578,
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

  List<List<SlotStatus>> _buildStatusGridForDate(String dateId) {
    switch (dateId) {
      case '2026-12-28':
        return const <List<SlotStatus>>[
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.booked,
            SlotStatus.holding,
            SlotStatus.available,
          ],
          <SlotStatus>[
            SlotStatus.booked,
            SlotStatus.selected,
            SlotStatus.selected,
            SlotStatus.available,
          ],
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.holding,
            SlotStatus.available,
            SlotStatus.booked,
          ],
        ];
      case '2026-12-29':
        return const <List<SlotStatus>>[
          <SlotStatus>[
            SlotStatus.booked,
            SlotStatus.available,
            SlotStatus.available,
            SlotStatus.holding,
          ],
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.booked,
            SlotStatus.available,
            SlotStatus.available,
          ],
          <SlotStatus>[
            SlotStatus.holding,
            SlotStatus.available,
            SlotStatus.booked,
            SlotStatus.available,
          ],
        ];
      case '2026-12-30':
        return const <List<SlotStatus>>[
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.available,
            SlotStatus.booked,
            SlotStatus.booked,
          ],
          <SlotStatus>[
            SlotStatus.holding,
            SlotStatus.available,
            SlotStatus.available,
            SlotStatus.available,
          ],
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.booked,
            SlotStatus.holding,
            SlotStatus.available,
          ],
        ];
      case '2026-12-31':
        return const <List<SlotStatus>>[
          <SlotStatus>[
            SlotStatus.booked,
            SlotStatus.booked,
            SlotStatus.holding,
            SlotStatus.available,
          ],
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.holding,
            SlotStatus.booked,
            SlotStatus.available,
          ],
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.available,
            SlotStatus.available,
            SlotStatus.booked,
          ],
        ];
      default:
        return const <List<SlotStatus>>[
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.holding,
            SlotStatus.available,
            SlotStatus.available,
          ],
          <SlotStatus>[
            SlotStatus.available,
            SlotStatus.available,
            SlotStatus.booked,
            SlotStatus.available,
          ],
          <SlotStatus>[
            SlotStatus.booked,
            SlotStatus.available,
            SlotStatus.available,
            SlotStatus.holding,
          ],
        ];
    }
  }
}
