import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/user_role.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../auth/providers/auth_provider.dart';
import '../../booking/providers/booking_payment_provider.dart';
import '../../booking/providers/booking_provider.dart';
import '../../my_bookings/providers/my_bookings_provider.dart';
import '../../owner_schedule/providers/owner_schedule_provider.dart';
import '../../player_home/providers/player_home_provider.dart';
import '../models/owner_stats_model.dart';
import '../providers/owner_bookings_provider.dart';
import '../providers/owner_qr_provider.dart';
import '../providers/owner_stats_provider.dart';
import '../widgets/hourly_occupancy_chart.dart';
import '../widgets/kpi_summary_grid.dart';
import '../widgets/owner_stats_header.dart';

class OwnerStatsScreen extends StatefulWidget {
  const OwnerStatsScreen({super.key});

  @override
  State<OwnerStatsScreen> createState() => _OwnerStatsScreenState();
}

class _OwnerStatsScreenState extends State<OwnerStatsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<OwnerStatsProvider>().initialize();
    });
  }

  void _switchToPlayerRole() {
    final AuthProvider authProvider = context.read<AuthProvider>();
    final PlayerHomeProvider playerHomeProvider =
        context.read<PlayerHomeProvider>();
    final BookingProvider bookingProvider = context.read<BookingProvider>();
    final BookingPaymentProvider bookingPaymentProvider =
        context.read<BookingPaymentProvider>();
    final MyBookingsProvider myBookingsProvider =
        context.read<MyBookingsProvider>();
    final OwnerScheduleProvider ownerScheduleProvider =
        context.read<OwnerScheduleProvider>();
    final OwnerBookingsProvider ownerBookingsProvider =
        context.read<OwnerBookingsProvider>();
    final OwnerQrProvider ownerQrProvider = context.read<OwnerQrProvider>();
    final OwnerStatsProvider ownerStatsProvider =
        context.read<OwnerStatsProvider>();

    authProvider.switchRole(
      UserRole.player,
      onClearRoleState: () {
        playerHomeProvider.resetState();
        bookingProvider.resetState();
        bookingPaymentProvider.resetState();
        myBookingsProvider.resetState();
        ownerScheduleProvider.resetState();
        ownerBookingsProvider.resetState();
        ownerQrProvider.resetState();
        ownerStatsProvider.resetState();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final OwnerStatsProvider provider = context.watch<OwnerStatsProvider>();
    final String venueName = provider.stats?.venueName ?? 'Phú Thọ Arena';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            OwnerStatsHeader(
              venueName: venueName,
              onSwitchToPlayerTap: _switchToPlayerRole,
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: provider.refresh,
                child: _buildBody(provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(OwnerStatsProvider provider) {
    if (provider.isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: const <Widget>[
          AppLoadingView(itemCount: 2),
        ],
      );
    }

    if (provider.hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
        children: <Widget>[
          AppErrorView(
            message: provider.errorMessage!,
            onRetry: provider.retry,
          ),
        ],
      );
    }

    final OwnerDashboardStats? stats = provider.stats;
    if (stats == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
        children: const <Widget>[
          AppEmptyView(
            title: 'Chưa có số liệu thống kê',
            message: 'Số liệu doanh thu và tỷ lệ lấp đầy sân sẽ hiển thị tại đây.',
            icon: Icons.bar_chart_rounded,
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: <Widget>[
        KpiSummaryGrid(stats: stats),
        const SizedBox(height: 16),
        HourlyOccupancyChart(items: stats.hourlyOccupancy),
      ],
    );
  }
}
