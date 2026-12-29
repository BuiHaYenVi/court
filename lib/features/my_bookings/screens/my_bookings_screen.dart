import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../models/my_booking_model.dart';
import '../providers/my_bookings_provider.dart';
import '../widgets/booking_segmented_tabs.dart';
import '../widgets/my_booking_card.dart';
import '../widgets/qr_checkin_modal.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<MyBookingsProvider>().initialize();
    });
  }

  Future<void> _openCancelOrRescheduleSheet(MyBookingItem booking) async {
    final _BookingActionChoice? choice =
        await showModalBottomSheet<_BookingActionChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorder,
      ),
      builder: (BuildContext sheetContext) {
        return _CancelRescheduleSheet(booking: booking);
      },
    );

    if (!mounted || choice == null) {
      return;
    }

    final MyBookingsProvider provider = context.read<MyBookingsProvider>();
    if (choice == _BookingActionChoice.cancel) {
      final bool cancelled = await provider.cancelBooking(booking.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              cancelled
                  ? 'Đã hủy lịch đặt sân ${booking.bookingCode}.'
                  : 'Không thể hủy lịch lúc này. Vui lòng thử lại.',
            ),
          ),
        );
      return;
    }

    final bool rescheduled = await provider.rescheduleBooking(
      booking.id,
      newTimeLabel: 'Thứ 6, 01/01 • 19:00 - 20:00 (Sân 2)',
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            rescheduled
                ? 'Đã gửi yêu cầu đổi lịch cho đơn ${booking.bookingCode}.'
                : 'Không thể đổi lịch lúc này. Vui lòng thử lại.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final MyBookingsProvider provider = context.watch<MyBookingsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Lịch của tôi',
                            style: AppTextStyles.screenHeaderTitle,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: AppRadius.pillBorder,
                          ),
                          child: Text(
                            '${provider.upcomingCount} lịch sắp tới',
                            style: AppTextStyles.paymentBadge,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: BookingSegmentedTabs(
                      selectedTab: provider.selectedTab,
                      onTabSelected: provider.selectTab,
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

  Widget _buildBody(MyBookingsProvider provider) {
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

    if (provider.isEmpty) {
      final (String title, String message) = switch (provider.selectedTab) {
        BookingTabStatus.upcoming => (
            'Chưa có lịch sắp tới',
            'Bạn chưa có lịch đặt sân nào sắp diễn ra. Hãy tìm sân và đặt ngay.',
          ),
        BookingTabStatus.completed => (
            'Chưa có lịch đã hoàn thành',
            'Các trận đấu đã hoàn tất của bạn sẽ được lưu trữ tại đây.',
          ),
        BookingTabStatus.cancelled => (
            'Chưa có lịch đã hủy',
            'Danh sách các đơn đặt sân đã hủy sẽ hiển thị tại đây.',
          ),
      };

      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
        children: <Widget>[
          AppEmptyView(
            title: title,
            message: message,
            icon: Icons.calendar_today_rounded,
          ),
        ],
      );
    }

    final List<MyBookingItem> bookings = provider.filteredBookings;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (BuildContext context, int index) {
        final MyBookingItem booking = bookings[index];
        return MyBookingCard(
          booking: booking,
          onShowQrTap: () => QrCheckinModal.show(context, booking: booking),
          onCancelOrRescheduleTap:
              booking.tabStatus == BookingTabStatus.upcoming
                  ? () => _openCancelOrRescheduleSheet(booking)
                  : null,
        );
      },
    );
  }
}

enum _BookingActionChoice {
  reschedule,
  cancel,
}

class _CancelRescheduleSheet extends StatelessWidget {
  const _CancelRescheduleSheet({required this.booking});

  final MyBookingItem booking;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Hủy / Đổi lịch (${booking.bookingCode})',
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 6),
            Text(
              '${booking.courtName} • ${booking.timeLabel}',
              style: AppTextStyles.cardSubtitle,
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: AppRadius.inputBorder,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.verified_user_outlined,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Chính sách hoàn tiền bậc thang',
                        style: AppTextStyles.depositLabel,
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  _RefundTierRow(
                    condition: 'Hủy trước 48 giờ trở lên',
                    refund: 'Hoàn 100%',
                    style: AppTextStyles.policyRefundFull,
                  ),
                  SizedBox(height: 8),
                  _RefundTierRow(
                    condition: 'Hủy trước 24 – 48 giờ',
                    refund: 'Hoàn 70%',
                    style: AppTextStyles.policyRefundPartial,
                  ),
                  SizedBox(height: 8),
                  _RefundTierRow(
                    condition: 'Hủy dưới 6 giờ trước giờ chơi',
                    refund: 'Hoàn 0%',
                    style: AppTextStyles.policyRefundNone,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pop(_BookingActionChoice.cancel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size(double.infinity, 44),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                  textStyle: AppTextStyles.destructiveButtonLabel,
                ),
                child: const Text('Xác nhận hủy lịch'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: AppColors.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.buttonBorder,
                  side: BorderSide(color: AppColors.border, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context)
                      .pop(_BookingActionChoice.reschedule),
                  child: const SizedBox(
                    height: 44,
                    child: Center(
                      child: Text(
                        'Đổi lịch chơi',
                        style: AppTextStyles.locationTitle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefundTierRow extends StatelessWidget {
  const _RefundTierRow({
    required this.condition,
    required this.refund,
    required this.style,
  });

  final String condition;
  final String refund;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            condition,
            style: AppTextStyles.policyCondition,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          refund,
          style: style,
        ),
      ],
    );
  }
}
