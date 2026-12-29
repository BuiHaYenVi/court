import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/booking_payment_model.dart';

class HoldCountdownBanner extends StatelessWidget {
  const HoldCountdownBanner({
    super.key,
    required this.formattedCountdown,
    required this.paymentStatus,
  });

  final String formattedCountdown;
  final PaymentStatus paymentStatus;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = switch (paymentStatus) {
      PaymentStatus.pending => AppColors.slotHeldBackground,
      PaymentStatus.confirmed => AppColors.primarySoft,
      PaymentStatus.expired => AppColors.slotBookedBackground,
    };

    final Color borderColor = switch (paymentStatus) {
      PaymentStatus.pending => AppColors.slotHeld,
      PaymentStatus.confirmed => AppColors.primary,
      PaymentStatus.expired => AppColors.slotBooked,
    };

    final Color contentColor = switch (paymentStatus) {
      PaymentStatus.pending => AppColors.slotHeldText,
      PaymentStatus.confirmed => AppColors.primaryDark,
      PaymentStatus.expired => AppColors.slotBookedText,
    };

    final IconData iconData = switch (paymentStatus) {
      PaymentStatus.pending => Icons.timer_outlined,
      PaymentStatus.confirmed => Icons.check_circle_outline_rounded,
      PaymentStatus.expired => Icons.timer_off_outlined,
    };

    final String statusText = switch (paymentStatus) {
      PaymentStatus.pending => 'Đang giữ chỗ',
      PaymentStatus.confirmed => PaymentStatus.confirmed.label,
      PaymentStatus.expired => PaymentStatus.expired.label,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.inputBorder,
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            iconData,
            size: 18,
            color: contentColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              statusText,
              style: AppTextStyles.countdownLabel.copyWith(
                color: contentColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (paymentStatus != PaymentStatus.confirmed) ...<Widget>[
            const SizedBox(width: 12),
            Text(
              formattedCountdown,
              style: AppTextStyles.countdownTimer.copyWith(
                color: contentColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
