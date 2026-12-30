import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../owner_schedule/models/owner_schedule_model.dart';
import '../models/owner_booking_model.dart';
import '../models/qr_checkin_result_model.dart';
import '../providers/owner_bookings_provider.dart';

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key});

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  static const List<OwnerBookingStatus> _filterOptions =
      <OwnerBookingStatus>[
    OwnerBookingStatus.all,
    OwnerBookingStatus.confirmed,
    OwnerBookingStatus.checkedIn,
    OwnerBookingStatus.cancelled,
    OwnerBookingStatus.expired,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<OwnerBookingsProvider>().initialize();
    });
  }

  Future<void> _handleCheckIn(
    OwnerBookingsProvider provider,
    OwnerBookingItem item,
  ) async {
    final QrCheckinResultModel? result = await provider.checkInBooking(item);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result != null
                ? 'Check-in thành công ${result.bookingCode} • Thu thêm ${CurrencyFormatter.formatVnd(result.remainingAmount)}'
                : (provider.actionErrorMessage ??
                    'Không thể check-in đơn lúc này.'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final OwnerBookingsProvider provider =
        context.watch<OwnerBookingsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Quản lý đơn đặt',
                          style: AppTextStyles.screenHeaderTitle,
                        ),
                      ),
                      if (!provider.isLoading && !provider.hasError)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: AppRadius.pillBorder,
                          ),
                          child: Text(
                            '${provider.bookings.length} đơn',
                            style: AppTextStyles.paymentBadge,
                          ),
                        ),
                    ],
                  ),
                  if (provider.venues.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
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
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filterOptions.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (BuildContext context, int index) {
                        final OwnerBookingStatus option = _filterOptions[index];
                        final bool selected = option == provider.selectedFilter;
                        return ChoiceChip(
                          label: Text(option.label),
                          selected: selected,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.inputFill,
                          labelStyle: selected
                              ? AppTextStyles.chipActive
                              : AppTextStyles.chipInactive,
                          onSelected: (_) => provider.selectFilter(option),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: provider.loadBookings,
                child: _buildBody(provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(OwnerBookingsProvider provider) {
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

    if (provider.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const <Widget>[
          AppEmptyView(
            title: 'Không có đơn đặt phù hợp',
            message: 'Chưa có đơn đặt sân nào khớp với bộ lọc hiện tại.',
            icon: Icons.assignment_outlined,
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: provider.bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (BuildContext context, int index) {
        final OwnerBookingItem item = provider.bookings[index];
        return _OwnerBookingCard(
          item: item,
          isSubmitting: provider.isSubmitting,
          onCheckInTap:
              item.canCheckIn ? () => _handleCheckIn(provider, item) : null,
        );
      },
    );
  }
}

class _OwnerBookingCard extends StatelessWidget {
  const _OwnerBookingCard({
    required this.item,
    required this.isSubmitting,
    this.onCheckInTap,
  });

  final OwnerBookingItem item;
  final bool isSubmitting;
  final VoidCallback? onCheckInTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, TextStyle style) = switch (item.status) {
      OwnerBookingStatus.confirmed => (
          AppColors.primarySoft,
          AppTextStyles.bookingStatusConfirmed,
        ),
      OwnerBookingStatus.checkedIn => (
          AppColors.inputFill,
          AppTextStyles.bookingStatusCompleted,
        ),
      OwnerBookingStatus.holding => (
          AppColors.slotHeldBackground,
          AppTextStyles.bookingStatusPending,
        ),
      _ => (
          AppColors.slotBookedBackground,
          AppTextStyles.bookingStatusCancelled,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Text(item.statusBadgeLabel, style: style),
              ),
              const Spacer(),
              Text(item.bookingCode, style: AppTextStyles.sectionCount),
            ],
          ),
          const SizedBox(height: 10),
          Text(item.customerName, style: AppTextStyles.cardTitle),
          if (item.customerPhone.isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Text(item.customerPhone, style: AppTextStyles.cardSubtitle),
          ],
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: AppRadius.inputBorder,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${item.playDate} • ${item.courtAndTimeLabel}',
                  style: AppTextStyles.bookingTimeText,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tổng: ${CurrencyFormatter.formatVnd(item.totalAmount)} • Cọc: ${CurrencyFormatter.formatVnd(item.depositAmount)}',
                  style: AppTextStyles.bookingAddressText,
                ),
              ],
            ),
          ),
          if (onCheckInTap != null) ...<Widget>[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isSubmitting ? null : onCheckInTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size(double.infinity, 44),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                ),
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                label: const Text('Check-in nhận sân'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
