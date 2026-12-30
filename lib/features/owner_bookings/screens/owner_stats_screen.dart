import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../auth/providers/auth_provider.dart';
import '../../booking/providers/booking_payment_provider.dart';
import '../../booking/providers/booking_provider.dart';
import '../../my_bookings/providers/my_bookings_provider.dart';
import '../../owner_schedule/models/owner_schedule_model.dart';
import '../../owner_schedule/providers/owner_schedule_provider.dart';
import '../../player_home/providers/player_home_provider.dart';
import '../models/owner_stats_model.dart';
import '../providers/owner_bookings_provider.dart';
import '../providers/owner_qr_provider.dart';
import '../providers/owner_stats_provider.dart';
import '../widgets/owner_stats_header.dart';
import 'owner_venue_settings_screen.dart';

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

  void _handleLogout() {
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

    authProvider.logout(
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
    final String venueName = provider.stats?.venueName ?? 'Cụm sân của bạn';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            OwnerStatsHeader(
              venueName: venueName,
              onLogoutTap: _handleLogout,
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              color: AppColors.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (provider.venues.isNotEmpty) ...<Widget>[
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: provider.venues.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final OwnerVenueOption venue = provider.venues[index];
                          final bool selected =
                              venue.id == provider.selectedVenueId;
                          return ChoiceChip(
                            label: Text(venue.name),
                            selected: selected,
                            selectedColor: AppColors.primaryDark,
                            backgroundColor: AppColors.inputFill,
                            labelStyle: selected
                                ? AppTextStyles.chipActive
                                : AppTextStyles.chipInactive,
                            onSelected: (_) => provider.selectVenue(venue.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('Tuần này'),
                        selected: provider.range == 'week',
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.inputFill,
                        labelStyle: provider.range == 'week'
                            ? AppTextStyles.chipActive
                            : AppTextStyles.chipInactive,
                        onSelected: (_) => provider.selectRange('week'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Tháng này'),
                        selected: provider.range == 'month',
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.inputFill,
                        labelStyle: provider.range == 'month'
                            ? AppTextStyles.chipActive
                            : AppTextStyles.chipInactive,
                        onSelected: (_) => provider.selectRange('month'),
                      ),
                    ],
                  ),
                ],
              ),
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
        padding: const EdgeInsets.all(16),
        children: const <Widget>[AppLoadingView(itemCount: 2)],
      );
    }

    if (provider.hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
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
        padding: const EdgeInsets.all(24),
        children: const <Widget>[
          AppEmptyView(
            title: 'Chưa có số liệu thống kê',
            message: 'Dữ liệu doanh thu sẽ hiển thị khi có đơn đặt sân.',
            icon: Icons.bar_chart_rounded,
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: <Widget>[
        Text(
          'Kỳ thống kê: ${stats.startDate} đến ${stats.endDate}',
          style: AppTextStyles.cardSubtitle,
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: <Widget>[
            _StatTile(
              title: 'Doanh thu thực',
              value: CurrencyFormatter.formatVnd(stats.netRevenue),
              valueStyle: AppTextStyles.kpiValuePrimary,
            ),
            _StatTile(
              title: 'Tỷ lệ lấp đầy',
              value: '${stats.occupancyRate}%',
              valueStyle: AppTextStyles.kpiValuePrimary,
            ),
            _StatTile(
              title: 'Tổng tiền cọc',
              value: CurrencyFormatter.formatVnd(stats.grossDeposit),
              valueStyle: AppTextStyles.kpiValueNeutral,
            ),
            _StatTile(
              title: 'Hoàn tiền',
              value: CurrencyFormatter.formatVnd(stats.refundedAmount),
              valueStyle: AppTextStyles.kpiValueDanger,
            ),
            _StatTile(
              title: 'Tổng đơn',
              value: '${stats.totalBookings}',
              valueStyle: AppTextStyles.kpiValueNeutral,
            ),
            _StatTile(
              title: 'Đã xác nhận',
              value: '${stats.confirmedCount}',
              valueStyle: AppTextStyles.kpiValuePrimary,
            ),
            _StatTile(
              title: 'Đã check-in',
              value: '${stats.checkedInCount}',
              valueStyle: AppTextStyles.kpiValueNeutral,
            ),
            _StatTile(
              title: 'Đã hủy / hết hạn',
              value: '${stats.cancelledCount}',
              valueStyle: AppTextStyles.kpiValueDanger,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => OwnerVenueSettingsScreen(
                    venueId: stats.venueId,
                    venueName: stats.venueName,
                  ),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryDark,
              side: const BorderSide(color: AppColors.primary),
              backgroundColor: AppColors.surface,
              minimumSize: const Size(double.infinity, 46),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.buttonBorder,
              ),
            ),
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: const Text('Cài đặt giá sân, STK & Xem đối soát'),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.title,
    required this.value,
    required this.valueStyle,
  });

  final String title;
  final String value;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(title, style: AppTextStyles.kpiTitle),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: valueStyle),
          ),
        ],
      ),
    );
  }
}
