import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/qr_checkin_result_model.dart';

class QrResultPreviewCard extends StatelessWidget {
  const QrResultPreviewCard({
    super.key,
    required this.result,
    required this.isSubmitting,
    required this.onConfirmCheckIn,
    required this.onScanNext,
  });

  final QrCheckinResultModel result;
  final bool isSubmitting;
  final VoidCallback onConfirmCheckIn;
  final VoidCallback onScanNext;

  @override
  Widget build(BuildContext context) {
    final bool checkedIn = result.isCheckedIn;
    final String badgeLabel = checkedIn
        ? 'Đã nhận sân • ${result.bookingCode}'
        : 'Quét thành công • ${result.bookingCode}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      badgeLabel,
                      style: AppTextStyles.paymentBadge,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                result.depositNote,
                style: AppTextStyles.priceCaption,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            result.customerName,
            style: AppTextStyles.cardTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            result.courtAndTimeLabel,
            style: AppTextStyles.cardSubtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: checkedIn
                  ? AppColors.primarySoft
                  : AppColors.slotHeldBackground,
              borderRadius: AppRadius.inputBorder,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  checkedIn ? 'Trạng thái thanh toán' : 'Cần thu thêm tại sân',
                  style: checkedIn
                      ? AppTextStyles.paymentBadge
                      : AppTextStyles.remainingCollectLabel,
                ),
                Text(
                  checkedIn
                      ? 'Đã thu đủ'
                      : CurrencyFormatter.formatVnd(result.remainingAmount),
                  style: checkedIn
                      ? AppTextStyles.priceValue
                      : AppTextStyles.remainingCollectValue,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : (checkedIn ? onScanNext : onConfirmCheckIn),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.textOnPrimary,
                disabledBackgroundColor: AppColors.buttonDisabledBackground,
                disabledForegroundColor: AppColors.buttonDisabledText,
                elevation: 0,
                minimumSize: const Size(double.infinity, 46),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.buttonBorder,
                ),
                textStyle: AppTextStyles.primaryButton,
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.textOnPrimary,
                      ),
                    )
                  : Text(checkedIn ? 'Quét mã tiếp theo' : 'Xác nhận nhận sân'),
            ),
          ),
        ],
      ),
    );
  }
}
