import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../models/owner_booking_model.dart';
import '../providers/owner_bookings_provider.dart';
import '../widgets/owner_booking_card.dart';
import '../widgets/owner_booking_filter_bar.dart';

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key});

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  late final OwnerBookingsProvider _bookingsProvider;

  @override
  void initState() {
    super.initState();
    _bookingsProvider = context.read<OwnerBookingsProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _bookingsProvider.initialize();
    });
  }

  @override
  void dispose() {
    _bookingsProvider.stopCountdown();
    super.dispose();
  }

  Future<void> _handleConfirm(OwnerBookingItem booking) async {
    final bool success = await _bookingsProvider.confirmBooking(booking.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Đã xác nhận đơn ${booking.bookingCode} (${booking.customerName}).'
                : 'Không thể xác nhận đơn lúc này. Vui lòng thử lại.',
          ),
        ),
      );
  }

  Future<void> _handleCancelOrRefund(OwnerBookingItem booking) async {
    final bool? confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorder,
      ),
      builder: (BuildContext sheetContext) {
        return _CancelRefundConfirmationSheet(booking: booking);
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    final bool success =
        await _bookingsProvider.cancelOrRefundBooking(booking.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Đã hủy và xử lý hoàn tiền cho đơn ${booking.bookingCode}.'
                : 'Không thể hủy đơn lúc này. Vui lòng thử lại.',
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
            OwnerBookingFilterBar(
              selectedFilter: provider.selectedFilter,
              filteredCount: provider.filteredCount,
              onFilterSelected: provider.selectFilter,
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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: const <Widget>[
          AppLoadingView(itemCount: 3),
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
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
        children: <Widget>[
          AppEmptyView(
            title: 'Không có đơn đặt phù hợp',
            message:
                'Hiện chưa có đơn đặt sân nào ở trạng thái "${provider.selectedFilter.label}".',
            icon: Icons.assignment_outlined,
            actionLabel: provider.selectedFilter != OwnerBookingStatus.all
                ? 'Xem tất cả đơn'
                : null,
            onAction: provider.selectedFilter != OwnerBookingStatus.all
                ? () => provider.selectFilter(OwnerBookingStatus.all)
                : null,
          ),
        ],
      );
    }

    final List<OwnerBookingItem> bookings = provider.filteredBookings;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (BuildContext context, int index) {
        final OwnerBookingItem booking = bookings[index];
        return OwnerBookingCard(
          booking: booking,
          isSubmitting: provider.isSubmitting,
          onConfirmTap: () => _handleConfirm(booking),
          onCancelOrRefundTap: () => _handleCancelOrRefund(booking),
        );
      },
    );
  }
}

class _CancelRefundConfirmationSheet extends StatelessWidget {
  const _CancelRefundConfirmationSheet({required this.booking});

  final OwnerBookingItem booking;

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
              'Xác nhận hủy / hoàn tiền (${booking.bookingCode})',
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 8),
            Text(
              '${booking.customerName} • ${booking.courtAndTimeLabel}',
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    'Số tiền cọc xử lý hoàn',
                    style: AppTextStyles.depositLabel,
                  ),
                  Text(
                    CurrencyFormatter.formatVnd(booking.depositAmount),
                    style: AppTextStyles.priceValue,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: Material(
                    color: AppColors.inputFill,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonBorder,
                      side: BorderSide(color: AppColors.border, width: 1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(false),
                      child: const SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            'Đóng',
                            style: AppTextStyles.locationTitle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: AppColors.textOnPrimary,
                      minimumSize: const Size(0, 44),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonBorder,
                      ),
                      textStyle: AppTextStyles.destructiveButtonLabel,
                    ),
                    child: const Text('Xác nhận hủy'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
