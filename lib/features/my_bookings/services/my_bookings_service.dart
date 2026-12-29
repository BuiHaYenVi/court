import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/my_booking_model.dart';

class MyBookingsService {
  MyBookingsService({
    required this._apiClient,
    Duration? mockDelay,
    this.simulateError = false,
  }) : _mockDelay = mockDelay ?? AppConstants.mockApiDelay;

  final ApiClient _apiClient;
  final Duration _mockDelay;
  final bool simulateError;

  final List<MyBookingItem> _mockBookings = <MyBookingItem>[
    const MyBookingItem(
      id: 'booking_8492',
      bookingCode: '#8492',
      courtName: 'Sân Cầu Lông Phú Thọ Arena',
      timeLabel: 'Thứ 2, 28/12 • 18:00 - 20:00 (Sân 2)',
      address: '215A Lý Thường Kiệt, Quận 11, TP.HCM',
      qrPayload: 'ONTO-CHECKIN-8492-PHUTHO',
      tabStatus: BookingTabStatus.upcoming,
      itemStatus: BookingItemStatus.confirmed,
      depositAmount: 120000,
      totalAmount: 240000,
    ),
    const MyBookingItem(
      id: 'booking_8501',
      bookingCode: '#8501',
      courtName: 'CLB Pickleball Thảo Điền Hub',
      timeLabel: 'Thứ 4, 30/12 • 19:00 - 20:00 (Sân 1)',
      address: '28 Xuân Thủy, Thảo Điền, TP. Thủ Đức',
      qrPayload: 'ONTO-CHECKIN-8501-THAODIEN',
      tabStatus: BookingTabStatus.upcoming,
      itemStatus: BookingItemStatus.pendingDeposit,
      depositAmount: 80000,
      totalAmount: 160000,
    ),
    const MyBookingItem(
      id: 'booking_8415',
      bookingCode: '#8415',
      courtName: 'Sân Bóng Đá Saigon Star',
      timeLabel: 'Thứ 7, 26/12 • 19:00 - 20:00 (Sân 5A)',
      address: '45 Nguyễn Thị Thập, Quận 7, TP.HCM',
      qrPayload: 'ONTO-CHECKIN-8415-SAIGONSTAR',
      tabStatus: BookingTabStatus.completed,
      itemStatus: BookingItemStatus.completed,
      depositAmount: 160000,
      totalAmount: 320000,
    ),
    const MyBookingItem(
      id: 'booking_8380',
      bookingCode: '#8380',
      courtName: 'Sân Cầu Lông Phú Thọ Arena',
      timeLabel: 'Thứ 5, 24/12 • 17:00 - 18:00 (Sân 3)',
      address: '215A Lý Thường Kiệt, Quận 11, TP.HCM',
      qrPayload: 'ONTO-CHECKIN-8380-PHUTHO',
      tabStatus: BookingTabStatus.cancelled,
      itemStatus: BookingItemStatus.cancelled,
      depositAmount: 60000,
      totalAmount: 120000,
    ),
  ];

  String get endpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.myBookingsEndpoint}';

  Future<List<MyBookingItem>> fetchBookings() async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải danh sách lịch đặt sân. Vui lòng thử lại.',
      );
    }

    return List<MyBookingItem>.unmodifiable(_mockBookings);
  }

  Future<MyBookingItem> cancelBooking(String bookingId) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể hủy lịch lúc này. Vui lòng thử lại.',
      );
    }

    final int index =
        _mockBookings.indexWhere((MyBookingItem item) => item.id == bookingId);
    if (index == -1) {
      throw const ApiException(message: 'Không tìm thấy đơn đặt sân.');
    }

    final MyBookingItem cancelled = _mockBookings[index].copyWith(
      tabStatus: BookingTabStatus.cancelled,
      itemStatus: BookingItemStatus.cancelled,
    );
    _mockBookings[index] = cancelled;
    return cancelled;
  }

  Future<MyBookingItem> rescheduleBooking(
    String bookingId, {
    required String newTimeLabel,
  }) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể đổi lịch lúc này. Vui lòng thử lại.',
      );
    }

    final int index =
        _mockBookings.indexWhere((MyBookingItem item) => item.id == bookingId);
    if (index == -1) {
      throw const ApiException(message: 'Không tìm thấy đơn đặt sân.');
    }

    final MyBookingItem updated = _mockBookings[index].copyWith(
      timeLabel: newTimeLabel,
    );
    _mockBookings[index] = updated;
    return updated;
  }
}
