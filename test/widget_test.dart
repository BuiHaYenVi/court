import 'dart:convert';

import 'package:da_ck_ltdd/app.dart';
import 'package:da_ck_ltdd/core/network/api_client.dart';
import 'package:da_ck_ltdd/features/auth/services/auth_service.dart';
import 'package:da_ck_ltdd/features/booking/services/booking_service.dart';
import 'package:da_ck_ltdd/features/my_bookings/services/my_bookings_service.dart';
import 'package:da_ck_ltdd/features/owner_bookings/services/owner_bookings_service.dart';
import 'package:da_ck_ltdd/features/owner_schedule/services/owner_schedule_service.dart';
import 'package:da_ck_ltdd/features/player_home/services/player_home_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

ApiClient _createMockApiClient() {
  final List<Map<String, dynamic>> venues = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'court_phu_tho_arena',
      'slug': 'court_phu_tho_arena',
      'name': 'Sân Cầu Lông Phú Thọ Arena',
      'sportType': 'badminton',
      'district': 'Quận 11',
      'city': 'TP. Hồ Chí Minh',
      'address': '215A Lý Thường Kiệt, P.15, Quận 11, TP.HCM',
      'distanceKm': 1.2,
      'courtSummary': '8 sân thảm Yonex',
      'rating': 4.9,
      'pricePerHour': 110000,
      'imageUrl': 'assets/images/badminton_arena.jpg',
      'amenities': <String>['parking', 'free_wifi', 'drinks', 'racket_rental'],
      'isFavorite': false,
    },
    <String, dynamic>{
      'id': 'court_thao_dien_hub',
      'slug': 'court_thao_dien_hub',
      'name': 'CLB Pickleball Thảo Điền Hub',
      'sportType': 'pickleball',
      'district': 'TP. Thủ Đức',
      'city': 'TP. Hồ Chí Minh',
      'address': '18 Xuân Thủy, Thảo Điền, TP. Thủ Đức, TP.HCM',
      'distanceKm': 2.4,
      'courtSummary': '6 sân mái che',
      'rating': 4.8,
      'pricePerHour': 160000,
      'imageUrl': 'assets/images/pickleball_hub.jpg',
      'amenities': <String>['parking', 'free_wifi', 'drinks', 'racket_rental'],
      'isFavorite': false,
    },
    <String, dynamic>{
      'id': 'court_saigon_star',
      'slug': 'court_saigon_star',
      'name': 'Sân Bóng Đá Saigon Star',
      'sportType': 'football',
      'district': 'Quận 7',
      'city': 'TP. Hồ Chí Minh',
      'address': '45 Nguyễn Thị Thập, Tân Phú, Quận 7, TP.HCM',
      'distanceKm': 3.1,
      'courtSummary': 'Sân 5 & sân 7 người',
      'rating': 4.7,
      'pricePerHour': 320000,
      'imageUrl': 'assets/images/football_star.jpg',
      'amenities': <String>['parking', 'free_wifi', 'drinks', 'ball_rental'],
      'isFavorite': false,
    },
  ];

  final Set<String> favoriteIds = <String>{
    'court_phu_tho_arena',
    'court_thao_dien_hub',
  };

  http.Response jsonRes(int statusCode, Map<String, dynamic> body) {
    return http.Response(
      jsonEncode(body),
      statusCode,
      headers: const <String, String>{
        'content-type': 'application/json; charset=utf-8',
      },
    );
  }

  final List<Map<String, dynamic>> myBookings = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'booking_8492',
      'bookingCode': '#8492',
      'venueId': 'court_phu_tho_arena',
      'courtName': 'Sân Cầu Lông Phú Thọ Arena',
      'timeLabel': 'Thứ 2, 28/12 • Sân 2 • 18:00 - 20:00',
      'playDate': '2026-12-28',
      'slotCount': 1,
      'address': '215A Lý Thường Kiệt, Quận 11, TP.HCM',
      'qrPayload': 'SBCHECKIN-8492',
      'tabStatus': 'upcoming',
      'itemStatus': 'confirmed',
      'depositAmount': 55000,
      'totalAmount': 110000,
    },
    <String, dynamic>{
      'id': 'booking_8501',
      'bookingCode': '#8501',
      'venueId': 'court_thao_dien_hub',
      'courtName': 'CLB Pickleball Thảo Điền Hub',
      'timeLabel': 'Thứ 4, 30/12 • Sân 1 • 19:00 - 20:00',
      'playDate': '2026-12-30',
      'slotCount': 1,
      'address': '18 Xuân Thủy, Thảo Điền, TP. Thủ Đức',
      'qrPayload': '',
      'tabStatus': 'upcoming',
      'itemStatus': 'pending_deposit',
      'depositAmount': 80000,
      'totalAmount': 160000,
    },
  ];

  final MockClient client = MockClient((http.Request request) async {
    final String path = request.url.path;
    final String authHeader = request.headers['authorization'] ?? '';
    final bool isPlayerAuth = authHeader == 'Bearer token_player';
    final bool isOwnerAuth = authHeader == 'Bearer token_owner';

    if (request.method == 'POST' && path.endsWith('/auth/login')) {
      final Map<String, dynamic> body =
          jsonDecode(request.body) as Map<String, dynamic>;
      final String identifier = body['identifier'] as String? ?? '';
      final String password = body['password'] as String? ?? '';

      if (identifier == '0903842190' && password == 'Player@123') {
        return jsonRes(200, <String, dynamic>{
          'accessToken': 'token_player',
          'user': <String, dynamic>{
            'id': 'u_player',
            'fullName': 'Nguyễn Minh Tuấn',
            'phoneNumber': '0903842190',
            'email': 'player@sportbooking.vn',
            'role': 'player',
            'membershipBadge': 'Người chơi • Thành viên',
            'ownerBadge': 'Chủ sân • Đối tác SportBooking',
            'avatarUrl': 'assets/images/user_avatar.jpg',
          },
        });
      }

      if (identifier == '0909111222' && password == 'Owner@123') {
        return jsonRes(200, <String, dynamic>{
          'accessToken': 'token_owner',
          'user': <String, dynamic>{
            'id': 'u_owner',
            'fullName': 'Trần Hoàng Nam',
            'phoneNumber': '0909111222',
            'email': 'owner@sportbooking.vn',
            'role': 'owner',
            'membershipBadge': 'Người chơi • Thành viên',
            'ownerBadge': 'Chủ sân • Đối tác SportBooking',
            'avatarUrl': 'assets/images/user_avatar.jpg',
          },
        });
      }

      return jsonRes(401, <String, dynamic>{
        'code': 'INVALID_CREDENTIALS',
        'message': 'Sai thông tin đăng nhập hoặc mật khẩu.',
      });
    }

    if (request.method == 'GET' && path.endsWith('/venues')) {
      final String sport = request.url.queryParameters['sport'] ?? '';
      final String query = (request.url.queryParameters['q'] ?? '').toLowerCase();

      final List<Map<String, dynamic>> filtered = venues.where((Map<String, dynamic> v) {
        if (sport.isNotEmpty && sport != 'all' && v['sportType'] != sport) {
          return false;
        }
        if (query.isNotEmpty) {
          final String searchable =
              '${v['name']} ${v['sportType']} ${v['district']} ${v['courtSummary']}'
                  .toLowerCase();
          return searchable.contains(query);
        }
        return true;
      }).map((Map<String, dynamic> v) {
        return <String, dynamic>{
          ...v,
          'isFavorite': isPlayerAuth && favoriteIds.contains(v['id']),
        };
      }).toList();

      return jsonRes(200, <String, dynamic>{
        'venues': filtered,
        'total': filtered.length,
      });
    }

    final RegExp favoriteRegex = RegExp(r'/venues/([^/]+)/favorite$');
    final RegExpMatch? favMatch = favoriteRegex.firstMatch(path);
    if (request.method == 'POST' && favMatch != null) {
      if (!isPlayerAuth && !isOwnerAuth) {
        return jsonRes(401, <String, dynamic>{
          'code': 'UNAUTHORIZED',
          'message': 'Vui lòng đăng nhập để thực hiện thao tác này.',
        });
      }
      if (isOwnerAuth) {
        return jsonRes(403, <String, dynamic>{
          'code': 'FORBIDDEN',
          'message': 'Bạn không có quyền truy cập chức năng này.',
        });
      }
      final String venueId = favMatch.group(1)!;
      final bool nextFav = !favoriteIds.contains(venueId);
      if (nextFav) {
        favoriteIds.add(venueId);
      } else {
        favoriteIds.remove(venueId);
      }
      return jsonRes(200, <String, dynamic>{
        'venueId': venueId,
        'isFavorite': nextFav,
      });
    }

    final RegExp availRegex = RegExp(r'/venues/([^/]+)/availability$');
    final RegExpMatch? availMatch = availRegex.firstMatch(path);
    if (request.method == 'GET' && availMatch != null) {
      final String venueId = availMatch.group(1)!;
      final Map<String, dynamic> venue = venues.firstWhere(
        (Map<String, dynamic> v) => v['id'] == venueId,
        orElse: () => venues.first,
      );
      final String dateId = request.url.queryParameters['date'] ?? '2026-12-30';
      final int price = venue['pricePerHour'] as int;

      final List<Map<String, dynamic>> slots = <Map<String, dynamic>>[];
      for (final String courtName in const <String>['Sân 1', 'Sân 2', 'Sân 3']) {
        for (final String timeLabel in const <String>['17:00', '18:00', '19:00', '20:00']) {
          final String status = (courtName == 'Sân 1' && timeLabel == '18:00')
              ? 'booked'
              : ((courtName == 'Sân 2' && timeLabel == '19:00')
                  ? 'holding'
                  : 'available');
          slots.add(<String, dynamic>{
            'id': '${dateId}_${courtName}_$timeLabel',
            'courtId': 'court_id_$courtName',
            'courtName': courtName,
            'timeLabel': timeLabel,
            'startHour': int.parse(timeLabel.split(':').first),
            'price': price,
            'status': status,
          });
        }
      }

      return jsonRes(200, <String, dynamic>{
        'venueId': venueId,
        'date': dateId,
        'pricePerHour': price,
        'slots': slots,
      });
    }

    if (request.method == 'POST' && path.endsWith('/bookings/hold')) {
      if (!isPlayerAuth) {
        return jsonRes(401, <String, dynamic>{
          'code': 'UNAUTHORIZED',
          'message': 'Vui lòng đăng nhập để thực hiện thao tác này.',
        });
      }
      final DateTime expiresAt =
          DateTime.now().toUtc().add(const Duration(minutes: 10));
      return jsonRes(201, <String, dynamic>{
        'bookingId': 'booking_mock_1',
        'bookingCode': 'SB8F3A21',
        'courtName': 'Sân Cầu Lông Phú Thọ Arena',
        'sportType': 'badminton',
        'playDateLabel': 'Thứ 3, 29/12/2026',
        'courtAndTimeLabel': 'Sân 1 • 17:00 - 18:00',
        'totalPrice': 110000,
        'depositAmount': 55000,
        'bankBin': '970422',
        'bankName': 'MB Bank (Quân Đội)',
        'accountHolder': 'SPORTBOOKING',
        'accountNumber': '0901234567',
        'transferContent': 'SB8F3A21',
        'vietQrUrl': '',
        'expiresAt': expiresAt.toIso8601String(),
        'remainingSeconds': 600,
        'paymentStatus': 'pending',
        'bookingStatus': 'holding',
      });
    }

    if (request.method == 'GET' && path.endsWith('/bookings/me')) {
      return jsonRes(200, <String, dynamic>{
        'bookings': myBookings,
        'total': myBookings.length,
      });
    }

    final RegExp cancelRegex = RegExp(r'/bookings/([^/]+)/cancel$');
    final RegExpMatch? cancelMatch = cancelRegex.firstMatch(path);
    if (request.method == 'POST' && cancelMatch != null) {
      final String bookingId = cancelMatch.group(1)!;
      final int idx = myBookings.indexWhere(
        (Map<String, dynamic> b) => b['id'] == bookingId,
      );
      final Map<String, dynamic> updated = <String, dynamic>{
        ...myBookings[idx],
        'tabStatus': 'cancelled',
        'itemStatus': 'cancelled',
      };
      myBookings[idx] = updated;
      return jsonRes(200, <String, dynamic>{
        'booking': updated,
        'refund': <String, dynamic>{
          'policyCode': 'REFUND_48H_PLUS',
          'policyName': 'Hủy trước 48 giờ trở lên',
          'hoursBefore': 50.0,
          'refundPercent': 100,
          'refundAmount': updated['depositAmount'],
        },
      });
    }

    final RegExp paymentStatusRegex =
        RegExp(r'/bookings/([^/]+)/payment-status$');
    final RegExpMatch? statusMatch = paymentStatusRegex.firstMatch(path);
    if (request.method == 'GET' && statusMatch != null) {
      return jsonRes(200, <String, dynamic>{
        'bookingId': statusMatch.group(1)!,
        'bookingCode': 'SB8F3A21',
        'status': 'holding',
        'totalPrice': 110000,
        'depositAmount': 55000,
        'expiresAt': DateTime.now()
            .toUtc()
            .add(const Duration(minutes: 10))
            .toIso8601String(),
        'remainingSeconds': 600,
      });
    }

    if (request.method == 'GET' && path.endsWith('/owner/venues')) {
      return jsonRes(200, <String, dynamic>{
        'venues': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'v_phu_tho',
            'slug': 'court_phu_tho_arena',
            'name': 'Sân Cầu Lông Phú Thọ Arena',
            'sportType': 'badminton',
          },
        ],
        'total': 1,
      });
    }

    if (request.method == 'GET' && path.endsWith('/owner/schedule')) {
      return jsonRes(200, <String, dynamic>{
        'venueId': 'v_phu_tho',
        'venueName': 'Sân Cầu Lông Phú Thọ Arena',
        'date': request.url.queryParameters['date'] ?? '2026-12-30',
        'timeRangeLabel': '06:00 - 22:00',
        'totalSessionsToday': 1,
        'slots': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 's1',
            'courtId': 'c1',
            'courtName': 'Sân 1',
            'timeLabel': '17:00',
            'startHour': 17,
            'status': 'available',
          },
        ],
      });
    }

    if (request.method == 'GET' && path.endsWith('/owner/stats')) {
      return jsonRes(200, <String, dynamic>{
        'venueId': 'v_phu_tho',
        'venueName': 'Sân Cầu Lông Phú Thọ Arena',
        'range': request.url.queryParameters['range'] ?? 'week',
        'startDate': '2026-12-28',
        'endDate': '2027-01-03',
        'totalBookings': 18,
        'confirmedCount': 10,
        'checkedInCount': 7,
        'cancelledCount': 1,
        'grossDeposit': 1920000,
        'refundedAmount': 0,
        'netRevenue': 1920000,
        'occupiedSlots': 20,
        'totalCapacitySlots': 100,
        'occupancyRate': 20.0,
      });
    }

    final RegExp detailRegex = RegExp(r'/venues/([^/]+)$');
    final RegExpMatch? detailMatch = detailRegex.firstMatch(path);
    if (request.method == 'GET' && detailMatch != null) {
      final String venueId = detailMatch.group(1)!;
      final Map<String, dynamic> venue = venues.firstWhere(
        (Map<String, dynamic> v) => v['id'] == venueId,
        orElse: () => venues.first,
      );
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final List<Map<String, dynamic>> dates = List<Map<String, dynamic>>.generate(
        7,
        (int i) {
          final DateTime date = today.add(Duration(days: i));
          final String id =
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
          return <String, dynamic>{
            'id': id,
            'weekdayLabel': 'T${date.weekday + 1 > 7 ? 'CN' : date.weekday + 1}',
            'dayLabel': date.day.toString().padLeft(2, '0'),
            'monthYearLabel': 'Tháng ${date.month}, ${date.year}',
          };
        },
      );

      return jsonRes(200, <String, dynamic>{
        'venue': <String, dynamic>{
          ...venue,
          'isFavorite': isPlayerAuth && favoriteIds.contains(venue['id']),
          'availableDates': dates,
        },
      });
    }

    return jsonRes(404, <String, dynamic>{
      'code': 'NOT_FOUND',
      'message': 'Endpoint không tồn tại.',
    });
  });

  return ApiClient(client: client);
}

Future<void> _loginFromProfile(
  WidgetTester tester, {
  required String demoButtonLabel,
}) async {
  await tester.tap(find.text('Hồ sơ'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(demoButtonLabel));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders Player Home screen in Guest Mode with 3 courts and 110k price', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = _createMockApiClient();

    await tester.pumpWidget(
      SportBookingApp(
        authService: AuthService(apiClient: apiClient),
        playerHomeService: PlayerHomeService(apiClient: apiClient),
        bookingService: BookingService(apiClient: apiClient, mockDelay: Duration.zero),
      ),
    );
    await tester.pumpAndSettle();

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
  });

  testWidgets('filters courts by sport chip and handles empty search state', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = _createMockApiClient();

    await tester.pumpWidget(
      SportBookingApp(
        authService: AuthService(apiClient: apiClient),
        playerHomeService: PlayerHomeService(apiClient: apiClient),
      ),
    );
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

  testWidgets('blocks guest on protected tabs and opens LoginScreen', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = _createMockApiClient();

    await tester.pumpWidget(
      SportBookingApp(
        authService: AuthService(apiClient: apiClient),
        playerHomeService: PlayerHomeService(apiClient: apiClient),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lịch của tôi'));
    await tester.pumpAndSettle();
    expect(find.text('Chào mừng trở lại SportBooking'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn đang xem ở chế độ Khách'), findsOneWidget);
  });

  testWidgets('shows error view with retry when PlayerHomeService fails', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = _createMockApiClient();

    await tester.pumpWidget(
      SportBookingApp(
        authService: AuthService(apiClient: apiClient),
        playerHomeService: PlayerHomeService(
          apiClient: apiClient,
          simulateError: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('logs in as Owner and logs out back to Guest Mode', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = _createMockApiClient();

    await tester.pumpWidget(
      SportBookingApp(
        authService: AuthService(apiClient: apiClient),
        playerHomeService: PlayerHomeService(apiClient: apiClient),
        ownerScheduleService: OwnerScheduleService(
          apiClient: apiClient,
          mockDelay: Duration.zero,
        ),
        ownerBookingsService: OwnerBookingsService(
          apiClient: apiClient,
          mockDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _loginFromProfile(tester, demoButtonLabel: 'Owner');

    expect(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Lịch sân'),
      ),
      findsOneWidget,
    );
    expect(find.text('Đơn đặt'), findsOneWidget);
    expect(find.text('Quét QR'), findsOneWidget);
    expect(find.text('Thống kê'), findsOneWidget);

    await tester.tap(find.text('Thống kê'));
    await tester.pumpAndSettle();

    expect(find.text('Đăng xuất'), findsOneWidget);
    expect(find.text('Doanh thu thực'), findsOneWidget);
    expect(find.text('1.920.000đ'), findsNWidgets(2));

    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();

    expect(find.text('Sân nổi bật gần bạn'), findsOneWidget);
    expect(find.text('Trang chủ'), findsOneWidget);
  });

  testWidgets('opens CourtDetailScreen with 110k price and guards booking for guest', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = _createMockApiClient();

    await tester.pumpWidget(
      SportBookingApp(
        authService: AuthService(apiClient: apiClient),
        playerHomeService: PlayerHomeService(apiClient: apiClient),
        bookingService: BookingService(
          apiClient: apiClient,
          mockDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đặt ngay').first);
    await tester.pumpAndSettle();

    expect(find.text('Sân Cầu Lông Phú Thọ Arena'), findsOneWidget);
    expect(find.text('110.000đ / giờ'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('110k').first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('110k').first);
    await tester.pumpAndSettle();

    expect(find.text('Đã chọn 1 khung giờ'), findsOneWidget);
    expect(find.text('110.000đ'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục đặt sân'));
    await tester.pumpAndSettle();

    expect(find.text('Chào mừng trở lại SportBooking'), findsOneWidget);

    await tester.tap(find.text('Player'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    expect(find.text('Tôi hiểu và tiếp tục đặt sân'), findsOneWidget);
    await tester.tap(find.text('Tôi hiểu và tiếp tục đặt sân'));
    await tester.pumpAndSettle();

    expect(find.text('Thanh toán giữ sân'), findsOneWidget);
  });

  testWidgets('renders MyBookingsScreen after Player login and handles cancel flow', (
    WidgetTester tester,
  ) async {
    final ApiClient apiClient = _createMockApiClient();

    await tester.pumpWidget(
      SportBookingApp(
        authService: AuthService(apiClient: apiClient),
        playerHomeService: PlayerHomeService(apiClient: apiClient),
        myBookingsService: MyBookingsService(
          apiClient: apiClient,
          mockDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _loginFromProfile(tester, demoButtonLabel: 'Player');

    await tester.tap(find.text('Lịch của tôi'));
    await tester.pumpAndSettle();

    expect(find.text('2 lịch sắp tới'), findsOneWidget);
    expect(find.text('#8492'), findsOneWidget);

    await tester.tap(find.text('Xem mã QR Check-in').first);
    await tester.pumpAndSettle();
    expect(find.text('Vé QR Check-in'), findsOneWidget);

    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hủy / Đổi lịch').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xác nhận hủy lịch'));
    await tester.pumpAndSettle();

    expect(find.text('1 lịch sắp tới'), findsOneWidget);
  });

  testWidgets('copies transfer info on BookingPaymentScreen', (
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

    final ApiClient apiClient = _createMockApiClient();

    await tester.pumpWidget(
      SportBookingApp(
        authService: AuthService(apiClient: apiClient),
        playerHomeService: PlayerHomeService(apiClient: apiClient),
        bookingService: BookingService(
          apiClient: apiClient,
          mockDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _loginFromProfile(tester, demoButtonLabel: 'Player');
    await tester.tap(find.text('Trang chủ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đặt ngay').first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('110k').first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('110k').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếp tục đặt sân'));
    await tester.pumpAndSettle();

    expect(find.text('Tôi hiểu và tiếp tục đặt sân'), findsOneWidget);
    await tester.tap(find.text('Tôi hiểu và tiếp tục đặt sân'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('0901234567'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sao chép').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sao chép').first);
    await tester.pumpAndSettle();

    expect(copiedText, '0901234567');
  });
}
