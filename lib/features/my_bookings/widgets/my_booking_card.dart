import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/my_booking_model.dart';

class MyBookingCard extends StatelessWidget {
  const MyBookingCard({
    super.key,
    required this.booking,
    required this.onShowQrTap,
    this.onCancelOrRescheduleTap,
  });

  final MyBookingItem booking;
  final VoidCallback onShowQrTap;
  final VoidCallback? onCancelOrRescheduleTap;

  @override
  Widget build(BuildContext context) {
    final bool isUpcoming = booking.tabStatus == BookingTabStatus.upcoming;
    final bool canShowQr = booking.tabStatus != BookingTabStatus.cancelled;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _BookingStatusBadge(status: booking.itemStatus),
              const Spacer(),
              Text(
                booking.bookingCode,
                style: AppTextStyles.sectionCount,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            booking.courtName,
            style: AppTextStyles.cardTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: const BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: AppRadius.inputBorder,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.access_time_rounded,
                        size: 16,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.timeLabel,
                        style: AppTextStyles.bookingTimeText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.address,
                        style: AppTextStyles.bookingAddressText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (canShowQr)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onShowQrTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 44),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                  textStyle: AppTextStyles.primaryButton,
                ),
                icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                label: const Text('Xem mã QR Check-in'),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Text(
                  'Tổng tiền sân',
                  style: AppTextStyles.cardSubtitle,
                ),
                Text(
                  CurrencyFormatter.formatVnd(booking.totalAmount),
                  style: AppTextStyles.locationTitle,
                ),
              ],
            ),
          if (isUpcoming && onCancelOrRescheduleTap != null) ...<Widget>[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: AppColors.inputFill,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.buttonBorder,
                  side: BorderSide(color: AppColors.border, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onCancelOrRescheduleTap,
                  child: const SizedBox(
                    height: 40,
                    child: Center(
                      child: Text(
                        'Hủy / Đổi lịch',
                        style: AppTextStyles.secondaryButtonLabel,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingStatusBadge extends StatelessWidget {
  const _BookingStatusBadge({required this.status});

  final BookingItemStatus status;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = switch (status) {
      BookingItemStatus.confirmed => AppColors.primarySoft,
      BookingItemStatus.pendingDeposit => AppColors.slotHeldBackground,
      BookingItemStatus.completed => AppColors.inputFill,
      BookingItemStatus.cancelled => AppColors.slotBookedBackground,
    };

    final TextStyle textStyle = switch (status) {
      BookingItemStatus.confirmed => AppTextStyles.bookingStatusConfirmed,
      BookingItemStatus.pendingDeposit => AppTextStyles.bookingStatusPending,
      BookingItemStatus.completed => AppTextStyles.bookingStatusCompleted,
      BookingItemStatus.cancelled => AppTextStyles.bookingStatusCancelled,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.pillBorder,
      ),
      child: Text(
        status.label,
        style: textStyle,
      ),
    );
  }
}
