import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/owner_booking_model.dart';
import '../models/owner_stats_model.dart';
import '../models/qr_checkin_result_model.dart';

class OwnerBookingsService {
  OwnerBookingsService({
    required this._apiClient,
    Duration? mockDelay,
    this.simulateError = false,
  }) : _mockDelay = mockDelay ?? AppConstants.mockApiDelay;

  final ApiClient _apiClient;
  final Duration _mockDelay;
  final bool simulateError;

  final List<OwnerBookingItem> _mockBookings = <OwnerBookingItem>[
    const OwnerBookingItem(
      id: 'owner_booking_8492',
      bookingCode: '#8492',
      customerName: 'Nguyễn Minh Tuấn',
      customerPhone: '0903 842 190',
      courtAndTimeLabel: 'Sân 2 • 18:00 - 20:00',
      dateAndDepositLabel: 'Thứ 2, 28/12 • Cọc 120.000đ',
      totalAmount: 240000,
      depositAmount: 120000,
      statusBadgeLabel: 'Đã cọc VietQR tự động',
      status: OwnerBookingStatus.confirmed,
    ),
    const OwnerBookingItem(
      id: 'owner_booking_8504',
      bookingCode: '#8504',
      customerName: 'Trần Quốc Bảo',
      customerPhone: '0918 552 341',
      courtAndTimeLabel: 'Sân 1 • 19:00 - 20:00',
      dateAndDepositLabel: 'Thứ 2, 28/12 • Cọc 60.000đ',
      totalAmount: 120000,
      depositAmount: 60000,
      statusBadgeLabel: 'Chờ cọc VietQR',
      status: OwnerBookingStatus.pendingDeposit,
      remainingSeconds: 492,
    ),
    const OwnerBookingItem(
      id: 'owner_booking_8479',
      bookingCode: '#8479',
      customerName: 'Lê Thị Minh Anh',
      customerPhone: '0987 112 409',
      courtAndTimeLabel: 'Sân 1 • 17:00 - 18:00',
      dateAndDepositLabel: 'Thứ 2, 28/12 • Thanh toán đủ',
      totalAmount: 120000,
      depositAmount: 120000,
      statusBadgeLabel: 'Đã nhận sân • Đã thu đủ',
      status: OwnerBookingStatus.checkedIn,
    ),
  ];

  String get endpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.ownerBookingsEndpoint}';

  Future<List<OwnerBookingItem>> fetchBookings() async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải danh sách đơn đặt sân. Vui lòng thử lại.',
      );
    }

    return List<OwnerBookingItem>.unmodifiable(_mockBookings);
  }

  Future<OwnerBookingItem> confirmBooking(String bookingId) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể xác nhận đơn lúc này. Vui lòng thử lại.',
      );
    }

    final int index =
        _mockBookings.indexWhere((OwnerBookingItem item) => item.id == bookingId);
    if (index == -1) {
      throw const ApiException(message: 'Không tìm thấy đơn đặt sân.');
    }

    final OwnerBookingItem current = _mockBookings[index];
    final OwnerBookingItem updated =
        current.status == OwnerBookingStatus.pendingDeposit
            ? current.copyWith(
                status: OwnerBookingStatus.confirmed,
                statusBadgeLabel: 'Đã cọc VietQR tự động',
                clearRemainingSeconds: true,
              )
            : current.copyWith(
                status: OwnerBookingStatus.checkedIn,
                statusBadgeLabel: 'Đã nhận sân • Đã thu đủ',
                dateAndDepositLabel: 'Thứ 2, 28/12 • Thanh toán đủ',
                depositAmount: current.totalAmount,
                clearRemainingSeconds: true,
              );

    _mockBookings[index] = updated;
    return updated;
  }

  Future<OwnerBookingItem> cancelOrRefundBooking(String bookingId) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể hủy hoặc hoàn tiền lúc này. Vui lòng thử lại.',
      );
    }

    final int index =
        _mockBookings.indexWhere((OwnerBookingItem item) => item.id == bookingId);
    if (index == -1) {
      throw const ApiException(message: 'Không tìm thấy đơn đặt sân.');
    }

    final OwnerBookingItem updated = _mockBookings[index].copyWith(
      status: OwnerBookingStatus.cancelled,
      statusBadgeLabel: 'Đã hủy • Đã xử lý hoàn tiền',
      clearRemainingSeconds: true,
    );

    _mockBookings[index] = updated;
    return updated;
  }

  Future<QrCheckinResultModel> lookupBookingByQr(String qrCode) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tra cứu mã QR lúc này. Vui lòng thử lại.',
      );
    }

    if (qrCode.trim().isEmpty) {
      throw const ApiException(
        message: 'Mã QR không hợp lệ. Vui lòng quét lại mã trên máy khách.',
      );
    }

    final int index = _mockBookings.indexWhere(
      (OwnerBookingItem item) => item.id == 'owner_booking_8492',
    );
    final bool alreadyCheckedIn = index != -1 &&
        _mockBookings[index].status == OwnerBookingStatus.checkedIn;

    return QrCheckinResultModel(
      bookingId: 'owner_booking_8492',
      bookingCode: '#8492',
      customerName: 'Nguyễn Minh Tuấn',
      courtAndTimeLabel: 'Sân 2 • 18:00 - 20:00 (28/12/2026)',
      depositNote: alreadyCheckedIn ? 'Đã thu đủ' : 'Đã cọc 50%',
      remainingAmount: alreadyCheckedIn ? 0 : 120000,
      isCheckedIn: alreadyCheckedIn,
    );
  }

  Future<QrCheckinResultModel> confirmCheckIn(String bookingId) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể xác nhận nhận sân lúc này. Vui lòng thử lại.',
      );
    }

    final int index =
        _mockBookings.indexWhere((OwnerBookingItem item) => item.id == bookingId);
    if (index != -1) {
      final OwnerBookingItem current = _mockBookings[index];
      _mockBookings[index] = current.copyWith(
        status: OwnerBookingStatus.checkedIn,
        statusBadgeLabel: 'Đã nhận sân • Đã thu đủ',
        dateAndDepositLabel: 'Thứ 2, 28/12 • Thanh toán đủ',
        depositAmount: current.totalAmount,
        clearRemainingSeconds: true,
      );
    }

    return const QrCheckinResultModel(
      bookingId: 'owner_booking_8492',
      bookingCode: '#8492',
      customerName: 'Nguyễn Minh Tuấn',
      courtAndTimeLabel: 'Sân 2 • 18:00 - 20:00 (28/12/2026)',
      depositNote: 'Đã thu đủ',
      remainingAmount: 0,
      isCheckedIn: true,
    );
  }

  Future<OwnerDashboardStats> fetchDashboardStats() async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải số liệu thống kê lúc này. Vui lòng thử lại.',
      );
    }

    return const OwnerDashboardStats(
      venueName: 'Phú Thọ Arena',
      todayRevenue: 3840000,
      revenueGrowthLabel: '+12% so với hôm qua',
      collectedDeposit: 1920000,
      totalBookings: 18,
      courtCapacityLabel: '85% công suất sân',
      cancelledOrNoShow: 1,
      cancelRateLabel: 'Tỷ lệ 5.5%',
      hourlyOccupancy: <HourlyOccupancyItem>[
        HourlyOccupancyItem(
          timeLabel: '07h',
          occupancyPercent: 40,
          isPeakHour: false,
        ),
        HourlyOccupancyItem(
          timeLabel: '10h',
          occupancyPercent: 20,
          isPeakHour: false,
        ),
        HourlyOccupancyItem(
          timeLabel: '14h',
          occupancyPercent: 35,
          isPeakHour: false,
        ),
        HourlyOccupancyItem(
          timeLabel: '17h',
          occupancyPercent: 80,
          isPeakHour: true,
        ),
        HourlyOccupancyItem(
          timeLabel: '18h',
          occupancyPercent: 100,
          isPeakHour: true,
        ),
        HourlyOccupancyItem(
          timeLabel: '19h',
          occupancyPercent: 90,
          isPeakHour: true,
        ),
        HourlyOccupancyItem(
          timeLabel: '20h',
          occupancyPercent: 80,
          isPeakHour: true,
        ),
      ],
    );
  }
}
