import 'package:da_ck_ltdd/app.dart';
import 'package:da_ck_ltdd/core/network/api_client.dart';
import 'package:da_ck_ltdd/features/booking/services/booking_service.dart';
import 'package:da_ck_ltdd/features/my_bookings/services/my_bookings_service.dart';
import 'package:da_ck_ltdd/features/owner_bookings/services/owner_bookings_service.dart';
import 'package:da_ck_ltdd/features/owner_schedule/services/owner_schedule_service.dart';
import 'package:da_ck_ltdd/features/player_home/services/player_home_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders Player Home screen with 3 sample courts and 4 tabs', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService service = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(SportBookingApp(playerHomeService: service));
    await tester.pumpAndSettle();

    expect(find.text('Khu vực hiện tại'), findsOneWidget);
    expect(find.text('TP. Hồ Chí Minh'), findsOneWidget);
    expect(find.text('Sân nổi bật gần bạn'), findsOneWidget);
    expect(find.text('3 cụm sân'), findsOneWidget);
    expect(find.text('Sân Cầu Lông Phú Thọ Arena'), findsOneWidget);
    expect(find.text('110.000đ/giờ'), findsOneWidget);
    expect(find.text('CLB Pickleball Thảo Điền Hub'), findsOneWidget);
    expect(find.text('160.000đ/giờ'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sân Bóng Đá Saigon Star'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sân Bóng Đá Saigon Star'), findsOneWidget);
    expect(find.text('320.000đ/giờ'), findsOneWidget);

    expect(find.text('Trang chủ'), findsOneWidget);
    expect(find.text('Lịch của tôi'), findsOneWidget);
    expect(find.text('Yêu thích'), findsOneWidget);
    expect(find.text('Hồ sơ'), findsOneWidget);
  });

  testWidgets('filters courts by sport chip and handles empty search state', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService service = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(SportBookingApp(playerHomeService: service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pickleball').first);
    await tester.pumpAndSettle();

    expect(find.text('1 cụm sân'), findsOneWidget);
    expect(find.text('CLB Pickleball Thảo Điền Hub'), findsOneWidget);
    expect(find.text('Sân Cầu Lông Phú Thọ Arena'), findsNothing);

    await tester.enterText(find.byType(TextField), 'khong ton tai');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Không tìm thấy cụm sân phù hợp'), findsOneWidget);
    expect(find.text('Đặt lại bộ lọc'), findsOneWidget);

    await tester.tap(find.text('Đặt lại bộ lọc'));
    await tester.pumpAndSettle();

    expect(find.text('3 cụm sân'), findsOneWidget);
  });

  testWidgets('shows error view with retry button when service fails', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService failingService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
      simulateError: true,
    );

    await tester.pumpWidget(SportBookingApp(playerHomeService: failingService));
    await tester.pumpAndSettle();

    expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('switches between Player and Owner navigation shells cleanly', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService service = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService ownerScheduleService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: service,
        ownerScheduleService: ownerScheduleService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();

    expect(find.text('Chuyển sang chế độ Chủ sân'), findsOneWidget);

    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    expect(find.text('Lịch sân'), findsOneWidget);
    expect(find.text('Đơn đặt'), findsOneWidget);
    expect(find.text('Quét QR'), findsOneWidget);
    expect(find.text('Thống kê'), findsOneWidget);
    expect(find.text('Trang chủ'), findsNothing);
  });

  testWidgets('toggles favorite state on court card and reflects in favorites tab', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService service = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(SportBookingApp(playerHomeService: service));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.favorite_rounded).first);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    await tester.tap(find.text('Yêu thích'));
    await tester.pumpAndSettle();

    expect(find.text('CLB Pickleball Thảo Điền Hub'), findsOneWidget);
    expect(find.text('Sân Cầu Lông Phú Thọ Arena'), findsNothing);
  });

  testWidgets('navigates to CourtDetailScreen and updates time slot selection', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final BookingService bookingService = BookingService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        bookingService: bookingService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đặt ngay').first);
    await tester.pumpAndSettle();

    expect(find.text('Sân Cầu Lông Phú Thọ Arena'), findsOneWidget);
    expect(
      find.text('215A Lý Thường Kiệt, P.15, Quận 11, TP.HCM'),
      findsOneWidget,
    );
    expect(find.text('Bãi giữ xe'), findsOneWidget);
    expect(find.text('Wifi miễn phí'), findsOneWidget);
    expect(find.text('Nước uống'), findsOneWidget);
    expect(find.text('Thuê vợt'), findsOneWidget);
    expect(find.text('Chọn ngày chơi'), findsOneWidget);
    expect(find.text('Tháng 12, 2026'), findsOneWidget);
    expect(find.text('Chọn khung giờ'), findsOneWidget);
    expect(find.text('120.000đ / giờ'), findsOneWidget);
    expect(find.text('Đã chọn 2 khung giờ'), findsOneWidget);
    expect(find.text('240.000đ'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sân 3'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đang giữ').last);
    await tester.pumpAndSettle();
    expect(find.text('Đã chọn 2 khung giờ'), findsOneWidget);

    await tester.tap(find.text('Đã đặt').last);
    await tester.pumpAndSettle();
    expect(find.text('Đã chọn 2 khung giờ'), findsOneWidget);

    await tester.tap(find.text('120k').first);
    await tester.pumpAndSettle();
    expect(find.text('Đã chọn 3 khung giờ'), findsOneWidget);
    expect(find.text('360.000đ'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('T3'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('T3'));
    await tester.pumpAndSettle();

    expect(find.text('Đã chọn 0 khung giờ'), findsOneWidget);
    expect(find.text('0đ'), findsOneWidget);

    final ElevatedButton continueButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Tiếp tục đặt sân'),
    );
    expect(continueButton.onPressed, isNull);
  });

  testWidgets('shows error state with retry on CourtDetailScreen when service fails', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final BookingService failingBookingService = BookingService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
      simulateError: true,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        bookingService: failingBookingService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sân Cầu Lông Phú Thọ Arena'));
    await tester.pumpAndSettle();

    expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('navigates to BookingPaymentScreen with countdown, VietQR, copy, policy, and webhook confirm', (
    WidgetTester tester,
  ) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall methodCall) async {
        if (methodCall.method == 'Clipboard.setData') {
          final Map<Object?, Object?> args =
              methodCall.arguments as Map<Object?, Object?>;
          copiedText = args['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final BookingService bookingService = BookingService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        bookingService: bookingService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đặt ngay').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tiếp tục đặt sân'));
    await tester.pumpAndSettle();

    expect(find.text('Thanh toán giữ sân'), findsOneWidget);
    expect(find.text('Đang giữ chỗ'), findsOneWidget);
    expect(find.text('09 : 38'), findsOneWidget);
    expect(find.text('Sân Cầu Lông Phú Thọ Arena'), findsOneWidget);
    expect(find.text('Mã đơn: ONTO-8492'), findsOneWidget);
    expect(find.text('Cầu lông'), findsOneWidget);
    expect(find.text('Thứ 2, 28/12/2026'), findsOneWidget);
    expect(find.text('Sân 2 • 18:00 - 20:00'), findsOneWidget);
    expect(find.text('Tổng tiền sân: 240.000đ'), findsOneWidget);
    expect(find.text('120.000đ'), findsOneWidget);
    expect(find.text('Chuyển khoản nhanh VietQR'), findsOneWidget);
    expect(find.text('Napas 24/7'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('09 : 37'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Chính sách hủy & hoàn tiền'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('MB Bank (Quân Đội)'), findsOneWidget);
    expect(find.text('ONTO SPORTS'), findsOneWidget);
    expect(find.text('0901234567'), findsOneWidget);
    expect(find.text('ONTO8492'), findsOneWidget);
    expect(find.text('Hoàn 100%'), findsOneWidget);
    expect(find.text('Hoàn 70%'), findsOneWidget);
    expect(find.text('Hoàn 0%'), findsOneWidget);

    await tester.ensureVisible(find.text('Sao chép').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sao chép').first);
    await tester.pumpAndSettle();
    expect(copiedText, '0901234567');
    expect(find.text('Đã sao chép số tài khoản'), findsOneWidget);

    await tester.ensureVisible(find.text('Chính sách hủy & hoàn tiền'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chính sách hủy & hoàn tiền'));
    await tester.pumpAndSettle();

    final Finder webhookBanner = find.text(
      'Đang chờ hệ thống tự động xác nhận chuyển khoản (10–30 giây)',
    );
    await tester.ensureVisible(webhookBanner);
    await tester.pumpAndSettle();
    await tester.tap(webhookBanner);
    await tester.pumpAndSettle();

    expect(
      find.text('Hệ thống đã tự động xác nhận thanh toán thành công!'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Chọn khung giờ'), findsOneWidget);
  });

  testWidgets('renders MyBookingsScreen with 2 upcoming cards, QR modal, tabs, and cancel flow', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final MyBookingsService myBookingsService = MyBookingsService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        myBookingsService: myBookingsService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lịch của tôi'));
    await tester.pumpAndSettle();

    expect(find.text('2 lịch sắp tới'), findsOneWidget);
    expect(find.text('Sắp tới'), findsOneWidget);
    expect(find.text('Hoàn thành'), findsOneWidget);
    expect(find.text('Đã hủy'), findsOneWidget);
    expect(find.text('#8492'), findsOneWidget);
    expect(find.text('Đã xác nhận • Cọc 50%'), findsOneWidget);
    expect(find.text('#8501'), findsOneWidget);
    expect(find.text('Chờ thanh toán cọc'), findsOneWidget);

    await tester.tap(find.text('Xem mã QR Check-in').first);
    await tester.pumpAndSettle();

    expect(find.text('Vé QR Check-in'), findsOneWidget);
    expect(find.text('ONTO-CHECKIN-8492-PHUTHO'), findsOneWidget);

    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hoàn thành'));
    await tester.pumpAndSettle();

    expect(find.text('#8415'), findsOneWidget);
    expect(find.text('Hủy / Đổi lịch'), findsNothing);

    await tester.tap(find.text('Sắp tới'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hủy / Đổi lịch').first);
    await tester.pumpAndSettle();

    expect(find.text('Chính sách hoàn tiền bậc thang'), findsOneWidget);
    expect(find.text('Hoàn 100%'), findsOneWidget);
    expect(find.text('Hoàn 70%'), findsOneWidget);
    expect(find.text('Hoàn 0%'), findsOneWidget);

    await tester.tap(find.text('Xác nhận hủy lịch'));
    await tester.pumpAndSettle();

    expect(find.text('1 lịch sắp tới'), findsOneWidget);
    expect(find.text('#8492'), findsNothing);

    await tester.tap(find.text('Đã hủy'));
    await tester.pumpAndSettle();
    expect(find.text('#8492'), findsOneWidget);
  });

  testWidgets('shows error state with retry on MyBookingsScreen when service fails', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final MyBookingsService failingService = MyBookingsService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
      simulateError: true,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        myBookingsService: failingService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lịch của tôi'));
    await tester.pumpAndSettle();

    expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('renders ProfileScreen with user info, 2 favorites, notification switches, and role switcher', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final BookingService bookingService = BookingService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        bookingService: bookingService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();

    expect(find.text('Nguyễn Minh Tuấn'), findsOneWidget);
    expect(find.text('0903 842 190 • minhtuan@onto.vn'), findsOneWidget);
    expect(find.text('Người chơi • Hạng Bạc'), findsOneWidget);
    expect(find.text('Chuyển sang chế độ Chủ sân'), findsOneWidget);
    expect(find.text('Quản lý lịch đặt, giá sân & doanh thu'), findsOneWidget);
    expect(find.text('Sân yêu thích đã lưu'), findsOneWidget);
    expect(find.text('2 sân'), findsOneWidget);
    expect(find.text('CLB Pickleball Thảo Điền Hub'), findsOneWidget);
    expect(find.text('TP. Thủ Đức • Từ 160.000đ/giờ'), findsOneWidget);
    expect(find.text('Sân Cầu Lông Phú Thọ Arena'), findsOneWidget);
    expect(find.text('Quận 11 • Từ 110.000đ/giờ'), findsOneWidget);
    expect(find.text('Cài đặt thông báo'), findsOneWidget);
    expect(find.text('Nhắc lịch trước 1 giờ'), findsOneWidget);
    expect(find.text('Ưu đãi khung giờ vàng'), findsOneWidget);

    final List<Switch> switchesBefore =
        tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switchesBefore.length, 2);
    expect(switchesBefore[0].value, isTrue);
    expect(switchesBefore[1].value, isFalse);

    await tester.ensureVisible(find.byType(Switch).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();

    final List<Switch> switchesAfter =
        tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switchesAfter[1].value, isTrue);

    await tester.ensureVisible(find.text('Sân Cầu Lông Phú Thọ Arena'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sân Cầu Lông Phú Thọ Arena'));
    await tester.pumpAndSettle();

    expect(find.text('Chọn khung giờ'), findsOneWidget);
  });

  testWidgets('renders OwnerScheduleScreen with 4x3 live grid, countdown, date arrows, and lock slot sheet', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService ownerScheduleService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        ownerScheduleService: ownerScheduleService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    expect(find.text('Chế độ Chủ sân'), findsOneWidget);
    expect(find.text('Phú Thọ Arena'), findsOneWidget);
    expect(find.text('Hôm nay: 18 ca • 4 trống'), findsOneWidget);
    expect(find.text('Thứ 2, 28/12/2026'), findsOneWidget);
    expect(find.text('Trạng thái sân theo giờ'), findsOneWidget);
    expect(find.text('17:00 - 21:00'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Anh Khoa'), findsOneWidget);
    expect(find.text('08:12'), findsOneWidget);
    expect(find.text('CLB Q.11'), findsOneWidget);
    expect(find.text('Q. Bảo'), findsOneWidget);
    expect(find.text('04:39'), findsOneWidget);
    expect(find.text('Khóa giờ / Tạo lịch cố định'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('08:11'), findsOneWidget);
    expect(find.text('04:38'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Thứ 3, 29/12/2026'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Thứ 2, 28/12/2026'), findsOneWidget);

    await tester.tap(find.text('Trống').at(1));
    await tester.pumpAndSettle();

    expect(find.text('Xác nhận khóa giờ'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Anh Minh');
    await tester.tap(find.text('Xác nhận khóa giờ'));
    await tester.pumpAndSettle();

    expect(find.text('Hôm nay: 19 ca • 3 trống'), findsOneWidget);
    expect(find.text('Anh Minh'), findsOneWidget);
  });

  testWidgets('shows error state with retry on OwnerScheduleScreen when service fails', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService failingOwnerService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
      simulateError: true,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        ownerScheduleService: failingOwnerService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('renders OwnerBookingsScreen with 3 bookings, countdown, filter chips, confirm, and cancel/refund flow', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService ownerScheduleService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerBookingsService ownerBookingsService = OwnerBookingsService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        ownerScheduleService: ownerScheduleService,
        ownerBookingsService: ownerBookingsService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đơn đặt'));
    await tester.pumpAndSettle();

    expect(find.text('Quản lý đơn đặt'), findsOneWidget);
    expect(find.text('3 đơn'), findsOneWidget);
    expect(find.text('#8492'), findsOneWidget);
    expect(find.text('Đã cọc VietQR tự động'), findsOneWidget);
    expect(find.text('Nguyễn Minh Tuấn'), findsOneWidget);
    expect(find.text('240.000đ'), findsOneWidget);
    expect(find.text('#8504'), findsOneWidget);
    expect(find.text('Chờ cọc VietQR • 08:12'), findsOneWidget);
    expect(find.text('Trần Quốc Bảo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Chờ cọc VietQR • 08:11'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Lê Thị Minh Anh'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('#8479'), findsOneWidget);
    expect(find.text('Đã nhận sân • Đã thu đủ'), findsOneWidget);

    await tester.tap(find.text('Chờ cọc'));
    await tester.pumpAndSettle();

    expect(find.text('1 đơn'), findsOneWidget);
    expect(find.text('#8504'), findsOneWidget);
    expect(find.text('#8492'), findsNothing);

    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();

    expect(find.text('0 đơn'), findsOneWidget);
    expect(find.text('Không có đơn đặt phù hợp'), findsOneWidget);

    await tester.tap(find.text('Xem tất cả đơn'));
    await tester.pumpAndSettle();
    expect(find.text('3 đơn'), findsOneWidget);

    await tester.tap(find.text('Hủy / Hoàn tiền').first);
    await tester.pumpAndSettle();

    expect(find.text('Xác nhận hủy / hoàn tiền (#8492)'), findsOneWidget);
    await tester.tap(find.text('Xác nhận hủy'));
    await tester.pumpAndSettle();

    expect(find.text('Đã hủy • Đã xử lý hoàn tiền'), findsOneWidget);
  });

  testWidgets('shows error state with retry on OwnerBookingsScreen when service fails', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService ownerScheduleService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerBookingsService failingBookingsService = OwnerBookingsService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
      simulateError: true,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        ownerScheduleService: ownerScheduleService,
        ownerBookingsService: failingBookingsService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đơn đặt'));
    await tester.pumpAndSettle();

    expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('renders OwnerQrScannerScreen with torch toggle, preview card, check-in confirmation, and rescan', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService ownerScheduleService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerBookingsService ownerBookingsService = OwnerBookingsService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        ownerScheduleService: ownerScheduleService,
        ownerBookingsService: ownerBookingsService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quét QR'));
    await tester.pumpAndSettle();

    expect(find.text('Chủ sân • Check-in nhanh'), findsOneWidget);
    expect(find.text('Quét mã QR khách'), findsOneWidget);
    expect(find.text('Đèn flash'), findsOneWidget);
    expect(
      find.text('Đưa mã QR trên điện thoại khách vào khung quét'),
      findsOneWidget,
    );
    expect(find.text('Quét thành công • #8492'), findsOneWidget);
    expect(find.text('Đã cọc 50%'), findsOneWidget);
    expect(find.text('Nguyễn Minh Tuấn'), findsOneWidget);
    expect(find.text('Sân 2 • 18:00 - 20:00 (28/12/2026)'), findsOneWidget);
    expect(find.text('Cần thu thêm tại sân'), findsOneWidget);
    expect(find.text('120.000đ'), findsOneWidget);
    expect(find.text('Xác nhận nhận sân'), findsOneWidget);

    await tester.tap(find.text('Đèn flash'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.flashlight_on_rounded), findsOneWidget);

    await tester.tap(find.text('Xác nhận nhận sân'));
    await tester.pumpAndSettle();

    expect(find.text('Check-in thành công'), findsOneWidget);
    expect(find.text('Đã nhận sân • #8492'), findsOneWidget);
    expect(find.text('Đã thu đủ'), findsNWidgets(2));
    expect(find.text('Quét mã tiếp theo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quét mã tiếp theo'));
    await tester.pump();
    expect(find.text('Giả lập quét mã QR (#8492)'), findsOneWidget);

    await tester.tap(find.text('Giả lập quét mã QR (#8492)'));
    await tester.pumpAndSettle();
    expect(find.text('Đã nhận sân • #8492'), findsOneWidget);
  });

  testWidgets('shows error view with retry on OwnerQrScannerScreen when QR lookup fails', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService ownerScheduleService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerBookingsService failingService = OwnerBookingsService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
      simulateError: true,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        ownerScheduleService: ownerScheduleService,
        ownerBookingsService: failingService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quét QR'));
    await tester.pumpAndSettle();

    expect(find.text('Không thể đọc mã QR'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('renders OwnerStatsScreen with 4 KPI cards, hourly bar chart, and role switch back to Player', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService ownerScheduleService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerBookingsService ownerBookingsService = OwnerBookingsService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        ownerScheduleService: ownerScheduleService,
        ownerBookingsService: ownerBookingsService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thống kê'));
    await tester.pumpAndSettle();

    expect(find.text('Phú Thọ Arena'), findsOneWidget);
    expect(find.text('Chuyển về chế độ Người chơi'), findsOneWidget);
    expect(find.text('Doanh thu hôm nay'), findsOneWidget);
    expect(find.text('3.840.000đ'), findsOneWidget);
    expect(find.text('+12% so với hôm qua'), findsOneWidget);
    expect(find.text('Tiền cọc đã thu'), findsOneWidget);
    expect(find.text('1.920.000đ'), findsOneWidget);
    expect(find.text('VietQR tự động'), findsOneWidget);
    expect(find.text('Tổng ca đặt'), findsOneWidget);
    expect(find.text('18 ca'), findsOneWidget);
    expect(find.text('85% công suất sân'), findsOneWidget);
    expect(find.text('Ca hủy / No-show'), findsOneWidget);
    expect(find.text('1 ca'), findsOneWidget);
    expect(find.text('Tỷ lệ 5.5%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('20h'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    expect(find.text('Tỷ lệ lấp đầy theo giờ'), findsOneWidget);
    expect(find.text('Hôm nay'), findsOneWidget);
    expect(find.text('Giờ cao điểm'), findsOneWidget);
    expect(find.text('Giờ bình thường'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('35%'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text('07h'), findsOneWidget);
    expect(find.text('18h'), findsOneWidget);
    expect(find.text('20h'), findsOneWidget);

    await tester.tap(find.text('Chuyển về chế độ Người chơi'));
    await tester.pumpAndSettle();

    expect(find.text('Trang chủ'), findsOneWidget);
    expect(find.text('Lịch của tôi'), findsOneWidget);
    expect(find.text('Yêu thích'), findsOneWidget);
    expect(find.text('Hồ sơ'), findsOneWidget);
    expect(find.text('Sân nổi bật gần bạn'), findsOneWidget);
  });

  testWidgets('shows error state with retry on OwnerStatsScreen when service fails', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = ApiClient();
    final PlayerHomeService homeService = PlayerHomeService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerScheduleService ownerScheduleService = OwnerScheduleService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
    );
    final OwnerBookingsService failingService = OwnerBookingsService(
      apiClient: apiClient,
      mockDelay: Duration.zero,
      simulateError: true,
    );

    await tester.pumpWidget(
      SportBookingApp(
        playerHomeService: homeService,
        ownerScheduleService: ownerScheduleService,
        ownerBookingsService: failingService,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang chế độ Chủ sân'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thống kê'));
    await tester.pumpAndSettle();

    expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
