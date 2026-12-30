import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/user_role.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/admin_navigation_shell.dart';
import 'core/widgets/owner_navigation_shell.dart';
import 'core/widgets/player_navigation_shell.dart';
import 'features/admin/providers/admin_provider.dart';
import 'features/admin/services/admin_service.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/services/auth_service.dart';
import 'features/booking/providers/booking_payment_provider.dart';
import 'features/booking/providers/booking_provider.dart';
import 'features/booking/services/booking_service.dart';
import 'features/my_bookings/providers/my_bookings_provider.dart';
import 'features/my_bookings/services/my_bookings_service.dart';
import 'features/owner_bookings/providers/owner_bookings_provider.dart';
import 'features/owner_bookings/providers/owner_qr_provider.dart';
import 'features/owner_bookings/providers/owner_stats_provider.dart';
import 'features/owner_bookings/services/owner_bookings_service.dart';
import 'features/owner_schedule/providers/owner_schedule_provider.dart';
import 'features/owner_schedule/services/owner_schedule_service.dart';
import 'features/player_home/providers/player_home_provider.dart';
import 'features/player_home/services/player_home_service.dart';

class SportBookingApp extends StatefulWidget {
  const SportBookingApp({
    super.key,
    this.authService,
    this.playerHomeService,
    this.bookingService,
    this.myBookingsService,
    this.ownerScheduleService,
    this.ownerBookingsService,
  });

  final AuthService? authService;
  final PlayerHomeService? playerHomeService;
  final BookingService? bookingService;
  final MyBookingsService? myBookingsService;
  final OwnerScheduleService? ownerScheduleService;
  final OwnerBookingsService? ownerBookingsService;

  @override
  State<SportBookingApp> createState() => _SportBookingAppState();
}

class _SportBookingAppState extends State<SportBookingApp> {
  late final ApiClient _apiClient;
  late final AuthService _authService;
  late final PlayerHomeService _playerHomeService;
  late final BookingService _bookingService;
  late final MyBookingsService _myBookingsService;
  late final OwnerScheduleService _ownerScheduleService;
  late final OwnerBookingsService _ownerBookingsService;
  late final AdminService _adminService;

  @override
  void initState() {
    super.initState();
    _apiClient = ApiClient();
    _authService = widget.authService ?? AuthService(apiClient: _apiClient);
    _playerHomeService =
        widget.playerHomeService ?? PlayerHomeService(apiClient: _apiClient);
    _bookingService =
        widget.bookingService ?? BookingService(apiClient: _apiClient);
    _myBookingsService =
        widget.myBookingsService ?? MyBookingsService(apiClient: _apiClient);
    _ownerScheduleService = widget.ownerScheduleService ??
        OwnerScheduleService(apiClient: _apiClient);
    _ownerBookingsService = widget.ownerBookingsService ??
        OwnerBookingsService(apiClient: _apiClient);
    _adminService = AdminService(apiClient: _apiClient);
  }

  @override
  void dispose() {
    _apiClient.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(service: _authService),
        ),
        ChangeNotifierProvider<PlayerHomeProvider>(
          create: (_) => PlayerHomeProvider(service: _playerHomeService),
        ),
        ChangeNotifierProvider<BookingProvider>(
          create: (_) => BookingProvider(service: _bookingService),
        ),
        ChangeNotifierProvider<BookingPaymentProvider>(
          create: (_) => BookingPaymentProvider(service: _bookingService),
        ),
        ChangeNotifierProvider<MyBookingsProvider>(
          create: (_) => MyBookingsProvider(service: _myBookingsService),
        ),
        ChangeNotifierProvider<OwnerScheduleProvider>(
          create: (_) => OwnerScheduleProvider(service: _ownerScheduleService),
        ),
        ChangeNotifierProvider<OwnerBookingsProvider>(
          create: (_) => OwnerBookingsProvider(service: _ownerBookingsService),
        ),
        ChangeNotifierProvider<OwnerQrProvider>(
          create: (_) => OwnerQrProvider(service: _ownerBookingsService),
        ),
        ChangeNotifierProvider<OwnerStatsProvider>(
          create: (_) => OwnerStatsProvider(service: _ownerBookingsService),
        ),
        ChangeNotifierProvider<AdminProvider>(
          create: (_) => AdminProvider(service: _adminService),
        ),
        Provider<OwnerBookingsService>.value(
          value: _ownerBookingsService,
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _RoleNavigationRoot(),
      ),
    );
  }
}

class _RoleNavigationRoot extends StatelessWidget {
  const _RoleNavigationRoot();

  @override
  Widget build(BuildContext context) {
    final UserRole role = context.select<AuthProvider, UserRole>(
      (AuthProvider provider) => provider.currentRole,
    );

    if (role == UserRole.admin) {
      return const AdminNavigationShell(
        key: ValueKey<UserRole>(UserRole.admin),
      );
    }

    if (role == UserRole.owner) {
      return const OwnerNavigationShell(
        key: ValueKey<UserRole>(UserRole.owner),
      );
    }

    return const PlayerNavigationShell(
      key: ValueKey<UserRole>(UserRole.player),
    );
  }
}
