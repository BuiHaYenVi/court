import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../auth/providers/auth_provider.dart';
import '../../booking/providers/booking_payment_provider.dart';
import '../../booking/providers/booking_provider.dart';
import '../../my_bookings/providers/my_bookings_provider.dart';
import '../../owner_bookings/providers/owner_bookings_provider.dart';
import '../../owner_bookings/providers/owner_qr_provider.dart';
import '../../owner_bookings/providers/owner_stats_provider.dart';
import '../../owner_schedule/providers/owner_schedule_provider.dart';
import '../../player_home/providers/player_home_provider.dart';
import '../providers/admin_provider.dart';

class AdminPayoutsStatsScreen extends StatefulWidget {
  const AdminPayoutsStatsScreen({super.key});

  @override
  State<AdminPayoutsStatsScreen> createState() =>
      _AdminPayoutsStatsScreenState();
}

class _AdminPayoutsStatsScreenState extends State<AdminPayoutsStatsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<AdminProvider>().loadPayoutsAndStats();
    });
  }

  void _logout() {
    final AuthProvider auth = context.read<AuthProvider>();
    final AdminProvider admin = context.read<AdminProvider>();
    final PlayerHomeProvider home = context.read<PlayerHomeProvider>();
    final BookingProvider booking = context.read<BookingProvider>();
    final BookingPaymentProvider payment =
        context.read<BookingPaymentProvider>();
    final MyBookingsProvider myBookings = context.read<MyBookingsProvider>();
    final OwnerScheduleProvider schedule =
        context.read<OwnerScheduleProvider>();
    final OwnerBookingsProvider ownerBookings =
        context.read<OwnerBookingsProvider>();
    final OwnerQrProvider qr = context.read<OwnerQrProvider>();
    final OwnerStatsProvider ownerStats = context.read<OwnerStatsProvider>();

    auth.logout(
      onClearRoleState: () {
        admin.resetState();
        home.resetState();
        booking.resetState();
        payment.resetState();
        myBookings.resetState();
        schedule.resetState();
        ownerBookings.resetState();
        qr.resetState();
        ownerStats.resetState();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AdminProvider provider = context.watch<AdminProvider>();
    final Map<String, dynamic> stats = provider.stats;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Đối soát & Thống kê',
                      style: AppTextStyles.screenHeaderTitle,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _logout,
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: AppColors.error,
                    ),
                    label: const Text(
                      'Đăng xuất',
                      style: AppTextStyles.bookingStatusCancelled,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: provider.loadPayoutsAndStats,
                child: provider.isLoading
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: const <Widget>[AppLoadingView(itemCount: 2)],
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppRadius.cardBorder,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Text(
                                  'Tổng quan hệ thống',
                                  style: AppTextStyles.cardTitle,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Người dùng: ${stats['totalUsers'] ?? 0} • Cụm sân đã duyệt: ${stats['totalVenues'] ?? 0}',
                                  style: AppTextStyles.cardSubtitle,
                                ),
                                Text(
                                  'Hoa hồng đã chốt: ${CurrencyFormatter.formatVnd((stats['totalCommission'] as num?)?.toInt() ?? 0)}',
                                  style: AppTextStyles.policyRefundFull,
                                ),
                                Text(
                                  'Đã chuyển đối soát: ${CurrencyFormatter.formatVnd((stats['totalPaidOut'] as num?)?.toInt() ?? 0)}',
                                  style: AppTextStyles.cardSubtitle,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: provider.isSubmitting ||
                                    provider.payoutPreviews.isEmpty
                                ? null
                                : () async {
                                    await provider.generatePayouts();
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryDark,
                              foregroundColor: AppColors.textOnPrimary,
                              minimumSize: const Size(double.infinity, 46),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.buttonBorder,
                              ),
                            ),
                            icon: const Icon(Icons.receipt_long_rounded),
                            label: Text(
                              'Chốt kỳ đối soát tuần này (${provider.payoutPreviews.length} sân)',
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Các kỳ đối soát đã tạo',
                            style: AppTextStyles.cardTitle,
                          ),
                          const SizedBox(height: 10),
                          if (provider.payouts.isEmpty)
                            const Text(
                              'Chưa có kỳ đối soát nào.',
                              style: AppTextStyles.cardSubtitle,
                            )
                          else
                            ...provider.payouts.map((Map<String, dynamic> p) {
                              final String id = p['id'] as String? ?? '';
                              final String status =
                                  p['status'] as String? ?? 'pending';
                              final int net =
                                  (p['netPayout'] as num?)?.toInt() ?? 0;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: const BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: AppRadius.cardBorder,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            p['venueName'] as String? ?? '',
                                            style: AppTextStyles.cardTitle,
                                          ),
                                          Text(
                                            '${p['periodStart']} → ${p['periodEnd']}',
                                            style: AppTextStyles.cardSubtitle,
                                          ),
                                          Text(
                                            'Chi trả: ${CurrencyFormatter.formatVnd(net)}',
                                            style:
                                                AppTextStyles.policyRefundFull,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (status == 'pending')
                                      ElevatedButton(
                                        onPressed: provider.isSubmitting
                                            ? null
                                            : () => provider.markPayoutPaid(id),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor:
                                              AppColors.textOnPrimary,
                                        ),
                                        child: const Text('Đã CK'),
                                      )
                                    else
                                      const Text(
                                        'Đã trả',
                                        style: AppTextStyles.policyRefundFull,
                                      ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
