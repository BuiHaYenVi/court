import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class QrScannerHeader extends StatelessWidget {
  const QrScannerHeader({
    super.key,
    required this.isTorchOn,
    required this.onToggleTorch,
  });

  final bool isTorchOn;
  final VoidCallback onToggleTorch;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: AppColors.scannerBackground,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Chủ sân • Check-in nhanh',
                  style: AppTextStyles.scannerCaption,
                ),
                SizedBox(height: 2),
                Text(
                  'Quét mã QR khách',
                  style: AppTextStyles.scannerTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: isTorchOn
                ? AppColors.scannerTorchOnBackground
                : AppColors.scannerSurface,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.pillBorder,
              side: BorderSide(
                color: isTorchOn ? AppColors.slotHeld : AppColors.scannerBorder,
                width: 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onToggleTorch,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isTorchOn
                          ? Icons.flashlight_on_rounded
                          : Icons.flashlight_off_outlined,
                      size: 16,
                      color: isTorchOn
                          ? AppColors.scannerTorchOnText
                          : AppColors.textOnPrimary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Đèn flash',
                      style: AppTextStyles.scannerTorchLabel.copyWith(
                        color: isTorchOn
                            ? AppColors.scannerTorchOnText
                            : AppColors.textOnPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
