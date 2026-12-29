import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';

class BookingBottomBar extends StatelessWidget {
  const BookingBottomBar({
    super.key,
    required this.selectedCount,
    required this.totalPrice,
    required this.isEnabled,
    required this.onContinueTap,
  });

  final int selectedCount;
  final int totalPrice;
  final bool isEnabled;
  final VoidCallback onContinueTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Đã chọn $selectedCount khung giờ',
                      style: AppTextStyles.priceCaption,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.formatVnd(totalPrice),
                      style: isEnabled
                          ? AppTextStyles.totalPriceValue
                          : AppTextStyles.totalPriceDisabled,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: isEnabled ? onContinueTap : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                  disabledBackgroundColor: AppColors.buttonDisabledBackground,
                  disabledForegroundColor: AppColors.buttonDisabledText,
                  elevation: 0,
                  minimumSize: const Size(168, 46),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                  textStyle: AppTextStyles.primaryButton,
                ),
                child: const Text('Tiếp tục đặt sân'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
