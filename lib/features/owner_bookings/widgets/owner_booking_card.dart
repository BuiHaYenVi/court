import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/owner_booking_model.dart';

class OwnerBookingCard extends StatelessWidget {
  const OwnerBookingCard({
    super.key,
    required this.booking,
    required this.isSubmitting,
    required this.onConfirmTap,
    required this.onCancelOrRefundTap,
  });

  final OwnerBookingItem booking;
  final bool isSubmitting;
  final VoidCallback onConfirmTap;
  final VoidCallback onCancelOrRefundTap;

  @override
  Widget build(BuildContext context) {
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
              _OwnerStatusBadge(
                status: booking.status,
                label: booking.displayStatusBadge,
              ),
              const Spacer(),
              Text(
                booking.bookingCode,
                style: AppTextStyles.sectionCount,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            booking.customerName,
            style: AppTextStyles.cardTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            booking.customerPhone,
            style: AppTextStyles.priceCaption,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: AppRadius.inputBorder,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        booking.courtAndTimeLabel,
                        style: AppTextStyles.bookingTimeText,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        booking.dateAndDepositLabel,
                        style: AppTextStyles.priceCaption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  CurrencyFormatter.formatVnd(booking.totalAmount),
                  style: AppTextStyles.priceValue,
                ),
              ],
            ),
          ),
          if (booking.canTakeAction) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : onConfirmTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: AppColors.textOnPrimary,
                      disabledBackgroundColor:
                          AppColors.buttonDisabledBackground,
                      disabledForegroundColor: AppColors.buttonDisabledText,
                      elevation: 0,
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonBorder,
                      ),
                      textStyle: AppTextStyles.primaryButton,
                    ),
                    child: const Text('Xác nhận'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Material(
                    color: AppColors.slotBookedBackground,
                    borderRadius: AppRadius.buttonBorder,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: isSubmitting ? null : onCancelOrRefundTap,
                      child: SizedBox(
                        height: 42,
                        child: Center(
                          child: Text(
                            'Hủy / Hoàn tiền',
                            style: AppTextStyles.policyRefundNone.copyWith(
                              color: isSubmitting
                                  ? AppColors.buttonDisabledText
                                  : AppColors.slotBookedText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _OwnerStatusBadge extends StatelessWidget {
  const _OwnerStatusBadge({
    required this.status,
    required this.label,
  });

  final OwnerBookingStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = switch (status) {
      OwnerBookingStatus.confirmed => AppColors.primarySoft,
      OwnerBookingStatus.pendingDeposit => AppColors.slotHeldBackground,
      OwnerBookingStatus.checkedIn => AppColors.inputFill,
      OwnerBookingStatus.cancelled => AppColors.slotBookedBackground,
      OwnerBookingStatus.all => AppColors.inputFill,
    };

    final TextStyle textStyle = switch (status) {
      OwnerBookingStatus.confirmed => AppTextStyles.bookingStatusConfirmed,
      OwnerBookingStatus.pendingDeposit => AppTextStyles.bookingStatusPending,
      OwnerBookingStatus.checkedIn => AppTextStyles.bookingStatusCompleted,
      OwnerBookingStatus.cancelled => AppTextStyles.bookingStatusCancelled,
      OwnerBookingStatus.all => AppTextStyles.bookingStatusCompleted,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.pillBorder,
      ),
      child: Text(
        label,
        style: textStyle,
      ),
    );
  }
}
